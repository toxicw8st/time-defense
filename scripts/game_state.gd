extends Node

## Central GameState autoload owning the single GameClock, Speed Toggle, Meta-Progression, and MissionState.
## Notation:
## s$ = spawn cost (threat cost to spawn an enemy unit)
## b$ = bounty (player $ earned for killing an enemy unit)
## $  = player money (starting $, tower $, refinery $, base-attack $)

signal before_mission_reset
signal mission_reset
signal mission_ended(outcome: String, reason: String)
signal lives_changed(new_lives: int)
signal enemy_base_hp_changed(new_hp: int)
signal economy_changed
signal enemy_killed(enemy_type: String, money_gained: int, research_gained: int, world_pos: Vector2)
signal enemy_leaked(enemy_type: String, lives_lost: int, world_pos: Vector2)
signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)
signal time_power_used(power_name: String)
signal surge_triggered(surge_count: int)
signal speed_changed(new_speed: float, is_paused: bool)
signal event_logged(message: String)
signal citadel_upgraded(new_stage: int)
signal ability_upgraded(ability_key: String, new_tier: int)
signal endless_started

class MissionState:
	var wave_number: int = 1
	var lives: int = Balance.PLAYER_STARTING_LIVES
	var enemy_base_hp: int = Balance.ENEMY_BASE_MAX_HP
	var mutations: Dictionary = {
		"armoured_stacks": 0,
		"armoured_active_stacks": 0, # Stays unchanged during a Rewind replay; syncs for the next NEW wave
		"thaw_stacks": 0,
		"thaw_hp_stacks": 0, # Activates on subsequent waves after Pause
		"swift_stacks": 0,
	}
	var rewound_in_current_build_phase: bool = false
	var surge_count: int = 0
	var surge_deadline_wave: int = 1 + Balance.SURGE_WAVE_SPAN # Beginning of Wave 6 initially
	var surge_timer_seconds: float = Balance.SURGE_BASE_WINDOW
	var manipulator_level: int = 1
	var manipulator_upgrading_remaining: float = 0.0
	var total_assets_spent: int = 0 # Cumulative $ spent on towers, upgrades, and refineries
	var replay_count_this_wave: int = 0
	var economy: Dictionary = {
		"money": Balance.STARTING_MONEY,
		"research": Balance.STARTING_RESEARCH,
		"refineries_owned": Balance.STARTING_REFINERIES,
		"refinery_tier": 1,
	}
	var ability_levels: Dictionary = {"pause": 1, "haste": 1, "rewind": 1}
	var citadel_stage: int = 0 # 0=Base, 1=Fortified, 2=Chrono-Dreadnought, 3=True Chrono-Singularity
	var citadel_sacrifices: Dictionary = {"kinetic": 0, "explosive": 0, "energy": 0, "chrono": 0, "economy": 0}
	var citadel_total_damage: float = 0.0
	var citadel_total_kills: int = 0
	var owned_research: Dictionary = {}
	var cleared_waves: Dictionary = {}
	var shown_prompts: Dictionary = {}
	var towers: Array[Dictionary] = []
	var is_over: bool = false
	var outcome: String = "" # "won", "lost", "stalled"
	var end_reason: String = ""
	var stats: Dictionary = {
		"waves_completed": 0,
		"powers_used": {"rewind": 0, "pause": 0, "haste": 0},
		"surges_suffered": 0,
		"charges_fired": 0,
		"money_earned": 0,
		"research_earned": 0,
		"time_towers_built": 0,
		"cold_lunch_awarded": false,
	}
	var seen_radio_beats: Dictionary = {}

var mission: MissionState = MissionState.new()
var mission_elapsed_seconds: float = 0.0
var is_clock_paused: bool = false
var is_wave_active: bool = false
var is_enemies_frozen: bool = false
var is_haste_active: bool = false
var base_attack_charging_active: bool = false
var prompts_muted: bool = false
var guide_completed: bool = false

# --- Speed Toggle (0.5x=1.5, 1x=3.0 DEFAULT, 1.5x=4.5 + Pause) ---
var game_speed: float = Balance.DEFAULT_GAME_SPEED
var is_speed_paused: bool = false
var _sim_hit_stop_remaining: float = 0.0
var _sim_hit_stop_cooldown: float = 0.0

# --- Persistent Rogue-Like Meta-Progression (Persists across missions, levels & sessions via user://) ---
const SAVE_FILE_PATH: String = "user://timedefense_save.cfg"

var meta_research: int = 0
var meta_research_ranks: Dictionary = {
	"rapid_cycling": 0,
	"reinforced_shots": 0,
	"extended_optics": 0,
	"efficient_manipulator": 0,
	"hive_breaker": 0,
}
var level_medals: Dictionary = {} # level_id (int) -> {"cleared": bool, "best_difficulty": String, "best_wave": int}
var achievements: Dictionary = {"cold_lunch": false}
var selected_mission_level: int = Balance.BASE_ATTACK_DEFAULT_LEVEL # 1/N rule: Level 1..5 shots
var selected_map_level: int = 1 # Map layout 1..5
var difficulty_key: String = "standard" # "standard" | "hard" | "nightmare"
var is_endless_mode: bool = false
var auto_wave_enabled: bool = false
var show_damage_numbers: bool = true
var sfx_volume: float = 0.85
var music_volume: float = 0.45
var voice_volume: float = 0.90
var saved_sfx_muted: bool = false
var voice_muted: bool = false
var reduce_screen_shake: bool = false
var reduce_flashes: bool = false
var is_sandbox_mode: bool = false
var sandbox_instant_build: bool = true
var sandbox_no_loss: bool = true
var sandbox_leaks: int = 0

# --- Scene Handoff State (Standalone Title Screen <-> Active Level / Save Loading) ---
var launched_from_title: bool = false
var pending_load_slot: String = ""
var pending_load_base_dir: String = ""
var pending_title_page: String = "home"


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		load_meta_progress()
	reset_mission()


func save_meta_progress(path: String = SAVE_FILE_PATH) -> bool:
	if DisplayServer.get_name() == "headless" and path == SAVE_FILE_PATH:
		return false
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "research", meta_research)
	for k in meta_research_ranks.keys():
		cfg.set_value("ranks", k, int(meta_research_ranks[k]))
	for lvl_id in level_medals.keys():
		cfg.set_value("medals", "level_%d" % int(lvl_id), level_medals[lvl_id])
	for ach_k in achievements.keys():
		cfg.set_value("achievements", str(ach_k), bool(achievements[ach_k]))
	cfg.set_value("prefs", "difficulty", difficulty_key)
	cfg.set_value("prefs", "prompts_muted", prompts_muted)
	cfg.set_value("prefs", "guide_completed", guide_completed)
	cfg.set_value("prefs", "show_damage_numbers", show_damage_numbers)
	cfg.set_value("prefs", "auto_wave", auto_wave_enabled)
	cfg.set_value("prefs", "sfx_volume", sfx_volume)
	cfg.set_value("prefs", "music_volume", music_volume)
	cfg.set_value("prefs", "voice_volume", voice_volume)
	cfg.set_value("prefs", "voice_muted", voice_muted)
	cfg.set_value("prefs", "reduce_screen_shake", reduce_screen_shake)
	cfg.set_value("prefs", "reduce_flashes", reduce_flashes)
	if SfxManager != null:
		cfg.set_value("prefs", "sfx_muted", SfxManager.muted)
	return cfg.save(path) == OK


func load_meta_progress(path: String = SAVE_FILE_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	meta_research = maxi(0, int(cfg.get_value("meta", "research", 0)))
	for k in meta_research_ranks.keys():
		meta_research_ranks[k] = maxi(0, int(cfg.get_value("ranks", k, 0)))
	level_medals.clear()
	achievements["cold_lunch"] = false
	for lvl_id in range(1, Balance.MAX_MISSION_LEVELS + 1):
		var key_str: String = "level_%d" % lvl_id
		if cfg.has_section_key("medals", key_str):
			var v = cfg.get_value("medals", key_str, {})
			if v is Dictionary:
				level_medals[lvl_id] = v
	for ach_k in achievements.keys():
		achievements[ach_k] = bool(cfg.get_value("achievements", str(ach_k), false))
	var saved_diff: String = str(cfg.get_value("prefs", "difficulty", "standard"))
	if Balance.DIFFICULTY_PRESETS.has(saved_diff):
		difficulty_key = saved_diff
	prompts_muted = bool(cfg.get_value("prefs", "prompts_muted", false))
	guide_completed = bool(cfg.get_value("prefs", "guide_completed", false))
	show_damage_numbers = bool(cfg.get_value("prefs", "show_damage_numbers", true))
	auto_wave_enabled = bool(cfg.get_value("prefs", "auto_wave", false))
	sfx_volume = clampf(float(cfg.get_value("prefs", "sfx_volume", 0.85)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("prefs", "music_volume", 0.45)), 0.0, 1.0)
	voice_volume = clampf(float(cfg.get_value("prefs", "voice_volume", 0.90)), 0.0, 1.0)
	saved_sfx_muted = bool(cfg.get_value("prefs", "sfx_muted", false))
	voice_muted = bool(cfg.get_value("prefs", "voice_muted", false))
	reduce_screen_shake = bool(cfg.get_value("prefs", "reduce_screen_shake", false))
	reduce_flashes = bool(cfg.get_value("prefs", "reduce_flashes", false))
	if SfxManager != null:
		SfxManager.set_volume_linear(sfx_volume)
		if SfxManager.has_method("set_music_volume_linear"):
			SfxManager.set_music_volume_linear(music_volume)
		SfxManager.set_muted(saved_sfx_muted)
	_sync_mission_research_mirror()
	economy_changed.emit()
	return true


func set_difficulty(diff_key: String) -> void:
	if Balance.DIFFICULTY_PRESETS.has(diff_key):
		difficulty_key = diff_key
		save_meta_progress()
		economy_changed.emit()


func get_difficulty_cfg() -> Dictionary:
	return Balance.DIFFICULTY_PRESETS.get(difficulty_key, Balance.DIFFICULTY_PRESETS["standard"])


func uses_construction_timers() -> bool:
	if is_sandbox_mode:
		return not sandbox_instant_build
	return bool(get_difficulty_cfg().get("has_construction_timers", false))


func get_level_cfg() -> Dictionary:
	return Balance.LEVELS.get(selected_map_level, Balance.LEVELS[1])


func record_best_wave(lvl_id: int, wave_reached: int) -> void:
	if is_sandbox_mode or wave_reached <= 0:
		return
	var prev: Dictionary = level_medals.get(lvl_id, {"cleared": false, "best_difficulty": difficulty_key, "best_wave": 0})
	if wave_reached > int(prev.get("best_wave", 0)):
		level_medals[lvl_id] = {
			"cleared": bool(prev.get("cleared", false)),
			"best_difficulty": str(prev.get("best_difficulty", difficulty_key)),
			"best_wave": wave_reached,
		}
		save_meta_progress()


func get_level_best_wave(lvl_id: int) -> int:
	return int(level_medals.get(lvl_id, {}).get("best_wave", 0))


func restore_lives(amount: int) -> void:
	if amount <= 0 or mission == null:
		return
	mission.lives = mini(Balance.PLAYER_STARTING_LIVES, mission.lives + amount)
	lives_changed.emit(mission.lives)


func get_ability_level(ability_key: String) -> int:
	if mission == null:
		return 1
	return clampi(int(mission.ability_levels.get(ability_key, 1)), 1, Balance.TIME_ABILITY_MAX_TIER)


func get_ability_tier_cfg(ability_key: String) -> Dictionary:
	return Balance.get_time_ability_tier_cfg(ability_key, get_ability_level(ability_key))


func get_citadel_damage_multiplier() -> float:
	var ranks: int = get_research_rank("hive_breaker")
	if ranks <= 0 and mission != null and mission.owned_research.get("hive_breaker", false):
		ranks = 1
	return 1.0 + float(ranks) * float(Balance.RESEARCH_NODES["hive_breaker"]["base_attack_bonus"])


func get_citadel_global_speed_bonus() -> float:
	if mission == null or mission.citadel_stage <= 0:
		return 0.0
	return float(Balance.CITADEL_STAGES.get(mission.citadel_stage, {}).get("global_speed_bonus", 0.0))


func get_overclock_crit_bonus() -> float:
	if not is_haste_active:
		return 0.0
	return float(get_ability_tier_cfg("haste").get("crit_bonus", 0.0))


func get_freeze_brittle_bonus() -> float:
	if not is_enemies_frozen:
		return 0.0
	return float(get_ability_tier_cfg("pause").get("brittle_pct", 0.0))


func has_global_camo_reveal() -> bool:
	if mission == null:
		return false
	return int(mission.citadel_sacrifices.get("energy", 0)) > 0


func record_level_clear(lvl_id: int, diff_key: String, wave_reached: int, lives_left: int = -1) -> void:
	if is_sandbox_mode:
		return
	var prev: Dictionary = level_medals.get(lvl_id, {"cleared": false, "best_difficulty": "standard", "best_wave": 0, "stars": 0, "best_lives": 0})
	var diff_rank := {"standard": 1, "hard": 2, "nightmare": 3}
	var best_diff: String = str(prev.get("best_difficulty", "standard"))
	if not bool(prev.get("cleared", false)) or int(diff_rank.get(diff_key, 1)) > int(diff_rank.get(best_diff, 1)):
		best_diff = diff_key
	var actual_lives: int = lives_left if lives_left >= 0 else (mission.lives if mission != null else Balance.PLAYER_STARTING_LIVES)
	var earned_stars: int = Balance.compute_campaign_stars(true, actual_lives, diff_key)
	var prev_stars: int = int(prev.get("stars", 1 if bool(prev.get("cleared", false)) else 0))
	level_medals[lvl_id] = {
		"cleared": true,
		"best_difficulty": best_diff,
		"best_wave": maxi(int(prev.get("best_wave", 0)), wave_reached),
		"stars": maxi(prev_stars, earned_stars),
		"best_lives": maxi(int(prev.get("best_lives", 0)), actual_lives),
	}
	save_meta_progress()


func get_level_stars(lvl_id: int) -> int:
	var rec: Dictionary = level_medals.get(lvl_id, {})
	if rec.is_empty():
		return 0
	if rec.has("stars"):
		return clampi(int(rec["stars"]), 0, 3)
	return 1 if bool(rec.get("cleared", false)) else 0


func get_total_campaign_stars() -> int:
	var total: int = 0
	for lid in range(1, Balance.MAX_MISSION_LEVELS + 1):
		total += get_level_stars(lid)
	return total


func get_max_campaign_stars() -> int:
	return Balance.MAX_MISSION_LEVELS * 3


func get_highest_unlocked_planet() -> int:
	if not Balance.CAMPAIGN_LOCK_ENFORCED:
		return Balance.MAX_MISSION_LEVELS
	var highest: int = 1
	for lid in range(1, Balance.MAX_MISSION_LEVELS):
		if bool(level_medals.get(lid, {}).get("cleared", false)):
			highest = lid + 1
		else:
			break
	return highest


func is_planet_unlocked(lvl_id: int) -> bool:
	if not Balance.CAMPAIGN_LOCK_ENFORCED:
		return true
	return clampi(lvl_id, 1, Balance.MAX_MISSION_LEVELS) <= get_highest_unlocked_planet()


func continue_into_endless() -> void:
	if mission == null:
		return
	mission.is_over = false
	mission.outcome = ""
	mission.end_reason = ""
	is_clock_paused = false
	is_wave_active = false
	is_endless_mode = true
	if AnalyticsManager != null:
		AnalyticsManager.record_endless_continue()
	event_logged.emit("ENDLESS CHRONO MODE ACTIVATED — survive as far as you can!")
	endless_started.emit()
	economy_changed.emit()


func trigger_sim_hit_stop(duration: float = 0.045) -> void:
	if reduce_screen_shake or mission == null or mission.is_over:
		return
	if _sim_hit_stop_cooldown > 0.0:
		return
	_sim_hit_stop_remaining = maxf(_sim_hit_stop_remaining, clampf(duration, 0.015, 0.065))
	_sim_hit_stop_cooldown = 0.45


func _process(delta: float) -> void:
	if _sim_hit_stop_cooldown > 0.0:
		_sim_hit_stop_cooldown = maxf(0.0, _sim_hit_stop_cooldown - delta)
	if _sim_hit_stop_remaining > 0.0:
		_sim_hit_stop_remaining = maxf(0.0, _sim_hit_stop_remaining - delta)
	var sim_dt: float = get_sim_delta(delta)
	if is_wave_active and sim_dt > 0.0 and not mission.is_over:
		mission_elapsed_seconds += sim_dt


func get_sim_delta(delta: float) -> float:
	if is_clock_paused or is_speed_paused or mission.is_over:
		return 0.0
	if _sim_hit_stop_remaining > 0.0:
		return delta * game_speed * 0.12
	return delta * game_speed


func set_game_speed(mult: float) -> void:
	game_speed = clampf(mult, 0.5, 6.0)
	is_speed_paused = false
	speed_changed.emit(game_speed, is_speed_paused)


func get_relative_speed_label() -> String:
	if is_speed_paused:
		return "0x"
	var rel: float = game_speed / Balance.DEFAULT_GAME_SPEED
	if absf(rel - 0.5) < 0.05:
		return "0.5x"
	if absf(rel - 1.0) < 0.05:
		return "1x"
	if absf(rel - 1.5) < 0.05:
		return "1.5x"
	return "%.1fx" % rel


func set_speed_paused(paused: bool) -> void:
	is_speed_paused = paused
	speed_changed.emit(game_speed, is_speed_paused)


func toggle_speed_pause() -> void:
	set_speed_paused(not is_speed_paused)


## Single-button speed cycler: Pause -> 0.5x -> 1x -> 1.5x -> Pause (starts at 1x).
func cycle_game_speed() -> void:
	if is_speed_paused:
		set_game_speed(Balance.SPEED_OPTION_SLOW)
	elif absf(game_speed - Balance.SPEED_OPTION_SLOW) < 0.15:
		set_game_speed(Balance.SPEED_OPTION_NORMAL)
	elif absf(game_speed - Balance.SPEED_OPTION_NORMAL) < 0.15:
		set_game_speed(Balance.SPEED_OPTION_FAST)
	else:
		set_speed_paused(true)


func set_sandbox_mode(enabled: bool) -> void:
	is_sandbox_mode = enabled
	sandbox_leaks = 0
	if enabled and mission != null:
		mission.economy["money"] = 999999
	economy_changed.emit()


func select_level(level_n: int) -> void:
	var clamped: int = clampi(level_n, 1, Balance.MAX_MISSION_LEVELS)
	selected_map_level = clamped
	selected_mission_level = int(Balance.LEVELS[clamped]["shots_required"])
	economy_changed.emit()


func reset_meta_progression() -> void:
	meta_research = 0
	for k in meta_research_ranks.keys():
		meta_research_ranks[k] = 0
	level_medals.clear()
	achievements["cold_lunch"] = false
	selected_mission_level = Balance.BASE_ATTACK_DEFAULT_LEVEL
	selected_map_level = 1
	difficulty_key = "standard"
	is_endless_mode = false
	is_sandbox_mode = false
	guide_completed = false
	_sync_mission_research_mirror()
	economy_changed.emit()


func _sync_mission_research_mirror() -> void:
	if mission == null:
		return
	mission.economy["research"] = meta_research
	for k in meta_research_ranks.keys():
		mission.owned_research[k] = int(meta_research_ranks[k]) > 0


func reset_mission() -> void:
	if mission != null:
		before_mission_reset.emit()
	mission = MissionState.new()
	if is_sandbox_mode:
		mission.economy["money"] = 999999
	else:
		mission.economy["money"] = Balance.STARTING_MONEY + int(get_level_cfg().get("starting_money_bonus", 0))
	sandbox_leaks = 0
	is_endless_mode = false
	mission_elapsed_seconds = 0.0
	is_clock_paused = false
	is_speed_paused = false
	_sim_hit_stop_remaining = 0.0
	_sim_hit_stop_cooldown = 0.0
	game_speed = Balance.DEFAULT_GAME_SPEED
	is_wave_active = false
	is_enemies_frozen = false
	is_haste_active = false
	base_attack_charging_active = false
	_sync_mission_research_mirror()
	mission_reset.emit()


func spend_money(amount: int, count_as_asset: bool = false) -> bool:
	if amount < 0:
		return false
	if is_sandbox_mode:
		mission.economy["money"] = 999999
		if count_as_asset:
			mission.total_assets_spent += amount
		economy_changed.emit()
		return true
	if mission.economy["money"] < amount:
		return false
	mission.economy["money"] -= amount
	if count_as_asset:
		mission.total_assets_spent += amount
	economy_changed.emit()
	return true


func add_money(amount: int, count_as_earned: bool = true) -> void:
	if amount <= 0:
		return
	if is_sandbox_mode:
		mission.economy["money"] = 999999
		economy_changed.emit()
		return
	mission.economy["money"] += amount
	if count_as_earned:
		mission.stats["money_earned"] += amount
	economy_changed.emit()


func add_research(amount: int, is_replay: bool = false) -> int:
	if amount <= 0:
		return 0
	var remaining_cap: int = maxi(0, Balance.MAX_RESEARCH_PER_MISSION - int(mission.stats["research_earned"]))
	if remaining_cap <= 0:
		return 0
	var eff_amount: int = amount
	if is_replay:
		eff_amount = maxi(0, int(floor(float(amount) * pow(Balance.REWIND_RESEARCH_MULT, float(maxi(1, mission.replay_count_this_wave))))))
	var granted: int = mini(eff_amount, remaining_cap)
	if granted <= 0:
		return 0
	meta_research += granted
	mission.stats["research_earned"] += granted
	_sync_mission_research_mirror()
	save_meta_progress()
	economy_changed.emit()
	return granted


func award_endless_milestone(wave_num: int) -> Dictionary:
	if is_sandbox_mode or not Balance.ENDLESS_MILESTONES.has(wave_num):
		return {}
	var mcfg: Dictionary = Balance.ENDLESS_MILESTONES[wave_num]
	var bonus_r: int = int(mcfg.get("research", 0))
	var bonus_cash: int = int(mcfg.get("cash", 0))
	if bonus_r > 0:
		meta_research += bonus_r
		mission.stats["research_earned"] += bonus_r
		_sync_mission_research_mirror()
	if bonus_cash > 0:
		add_money(bonus_cash, true)
	save_meta_progress()
	economy_changed.emit()
	return mcfg


func spend_research(amount: int) -> bool:
	if amount < 0 or meta_research < amount:
		return false
	meta_research -= amount
	_sync_mission_research_mirror()
	save_meta_progress()
	economy_changed.emit()
	return true


func get_research_rank(node_key: String) -> int:
	return int(meta_research_ranks.get(node_key, 0))


func get_next_research_cost(node_key: String) -> int:
	if not Balance.RESEARCH_NODES.has(node_key):
		return 999999
	var rank: int = get_research_rank(node_key)
	var costs: Array = Balance.RESEARCH_NODES[node_key]["rank_costs"]
	if rank >= costs.size():
		return -1
	return int(costs[rank])


func buy_meta_research(node_key: String) -> bool:
	if not Balance.RESEARCH_NODES.has(node_key):
		return false
	var cost: int = get_next_research_cost(node_key)
	if cost < 0 or meta_research < cost:
		return false
	if not spend_research(cost):
		return false
	var new_rank: int = get_research_rank(node_key) + 1
	meta_research_ranks[node_key] = new_rank
	_sync_mission_research_mirror()
	save_meta_progress()
	economy_changed.emit()
	if AnalyticsManager != null:
		AnalyticsManager.record_research_bought(node_key, new_rank, cost)
	return true


func award_kill_earnings(enemy_type: String, money_gained: int, research_gained: int, world_pos: Vector2, is_replay: bool = false) -> void:
	add_money(money_gained, true)
	var actual_r: int = add_research(research_gained, is_replay)
	enemy_killed.emit(enemy_type, money_gained, actual_r, world_pos)


func lose_lives(amount: int, enemy_type: String = "crawler", world_pos: Vector2 = Vector2.ZERO) -> void:
	if mission.is_over:
		return
	if is_sandbox_mode and sandbox_no_loss:
		sandbox_leaks += amount
		lives_changed.emit(mission.lives)
		enemy_leaked.emit(enemy_type, amount, world_pos)
		return
	mission.lives = max(0, mission.lives - amount)
	lives_changed.emit(mission.lives)
	enemy_leaked.emit(enemy_type, amount, world_pos)
	if mission.lives <= 0:
		end_mission("lost", "Player base fell (0 lives remaining)")


func is_time_tower_type(tower_type: String) -> bool:
	return tower_type == "slow" or tower_type == "railgun" or tower_type.contains("slow") or tower_type.contains("railgun")


func record_tower_constructed(tower_type: String) -> void:
	if is_time_tower_type(tower_type):
		mission.stats["time_towers_built"] = int(mission.stats.get("time_towers_built", 0)) + 1


func is_cold_lunch_eligible() -> bool:
	if is_sandbox_mode or mission == null:
		return false
	if int(mission.stats.get("time_towers_built", 0)) > 0:
		return false
	var pu: Dictionary = mission.stats.get("powers_used", {})
	var total_p: int = int(pu.get("pause", 0)) + int(pu.get("haste", 0)) + int(pu.get("rewind", 0))
	return total_p == 0


func end_mission(outcome: String, reason: String) -> void:
	if mission.is_over:
		return
	mission.is_over = true
	mission.outcome = outcome
	mission.end_reason = reason
	is_clock_paused = true
	if outcome == "won":
		if is_cold_lunch_eligible():
			mission.stats["cold_lunch_awarded"] = true
			achievements["cold_lunch"] = true
			save_meta_progress()
		record_level_clear(selected_map_level, difficulty_key, maxi(1, mission.wave_number - 1))
	else:
		record_best_wave(selected_map_level, maxi(1, int(mission.stats.get("waves_completed", 0))))
	mission_ended.emit(outcome, reason)


func normalize_enemy_type(enemy_type: String) -> String:
	if enemy_type == "runner":
		return "crawler"
	if enemy_type == "boss":
		return "juggernaut"
	return enemy_type


## Stacked HP multiplier from Difficulty preset and Sector modifier (v3.0: zero permanent Time Power mutations!).
func get_enemy_hp_multiplier() -> float:
	var diff_mult: float = float(get_difficulty_cfg().get("hp_mult", 1.0))
	var lvl_mult: float = 1.0 + float(get_level_cfg().get("enemy_hp_bonus", 0.0))
	return diff_mult * lvl_mult


func get_enemy_speed_multiplier() -> float:
	if is_enemies_frozen:
		return 0.0
	return float(get_difficulty_cfg().get("speed_mult", 1.0))


func get_enemy_bounty_multiplier(wave_override: int = -1) -> float:
	var diff_mult: float = float(get_difficulty_cfg().get("bounty_mult", 1.0))
	var lvl_mult: float = 1.0 + float(get_level_cfg().get("bounty_bonus", 0.0))
	# BTD5-style kill-bounty brackets: exact 1.0x W1-15, then steep drop W16+ so Refinery Tech / Banks fund Apex T5!
	var wave_n: int = wave_override if wave_override >= 1 else (mission.wave_number if mission != null else 1)
	var bracket_mult: float = 1.0
	if wave_n >= 36:
		bracket_mult = 0.28
	elif wave_n >= 26:
		bracket_mult = 0.45
	elif wave_n >= 16:
		bracket_mult = 0.70
	return diff_mult * lvl_mult * bracket_mult


func get_enemy_kill_bounty_multiplier(wave_override: int = -1) -> float:
	return get_enemy_bounty_multiplier(wave_override) * Balance.KILL_BOUNTY_SHARE


func get_refinery_tier() -> int:
	if mission == null:
		return 1
	return clampi(int(mission.economy.get("refinery_tier", 1)), 1, Balance.REFINERY_MAX_TIER)


func get_refinery_tier_cfg() -> Dictionary:
	return Balance.get_refinery_tier_cfg(get_refinery_tier())


func get_refinery_rate_per_sec() -> float:
	return float(get_refinery_tier_cfg().get("rate_per_sec", Balance.REFINERY_RATE_PER_SEC))


func get_level_tower_range_multiplier() -> float:
	return 1.0 + float(get_level_cfg().get("tower_range_bonus", 0.0))


func get_effective_enemy_speed(enemy_type: String) -> float:
	var key: String = normalize_enemy_type(enemy_type)
	var base_speed: float = Balance.ENEMIES[key]["speed"]
	if key == "blitzer":
		base_speed *= (1.0 + float(get_level_cfg().get("blitzer_speed_bonus", 0.0)))
	return base_speed * get_enemy_speed_multiplier()


## Fixed base HP per unit type for Waves 1-40; Wave 41+ Endless applies Alien Rift species-specific mutations!
func get_enemy_wave_hp(enemy_type: String, wave_num: int = 1) -> int:
	var key: String = normalize_enemy_type(enemy_type)
	var cfg: Dictionary = Balance.ENEMIES[key]
	var base_hp: float = float(cfg["base_hp"])
	var rift_prof: Dictionary = Balance.get_endless_mutation_profile(key, wave_num)
	var scaled: float = base_hp * get_enemy_hp_multiplier() * float(rift_prof.get("hp_mult", 1.0))
	return int(round(scaled))


func get_tower_damage_research_multiplier() -> float:
	var ranks: int = get_research_rank("reinforced_shots")
	if ranks <= 0 and mission.owned_research.get("reinforced_shots", false):
		ranks = 1
	return 1.0 + float(ranks) * float(Balance.RESEARCH_NODES["reinforced_shots"]["damage_bonus"])


func get_tower_range_research_multiplier() -> float:
	var ranks: int = get_research_rank("extended_optics")
	if ranks <= 0 and mission.owned_research.get("extended_optics", false):
		ranks = 1
	return 1.0 + float(ranks) * float(Balance.RESEARCH_NODES["extended_optics"]["range_bonus"])


func get_tower_attack_speed_multiplier() -> float:
	var ranks: int = get_research_rank("rapid_cycling")
	if ranks <= 0 and mission.owned_research.get("rapid_cycling", false):
		ranks = 1
	var research_bonus: float = 1.0 + float(ranks) * float(Balance.RESEARCH_NODES["rapid_cycling"]["fire_rate_bonus"])
	var citadel_mult: float = 1.0 + get_citadel_global_speed_bonus()
	var overclock_bonus: float = float(get_ability_tier_cfg("haste").get("speed_bonus", 0.50))
	var haste_mult: float = (1.0 + overclock_bonus) if is_haste_active else 1.0
	return research_bonus * citadel_mult * haste_mult


func get_construction_speed_multiplier() -> float:
	if is_haste_active:
		return float(get_ability_tier_cfg("haste").get("build_mult", 1.50))
	return 1.0


func is_base_locked() -> bool:
	return false


func is_base_charging() -> bool:
	return false
