extends Node2D
class_name TowerUnit

const Visuals = preload("res://scripts/tower_visuals.gd")
const TowerAbilitiesData = preload("res://data/tower_abilities.gd")

## Tower unit supporting 4 damage types & 5 tower types:
## - Blaster Turret ($90): Piercing (150% vs Armored, 120% vs Reflective, 180% vs Juggernaut)
## - Cluster Mortar ($110): Normal AoE (100% vs Standard, 50% vs Armored, 110% vs Reflective)
## - Laser Spire ($100): Laser beam (150% vs Standard, 85% vs Armored, 10% vs Reflective)
## - Chrono Slow Tower ($100): Time slow (30% 2s, Jugg 15%) + Decay DoT upgrades (0/5/10/20% current HP/s)
## - Time Decay Rail Gun ($375): Long-range Time hitscan (50% slow 4s, Jugg 25%) + Decay DoT upgrades

signal construction_completed(tower: TowerUnit)

var tower_id: int = 0
var tower_type: String = "blaster"
var pad_index: int = -1
var total_spent: int = 0
var target_mode: String = "first" # Per-tower target priority: first/last/strongest/weakest/fastest/slowest
var levels: Dictionary = {
	"damage": 0,
	"range": 0,
	"fire_rate": 0,
}
var upgrade_credit: Dictionary = {
	"damage": 0,
	"range": 0,
	"fire_rate": 0,
}
var apex_tier: int = 0 # 0 = Standard/Combo, 1 = Tier-4 Milestone Perk, 2 = Tier-5 APEX OVERDRIVE
var placed_wave: int = 1
var placed_during_build_phase: bool = false

var current_job: ConstructionJob = null
var is_built: bool = false
var fire_cooldown: float = 0.0
var is_selected: bool = false
var is_combine_highlighted: bool = false
var combine_badge_text: String = ""
var combine_badge_affordable: bool = false
var combine_badge_meets_ranks: bool = false
var map_ref: GameMap = null
var projectile_scene: PackedScene = preload("res://scenes/projectile.tscn")
var aim_angle: float = -PI * 0.5
var muzzle_flash_timer: float = 0.0
var anim_time: float = 0.0
var _shot_counter: int = 0
var _ramp_target_id: int = -1
var _ramp_stacks: int = 0
var _opened_enemy_ids: Dictionary = {}
var total_damage_dealt: float = 0.0
var total_kills: int = 0
var total_enemies_slowed: int = 0
var _slowed_enemy_ids: Dictionary = {}
var _blind_cloak_bark_cd: float = 0.0
var _recoil_spring: float = 0.0
var _recoil_vel: float = 0.0
var _idle_home_angle: float = -PI * 0.5
var _shell_casings: Array[Dictionary] = []

# v3.3.1 High-FPS sprite & targeting caches (zero per-frame queue_redraw & zero-alloc targeting!)
var _base_sprite: Sprite2D = null
var _turret_sprite: Sprite2D = null
var _turret_sprite_type: String = ""
var _turret_base_scale: Vector2 = Vector2.ONE
var _turret_bp_scale: Vector2 = Vector2.ONE
var _turret_is_radial: bool = false
var _anim_cfg: Dictionary = {}
var _fire_anim_timer: float = 0.0
var _fire_anim_duration: float = 0.28
var _ability_mods: Dictionary = {}
var _ability_mods_sig: String = ""
var _last_shot_top: bool = true
var _radial_spin_angle: float = 0.0
var _preview_target_ref: WeakRef = null
var _preview_retarget_cd: float = 0.0
var _redraw_fx_accum: float = 0.0
var _had_muzzle_flash: bool = false
var _had_shell_casings: bool = false
var _last_drawn_haste: bool = false
var _last_drawn_apex: int = -1
var _last_drawn_type: String = ""
var _last_drawn_sel: bool = false
var _last_drawn_hl: bool = false
static var _combat_sfx_last_ms: Dictionary = {}

func _play_combat_sfx(sfx_name: String, min_gap_ms: int, pitch_var: float = 0.08, vol_db: float = 0.0) -> void:
	if SfxManager == null:
		return
	var now_ms: int = Time.get_ticks_msec()
	var last_ms: int = int(_combat_sfx_last_ms.get(sfx_name, -999999))
	if now_ms - last_ms < min_gap_ms:
		return
	_combat_sfx_last_ms[sfx_name] = now_ms
	SfxManager.play(sfx_name, pitch_var, vol_db)

# v3.2 Zero-cost event-driven Command Relay aura cache (recomputed ONLY on tower state change!)
var aura_dmg_bonus: float = 0.0
var aura_rate_bonus: float = 0.0
var aura_range_bonus: float = 0.0
var aura_splash_bonus: float = 0.0
var aura_camo_grant: bool = false
var aura_strip_shield: bool = false
var aura_adaptive_mib: bool = false
var aura_discount_pct: float = 0.0
var aura_bounty_bonus: float = 0.0
var aura_boss_dmg_bonus: float = 0.0
var aura_execute_hp_pct: float = 0.0
var aura_armor_pen_pct: float = 0.0
var aura_armor_crack: bool = false
var aura_laser_echo_pct: float = 0.0
var aura_ignore_reflective: bool = false
var aura_source_count: int = 0
var smart_targeting_active: bool = false # Map-wide Smart Fire Control granted by a T5 Apex Omniscience Core (relay+relay)
var frost_pause_timer: float = 0.0 # Phase 5B: brief pause from rare Freezer-Moth frost pulse (cleared by Overclock)

# Part 2: Signature aimed & mechanical fusion state (laser+laser, mortar+mortar, blaster+blaster)
var aim_target_pos: Vector2 = Vector2.ZERO
var has_custom_aim: bool = false
var spin_up_charge: float = 0.0
var continuous_beam_active: bool = false
var _beam_tick_accum: float = 0.0
var _beam_end_pos: Vector2 = Vector2.ZERO

# Part 3: Mining Drone Bay & Flying Drone Engine state (annihilator + all 7 drone fusions)
const DRONE_PATH_MODES: Array[String] = ["circle", "figure8", "line", "lock_spot", "pursuit"]
var drones: Array[Dictionary] = []
var drone_path_mode: String = "circle"
var drone_swarm_bonus: int = 0
var drone_swarm_timer: float = 0.0
var _mobile_relay_accum: float = 0.0
var mobile_aura_dmg: float = 0.0
var mobile_aura_rate: float = 0.0
var mobile_aura_timer: float = 0.0

# Part 4: BTD6-style Active Tower Ability cooldown state
var active_ability_cd: float = 0.0
var active_ability_active_timer: float = 0.0


func has_active_ability() -> bool:
	return Balance.ACTIVE_TOWER_ABILITIES.has(tower_type)


func get_active_ability_cfg() -> Dictionary:
	return Balance.ACTIVE_TOWER_ABILITIES.get(tower_type, {})


func is_active_ability_ready() -> bool:
	if not has_active_ability() or not is_built or current_job != null or GameState.mission.is_over:
		return false
	if not GameState.is_wave_active and not GameState.is_sandbox_mode:
		return false
	return active_ability_cd <= 0.0


func trigger_active_ability() -> bool:
	if not is_active_ability_ready() or map_ref == null:
		return false
	var cfg: Dictionary = get_active_ability_cfg()
	var cd_val: float = float(cfg.get("cooldown", 30.0))
	var dur_val: float = float(cfg.get("duration", 0.0))
	active_ability_cd = cd_val
	active_ability_active_timer = dur_val
	var col: Color = cfg.get("color", Color(0.42, 0.92, 1.0))
	var ab_name: String = str(cfg.get("name", "Ability"))
	match tower_type:
		"annihilator+annihilator":
			drone_swarm_bonus = 6
			drone_swarm_timer = maxf(8.0, dur_val)
			map_ref.spawn_apex_shockwave(position, col, 95.0, 0.50)
			map_ref.spawn_floater(position + Vector2(-42.0, -32.0), "12-DRONE SWARM!", col)
		"slow+relay":
			var jam_d: float = maxf(6.0, dur_val)
			for e in map_ref.get_active_enemies():
				if is_instance_valid(e) and e.is_alive():
					e.apply_ability_jam(jam_d)
			map_ref.spawn_apex_shockwave(position, col, 360.0, 0.65)
			map_ref.spawn_floater(position + Vector2(-44.0, -32.0), "SYSTEM JAMMED 8s!", col)
		"relay+relay":
			var rad: float = get_effective_aura_radius()
			var r2: float = rad * rad
			var surge_d: float = maxf(6.0, dur_val)
			for t in map_ref.get_all_towers():
				if is_instance_valid(t) and t.is_built and not t.is_pure_support_tower():
					if t.position.distance_squared_to(position) <= r2 or t.aura_source_count > 0:
						t.apply_mobile_relay_buff(0.15, 0.40, surge_d)
			map_ref.spawn_apex_shockwave(position, col, maxf(160.0, rad), 0.55)
			map_ref.spawn_floater(position + Vector2(-44.0, -32.0), "OVERDRIVE +40%!", col)
		"annihilator+relay":
			var bonus_cash: int = mini(450, 250 + GameState.mission.wave_number * 10)
			GameState.add_money(bonus_cash, true)
			for t in map_ref.get_all_towers():
				if is_instance_valid(t) and t.frost_pause_timer > 0.0:
					t.frost_pause_timer = 0.0
					t.queue_redraw()
			map_ref.spawn_apex_shockwave(position, col, 140.0, 0.50)
			map_ref.spawn_floater(position + Vector2(-42.0, -32.0), "+$%d SALVAGE!" % bonus_cash, col)
		"mortar+relay":
			var enemies: Array[EnemyUnit] = map_ref.get_active_enemies()
			var strike_pos: Vector2 = map_ref.get_nearest_track_point(position)
			if not enemies.is_empty():
				var best_e: EnemyUnit = enemies[0]
				for e in enemies:
					if is_instance_valid(e) and e.is_alive() and e.distance_along_path > best_e.distance_along_path:
						best_e = e
				strike_pos = best_e.position
			var blast_r: float = 115.0
			var blast_r2: float = blast_r * blast_r
			var b_dmg: float = 95.0 + float(GameState.mission.wave_number) * 6.0
			map_ref.spawn_citadel_beam(strike_pos + Vector2(0.0, -240.0), strike_pos, col, 7.5)
			map_ref.spawn_apex_shockwave(strike_pos, col, blast_r, 0.55)
			for e in enemies:
				if is_instance_valid(e) and e.is_alive() and e.position.distance_squared_to(strike_pos) <= blast_r2:
					e.take_damage(b_dmg, "Normal", self, true)
					if e.is_alive():
						e.apply_damage_mark(0.35, maxf(5.0, dur_val))
			map_ref.spawn_floater(strike_pos + Vector2(-46.0, -28.0), "TARGET PAINT +35%!", col)
	if SfxManager != null:
		SfxManager.play("ability")
	GameState.event_logged.emit("Activated %s (%s)!" % [ab_name, Balance.TOWERS[tower_type]["name"]])
	queue_redraw()
	return true


func is_drone_bay() -> bool:
	return bool(Balance.TOWERS.get(tower_type, {}).get("is_drone_bay", false))


func get_desired_drone_count() -> int:
	if not is_drone_bay():
		return 0
	var base_n: int = int(Balance.TOWERS[tower_type].get("drone_count", 3))
	var bonus_n: int = int(get_ability_mods().get("bonus_drones", 0))
	var swarm_n: int = drone_swarm_bonus if drone_swarm_timer > 0.0 else 0
	return maxi(1, base_n + bonus_n + swarm_n)


func get_unlocked_drone_modes() -> Array[String]:
	var modes: Array[String] = ["circle", "figure8", "line"]
	var ab: Dictionary = get_ability_mods()
	var rng_lv: int = int(levels.get("range", 0))
	if rng_lv >= 2 or bool(ab.get("unlock_lock_spot", false)) or apex_tier >= 1:
		modes.append("lock_spot")
	if rng_lv >= 3 or bool(ab.get("unlock_pursuit", false)) or apex_tier >= 2:
		modes.append("pursuit")
	return modes


func cycle_drone_path_mode(dir: int = 1) -> String:
	var modes: Array[String] = get_unlocked_drone_modes()
	var idx: int = modes.find(drone_path_mode)
	if idx == -1:
		idx = 0
	var next_idx: int = (idx + dir + modes.size()) % modes.size()
	drone_path_mode = modes[next_idx]
	if drone_path_mode == "lock_spot":
		ensure_default_aim_target()
	queue_redraw()
	return drone_path_mode


func get_drone_mode_label() -> String:
	match drone_path_mode:
		"circle":
			return "PATROL: CIRCLE"
		"figure8":
			return "PATROL: FIG-8"
		"line":
			return "PATROL: LINE"
		"lock_spot":
			return "LOCK SPOT"
		"pursuit":
			return "PURSUE TARGETS"
		_:
			return "PATROL: CIRCLE"


func apply_mobile_relay_buff(dmg_b: float, rate_b: float, duration: float = 0.65) -> void:
	if is_pure_support_tower():
		return
	mobile_aura_dmg = maxf(mobile_aura_dmg, dmg_b)
	mobile_aura_rate = maxf(mobile_aura_rate, rate_b)
	mobile_aura_timer = maxf(mobile_aura_timer, duration)
	if frost_pause_timer > 0.0:
		frost_pause_timer = 0.0
		queue_redraw()


func uses_aimed_beam() -> bool:
	return bool(Balance.TOWERS.get(tower_type, {}).get("aimed_beam_mode", false))


func uses_aimed_artillery() -> bool:
	return bool(Balance.TOWERS.get(tower_type, {}).get("aimed_artillery_mode", false))


func uses_ray_of_doom() -> bool:
	if not bool(Balance.TOWERS.get(tower_type, {}).get("ray_of_doom_at_t5", false)):
		return false
	return apex_tier >= 2 or int(levels.get("damage", 0)) >= 5 or int(levels.get("fire_rate", 0)) >= 5 or int(levels.get("range", 0)) >= 5


func needs_aim_pick_button() -> bool:
	return uses_aimed_beam() or uses_aimed_artillery() or (is_drone_bay() and drone_path_mode == "lock_spot")


func ensure_default_aim_target() -> void:
	if has_custom_aim:
		return
	if map_ref != null and map_ref.has_method("get_nearest_track_point"):
		aim_target_pos = map_ref.get_nearest_track_point(position)
	else:
		aim_target_pos = position + Vector2(120.0, 0.0)
	has_custom_aim = true


func set_aim_target(world_pos: Vector2) -> void:
	aim_target_pos = world_pos
	has_custom_aim = true
	if aim_target_pos.distance_squared_to(position) > 4.0:
		aim_angle = (aim_target_pos - position).angle()
		_idle_home_angle = aim_angle
	queue_redraw()


func apply_frost_pause(duration: float) -> bool:
	if duration <= 0.0 or GameState.is_haste_active:
		return false
	frost_pause_timer = maxf(frost_pause_timer, duration)
	if map_ref != null and map_ref.has_method("spawn_floater"):
		map_ref.spawn_floater(position + Vector2(-24.0, -26.0), "FROSTED!", Color(0.55, 0.92, 1.0))
	queue_redraw()
	return true


func reset_aura_buffs() -> void:
	aura_dmg_bonus = 0.0
	aura_rate_bonus = 0.0
	aura_range_bonus = 0.0
	aura_splash_bonus = 0.0
	aura_camo_grant = false
	aura_strip_shield = false
	aura_adaptive_mib = false
	aura_discount_pct = 0.0
	aura_bounty_bonus = 0.0
	aura_boss_dmg_bonus = 0.0
	aura_execute_hp_pct = 0.0
	aura_armor_pen_pct = 0.0
	aura_armor_crack = false
	aura_laser_echo_pct = 0.0
	aura_ignore_reflective = false
	aura_source_count = 0
	smart_targeting_active = false


func is_pure_support_tower() -> bool:
	return bool(Balance.TOWERS.get(tower_type, {}).get("is_support_only", false))


func is_relay_tower() -> bool:
	return bool(Balance.TOWERS.get(tower_type, {}).get("is_relay", false))


func get_ability_mods() -> Dictionary:
	var sig: String = "%s|%d|%d|%d" % [
		tower_type,
		int(levels.get("damage", 0)),
		int(levels.get("range", 0)),
		int(levels.get("fire_rate", 0)),
	]
	if sig != _ability_mods_sig:
		_ability_mods_sig = sig
		_ability_mods = TowerAbilitiesData.get_active_mods(tower_type, levels)
	return _ability_mods


func get_ability_mod_float(key: String, default_val: float = 0.0) -> float:
	return float(get_ability_mods().get(key, default_val))


func get_ability_mod_int(key: String, default_val: int = 0) -> int:
	return int(get_ability_mods().get(key, default_val))


func has_ability_mod(key: String) -> bool:
	return bool(get_ability_mods().get(key, false))


func has_shield_strip() -> bool:
	return bool(Balance.TOWERS.get(tower_type, {}).get("strip_shield_aura_base", false)) or has_apex_mod("strip_shield_aura") or has_ability_mod("strip_shield") or aura_strip_shield


func get_aura_bounty_bonus() -> float:
	return aura_bounty_bonus


func get_aura_combat_flags() -> Dictionary:
	var ab: Dictionary = get_ability_mods()
	return {
		"adaptive_mib": aura_adaptive_mib,
		"ignore_reflective": aura_ignore_reflective or bool(ab.get("ignore_reflective", false)),
		"armor_pen_pct": aura_armor_pen_pct,
		"boss_dmg_bonus": aura_boss_dmg_bonus + float(ab.get("boss_dmg_bonus", 0.0)),
		"laser_echo_pct": aura_laser_echo_pct,
		"strip_shield": aura_strip_shield or bool(ab.get("strip_shield", false)),
		"execute_hp_pct": maxf(aura_execute_hp_pct, float(ab.get("execute_hp_pct", 0.0))),
	}


func get_effective_aura_radius() -> float:
	var cfg: Dictionary = Balance.TOWERS.get(tower_type, {})
	if cfg.has("aura_radius"):
		var base_a: float = float(cfg["aura_radius"])
		var rng_lvl: int = clampi(int(levels["range"]), 0, Balance.TOWER_RANGE_TOTAL_BONUSES.size() - 1)
		var upg_mult: float = 1.0 + Balance.TOWER_RANGE_TOTAL_BONUSES[rng_lvl]
		return base_a * upg_mult * GameState.get_tower_range_research_multiplier() * GameState.get_level_tower_range_multiplier() * get_apex_mod_float("range_mult", 1.0)
	return get_effective_range()


func get_provided_aura() -> Dictionary:
	if not is_relay_tower():
		return {}
	var cfg: Dictionary = Balance.TOWERS.get(tower_type, {})
	var d_lvl: int = clampi(int(levels.get("damage", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL)
	var r_lvl: int = clampi(int(levels.get("range", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL)
	var s_lvl: int = clampi(int(levels.get("fire_rate", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL)
	var a_rate: float = 0.0
	var rate_arr: Array = cfg.get("aura_rate_by_level", [])
	if not rate_arr.is_empty():
		a_rate = float(rate_arr[clampi(s_lvl, 0, rate_arr.size() - 1)])
	a_rate += get_apex_mod_float("aura_rate_add", 0.0)
	var a_dmg: float = 0.0
	var dmg_arr: Array = cfg.get("aura_dmg_by_level", [])
	if not dmg_arr.is_empty():
		a_dmg = float(dmg_arr[clampi(d_lvl, 0, dmg_arr.size() - 1)])
	a_dmg += get_apex_mod_float("aura_dmg_add", 0.0)
	var a_rng: float = 0.0
	var rng_arr: Array = cfg.get("aura_range_by_level", [])
	if not rng_arr.is_empty():
		a_rng = float(rng_arr[clampi(r_lvl, 0, rng_arr.size() - 1)])
	a_rng += get_apex_mod_float("aura_range_add", 0.0)
	var a_splash: float = 0.0
	var spl_arr: Array = cfg.get("aura_splash_by_level", [])
	if not spl_arr.is_empty():
		a_splash = float(spl_arr[clampi(d_lvl, 0, spl_arr.size() - 1)])
	var ab_a: Dictionary = get_ability_mods()
	a_splash += get_apex_mod_float("aura_splash_add", 0.0) + float(ab_a.get("aura_splash_add", 0.0))
	var min_camo_lv: int = int(cfg.get("aura_camo_min_range_lv", 99))
	var grants_camo: bool = bool(cfg.get("aura_camo_grant", false)) or (r_lvl >= min_camo_lv) or has_apex_mod("aura_camo_grant") or bool(ab_a.get("aura_camo_grant", false))
	var discount: float = minf(0.40, float(cfg.get("aura_discount_pct", 0.0)) + get_apex_mod_float("aura_discount_add", 0.0) + float(ab_a.get("aura_discount_add", 0.0)))
	return {
		"rate": a_rate,
		"dmg": a_dmg,
		"range": a_rng,
		"splash": a_splash,
		"camo": grants_camo,
		"discount": discount,
		"strip_shield": has_apex_mod("aura_strip_shield") or bool(ab_a.get("aura_strip_shield", false)),
		"adaptive_mib": has_apex_mod("aura_adaptive_mib") or bool(ab_a.get("aura_adaptive_mib", false)),
		"global_smart_targeting": has_apex_mod("global_smart_targeting"),
		"bounty_bonus": get_apex_mod_float("aura_bounty_bonus", 0.0) + float(ab_a.get("aura_bounty_bonus_add", 0.0)),
		"boss_dmg_bonus": get_apex_mod_float("aura_boss_dmg_bonus", 0.0) + float(ab_a.get("aura_boss_dmg_add", 0.0)),
		"execute_hp_pct": maxf(get_apex_mod_float("aura_execute_hp_pct", 0.0), float(ab_a.get("aura_execute_hp_pct", 0.0))),
		"armor_pen_pct": minf(0.60, float(cfg.get("aura_armor_pen_pct", 0.0)) + float(ab_a.get("aura_armor_pen_add", 0.0))),
		"armor_crack": has_apex_mod("aura_armor_crack") or bool(ab_a.get("aura_armor_crack", false)),
		"laser_echo_pct": get_apex_mod_float("aura_laser_echo_pct", 0.0) + float(ab_a.get("aura_laser_echo_add", 0.0)),
		"ignore_reflective": has_apex_mod("aura_ignore_reflective") or bool(ab_a.get("aura_ignore_reflective", false)),
	}


func get_provided_aura_summary() -> String:
	var a: Dictionary = get_provided_aura()
	if a.is_empty():
		return ""
	var parts: Array[String] = []
	if float(a["rate"]) > 0.001:
		parts.append("+%d%% Spd" % int(round(float(a["rate"]) * 100.0)))
	if float(a["dmg"]) > 0.001:
		parts.append("+%d%% Dmg" % int(round(float(a["dmg"]) * 100.0)))
	if float(a["range"]) > 0.001:
		parts.append("+%d%% Rng" % int(round(float(a["range"]) * 100.0)))
	if float(a["splash"]) > 0.001:
		parts.append("+%d%% Blast" % int(round(float(a["splash"]) * 100.0)))
	if bool(a["camo"]):
		parts.append("Detects Cloaked")
	if float(a["discount"]) > 0.001:
		parts.append("-%d%% Cost" % int(round(float(a["discount"]) * 100.0)))
	if float(a["armor_pen_pct"]) > 0.001:
		parts.append("+%d%% ArmPen" % int(round(float(a["armor_pen_pct"]) * 100.0)))
	if bool(a["strip_shield"]):
		parts.append("Pierce-Shield")
	if bool(a.get("global_smart_targeting", false)):
		parts.append("Smart Fire-Control (Map-Wide)")
	if bool(a["adaptive_mib"]):
		parts.append("All-Armor")
	if float(a["boss_dmg_bonus"]) > 0.001:
		parts.append("+%d%% Boss" % int(round(float(a["boss_dmg_bonus"]) * 100.0)))
	if float(a["bounty_bonus"]) > 0.001:
		parts.append("+%d%% Bounty" % int(round(float(a["bounty_bonus"]) * 100.0)))
	if bool(a["armor_crack"]):
		parts.append("5th-Crack")
	if float(a["laser_echo_pct"]) > 0.001:
		parts.append("+%d%% LaserEcho" % int(round(float(a["laser_echo_pct"]) * 100.0)))
	if bool(a["ignore_reflective"]):
		parts.append("No-Refl")
	if float(a["execute_hp_pct"]) > 0.001:
		parts.append("Exec<%d%%" % int(round(float(a["execute_hp_pct"]) * 100.0)))
	return " · ".join(parts)


func get_aura_buffs_summary() -> String:
	if aura_source_count <= 0 and not smart_targeting_active:
		return ""
	var parts: Array[String] = []
	if smart_targeting_active:
		parts.append("Smart AI")
	if aura_rate_bonus > 0.001:
		parts.append("+%d%% Spd" % int(round(aura_rate_bonus * 100.0)))
	if aura_dmg_bonus > 0.001:
		parts.append("+%d%% Dmg" % int(round(aura_dmg_bonus * 100.0)))
	if aura_range_bonus > 0.001:
		parts.append("+%d%% Rng" % int(round(aura_range_bonus * 100.0)))
	if aura_splash_bonus > 0.001:
		parts.append("+%d%% Blast" % int(round(aura_splash_bonus * 100.0)))
	if aura_camo_grant:
		parts.append("Detects Cloaked")
	if aura_discount_pct > 0.001:
		parts.append("-%d%% Cost" % int(round(aura_discount_pct * 100.0)))
	if aura_armor_pen_pct > 0.001:
		parts.append("+%d%% ArmPen" % int(round(aura_armor_pen_pct * 100.0)))
	if aura_strip_shield:
		parts.append("Pierce-Shield")
	if aura_adaptive_mib:
		parts.append("All-Armor")
	if aura_boss_dmg_bonus > 0.001:
		parts.append("+%d%% Boss" % int(round(aura_boss_dmg_bonus * 100.0)))
	if aura_bounty_bonus > 0.001:
		parts.append("+%d%% $" % int(round(aura_bounty_bonus * 100.0)))
	if aura_armor_crack:
		parts.append("5th-Crack")
	if aura_laser_echo_pct > 0.001:
		parts.append("+%d%% Echo" % int(round(aura_laser_echo_pct * 100.0)))
	if aura_ignore_reflective:
		parts.append("No-Refl")
	if aura_execute_hp_pct > 0.001:
		parts.append("Exec<%d%%" % int(round(aura_execute_hp_pct * 100.0)))
	return " · ".join(parts)


func get_upgrade_credit(stat_key: String) -> int:
	if int(levels.get(stat_key, 0)) >= Balance.TOWER_UPGRADE_MAX_LEVEL:
		return 0
	return maxi(0, int(upgrade_credit.get(stat_key, 0)))


func get_total_upgrade_credit() -> int:
	return get_upgrade_credit("damage") + get_upgrade_credit("range") + get_upgrade_credit("fire_rate")


func get_upgrade_full_cost_effective(stat_key: String) -> int:
	var lvl: int = clampi(int(levels.get(stat_key, 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL - 1)
	var base_cost: int = Balance.get_tower_upgrade_cost(stat_key, lvl, tower_type)
	if aura_discount_pct > 0.001:
		var discounted: float = float(base_cost) * (1.0 - clampf(aura_discount_pct, 0.0, 0.50))
		return maxi(5, int(round(discounted / 5.0)) * 5)
	return base_cost


func get_upgrade_cost_effective(stat_key: String) -> int:
	var full_cost: int = get_upgrade_full_cost_effective(stat_key)
	var credit: int = get_upgrade_credit(stat_key)
	return maxi(0, full_cost - credit)


func get_apex_cost_effective() -> int:
	var next_cfg: Dictionary = get_next_apex_cfg()
	if next_cfg.is_empty():
		return 0
	var base_cost: int = int(next_cfg["cost"])
	if aura_discount_pct > 0.001:
		var discounted: float = float(base_cost) * (1.0 - clampf(aura_discount_pct, 0.0, 0.50))
		return maxi(50, int(round(discounted / 10.0)) * 10)
	return base_cost


func record_damage(amount: float, killed: bool = false) -> void:
	if amount > 0.0:
		total_damage_dealt += amount
	if killed:
		total_kills += 1
		var salv_cash: int = int(Balance.TOWERS.get(tower_type, {}).get("drone_salvage_cash", 0))
		if salv_cash > 0 and not GameState.mission.is_over:
			GameState.add_money(salv_cash, true)
			if map_ref != null and map_ref.has_method("spawn_floater") and (total_kills % 2 == 1):
				map_ref.spawn_floater(position + Vector2(-24.0, -28.0), "+$%d SALVAGE" % salv_cash, Color(0.36, 1.0, 0.72))
	if AnalyticsManager != null and (amount > 0.0 or killed):
		AnalyticsManager.record_tower_combat(tower_type, amount, killed)


func record_slow_applied(enemy_id: int) -> void:
	if _slowed_enemy_ids.has(enemy_id):
		return
	if _slowed_enemy_ids.size() > 600:
		_slowed_enemy_ids.clear()
	_slowed_enemy_ids[enemy_id] = true
	total_enemies_slowed += 1


func get_total_upgrade_ranks() -> int:
	return int(levels.get("damage", 0)) + int(levels.get("range", 0)) + int(levels.get("fire_rate", 0))


func get_apex_mods() -> Dictionary:
	if apex_tier <= 0 or not Balance.is_combo_tower(tower_type):
		return {}
	return Balance.get_combo_evolution_cfg(tower_type, apex_tier).get("mods", {})


func get_apex_mod_float(key: String, default_val: float = 0.0) -> float:
	var mods: Dictionary = get_apex_mods()
	return float(mods.get(key, default_val))


func get_apex_mod_int(key: String, default_val: int = 0) -> int:
	var mods: Dictionary = get_apex_mods()
	return int(mods.get(key, default_val))


func has_apex_mod(key: String) -> bool:
	var mods: Dictionary = get_apex_mods()
	return bool(mods.get(key, false))


func get_apex_execute_pct() -> float:
	return maxf(get_apex_mod_float("execute_hp_pct", 0.0), get_ability_mod_float("execute_hp_pct", 0.0))


func get_next_apex_cfg() -> Dictionary:
	if not Balance.is_combo_tower(tower_type) or apex_tier >= 2:
		return {}
	return Balance.get_combo_evolution_cfg(tower_type, apex_tier + 1)


func is_apex_blocked_by_map_limit() -> bool:
	if not Balance.is_combo_tower(tower_type) or apex_tier != 1:
		return false
	if map_ref != null and map_ref.has_method("has_other_apex_of_type"):
		return map_ref.has_other_apex_of_type(tower_type, self)
	return false


func can_evolve_apex() -> bool:
	if not is_built or current_job != null or GameState.mission.is_over:
		return false
	if not Balance.is_combo_tower(tower_type) or apex_tier >= 2:
		return false
	if is_apex_blocked_by_map_limit():
		return false
	var next_cfg: Dictionary = get_next_apex_cfg()
	if next_cfg.is_empty():
		return false
	var cost: int = get_apex_cost_effective()
	return GameState.is_sandbox_mode or GameState.mission.economy["money"] >= cost


func start_apex_evolution() -> bool:
	if not can_evolve_apex():
		return false
	var next_tier: int = apex_tier + 1
	var next_cfg: Dictionary = get_next_apex_cfg()
	var cost: int = get_apex_cost_effective()
	var btime: float = float(next_cfg.get("build_time", 6.0))
	if not GameState.spend_money(cost, true):
		return false
	total_spent += cost
	if AnalyticsManager != null:
		AnalyticsManager.record_tower_upgrade(tower_type, "apex", next_tier, cost)
	if not GameState.uses_construction_timers():
		apex_tier = next_tier
		_celebrate_apex_unlock(next_cfg)
		if map_ref != null and map_ref.has_method("recompute_support_auras"):
			map_ref.recompute_support_auras()
		construction_completed.emit(self)
		queue_redraw()
		return true
	current_job = ConstructionJob.new("tower_apex", btime, str(next_tier))
	if map_ref != null and map_ref.has_method("queue_tower_badges_redraw"):
		map_ref.queue_tower_badges_redraw()
	queue_redraw()
	return true


func _celebrate_apex_unlock(evo_cfg: Dictionary) -> void:
	var evo_name: String = str(evo_cfg.get("name", "Evolution"))
	var prefix: String = "* APEX T5" if apex_tier >= 2 else "TIER 4 EVOLVED"
	if SfxManager != null:
		SfxManager.play("combine")
	GameState.event_logged.emit("%s: %s (%s)!" % [prefix, evo_name, Balance.TOWERS[tower_type]["name"]])
	if map_ref != null:
		var sw_col := Color(0.45, 0.96, 1.0) if apex_tier >= 2 else Color(1.0, 0.86, 0.34)
		map_ref.spawn_apex_shockwave(position, sw_col, 130.0 if apex_tier >= 2 else 95.0, 0.72 if apex_tier >= 2 else 0.52)
		if apex_tier >= 2:
			map_ref.trigger_screen_shake(0.28, 3.6)
		map_ref.spawn_floater(position + Vector2(-56.0, -34.0), "%s: %s!" % [prefix, evo_name], sw_col)


func can_detect_cloaked() -> bool:
	if GameState.has_global_camo_reveal():
		return true
	if aura_camo_grant:
		return true
	if int(levels.get("range", 0)) >= 2:
		return true
	if apex_tier >= 1 or has_apex_mod("reveals_cloaked"):
		return true
	if bool(Balance.TOWERS.get(tower_type, {}).get("reveals_cloaked_on_hit", false)) or bool(Balance.TOWERS.get(tower_type, {}).get("aura_camo_grant", false)):
		return true
	if spawner_creates_bubble() or is_radial_time_wave():
		return true
	var dt: String = get_damage_type()
	return dt == "Time" or dt == "Laser" or dt == "Shock"


func get_estimated_dps() -> float:
	if is_pure_support_tower():
		return 0.0
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var rate: float = get_effective_fire_rate()
	var dmg: float = get_effective_damage()
	var dmg_lvl: int = clampi(int(levels["damage"]), 0, Balance.TOWER_DAMAGE_TOTAL_BONUSES.size() - 1)
	var dmg_scale: float = (1.0 + Balance.TOWER_DAMAGE_TOTAL_BONUSES[dmg_lvl]) * GameState.get_tower_damage_research_multiplier() * get_apex_mod_float("dmg_mult", 1.0) * (1.0 + aura_dmg_bonus)
	var sec: float = float(cfg.get("secondary_damage", 0.0)) * dmg_scale
	var direct: float = (dmg + sec) * rate
	if is_drone_bay():
		direct *= float(get_desired_drone_count())
	var decay: float = get_decay_flat_damage()
	var burn: float = float(cfg.get("bubble_burn_dps", 0.0)) * dmg_scale * get_apex_mod_float("bubble_burn_mult", 1.0)
	return direct + decay + burn


func setup(p_id: int, p_type: String, p_pad_index: int, p_pos: Vector2, p_map: GameMap) -> void:
	tower_id = p_id
	tower_type = p_type
	pad_index = p_pad_index
	position = p_pos
	map_ref = p_map
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	total_spent = Balance.get_tower_buy_cost(tower_type)
	target_mode = str(cfg.get("targeting", "first"))
	levels = {"damage": 0, "range": 0, "fire_rate": 0}
	upgrade_credit = {"damage": 0, "range": 0, "fire_rate": 0}
	apex_tier = 0
	placed_wave = GameState.mission.wave_number
	placed_during_build_phase = not GameState.is_wave_active
	is_built = false
	fire_cooldown = 0.0
	_shot_counter = 0
	_ramp_target_id = -1
	_ramp_stacks = 0
	_opened_enemy_ids.clear()
	total_damage_dealt = 0.0
	total_kills = 0
	if not GameState.uses_construction_timers():
		current_job = null
		is_built = true
		if SfxManager != null:
			SfxManager.play("build")
		GameState.event_logged.emit("%s built on P%d" % [Balance.TOWERS[tower_type]["name"], pad_index + 1])
	else:
		current_job = ConstructionJob.new("tower_build", float(cfg["build_time"]))
	queue_redraw()


func restore_from_snapshot(p_id: int, td: Dictionary, p_map: GameMap) -> void:
	tower_id = p_id
	tower_type = str(td.get("tower_type", "blaster"))
	if not Balance.TOWERS.has(tower_type):
		tower_type = "blaster"
	pad_index = int(td.get("pad_index", -1))
	position = Vector2(float(td.get("pos_x", 0.0)), float(td.get("pos_y", 0.0)))
	map_ref = p_map
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	total_spent = maxi(int(cfg.get("cost", 0)), int(td.get("total_spent", int(cfg.get("cost", 0)))))
	target_mode = str(td.get("target_mode", str(cfg.get("targeting", "first"))))
	var lv_in: Dictionary = td.get("levels", {}) if td.get("levels", {}) is Dictionary else {}
	levels = {
		"damage": clampi(int(lv_in.get("damage", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL),
		"range": clampi(int(lv_in.get("range", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL),
		"fire_rate": clampi(int(lv_in.get("fire_rate", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL),
	}
	var cr_in: Dictionary = td.get("upgrade_credit", {}) if td.get("upgrade_credit", {}) is Dictionary else {}
	upgrade_credit = {
		"damage": 0 if int(levels["damage"]) >= Balance.TOWER_UPGRADE_MAX_LEVEL else maxi(0, int(cr_in.get("damage", 0))),
		"range": 0 if int(levels["range"]) >= Balance.TOWER_UPGRADE_MAX_LEVEL else maxi(0, int(cr_in.get("range", 0))),
		"fire_rate": 0 if int(levels["fire_rate"]) >= Balance.TOWER_UPGRADE_MAX_LEVEL else maxi(0, int(cr_in.get("fire_rate", 0))),
	}
	apex_tier = clampi(int(td.get("apex_tier", 0)), 0, 2)
	placed_wave = maxi(1, int(td.get("placed_wave", 1)))
	placed_during_build_phase = false
	current_job = null
	is_built = true
	fire_cooldown = 0.0
	_shot_counter = 0
	_ramp_target_id = -1
	_ramp_stacks = 0
	_opened_enemy_ids.clear()
	total_damage_dealt = maxf(0.0, float(td.get("total_damage_dealt", 0.0)))
	total_kills = maxi(0, int(td.get("total_kills", 0)))
	total_enemies_slowed = maxi(0, int(td.get("total_enemies_slowed", 0)))
	_sync_turret_sprite()
	queue_redraw()


func can_combine() -> bool:
	return is_built and current_job == null and not GameState.mission.is_over and not Balance.is_combo_tower(tower_type)


func transform_to_combo(
	combo_type: String,
	added_spent: int,
	merged_levels: Dictionary,
	merge_build_time: float,
	instant_complete: bool = false,
	merged_credits: Dictionary = {}
) -> void:
	var cfg: Dictionary = Balance.TOWERS[combo_type]
	tower_type = combo_type
	total_spent += maxi(0, added_spent)
	levels = {
		"damage": clampi(int(merged_levels.get("damage", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL),
		"range": clampi(int(merged_levels.get("range", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL),
		"fire_rate": clampi(int(merged_levels.get("fire_rate", 0)), 0, Balance.TOWER_UPGRADE_MAX_LEVEL),
	}
	upgrade_credit = {
		"damage": 0 if int(levels["damage"]) >= Balance.TOWER_UPGRADE_MAX_LEVEL else maxi(0, int(merged_credits.get("damage", 0))),
		"range": 0 if int(levels["range"]) >= Balance.TOWER_UPGRADE_MAX_LEVEL else maxi(0, int(merged_credits.get("range", 0))),
		"fire_rate": 0 if int(levels["fire_rate"]) >= Balance.TOWER_UPGRADE_MAX_LEVEL else maxi(0, int(merged_credits.get("fire_rate", 0))),
	}
	apex_tier = 0
	placed_during_build_phase = false
	fire_cooldown = 0.0
	_shot_counter = 0
	_ramp_target_id = -1
	_ramp_stacks = 0
	_opened_enemy_ids.clear()
	is_combine_highlighted = false
	combine_badge_text = ""
	combine_badge_affordable = false
	combine_badge_meets_ranks = false
	if instant_complete or not GameState.uses_construction_timers():
		current_job = null
		is_built = true
		if map_ref != null and map_ref.has_method("recompute_support_auras"):
			map_ref.recompute_support_auras()
		construction_completed.emit(self)
	else:
		is_built = false
		current_job = ConstructionJob.new("tower_combine", maxf(0.5, merge_build_time))
	if map_ref != null and map_ref.has_method("queue_tower_badges_redraw"):
		map_ref.queue_tower_badges_redraw()
	queue_redraw()


func is_constructing() -> bool:
	return current_job != null


func can_fire() -> bool:
	if is_pure_support_tower():
		return false
	if frost_pause_timer > 0.0 and not GameState.is_haste_active:
		return false
	return is_built and current_job == null and not GameState.mission.is_over


func get_damage_type() -> String:
	return str(Balance.TOWERS[tower_type].get("damage_type", "Normal"))


func uses_decay_upgrades() -> bool:
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	return not cfg.get("decay_flat_by_level", []).is_empty() or tower_type == "slow" or tower_type == "railgun"


func spawner_creates_bubble() -> bool:
	return bool(Balance.TOWERS[tower_type].get("spawns_bubble", false))


func is_radial_time_wave() -> bool:
	return bool(Balance.TOWERS[tower_type].get("radial_time_wave", false))


func get_effective_bubble_radius() -> float:
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var r_ladder: Array = cfg.get("bubble_radius_by_level", [])
	var r_val: float
	if not r_ladder.is_empty():
		var lvl: int = clampi(int(levels["damage"]), 0, r_ladder.size() - 1)
		r_val = float(r_ladder[lvl])
	else:
		var base_r: float = float(cfg.get("bubble_radius", cfg.get("splash_radius", 42.0)))
		r_val = base_r + float(int(levels["damage"])) * 6.0
	return r_val * get_apex_mod_float("bubble_radius_mult", 1.0)


func get_decay_flat_damage() -> float:
	if not uses_decay_upgrades():
		return 0.0
	var ladder: Array = Balance.TOWERS[tower_type].get("decay_flat_by_level", [0.0, 5.0, 11.0, 18.0, 27.0, 38.0])
	var lvl: int = clampi(int(levels["damage"]), 0, ladder.size() - 1)
	return float(ladder[lvl]) * GameState.get_tower_damage_research_multiplier() * get_apex_mod_float("decay_mult", 1.0) * (1.0 + aura_dmg_bonus)


func get_bubble_decay_flat_damage() -> float:
	if not uses_decay_upgrades():
		return 0.0
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	if cfg.has("bubble_decay_flat_by_level"):
		var b_ladder: Array = cfg["bubble_decay_flat_by_level"]
		var lvl: int = clampi(int(levels["damage"]), 0, b_ladder.size() - 1)
		return float(b_ladder[lvl]) * GameState.get_tower_damage_research_multiplier() * get_apex_mod_float("decay_mult", 1.0) * (1.0 + aura_dmg_bonus)
	return get_decay_flat_damage()


func get_decay_tick_pct() -> float:
	return get_decay_flat_damage()


func get_effective_damage() -> float:
	var base: float = float(Balance.TOWERS[tower_type]["damage"])
	var dmg_lvl: int = clampi(int(levels["damage"]), 0, Balance.TOWER_DAMAGE_TOTAL_BONUSES.size() - 1)
	var upg_mult: float = 1.0 + Balance.TOWER_DAMAGE_TOTAL_BONUSES[dmg_lvl]
	var tot_aura_dmg: float = maxf(aura_dmg_bonus, mobile_aura_dmg if mobile_aura_timer > 0.0 else 0.0)
	return base * upg_mult * GameState.get_tower_damage_research_multiplier() * get_apex_mod_float("dmg_mult", 1.0) * (1.0 + tot_aura_dmg)


func get_effective_fire_rate() -> float:
	var base: float = float(Balance.TOWERS[tower_type]["fire_rate"])
	var spd_lvl: int = clampi(int(levels["fire_rate"]), 0, Balance.TOWER_FIRE_RATE_TOTAL_BONUSES.size() - 1)
	var upg_mult: float = 1.0 + Balance.TOWER_FIRE_RATE_TOTAL_BONUSES[spd_lvl]
	var spin_max: float = float(Balance.TOWERS[tower_type].get("spin_up_max_bonus", 0.0))
	var spin_mult: float = 1.0 + (spin_up_charge * spin_max) if spin_max > 0.0 else 1.0
	var tot_aura_rate: float = maxf(aura_rate_bonus, mobile_aura_rate if mobile_aura_timer > 0.0 else 0.0)
	return base * upg_mult * spin_mult * GameState.get_tower_attack_speed_multiplier() * get_apex_mod_float("rate_mult", 1.0) * (1.0 + tot_aura_rate)


## Total range progression per level: Lv0 = 1.0x, Lv1 = +25% (1.25x), Lv2 = +60% (1.60x), Lv3 = +100% (2.00x).
func get_effective_range() -> float:
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	if bool(cfg.get("infinite_range", false)):
		return 9999.0
	var base: float = float(cfg["range"])
	var rng_lvl: int = clampi(int(levels["range"]), 0, Balance.TOWER_RANGE_TOTAL_BONUSES.size() - 1)
	var upg_mult: float = 1.0 + Balance.TOWER_RANGE_TOTAL_BONUSES[rng_lvl]
	var a_rng_mult: float = 1.0 if is_pure_support_tower() else (1.0 + aura_range_bonus)
	var raw_rng: float = base * upg_mult * GameState.get_tower_range_research_multiplier() * GameState.get_level_tower_range_multiplier() * get_apex_mod_float("range_mult", 1.0) * a_rng_mult
	return minf(raw_rng, Balance.MAX_TOWER_EFFECTIVE_RANGE)


func get_min_range() -> float:
	return float(Balance.TOWERS[tower_type].get("min_range", 0.0))


func can_undo_placement() -> bool:
	if GameState.mission.is_over:
		return false
	if not placed_during_build_phase or GameState.is_wave_active:
		return false
	if GameState.mission.wave_number != placed_wave:
		return false
	if total_damage_dealt > 0.0 or Balance.is_combo_tower(tower_type):
		return false
	return true


func get_sell_refund() -> int:
	if can_undo_placement():
		return total_spent
	return int(floor(float(total_spent) * Balance.TOWER_SELL_REFUND_RATIO))


func set_target_mode(mode: String) -> void:
	if Balance.TARGETING_MODES.has(mode):
		target_mode = mode
		if map_ref != null and map_ref.has_method("queue_tower_badges_redraw"):
			map_ref.queue_tower_badges_redraw()
		queue_redraw()


func cycle_target_mode() -> String:
	var idx: int = Balance.TARGETING_MODES.find(target_mode)
	var next_idx: int = (idx + 1) % Balance.TARGETING_MODES.size()
	target_mode = Balance.TARGETING_MODES[next_idx]
	if map_ref != null and map_ref.has_method("queue_tower_badges_redraw"):
		map_ref.queue_tower_badges_redraw()
	queue_redraw()
	return target_mode


func get_crosspath_max_level(stat_key: String) -> int:
	return Balance.get_crosspath_max_level(levels, stat_key)


func get_crosspath_block_reason(stat_key: String) -> String:
	return Balance.get_crosspath_block_reason(levels, stat_key)


func is_upgrade_path_closed(stat_key: String) -> bool:
	var lvl: int = int(levels.get(stat_key, 0))
	var cap: int = get_crosspath_max_level(stat_key)
	return lvl >= cap and lvl < Balance.TOWER_UPGRADE_MAX_LEVEL


func get_crosspath_code() -> String:
	return "%d-%d-%d" % [int(levels.get("damage", 0)), int(levels.get("fire_rate", 0)), int(levels.get("range", 0))]


func can_start_upgrade(stat_key: String) -> bool:
	if not is_built or current_job != null or GameState.mission.is_over:
		return false
	var lvl: int = int(levels.get(stat_key, 0))
	if lvl >= get_crosspath_max_level(stat_key):
		return false
	var cost: int = get_upgrade_cost_effective(stat_key)
	return GameState.is_sandbox_mode or GameState.mission.economy["money"] >= cost


func start_upgrade(stat_key: String) -> bool:
	if not can_start_upgrade(stat_key):
		return false
	var lvl: int = int(levels[stat_key])
	var full_cost: int = get_upgrade_full_cost_effective(stat_key)
	var credit_now: int = get_upgrade_credit(stat_key)
	var cost: int = maxi(0, full_cost - credit_now)
	var build_time: float = Balance.TOWER_UPGRADE_BUILD_TIMES[lvl]
	if not GameState.spend_money(cost, true):
		return false
	total_spent += cost
	var used_credit: int = mini(credit_now, full_cost)
	upgrade_credit[stat_key] = 0 if (lvl + 1 >= Balance.TOWER_UPGRADE_MAX_LEVEL) else maxi(0, credit_now - used_credit)
	if AnalyticsManager != null:
		AnalyticsManager.record_tower_upgrade(tower_type, stat_key, lvl + 1, cost)
	if not GameState.uses_construction_timers():
		levels[stat_key] = lvl + 1
		if SfxManager != null:
			SfxManager.play("build")
		var inst_disp: String = _get_upgrade_display_name(stat_key)
		GameState.event_logged.emit("%s %s upgraded to Lvl %d" % [Balance.TOWERS[tower_type]["name"], inst_disp, levels[stat_key]])
		if map_ref != null and map_ref.has_method("recompute_support_auras"):
			map_ref.recompute_support_auras()
		construction_completed.emit(self)
		queue_redraw()
		return true
	current_job = ConstructionJob.new("tower_upgrade", build_time, stat_key)
	if map_ref != null and map_ref.has_method("queue_tower_badges_redraw"):
		map_ref.queue_tower_badges_redraw()
	queue_redraw()
	return true


func _get_upgrade_display_name(stat_key: String) -> String:
	if is_pure_support_tower():
		if stat_key == "damage":
			return "Amp"
		if stat_key == "range":
			return "Radius"
		return "Overdrive"
	if stat_key == "damage" and uses_decay_upgrades():
		return "Decay"
	return stat_key.capitalize()


func has_animated_sprite_sheet() -> bool:
	return not _anim_cfg.is_empty()


func _ensure_turret_sprite() -> void:
	if _base_sprite == null:
		_base_sprite = Sprite2D.new()
		_base_sprite.name = "BaseSprite"
		_base_sprite.centered = false
		_base_sprite.show_behind_parent = true
		# CRITICAL: Keep BaseSprite at z_index = 0 (NEVER negative!) so it renders ABOVE
		# Main/Background and Map/StaticBackdropLayer (both z_index = 0). Child order below
		# guarantees BaseSprite always draws beneath TurretSprite.
		_base_sprite.z_index = 0
		_base_sprite.z_as_relative = true
		_base_sprite.visible = false
		add_child(_base_sprite)
	if _turret_sprite == null:
		_turret_sprite = Sprite2D.new()
		_turret_sprite.name = "TurretSprite"
		_turret_sprite.centered = false
		_turret_sprite.show_behind_parent = true
		_turret_sprite.z_index = 0
		_turret_sprite.z_as_relative = true
		add_child(_turret_sprite)
	if _base_sprite.get_index() > _turret_sprite.get_index():
		move_child(_base_sprite, 0)
	if _turret_sprite_type != tower_type:
		_turret_sprite_type = tower_type
		_anim_cfg = SpriteLibrary.get_tower_anim_sheets(tower_type)
		if not _anim_cfg.is_empty():
			var base_tex: Texture2D = _anim_cfg["base_tex"]
			var tur_tex: Texture2D = _anim_cfg["turret_tex"]
			var cell_w: float = maxf(1.0, float(_anim_cfg["cell_w"]))
			var cell_h: float = maxf(1.0, float(_anim_cfg["cell_h"]))
			var piv_x: float = float(_anim_cfg["pivot_x"])
			var piv_y: float = float(_anim_cfg["pivot_y"])
			var ped_ratio: float = clampf(float(_anim_cfg["pedestal_ratio"]), 0.38, 1.0)
			var is_combo: bool = Balance.is_combo_tower(tower_type)
			var ped_px: float = 49.0 if is_combo else 43.0
			var cell_draw_px: float = ped_px / ped_ratio
			var bp_cell_px: float = 34.0 / ped_ratio
			var off := Vector2(-cell_w * piv_x, -cell_h * piv_y)

			_base_sprite.texture = base_tex
			_base_sprite.hframes = int(_anim_cfg["base_hframes"])
			_base_sprite.vframes = int(_anim_cfg["base_vframes"])
			_base_sprite.frame_coords = Vector2i.ZERO
			_base_sprite.offset = off
			_base_sprite.position = Vector2.ZERO
			_base_sprite.rotation = 0.0
			_base_sprite.visible = true

			_turret_sprite.texture = tur_tex
			_turret_sprite.hframes = int(_anim_cfg["turret_hframes"])
			_turret_sprite.vframes = int(_anim_cfg["turret_vframes"])
			_turret_sprite.frame_coords = Vector2i.ZERO
			_turret_sprite.offset = off
			_turret_base_scale = Vector2(cell_draw_px / cell_w, cell_draw_px / cell_h)
			_turret_bp_scale = Vector2(bp_cell_px / cell_w, bp_cell_px / cell_h)
			_turret_is_radial = bool(_anim_cfg.get("is_radial", false))
			_turret_sprite.visible = true
		else:
			_base_sprite.texture = null
			_base_sprite.visible = false
			var tex: Texture2D = SpriteLibrary.get_tower_texture(tower_type)
			_turret_sprite.texture = tex
			_turret_sprite.hframes = 1
			_turret_sprite.vframes = 1
			_turret_sprite.frame = 0
			if tex != null:
				var meta: Dictionary = SpriteLibrary.get_tower_meta(tower_type)
				var is_combo: bool = Balance.is_combo_tower(tower_type)
				var draw_size: Vector2 = SpriteLibrary.compute_tower_draw_size(tex, meta, 49.0 if is_combo else 43.0, 86.0 if is_combo else 74.0)
				var bp_size: Vector2 = SpriteLibrary.compute_tower_draw_size(tex, meta, 34.0, 56.0)
				var tw: float = maxf(1.0, float(tex.get_width()))
				var th: float = maxf(1.0, float(tex.get_height()))
				var piv_x: float = float(meta.get("pivot_x", 0.5))
				var piv_y: float = float(meta.get("pivot_y", 0.5))
				_turret_sprite.offset = Vector2(-tw * piv_x, -th * piv_y)
				_turret_base_scale = Vector2(draw_size.x / tw, draw_size.y / th)
				_turret_bp_scale = Vector2(bp_size.x / tw, bp_size.y / th)
				_turret_is_radial = bool(meta.get("radial", false))
				_turret_sprite.visible = true
			else:
				_turret_sprite.visible = false
		queue_redraw()


func _sync_turret_sprite() -> void:
	_ensure_turret_sprite()
	if _turret_sprite == null or not _turret_sprite.visible:
		return
	var using_two_layer: bool = (not _anim_cfg.is_empty() and _base_sprite != null and _base_sprite.visible)
	if using_two_layer:
		var tier_row: int = SpriteLibrary.compute_tier_row(levels, apex_tier, _anim_cfg.get("rank_thresholds", [0, 3, 7, 12]))
		var base_col: int = clampi(tier_row, 0, maxi(0, _base_sprite.hframes - 1))
		var tur_row: int = clampi(tier_row, 0, maxi(0, _turret_sprite.vframes - 1))
		_base_sprite.frame_coords = Vector2i(base_col, 0)
		_base_sprite.position = Vector2.ZERO
		_base_sprite.rotation = 0.0 # Stationary octagonal base NEVER rotates!

		if current_job != null:
			var bp_tint := Color(0.45, 0.90, 1.0, 0.42)
			_base_sprite.scale = _turret_bp_scale
			_base_sprite.modulate = bp_tint
			_turret_sprite.frame_coords = Vector2i(0, tur_row)
			_turret_sprite.position = Vector2.ZERO
			_turret_sprite.rotation = aim_angle
			_turret_sprite.scale = _turret_bp_scale
			_turret_sprite.modulate = bp_tint
			return

		_base_sprite.scale = _turret_base_scale
		_base_sprite.modulate = Color.WHITE

		# Select frame column along pre-fire ignite -> firing -> recoil/eject -> idle cadence
		var anim_col: int = 0
		if _fire_anim_timer > 0.0 and _fire_anim_duration > 0.001:
			var progress: float = 1.0 - clampf(_fire_anim_timer / _fire_anim_duration, 0.0, 1.0)
			if bool(_anim_cfg.get("is_twin_barrel", true)) and _turret_sprite.hframes >= 5:
				if progress < 0.40:
					anim_col = 1 if _last_shot_top else 3
				else:
					anim_col = 2 if _last_shot_top else 4
			else:
				if progress < 0.38:
					anim_col = mini(2, _turret_sprite.hframes - 1)
				else:
					anim_col = mini(3, _turret_sprite.hframes - 1)
		elif is_pure_support_tower() and _turret_sprite.hframes >= 4:
			# Passive Command Relay hubs rhythmically cycle Idle -> Sync Charge -> Broadcast Pulse -> Harmonic Ripple!
			var relay_phase: float = fmod(anim_time + float(tower_id) * 0.47, 2.8) / 2.8
			if relay_phase < 0.34:
				anim_col = 0
			elif relay_phase < 0.52:
				anim_col = 1
			elif relay_phase < 0.74:
				anim_col = 2
			else:
				anim_col = 3
		elif bool(_anim_cfg.get("pre_fire_ignite", false)) and _turret_sprite.hframes >= 4:
			# Show Col 1 (Chamber Ignite / Charge) right before discharging while tracking an active target!
			var ignite_win: float = minf(0.48, 0.28 / maxf(0.15, get_effective_fire_rate()))
			if fire_cooldown > 0.0 and fire_cooldown <= ignite_win and GameState.is_wave_active:
				var pt_obj: Object = _preview_target_ref.get_ref() if _preview_target_ref != null else null
				if pt_obj is EnemyUnit and (pt_obj as EnemyUnit).is_alive():
					anim_col = 1
		_turret_sprite.frame_coords = Vector2i(clampi(anim_col, 0, _turret_sprite.hframes - 1), tur_row)

		if _turret_is_radial:
			var pulse_b: float = 1.0 + 0.02 * sin(anim_time * 4.2) + (0.045 * clampf(muzzle_flash_timer / 0.14, 0.0, 1.0))
			_turret_sprite.position = Vector2.ZERO
			_turret_sprite.rotation = _radial_spin_angle
			_turret_sprite.scale = _turret_base_scale * pulse_b
		else:
			var recoil_t: float = maxf(0.0, _recoil_spring) * float(_anim_cfg.get("recoil_px", 2.8))
			var fwd_t := Vector2(cos(aim_angle), sin(aim_angle))
			_turret_sprite.position = -fwd_t * recoil_t
			_turret_sprite.rotation = aim_angle
			_turret_sprite.scale = _turret_base_scale
		if muzzle_flash_timer > 0.0:
			var fb_t: float = clampf(muzzle_flash_timer / 0.14, 0.0, 1.0) * 0.16
			_turret_sprite.modulate = Color(1.0 + fb_t, 1.0 + fb_t, 1.0 + fb_t * 0.8, 1.0)
		else:
			_turret_sprite.modulate = Color.WHITE
		return

	if current_job != null:
		_turret_sprite.position = Vector2.ZERO
		_turret_sprite.rotation = aim_angle
		_turret_sprite.scale = _turret_bp_scale
		_turret_sprite.modulate = Color(0.45, 0.90, 1.0, 0.42)
		return
	var recoil: float = maxf(0.0, _recoil_spring) * 4.4
	var sq_x: float = clampf(1.0 - _recoil_spring * 0.14, 0.84, 1.10)
	var sq_y: float = clampf(1.0 + _recoil_spring * 0.13, 0.92, 1.16)
	if _turret_is_radial:
		var rad_breath: float = 1.0 + 0.03 * sin(anim_time * 4.2) + (0.09 * clampf(muzzle_flash_timer / 0.14, 0.0, 1.0))
		_turret_sprite.position = Vector2.ZERO
		_turret_sprite.rotation = anim_time * 0.42
		_turret_sprite.scale = _turret_base_scale * rad_breath
	else:
		var fwd := Vector2(cos(aim_angle), sin(aim_angle))
		_turret_sprite.position = -fwd * (recoil * 1.15)
		_turret_sprite.rotation = aim_angle
		_turret_sprite.scale = Vector2(_turret_base_scale.x * sq_x, _turret_base_scale.y * sq_y)
	if muzzle_flash_timer > 0.0:
		var fb: float = clampf(muzzle_flash_timer / 0.14, 0.0, 1.0) * 0.24
		_turret_sprite.modulate = Color(1.0 + fb, 1.0 + fb, 1.0 + fb * 0.7, 1.0)
	else:
		_turret_sprite.modulate = Color.WHITE


func _process(delta: float) -> void:
	anim_time += delta
	if muzzle_flash_timer > 0.0:
		muzzle_flash_timer = maxf(0.0, muzzle_flash_timer - delta)
	if _fire_anim_timer > 0.0:
		_fire_anim_timer = maxf(0.0, _fire_anim_timer - GameState.get_sim_delta(delta))
	if _turret_is_radial and is_built and current_job == null:
		var spin_spd: float = 2.1 if (_fire_anim_timer > 0.0) else 0.62
		_radial_spin_angle = fmod(_radial_spin_angle + delta * spin_spd, TAU)
	if _blind_cloak_bark_cd > 0.0:
		_blind_cloak_bark_cd = maxf(0.0, _blind_cloak_bark_cd - delta)
	# Elastic recoil spring-damper (snaps back on fire, bounces cleanly back to 0)
	if absf(_recoil_spring) > 0.002 or absf(_recoil_vel) > 0.002:
		var k_stiff: float = 190.0
		var k_damp: float = 17.0
		var acc: float = -k_stiff * _recoil_spring - k_damp * _recoil_vel
		_recoil_vel += acc * delta
		_recoil_spring += _recoil_vel * delta
	else:
		_recoil_spring = 0.0
		_recoil_vel = 0.0
	# Update ejected brass shell casings / mortar smoke puffs
	var has_casings: bool = not _shell_casings.is_empty()
	if has_casings:
		for si in range(_shell_casings.size() - 1, -1, -1):
			var c: Dictionary = _shell_casings[si]
			c["t"] = float(c["t"]) - delta
			c["pos"] = (c["pos"] as Vector2) + (c["vel"] as Vector2) * delta
			c["vel"] = (c["vel"] as Vector2) * pow(0.08, delta)
			c["rot"] = float(c["rot"]) + float(c["spin"]) * delta
			if float(c["t"]) <= 0.0:
				_shell_casings.remove_at(si)
		has_casings = not _shell_casings.is_empty()
	# Standby patrol swivel when built & no target locked
	if is_built and current_job == null and not GameState.is_wave_active:
		var patrol_ang: float = _idle_home_angle + sin(anim_time * 0.95 + float(tower_id) * 1.3) * 0.42
		aim_angle = lerp_angle(aim_angle, patrol_ang, clampf(delta * 2.5, 0.0, 1.0))

	advance_tower(GameState.get_sim_delta(delta))
	_sync_turret_sprite()

	# When GameMap batches all tower badges, pips, rings & flashes onto dedicated overlays,
	# skip per-tower _draw() and let GameMap drive combat FX cleanly at 30 Hz (never 60+ Hz on every muzzle flash!).
	if _turret_sprite != null and _turret_sprite.visible and map_ref != null and map_ref.has_method("uses_batched_unit_overlays") and map_ref.uses_batched_unit_overlays():
		if current_job != null:
			map_ref.queue_fx_overlay_redraw()
		_had_muzzle_flash = muzzle_flash_timer > 0.0
		_had_shell_casings = has_casings
		return

	# Standalone fallback: only rebuild CanvasItem draw list when vector overlays/badges/FX actually change!
	var state_changed_draw: bool = (
		_last_drawn_haste != GameState.is_haste_active
		or _last_drawn_apex != apex_tier
		or _last_drawn_type != tower_type
		or _last_drawn_sel != is_selected
		or _last_drawn_hl != is_combine_highlighted
	)
	var transient_fx: bool = (
		current_job != null
		or muzzle_flash_timer > 0.0
		or _had_muzzle_flash
		or has_casings
		or _had_shell_casings
		or (_turret_sprite == null or not _turret_sprite.visible)
	)
	_had_muzzle_flash = muzzle_flash_timer > 0.0
	_had_shell_casings = has_casings
	if state_changed_draw or transient_fx:
		_last_drawn_haste = GameState.is_haste_active
		_last_drawn_apex = apex_tier
		_last_drawn_type = tower_type
		_last_drawn_sel = is_selected
		_last_drawn_hl = is_combine_highlighted
		_redraw_fx_accum = 0.0
		queue_redraw()
	elif is_selected or is_combine_highlighted or apex_tier >= 1:
		_redraw_fx_accum += delta
		var fx_step: float = 0.066 if (is_selected or is_combine_highlighted) else 0.10
		if _redraw_fx_accum >= fx_step:
			_redraw_fx_accum = 0.0
			queue_redraw()


func advance_tower(delta: float) -> void:
	if GameState.mission.is_over or delta <= 0.0:
		return

	if current_job != null:
		if not GameState.is_wave_active and not GameState.is_sandbox_mode:
			return
		var speed_mult: float = GameState.get_construction_speed_multiplier()
		if not GameState.uses_construction_timers():
			speed_mult = 999.0
		var finished: bool = current_job.advance(delta, speed_mult)
		queue_redraw()
		if finished:
			var completed_job := current_job
			current_job = null
			if completed_job.kind == "tower_build":
				is_built = true
				if SfxManager != null:
					SfxManager.play("build")
				GameState.event_logged.emit("%s built on P%d" % [Balance.TOWERS[tower_type]["name"], pad_index + 1])
			elif completed_job.kind == "tower_combine":
				is_built = true
				if SfxManager != null:
					SfxManager.play("combine")
				GameState.event_logged.emit("Combined into %s!" % Balance.TOWERS[tower_type]["name"])
			elif completed_job.kind == "tower_apex":
				apex_tier = clampi(int(completed_job.target_key), 1, 2)
				var evo_cfg: Dictionary = Balance.get_combo_evolution_cfg(tower_type, apex_tier)
				_celebrate_apex_unlock(evo_cfg)
			elif completed_job.kind == "tower_upgrade":
				var key: String = completed_job.target_key
				levels[key] = int(levels.get(key, 0)) + 1
				if SfxManager != null:
					SfxManager.play("build")
				var disp_key: String = _get_upgrade_display_name(key)
				GameState.event_logged.emit("%s %s upgraded to Lvl %d" % [Balance.TOWERS[tower_type]["name"], disp_key, levels[key]])
			if map_ref != null and map_ref.has_method("recompute_support_auras"):
				map_ref.recompute_support_auras()
			construction_completed.emit(self)
			queue_redraw()
		return

	if frost_pause_timer > 0.0:
		if GameState.is_haste_active:
			frost_pause_timer = 0.0
			queue_redraw()
		else:
			frost_pause_timer = maxf(0.0, frost_pause_timer - delta)
			if frost_pause_timer <= 0.0:
				queue_redraw()

	if mobile_aura_timer > 0.0:
		mobile_aura_timer = maxf(0.0, mobile_aura_timer - delta)
		if mobile_aura_timer <= 0.0:
			mobile_aura_dmg = 0.0
			mobile_aura_rate = 0.0

	if is_built and current_job == null and not GameState.mission.is_over and (GameState.is_wave_active or GameState.is_sandbox_mode):
		if active_ability_cd > 0.0:
			active_ability_cd = maxf(0.0, active_ability_cd - delta)
		if active_ability_active_timer > 0.0:
			active_ability_active_timer = maxf(0.0, active_ability_active_timer - delta)

	if not can_fire():
		continuous_beam_active = false
		spin_up_charge = maxf(0.0, spin_up_charge - delta * 0.45)
		return

	if drone_swarm_timer > 0.0:
		drone_swarm_timer = maxf(0.0, drone_swarm_timer - delta)
		if drone_swarm_timer <= 0.0:
			drone_swarm_bonus = 0

	if is_drone_bay():
		aim_angle = wrapf(aim_angle + delta * 0.45, -PI, PI)
		_step_drones(delta)
		return

	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	# Spin-up cooldown decay for rotary miniguns (blaster+blaster); firing bumps spin_up_charge up toward 1.0
	if spin_up_charge > 0.0 and float(Balance.TOWERS[tower_type].get("spin_up_max_bonus", 0.0)) > 0.0:
		spin_up_charge = maxf(0.0, spin_up_charge - delta * 0.28)

	# Aimed Map-Wide Artillery (mortar+mortar): continuously bombards player-chosen reticle while enemies are active
	if uses_aimed_artillery():
		ensure_default_aim_target()
		var art_dir: Vector2 = aim_target_pos - position
		if art_dir.length_squared() > 4.0:
			aim_angle = lerp_angle(aim_angle, art_dir.angle(), clampf(delta * 10.0, 0.0, 1.0))
			_idle_home_angle = aim_angle
		if fire_cooldown <= 0.0 and map_ref != null and not map_ref.get_active_enemies().is_empty():
			_fire_aimed_artillery()
			fire_cooldown = 1.0 / maxf(0.05, get_effective_fire_rate())
		return

	# Aimed Laser Corridor / Tier 5 Ray of Doom (laser+laser)
	if uses_aimed_beam():
		ensure_default_aim_target()
		var beam_dir_v: Vector2 = aim_target_pos - position
		var beam_dir: Vector2 = beam_dir_v.normalized() if beam_dir_v.length_squared() > 4.0 else Vector2.RIGHT
		aim_angle = beam_dir.angle()
		_idle_home_angle = aim_angle
		var active_es: Array[EnemyUnit] = map_ref.get_active_enemies() if map_ref != null else ([] as Array[EnemyUnit])
		if uses_ray_of_doom():
			var beam_len: float = maxf(get_effective_range() * 1.85, 560.0)
			_beam_end_pos = position + beam_dir * beam_len
			continuous_beam_active = not active_es.is_empty()
			if continuous_beam_active:
				_beam_tick_accum += delta
				while _beam_tick_accum >= 0.10:
					_beam_tick_accum -= 0.10
					_tick_ray_of_doom(beam_dir, beam_len)
			return
		continuous_beam_active = false
		if fire_cooldown <= 0.0 and not active_es.is_empty():
			if _fire_aimed_beam(beam_dir):
				fire_cooldown = 1.0 / maxf(0.05, get_effective_fire_rate())
		return

	continuous_beam_active = false
	# Radial Time Wave Sphere towers (standalone Chrono Slow & Slow+Relay): pulse 360-degree sphere around tower, never shoot projectiles!
	if is_radial_time_wave():
		aim_angle = wrapf(aim_angle + delta * 0.55, -PI, PI)
		if fire_cooldown <= 0.0:
			var any_in_r: EnemyUnit = _pick_target()
			if any_in_r != null:
				_fire_radial_time_wave()
				var rate_w: float = maxf(0.05, get_effective_fire_rate())
				fire_cooldown = 1.0 / rate_w
		return

	_preview_retarget_cd = maxf(0.0, _preview_retarget_cd - delta)
	var preview_tgt: EnemyUnit = null
	if fire_cooldown <= 0.0:
		preview_tgt = _pick_target()
		_preview_target_ref = weakref(preview_tgt) if preview_tgt != null else null
		_preview_retarget_cd = 0.12
	else:
		if _preview_target_ref != null:
			var cached_obj = _preview_target_ref.get_ref()
			if cached_obj is EnemyUnit and is_instance_valid(cached_obj) and cached_obj.is_alive():
				var eff_r: float = get_effective_range()
				var min_r: float = get_min_range()
				var d2: float = position.distance_squared_to(cached_obj.position)
				if d2 <= eff_r * eff_r and d2 >= min_r * min_r and (not cached_obj.is_effectively_cloaked() or can_detect_cloaked()):
					preview_tgt = cached_obj
		if preview_tgt == null and _preview_retarget_cd <= 0.0:
			preview_tgt = _pick_target()
			_preview_target_ref = weakref(preview_tgt) if preview_tgt != null else null
			_preview_retarget_cd = 0.12
	if preview_tgt != null:
		var desired_angle: float = (preview_tgt.position - position).angle()
		aim_angle = lerp_angle(aim_angle, desired_angle, clampf(delta * 14.0, 0.0, 1.0))
		_idle_home_angle = aim_angle
	else:
		# Standby patrol sweep between enemy packs during a wave
		var idle_ang: float = _idle_home_angle + sin(anim_time * 1.1 + float(tower_id) * 1.3) * 0.36
		aim_angle = lerp_angle(aim_angle, idle_ang, clampf(delta * 2.2, 0.0, 1.0))
	if fire_cooldown <= 0.0:
		var target: EnemyUnit = preview_tgt if preview_tgt != null else _pick_target()
		if target != null:
			_fire_at(target)
			var rate: float = maxf(0.05, get_effective_fire_rate())
			fire_cooldown = 1.0 / rate


func _pick_target() -> EnemyUnit:
	if map_ref == null:
		return null
	var eff_range: float = get_effective_range()
	var max_r2: float = eff_range * eff_range
	var min_r: float = get_min_range()
	var min_r2: float = min_r * min_r
	var can_see_cloak: bool = can_detect_cloaked()
	var dmg_type: String = str(Balance.TOWERS.get(tower_type, {}).get("damage_type", "Normal"))
	var use_smart: bool = smart_targeting_active and dmg_type in ["Normal", "Piercing", "Laser", "Time", "Shock"]
	var ignore_refl: bool = aura_ignore_reflective or has_ability_mod("ignore_reflective")
	var best: EnemyUnit = null
	var best_spd: float = 0.0
	var best_mult: float = -1.0
	for enemy in map_ref.get_active_enemies():
		var d2: float = position.distance_squared_to(enemy.position)
		if d2 > max_r2 or d2 < min_r2:
			continue
		if enemy.is_effectively_cloaked() and not can_see_cloak:
			if _blind_cloak_bark_cd <= 0.0 and map_ref.has_method("spawn_floater"):
				_blind_cloak_bark_cd = 6.5
				map_ref.spawn_floater(position + Vector2(-12.0, -28.0), "???", Color(0.95, 0.52, 1.0))
			continue
		var cur_mult: float = 1.0
		if use_smart:
			var tags: Array = enemy.armour_tags
			if ignore_refl and dmg_type == "Laser" and tags.has("Reflective"):
				var filt_tags: Array = []
				for tg in tags:
					if str(tg) != "Reflective":
						filt_tags.append(tg)
				cur_mult = Balance.get_damage_multiplier(dmg_type, filt_tags)
			else:
				cur_mult = Balance.get_damage_multiplier(dmg_type, tags)
		if best == null:
			best = enemy
			best_mult = cur_mult
			if target_mode == "fastest" or target_mode == "slowest":
				best_spd = enemy.get_current_move_speed()
			continue
		if use_smart:
			if cur_mult > best_mult + 0.005:
				best = enemy
				best_mult = cur_mult
				if target_mode == "fastest" or target_mode == "slowest":
					best_spd = enemy.get_current_move_speed()
				continue
			if cur_mult < best_mult - 0.005:
				continue
		match target_mode:
			"last":
				if enemy.distance_along_path < best.distance_along_path:
					best = enemy
			"strongest":
				if enemy.max_hp > best.max_hp or (is_equal_approx(enemy.max_hp, best.max_hp) and enemy.distance_along_path > best.distance_along_path):
					best = enemy
			"weakest":
				if enemy.hp < best.hp or (is_equal_approx(enemy.hp, best.hp) and enemy.distance_along_path > best.distance_along_path):
					best = enemy
			"fastest":
				var s: float = enemy.get_current_move_speed()
				if s > best_spd or (is_equal_approx(s, best_spd) and enemy.distance_along_path > best.distance_along_path):
					best = enemy
					best_spd = s
			"slowest":
				var s2: float = enemy.get_current_move_speed()
				if s2 < best_spd or (is_equal_approx(s2, best_spd) and enemy.distance_along_path > best.distance_along_path):
					best = enemy
					best_spd = s2
			_: # "first" (default: furthest along path)
				if enemy.distance_along_path > best.distance_along_path:
					best = enemy
	return best


func _step_drones(delta: float) -> void:
	if map_ref == null:
		return
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var desired_n: int = get_desired_drone_count()
	while drones.size() < desired_n:
		var idx_n: int = drones.size()
		drones.append({
			"pos": position + Vector2.from_angle(float(idx_n) * 2.1) * 18.0,
			"angle": 0.0,
			"phase": float(idx_n) * (TAU / float(maxi(1, desired_n))),
			"fire_cd": 0.08 * float(idx_n),
			"flash": 0.0,
		})
	while drones.size() > desired_n:
		drones.pop_back()

	var spd_lvl: int = int(levels.get("fire_rate", 0))
	var d_speed: float = float(cfg.get("drone_speed", 148.0)) * (1.0 + 0.08 * float(spd_lvl)) * GameState.get_tower_attack_speed_multiplier()
	var atk_r: float = float(cfg.get("drone_attack_range", 96.0)) * (1.0 + 0.10 * float(int(levels.get("range", 0))))
	var patrol_r: float = clampf(get_effective_range() * 0.46, 44.0, 96.0)
	var nearest_track: Vector2 = map_ref.get_nearest_track_point(position)
	var patrol_center: Vector2 = position.lerp(nearest_track, 0.50)
	if drone_path_mode == "lock_spot":
		ensure_default_aim_target()
		patrol_center = aim_target_pos
	var track_dir: Vector2 = (nearest_track - position).normalized() if nearest_track.distance_squared_to(position) > 4.0 else Vector2.RIGHT
	var track_tan := Vector2(-track_dir.y, track_dir.x)
	var phase_step: float = delta * (d_speed / maxf(48.0, patrol_r))
	var pursuit_target: EnemyUnit = _pick_drone_target(position, 9999.0, true) if drone_path_mode == "pursuit" else null
	var fire_rate: float = maxf(0.15, get_effective_fire_rate())

	for i in range(drones.size()):
		var d: Dictionary = drones[i]
		d["phase"] = wrapf(float(d["phase"]) + phase_step, 0.0, TAU)
		d["fire_cd"] = maxf(0.0, float(d["fire_cd"]) - delta)
		d["flash"] = maxf(0.0, float(d["flash"]) - delta)
		var ph: float = float(d["phase"])
		var goal: Vector2 = patrol_center
		if drone_path_mode == "pursuit" and pursuit_target != null and is_instance_valid(pursuit_target) and pursuit_target.is_alive():
			goal = pursuit_target.position + Vector2(cos(ph * 1.6), sin(ph * 1.6)) * 26.0
		elif drone_path_mode == "figure8":
			var lx: float = cos(ph) * patrol_r * 1.15
			var ly: float = sin(ph * 2.0) * patrol_r * 0.56
			goal = patrol_center + track_tan * lx + track_dir * ly
		elif drone_path_mode == "line":
			goal = patrol_center + track_tan * (sin(ph) * patrol_r * 1.32) + track_dir * (cos(ph) * 10.0)
		else:
			goal = patrol_center + Vector2(cos(ph), sin(ph)) * patrol_r
		var cur_p: Vector2 = d["pos"]
		var next_p: Vector2 = cur_p.move_toward(goal, d_speed * delta)
		var mv: Vector2 = next_p - cur_p
		if mv.length_squared() > 0.04:
			d["angle"] = lerp_angle(float(d["angle"]), mv.angle(), clampf(delta * 12.0, 0.0, 1.0))
		d["pos"] = next_p
		if float(d["fire_cd"]) <= 0.0:
			var tgt: EnemyUnit = _pick_drone_target(next_p, atk_r, false)
			if tgt == null and drone_path_mode == "pursuit" and pursuit_target != null and next_p.distance_to(pursuit_target.position) <= atk_r * 1.25:
				tgt = pursuit_target
			if tgt != null:
				d["angle"] = (tgt.position - next_p).angle()
				d["flash"] = 0.14
				_fire_at(tgt, next_p)
				d["fire_cd"] = 1.0 / fire_rate

	# Mobile Command Bay (annihilator+relay): flying drones project a moving mini-Relay aura & thaw frosted towers!
	if bool(cfg.get("drone_mobile_relay", false)):
		_mobile_relay_accum += delta
		if _mobile_relay_accum >= 0.25:
			_mobile_relay_accum = 0.0
			_update_mobile_relay_auras(cfg)


func _pick_drone_target(from_pos: Vector2, max_r: float, global_pick: bool) -> EnemyUnit:
	if map_ref == null:
		return null
	var max_r2: float = max_r * max_r
	var can_see_cloak: bool = can_detect_cloaked()
	var best: EnemyUnit = null
	for e in map_ref.get_active_enemies():
		if not is_instance_valid(e) or not e.is_alive():
			continue
		if e.is_effectively_cloaked() and not can_see_cloak:
			continue
		if not global_pick and from_pos.distance_squared_to(e.position) > max_r2:
			continue
		if best == null:
			best = e
			continue
		match target_mode:
			"strongest":
				if e.hp > best.hp:
					best = e
			"last":
				if e.distance_along_path < best.distance_along_path:
					best = e
			_:
				if e.distance_along_path > best.distance_along_path:
					best = e
	return best


func _update_mobile_relay_auras(cfg: Dictionary) -> void:
	var m_rad: float = float(cfg.get("drone_relay_radius", 82.0))
	var m_r2: float = m_rad * m_rad
	var d_lad: Array = cfg.get("aura_dmg_by_level", [0.12])
	var r_lad: Array = cfg.get("aura_rate_by_level", [0.10])
	var d_b: float = float(d_lad[clampi(int(levels["damage"]), 0, d_lad.size() - 1)])
	var r_b: float = float(r_lad[clampi(int(levels["fire_rate"]), 0, r_lad.size() - 1)])
	for t in map_ref.get_all_towers():
		if t == self or not is_instance_valid(t) or not t.is_built or t.is_pure_support_tower():
			continue
		for d in drones:
			if (d["pos"] as Vector2).distance_squared_to(t.position) <= m_r2:
				t.apply_mobile_relay_buff(d_b, r_b, 0.55)
				break


func _fire_aimed_artillery() -> void:
	if map_ref == null:
		return
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var ab: Dictionary = get_ability_mods()
	var dmg: float = get_effective_damage()
	var base_dmg: float = maxf(0.1, float(cfg["damage"]))
	var dmg_scale: float = dmg / base_dmg
	var dtype: String = String(cfg.get("damage_type", "Normal"))
	var accent_col: Color = Visuals.get_accent_color(tower_type)
	var ab_splash_m: float = maxf(1.0, float(ab.get("splash_mult", 1.0)))
	var splash_r: float = float(cfg.get("splash_radius", 84.0)) * get_apex_mod_float("splash_mult", 1.0) * ab_splash_m * (1.0 + aura_splash_bonus)
	var mirv_cnt: int = int(cfg.get("mirv_subshells", 0)) + get_apex_mod_int("bonus_mirv_subshells", 0) + int(ab.get("bonus_mirv", 0))
	var apex_stun: float = maxf(get_apex_mod_float("stun_duration", 0.0), float(ab.get("stun_duration", 0.0)))
	var apex_slag_nova: float = maxf(get_apex_mod_float("slag_nova_dmg", 0.0), float(ab.get("slag_nova_dmg", 0.0)))
	var apex_anti_regen: bool = has_apex_mod("bubble_anti_regen") or bool(ab.get("anti_regen", false))
	var shred_max: int = maxi(get_apex_mod_int("bonus_shred_stacks", 0), int(ab.get("armor_shred_stacks", 0)))
	muzzle_flash_timer = 0.16
	_recoil_spring = 1.0
	_recoil_vel = 2.8
	_shot_counter += 1
	if not _anim_cfg.is_empty():
		var shot_period: float = 1.0 / maxf(0.18, get_effective_fire_rate())
		_fire_anim_duration = clampf(shot_period * 0.50, 0.14, float(_anim_cfg.get("fire_anim_max_dur", 0.34)))
		_fire_anim_timer = _fire_anim_duration
	_play_combat_sfx("blaster", 95, 0.12, -1.2)
	var shell: ProjectileEffect = map_ref.spawn_projectile()
	shell.setup_mortar_shell(position, aim_target_pos, float(cfg.get("projectile_flight_time", 0.52)), dmg, splash_r, float(cfg.get("splash_edge_ratio", 0.64)), map_ref, dtype)
	shell.configure_mortar_extras(accent_col, float(cfg.get("secondary_damage", 0.0)) * dmg_scale, String(cfg.get("secondary_damage_type", "Normal")), mirv_cnt, 0.0, 0.0, 0.0, {}, false, float(cfg.get("mirv_damage_ratio", 0.52)), self)
	shell.configure_apex_mortar_extras(apex_stun, apex_slag_nova, shred_max, false, apex_anti_regen, 0.0, 4.5, 0.0, 5.5, {})


func _fire_aimed_beam(beam_dir: Vector2) -> bool:
	if map_ref == null:
		return false
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var ab: Dictionary = get_ability_mods()
	var beam_len: float = maxf(get_effective_range() * 1.45, 290.0)
	var can_see_cloak: bool = can_detect_cloaked()
	var half_w: float = 20.0
	var line_hits: Array = []
	for e in map_ref.get_active_enemies():
		if not is_instance_valid(e) or not e.is_alive():
			continue
		if e.is_effectively_cloaked() and not can_see_cloak:
			continue
		var rel: Vector2 = e.position - position
		var proj: float = rel.dot(beam_dir)
		if proj < 4.0 or proj > beam_len:
			continue
		var perp: float = absf(rel.cross(beam_dir))
		if perp <= half_w + e.get_visual_radius() * 0.55:
			line_hits.append({"enemy": e, "proj": proj})
	if line_hits.is_empty():
		return false
	line_hits.sort_custom(func(a, b): return float(a["proj"]) < float(b["proj"]))
	var max_pierce: int = maxi(2, int(cfg.get("beam_pierce", 5)) + get_apex_mod_int("bonus_pierce", 0) + int(ab.get("bonus_pierce", 0)))
	var hit_n: int = mini(max_pierce, line_hits.size())
	var dmg: float = get_effective_damage()
	var accent_col: Color = Visuals.get_accent_color(tower_type)
	muzzle_flash_timer = 0.14
	_recoil_spring = 0.65
	_shot_counter += 1
	_play_combat_sfx("laser", 95)
	var farthest_proj: float = beam_len * 0.85
	var hit_list: Array[EnemyUnit] = []
	for i in range(hit_n):
		var he: EnemyUnit = line_hits[i]["enemy"]
		hit_list.append(he)
		farthest_proj = maxf(farthest_proj, float(line_hits[i]["proj"]))
		if is_instance_valid(he) and he.is_alive():
			he.take_damage(dmg * (1.0 if i == 0 else 0.88), "Laser", self)
			if he.is_alive() and bool(ab.get("anti_regen", false)):
				he.suppress_regen(2.6)
	# Prism refraction arc off the primary corridor hit onto adjacent bugs within refract_radius!
	var ref_r: float = float(cfg.get("refract_radius", 70.0)) + get_apex_mod_float("refract_radius_add", 0.0)
	var ref_ratio: float = float(cfg.get("refract_ratio", 0.35)) + get_apex_mod_float("refract_ratio_add", 0.0)
	if ref_r > 0.0 and ref_ratio > 0.0 and not hit_list.is_empty():
		var origin_e: EnemyUnit = hit_list[0]
		var origin_p: Vector2 = origin_e.position if is_instance_valid(origin_e) else (position + beam_dir * farthest_proj)
		var ref_r2: float = ref_r * ref_r
		for cand in map_ref.get_active_enemies():
			if cand == origin_e or not is_instance_valid(cand) or not cand.is_alive():
				continue
			if origin_p.distance_squared_to(cand.position) <= ref_r2:
				var arc: ProjectileEffect = map_ref.spawn_projectile()
				arc.setup_tracer(origin_p, cand.position, Color(0.55, 0.96, 1.0), 2.0, 0.12, "gauss")
				cand.take_damage(dmg * ref_ratio, "Laser", self)
				break
	var tracer: ProjectileEffect = map_ref.spawn_projectile()
	tracer.setup_tracer(position + beam_dir * 16.0, position + beam_dir * farthest_proj, accent_col, 4.2, 0.14, "laser")
	return true


func _tick_ray_of_doom(beam_dir: Vector2, beam_len: float) -> void:
	if map_ref == null:
		return
	var can_see_cloak: bool = can_detect_cloaked()
	var dps: float = get_effective_damage() * get_effective_fire_rate() * 1.38
	var tick_dmg: float = dps * 0.10
	var half_w: float = 24.0
	for e in map_ref.get_active_enemies():
		if not is_instance_valid(e) or not e.is_alive():
			continue
		if e.is_effectively_cloaked() and not can_see_cloak:
			continue
		var rel: Vector2 = e.position - position
		var proj: float = rel.dot(beam_dir)
		if proj < 0.0 or proj > beam_len:
			continue
		if absf(rel.cross(beam_dir)) <= half_w + e.get_visual_radius() * 0.65:
			e.take_damage(tick_dmg, "Laser", self)
			if e.is_alive():
				e.suppress_regen(1.5)


func _fire_radial_time_wave() -> void:
	muzzle_flash_timer = 0.18
	_recoil_spring = 0.65
	_recoil_vel = 2.0
	_shot_counter += 1
	if not _anim_cfg.is_empty():
		var shot_period: float = 1.0 / maxf(0.18, get_effective_fire_rate())
		var max_dur: float = float(_anim_cfg.get("fire_anim_max_dur", 0.34))
		_fire_anim_duration = clampf(shot_period * 0.50, 0.14, max_dur)
		_fire_anim_timer = _fire_anim_duration
	queue_redraw()
	_play_combat_sfx("bubble", 130)
	if map_ref == null:
		return
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var accent_col: Color = cfg.get("bubble_color", Visuals.get_accent_color(tower_type))
	var ab_w: Dictionary = get_ability_mods()
	var slow_pct: float = minf(Balance.MAX_TOWER_SLOW_PCT, float(cfg.get("slow_pct", 0.25)) + get_apex_mod_float("bubble_slow_add", 0.0) + float(ab_w.get("slow_add", 0.0)))
	var slow_dur: float = float(cfg.get("slow_duration", 2.8)) + get_apex_mod_float("bubble_duration_add", 0.0) + float(ab_w.get("slow_dur_add", 0.0))
	var decay_flat: float = get_decay_flat_damage()
	var decay_ticks: int = int(cfg.get("decay_ticks", 3))
	var anti_regen: bool = has_apex_mod("bubble_anti_regen") or bool(cfg.get("bubble_anti_regen_base", false)) or bool(ab_w.get("anti_regen", false))
	var pull_px: float = 0.0
	var wave_dur: float = float(cfg.get("wave_duration", 0.65))
	var wave_rad: float = get_effective_range() * get_apex_mod_float("bubble_radius_mult", 1.0)
	var wave: ProjectileEffect = map_ref.spawn_projectile()
	wave.setup_time_wave_sphere(
		position,
		wave_dur,
		wave_rad,
		slow_pct,
		slow_dur,
		decay_flat,
		decay_ticks,
		map_ref,
		accent_col,
		anti_regen,
		pull_px,
		self
	)
	var jam_dur: float = float(cfg.get("jam_duration", 4.0)) if bool(cfg.get("jams_enemy_abilities", false)) else 0.0
	wave.configure_time_wave_extras(
		float(ab_w.get("stun_duration", 0.0)),
		int(ab_w.get("armor_shred_stacks", 0)),
		float(ab_w.get("paint_mark_pct", 0.0)),
		jam_dur
	)


func _fire_at(target: EnemyUnit, origin_override: Vector2 = Vector2(-9999.0, -9999.0)) -> void:
	var has_origin_override: bool = origin_override.x > -9000.0
	if not has_origin_override:
		aim_angle = (target.position - position).angle()
		_idle_home_angle = aim_angle
		muzzle_flash_timer = 0.14
		_recoil_spring = 1.0
		_recoil_vel = 2.8
	_shot_counter += 1
	_last_shot_top = (_shot_counter % 2 == 1)
	if float(Balance.TOWERS[tower_type].get("spin_up_max_bonus", 0.0)) > 0.0:
		spin_up_charge = minf(1.0, spin_up_charge + 0.16)
	if not _anim_cfg.is_empty():
		# Sync animated Fire -> Recoil/Eject window cleanly to effective fire rate
		var shot_period: float = 1.0 / maxf(0.18, get_effective_fire_rate())
		var max_dur: float = float(_anim_cfg.get("fire_anim_max_dur", 0.34))
		_fire_anim_duration = clampf(shot_period * 0.56, 0.14, max_dur)
		_fire_anim_timer = _fire_anim_duration
	# Spawn tactile procedural shell casing/smoke ONLY on non-animated single-layer sprites
	# (animated sprite sheets already draw crisp painted shell eject & muzzle flashes!)
	if _anim_cfg.is_empty() and _shell_casings.size() < 8 and (tower_type.contains("blaster") or tower_type.contains("annihilator") or tower_type.contains("mortar")):
		var fwd_e: Vector2 = Vector2.RIGHT.rotated(aim_angle)
		var side_e: Vector2 = Vector2(-fwd_e.y, fwd_e.x) * (1.0 if (_shot_counter % 2 == 0) else -1.0)
		var is_smoke: bool = tower_type.contains("mortar")
		_shell_casings.append({
			"pos": fwd_e * (12.0 if is_smoke else 2.0) + side_e * (2.0 if is_smoke else 6.0),
			"vel": (fwd_e * 28.0 + side_e * 12.0) if is_smoke else (side_e * 48.0 - fwd_e * 14.0),
			"rot": aim_angle,
			"spin": 2.0 if is_smoke else 14.0,
			"t": 0.42 if is_smoke else 0.36,
			"max_t": 0.42 if is_smoke else 0.36,
			"smoke": is_smoke,
		})
	queue_redraw()

	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var dmg: float = get_effective_damage() * (1.0 + GameState.get_overclock_crit_bonus())
	var dmg_lvl: int = clampi(int(levels["damage"]), 0, Balance.TOWER_DAMAGE_TOTAL_BONUSES.size() - 1)
	var dmg_scale: float = (1.0 + Balance.TOWER_DAMAGE_TOTAL_BONUSES[dmg_lvl]) * GameState.get_tower_damage_research_multiplier() * get_apex_mod_float("dmg_mult", 1.0) * (1.0 + aura_dmg_bonus)
	var dtype: String = get_damage_type()
	var accent_col: Color = Visuals.get_accent_color(tower_type)

	# Adaptive prism damage type for smart_matrix combos (e.g. blaster+laser)
	if bool(cfg.get("smart_matrix", false)):
		var best_type: String = dtype
		var best_mult: float = Balance.get_damage_multiplier(dtype, target.armour_tags)
		for cand in ["Piercing", "Laser", "Normal"]:
			var cm: float = Balance.get_damage_multiplier(cand, target.armour_tags)
			if cm > best_mult:
				best_mult = cm
				best_type = cand
		dtype = best_type

	var ab: Dictionary = get_ability_mods()

	# Ramp bonus on locked target (laser Focused Lens..Core-Drill Meltdown & laser+laser) — Haste doubles ramp speed!
	if bool(cfg.get("ramps_damage", false)) or bool(ab.get("ramps_damage", false)):
		var max_r: int = maxi(int(cfg.get("ramp_max_stacks", 0)), int(ab.get("ramp_max_stacks", 4))) + get_apex_mod_int("ramp_max_add", 0)
		var per_r: float = maxf(float(cfg.get("ramp_per_stack", 0.0)), float(ab.get("ramp_per_stack", 0.06)))
		var step_r: int = 2 if GameState.is_haste_active else 1
		if _ramp_target_id == target.enemy_id:
			_ramp_stacks = mini(max_r, _ramp_stacks + step_r)
		else:
			_ramp_target_id = target.enemy_id
			_ramp_stacks = 0
		dmg *= (1.0 + float(_ramp_stacks) * per_r)
	else:
		_ramp_stacks = 0

	# First-shot opener bonus (Laser Target Lock, Railgun First-Strike, MAC Reinforced Crates, annihilator+annihilator)
	var opener_bonus: float = maxf(float(cfg.get("opener_bonus_pct", 0.0)), float(ab.get("opener_bonus_pct", 0.0))) + get_apex_mod_float("opener_bonus_add", 0.0)
	var triggered_opener: bool = false
	if opener_bonus > 0.0 and not _opened_enemy_ids.has(target.enemy_id):
		if _opened_enemy_ids.size() > 128:
			_opened_enemy_ids.clear()
		_opened_enemy_ids[target.enemy_id] = true
		dmg *= (1.0 + opener_bonus)
		triggered_opener = true

	# Every-Nth-shot armor crack burst (Blaster Depleted Core, MAC Double-Stamp, native combos, or Relay Synchronized Volley!)
	var cfg_crack: int = int(cfg.get("armor_crack_every", 0))
	var ab_crack: int = int(ab.get("armor_crack_every", 0))
	var crack_every: int = cfg_crack if (cfg_crack > 0 and (ab_crack <= 0 or cfg_crack <= ab_crack)) else ab_crack
	var is_crack_shot: bool = false
	if crack_every > 0 and (_shot_counter % crack_every == 0):
		is_crack_shot = true
		var crack_mult: float = maxf(float(cfg.get("armor_crack_mult", 1.25)), float(ab.get("armor_crack_mult", 1.25))) + get_apex_mod_float("armor_crack_mult_add", 0.0)
		dmg *= crack_mult
	elif aura_armor_crack and (_shot_counter % 5 == 0):
		is_crack_shot = true
		dmg *= 1.20

	# Precision Camo Optics perk: Range Lv2+ grants +25%..+40% bonus damage vs Cloaked enemies!
	var rng_lvl: int = int(levels.get("range", 0))
	if rng_lvl >= 2 and target.is_cloaked_type:
		dmg *= (1.25 + 0.05 * float(rng_lvl - 2))

	var sec_dmg: float = float(cfg.get("secondary_damage", 0.0)) * dmg_scale
	var sec_type: String = String(cfg.get("secondary_damage_type", "Laser" if tower_type.contains("laser") else "Time"))
	var slow_pct: float = minf(Balance.MAX_TOWER_SLOW_PCT, float(cfg.get("slow_pct", 0.0)) + get_apex_mod_float("bubble_slow_add", 0.0) + (float(ab.get("slow_add", 0.0)) if float(cfg.get("slow_pct", 0.0)) > 0.0 else 0.0))
	var slow_dur: float = float(cfg.get("slow_duration", 3.5)) + float(ab.get("slow_dur_add", 0.0))
	var decay_flat: float = get_decay_flat_damage()
	var decay_ticks: int = int(cfg.get("decay_ticks", 2))
	var creates_bubble: bool = spawner_creates_bubble()
	var apex_stun: float = maxf(get_apex_mod_float("stun_duration", 0.0), float(ab.get("stun_duration", 0.0)))
	var apex_slag_nova: float = maxf(get_apex_mod_float("slag_nova_dmg", 0.0), float(ab.get("slag_nova_dmg", 0.0)))
	var apex_anti_regen: bool = has_apex_mod("bubble_anti_regen") or bool(cfg.get("bubble_anti_regen_base", false)) or bool(ab.get("anti_regen", false))
	var apex_reveals: bool = has_apex_mod("reveals_cloaked") or bool(cfg.get("reveals_cloaked_on_hit", false)) or bool(ab.get("reveals_cloaked", false))
	var apex_vortex_pull: float = 0.0
	var flare_mark_pct: float = maxf(float(cfg.get("flare_splash_mark_pct", 0.0)), float(ab.get("flare_mark_pct", 0.0))) + get_apex_mod_float("flare_splash_mark_add", 0.0)
	var flare_mark_dur: float = float(cfg.get("flare_mark_dur", 4.5))
	var target_mark_pct: float = float(cfg.get("target_mark_pct", 0.0))
	if target_mark_pct > 0.0:
		target_mark_pct = minf(0.45, target_mark_pct + float(ab.get("flare_mark_pct", 0.0)) + get_apex_mod_float("flare_splash_mark_add", 0.0))
	var target_mark_dur: float = float(cfg.get("target_mark_dur", 5.5))
	var slag_pool_cfg: Dictionary = {}
	if bool(cfg.get("spawns_slag_pool", false)):
		slag_pool_cfg = {
			"radius": float(cfg.get("slag_radius", 58.0)) * (1.0 + aura_splash_bonus * 0.5),
			"dps": maxf(8.0, (dmg + sec_dmg) * float(cfg.get("slag_dps_ratio", 0.42))),
			"duration": float(cfg.get("slag_duration", 4.5)),
		}
	var boss_mark_pct: float = maxf(float(cfg.get("boss_mark_pct", 0.0)), float(ab.get("boss_mark_pct", 0.0))) + get_apex_mod_float("boss_mark_add", 0.0)
	var boss_mark_dur: float = float(cfg.get("boss_mark_dur", 5.5))
	var paint_mark_pct: float = maxf(get_apex_mod_float("paint_mark_pct", 0.0), float(ab.get("paint_mark_pct", 0.0)))
	var paint_mark_dur: float = get_apex_mod_float("paint_mark_dur", 4.5)
	var orbital_every: int = get_apex_mod_int("orbital_strike_every", 0)
	var orbital_dmg: float = get_apex_mod_float("orbital_strike_dmg", 0.0) * GameState.get_tower_damage_research_multiplier() * (1.0 + aura_dmg_bonus)
	if orbital_every <= 0 and int(ab.get("orbital_every", 0)) > 0:
		orbital_every = int(ab.get("orbital_every", 0))
		orbital_dmg = dmg * float(ab.get("orbital_dmg_mult", 1.60))
	var shred_bonus: int = get_apex_mod_int("bonus_shred_stacks", 0)
	var ab_shred: int = int(ab.get("armor_shred_stacks", 0))
	var shred_pct: float = float(cfg.get("armor_shred_pct", 0.0))
	var shred_max: int = maxi(int(cfg.get("armor_shred_max_stacks", 3)) + shred_bonus, ab_shred)
	if shred_pct <= 0.0 and (shred_bonus > 0 or ab_shred > 0):
		shred_pct = 0.10
		shred_max = maxi(shred_bonus, ab_shred)

	var bubble_cfg: Dictionary = {}
	var has_split_bubble_decay: bool = cfg.has("bubble_decay_flat_by_level")
	if creates_bubble:
		bubble_cfg = {
			"duration": float(cfg.get("bubble_duration", 3.5)) + get_apex_mod_float("bubble_duration_add", 0.0),
			"radius": get_effective_bubble_radius(),
			"slow_pct": slow_pct if slow_pct > 0.0 else 0.30,
			"decay_flat": get_bubble_decay_flat_damage(),
			"decay_ticks": decay_ticks,
			"burn_dps": float(cfg.get("bubble_burn_dps", 0.0)) * dmg_scale * get_apex_mod_float("bubble_burn_mult", 1.0),
			"burn_type": String(cfg.get("bubble_burn_type", "Laser" if tower_type.contains("laser") else "Time")),
			"color": accent_col,
			"slow_linger": float(cfg.get("bubble_slow_linger", 0.45)),
			"pull_px_per_sec": apex_vortex_pull,
			"anti_regen": apex_anti_regen,
		}

	var shot_origin: Vector2 = origin_override if has_origin_override else position
	if not has_origin_override and bool(_anim_cfg.get("is_twin_barrel", false)):
		var fwd_s: Vector2 = Vector2.RIGHT.rotated(aim_angle)
		var side_s: Vector2 = Vector2(-fwd_s.y, fwd_s.x) * (-1.0 if _last_shot_top else 1.0)
		shot_origin = position + fwd_s * 16.0 + side_s * 6.5

	var ab_splash_m: float = maxf(1.0, float(ab.get("splash_mult", 1.0)))
	var splash_r: float = float(cfg.get("splash_radius", 0.0)) * get_apex_mod_float("splash_mult", 1.0) * ab_splash_m * (1.0 + aura_splash_bonus)
	if splash_r > 0.0:
		# Mortar & mortar-hybrid shell delivery
		_play_combat_sfx("blaster", 90, 0.12, -1.5)
		if map_ref != null:
			var shell: ProjectileEffect = map_ref.spawn_projectile()
			shell.setup_mortar_shell(
				shot_origin,
				target.position,
				float(cfg.get("projectile_flight_time", 0.48)),
				dmg,
				splash_r,
				float(cfg.get("splash_edge_ratio", 0.5)),
				map_ref,
				dtype
			)
			shell.configure_mortar_extras(
				accent_col,
				sec_dmg,
				sec_type,
				int(cfg.get("mirv_subshells", 0)) + get_apex_mod_int("bonus_mirv_subshells", 0) + int(ab.get("bonus_mirv", 0)),
				slow_pct if not creates_bubble else 0.0,
				slow_dur,
				decay_flat,
				bubble_cfg,
				bool(cfg.get("direct_primary_only", false)),
				float(cfg.get("mirv_damage_ratio", 0.36)),
				self
			)
			shell.configure_apex_mortar_extras(
				apex_stun,
				apex_slag_nova,
				shred_max if shred_pct > 0.0 else 0,
				apex_reveals,
				apex_anti_regen,
				flare_mark_pct if target_mark_pct <= 0.0 else 0.0,
				flare_mark_dur,
				target_mark_pct,
				target_mark_dur,
				slag_pool_cfg
			)
			# mortar+relay T5 Orbital Designator: every 4th shot calls down an instant orbital beam strike!
			if orbital_every > 0 and orbital_dmg > 0.0 and (_shot_counter % orbital_every == 0):
				var strike_pos: Vector2 = target.position
				map_ref.spawn_citadel_beam(strike_pos + Vector2(0.0, -240.0), strike_pos, Color(1.0, 0.78, 0.30), 6.2)
				map_ref.spawn_apex_shockwave(strike_pos, Color(1.0, 0.72, 0.28), 78.0, 0.45)
				var orb_r2: float = 78.0 * 78.0
				for o_e in map_ref.get_active_enemies():
					if is_instance_valid(o_e) and o_e.is_alive() and o_e.position.distance_squared_to(strike_pos) <= orb_r2:
						o_e.take_damage(orbital_dmg, "Normal", self, true)
						if flare_mark_pct > 0.0 and o_e.is_alive():
							o_e.apply_splash_mark(flare_mark_pct, flare_mark_dur)
		return

	# Direct beam / rail / tracer / bubble-projector fire
	if creates_bubble:
		_play_combat_sfx("bubble", 130)
	elif tower_type.contains("railgun") or tower_type.contains("annihilator"):
		_play_combat_sfx("railgun", 110)
	elif tower_type.contains("laser"):
		_play_combat_sfx("laser", 95)
	else:
		_play_combat_sfx("blaster", 85)

	var pierce_cnt: int = maxi(1, int(cfg.get("pierce_count", 1)) + get_apex_mod_int("bonus_pierce", 0) + int(ab.get("bonus_pierce", 0)))
	var hit_targets: Array[EnemyUnit] = [target]
	var beam_end: Vector2 = target.position

	if pierce_cnt > 1 and map_ref != null:
		var seg: Vector2 = target.position - position
		var seg_len: float = maxf(1.0, seg.length())
		var dir: Vector2 = seg / seg_len
		var full_map_rail: bool = bool(cfg.get("full_map_rail_pierce", false))
		var max_ray_len: float = 1200.0 if full_map_rail else get_effective_range()
		if full_map_rail:
			beam_end = position + dir * 1080.0
		var candidates: Array = []
		for cand in map_ref.get_active_enemies():
			if cand == target or not is_instance_valid(cand) or not cand.is_alive():
				continue
			var rel: Vector2 = cand.position - position
			var proj: float = rel.dot(dir)
			if proj <= 0.0 or proj > max_ray_len:
				continue
			var perp_dist: float = absf(rel.x * (-dir.y) + rel.y * dir.x)
			if perp_dist <= 26.0:
				candidates.append({"enemy": cand, "proj": proj})
		candidates.sort_custom(func(a, b): return float(a["proj"]) < float(b["proj"]))
		for c_entry in candidates:
			if hit_targets.size() >= pierce_cnt:
				break
			var extra_e: EnemyUnit = c_entry["enemy"]
			hit_targets.append(extra_e)
			if float(c_entry["proj"]) > (beam_end - position).length():
				beam_end = extra_e.position

	if map_ref != null:
		var tracer: ProjectileEffect = map_ref.spawn_projectile()
		var beam_width: float = 2.5
		var beam_dur: float = 0.09
		if tower_type == "slow" or creates_bubble:
			beam_width = 3.2
			beam_dur = 0.14
		elif tower_type.contains("railgun") or tower_type.contains("annihilator"):
			beam_width = 4.4
			beam_dur = 0.20
		elif bool(cfg.get("ramps_damage", false)):
			beam_width = 2.6 + float(_ramp_stacks) * 0.25
		if apex_tier >= 1:
			beam_width += 0.9 * float(apex_tier)
		if is_crack_shot:
			beam_width += 1.4
		var t_col: Color = Color(0.45, 0.9, 1.0) if tower_type == "blaster" else (
			Color(1.0, 0.35, 0.85) if tower_type == "laser" else (
			Color(0.35, 0.92, 1.0) if tower_type == "slow" else (
			Color(0.88, 0.55, 1.0) if tower_type == "railgun" else (
			Color(1.0, 0.78, 0.26) if tower_type == "annihilator" else accent_col))))
		if is_crack_shot:
			t_col = Color(1.0, 0.92, 0.42)
		elif apex_tier >= 2:
			t_col = t_col.lerp(Color(0.62, 0.98, 1.0), 0.35)
		var t_style: String = "bolt"
		if tower_type.contains("railgun"):
			t_style = "railgun"
		elif tower_type.contains("annihilator"):
			t_style = "gauss"
		elif tower_type.contains("laser") or bool(cfg.get("ramps_damage", false)):
			t_style = "laser"
		elif tower_type == "slow" or creates_bubble:
			t_style = "chrono"
		tracer.setup_tracer(shot_origin, beam_end, t_col, beam_width, beam_dur, t_style)

		if creates_bubble:
			var bubble: ProjectileEffect = map_ref.spawn_projectile()
			bubble.setup_chrono_bubble(
				target.position,
				float(bubble_cfg["duration"]),
				float(bubble_cfg["radius"]),
				float(bubble_cfg["slow_pct"]),
				float(bubble_cfg["decay_flat"]),
				int(bubble_cfg["decay_ticks"]),
				map_ref,
				float(bubble_cfg["burn_dps"]),
				String(bubble_cfg["burn_type"]),
				accent_col,
				float(bubble_cfg["slow_linger"]),
				self
			)
			bubble.configure_apex_bubble_extras(apex_vortex_pull, apex_anti_regen)

	for i in range(hit_targets.size()):
		var h_target: EnemyUnit = hit_targets[i]
		if not is_instance_valid(h_target) or not h_target.is_alive():
			continue
		var t_pos_snap: Vector2 = h_target.position
		var falloff_mult: float = 1.0 if i == 0 else 0.78
		if apex_slag_nova > 0.0:
			h_target.mark_slag_nova(apex_slag_nova, self)
		var dealt_total: float = 0.0
		if dmg > 0.0:
			dealt_total += h_target.take_damage(dmg * falloff_mult, dtype, self)
		if sec_dmg > 0.0 and is_instance_valid(h_target) and h_target.is_alive():
			dealt_total += h_target.take_damage(sec_dmg * falloff_mult, sec_type, self)
		if map_ref != null and GameState.show_damage_numbers and (is_crack_shot or triggered_opener or dealt_total >= 120.0):
			var pop_col := Color(1.0, 0.90, 0.36) if (is_crack_shot or triggered_opener) else Color(0.96, 0.72, 1.0)
			map_ref.spawn_damage_popup(t_pos_snap, int(round(dealt_total)), pop_col, is_crack_shot or triggered_opener)
		if is_instance_valid(h_target) and h_target.is_alive():
			if shred_pct > 0.0:
				h_target.apply_armor_shred(shred_max, 3.8)
			if slow_pct > 0.0 and (not creates_bubble or has_split_bubble_decay):
				h_target.apply_time_hit(slow_pct, slow_dur, decay_flat, decay_ticks, self)
			if apex_stun > 0.0:
				h_target.apply_stun(apex_stun)
			if apex_reveals:
				h_target.reveal_cloak(4.5)
			if apex_anti_regen:
				h_target.suppress_regen(2.8)
			if paint_mark_pct > 0.0:
				h_target.apply_damage_mark(paint_mark_pct, paint_mark_dur)
			if boss_mark_pct > 0.0 and (h_target.enemy_type == "juggernaut" or h_target.enemy_type == "colossus" or h_target.enemy_type == "carrier" or h_target.enemy_type == "scrap_barge_queen" or h_target.enemy_type == "rewind_beetle" or h_target.enemy_type == "thermos_hauler" or h_target.enemy_type == "megala_moth"):
				h_target.apply_damage_mark(boss_mark_pct, boss_mark_dur)

	# Secondary Prism Chain Refraction & Named Ability Ricochet (Blaster Rapid Loader, Laser Split Prism, Railgun Chain, MAC Hyper-Mail!)
	var base_refract_r: float = float(cfg.get("refract_radius", 0.0))
	var base_refract_ratio: float = float(cfg.get("refract_ratio", 0.0))
	var bonus_refract_cnt: int = get_apex_mod_int("bonus_refract_targets", 0)
	var ab_rico_every: int = int(ab.get("ricochet_every", 0))
	var ab_rico_cnt: int = int(ab.get("ricochet_bounces", 0)) if (ab_rico_every > 0 and (_shot_counter % ab_rico_every == 0)) else 0
	var total_refract_cnt: int = maxi((1 if (base_refract_r > 0.0 and base_refract_ratio > 0.0) else 0) + bonus_refract_cnt, ab_rico_cnt)
	var eff_refract_r: float = maxf(base_refract_r + get_apex_mod_float("refract_radius_add", 0.0), 110.0 if ab_rico_cnt > 0 else 0.0)
	var eff_refract_ratio: float = maxf(base_refract_ratio + get_apex_mod_float("refract_ratio_add", 0.0), 0.65 if ab_rico_cnt > 0 else 0.0)
	if total_refract_cnt > 0 and eff_refract_r > 0.0 and eff_refract_ratio > 0.0 and map_ref != null:
		var origin_p: Vector2 = beam_end
		var ref_r2: float = eff_refract_r * eff_refract_r
		var chain_cands: Array = []
		for cand in map_ref.get_active_enemies():
			if cand == target or hit_targets.has(cand) or not is_instance_valid(cand) or not cand.is_alive():
				continue
			var cd2: float = origin_p.distance_squared_to(cand.position)
			if cd2 <= ref_r2:
				chain_cands.append({"enemy": cand, "d": cd2})
		chain_cands.sort_custom(func(a, b): return float(a["d"]) < float(b["d"]))
		var chained_n: int = mini(total_refract_cnt, chain_cands.size())
		for ci in range(chained_n):
			var chain_e: EnemyUnit = chain_cands[ci]["enemy"]
			if not is_instance_valid(chain_e) or not chain_e.is_alive():
				continue
			if apex_slag_nova > 0.0:
				chain_e.mark_slag_nova(apex_slag_nova, self)
			var arc: ProjectileEffect = map_ref.spawn_projectile()
			arc.setup_tracer(origin_p, chain_e.position, Color(0.55, 0.96, 1.0), 2.1 if apex_tier >= 1 else 1.9, 0.12, "gauss")
			chain_e.take_damage(dmg * eff_refract_ratio, "Laser", self)

	# Base & Apex Kinetic / Smart-Matrix Ricochet Rounds (Carbine native 2-5x, Vulcan, Shredder, Zero-Vector)
	var rico_cnt: int = int(cfg.get("ricochet_count", 0)) + get_apex_mod_int("ricochet_count", 0)
	var rico_ratio: float = maxf(float(cfg.get("ricochet_ratio", 0.0)), get_apex_mod_float("ricochet_ratio", 0.0))
	if rico_cnt > 0 and rico_ratio > 0.0 and map_ref != null:
		var r_origin: Vector2 = beam_end
		var rico_r2: float = 105.0 * 105.0
		var r_cands: Array = []
		for cand in map_ref.get_active_enemies():
			if cand == target or hit_targets.has(cand) or not is_instance_valid(cand) or not cand.is_alive():
				continue
			var rd2: float = r_origin.distance_squared_to(cand.position)
			if rd2 <= rico_r2:
				r_cands.append({"enemy": cand, "d": rd2})
		r_cands.sort_custom(func(a, b): return float(a["d"]) < float(b["d"]))
		var bounced: int = mini(rico_cnt, r_cands.size())
		for ri in range(bounced):
			var re: EnemyUnit = r_cands[ri]["enemy"]
			if not is_instance_valid(re) or not re.is_alive():
				continue
			var r_dtype: String = dtype
			if bool(cfg.get("smart_matrix", false)):
				var best_m: float = Balance.get_damage_multiplier(r_dtype, re.armour_tags)
				for cand_dt in ["Piercing", "Laser", "Normal"]:
					var cm: float = Balance.get_damage_multiplier(cand_dt, re.armour_tags)
					if cm > best_m:
						best_m = cm
						r_dtype = cand_dt
			var r_tracer: ProjectileEffect = map_ref.spawn_projectile()
			r_tracer.setup_tracer(r_origin, re.position, Color(1.0, 0.88, 0.42), 2.0, 0.10, "bolt")
			re.take_damage(dmg * rico_ratio, r_dtype, self)
			if shred_pct > 0.0 and is_instance_valid(re) and re.is_alive():
				re.apply_armor_shred(shred_max, 3.2)


func _make_octagon(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(8):
		var a: float = float(i) * PI * 0.25 + PI * 0.125
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


func _rot_pt(pt: Vector2, ang: float) -> Vector2:
	return pt.rotated(ang)


func _draw_rot_poly(pts: Array, ang: float, col: Color) -> void:
	var p := PackedVector2Array()
	for v in pts:
		p.append((v as Vector2).rotated(ang))
	draw_colored_polygon(p, col)


func _draw() -> void:
	if _turret_sprite != null and _turret_sprite.visible and map_ref != null and map_ref.has_method("uses_batched_unit_overlays") and map_ref.uses_batched_unit_overlays():
		return
	var font: Font = ThemeDB.fallback_font
	var eff_range: float = get_effective_range()
	var min_r: float = get_min_range()
	var is_relay: bool = is_relay_tower()
	var aura_rad: float = get_effective_aura_radius() if is_relay else 0.0

	# Subtle ambient Relay aura perimeter when built (so players can read network coverage effortlessly)
	if is_relay and is_built and current_job == null and not is_selected:
		var r_col := Color(1.0, 0.86, 0.36, 0.24) if tower_type == "relay+relay" else Color(0.32, 0.96, 0.88, 0.20)
		draw_arc(Vector2.ZERO, aura_rad, 0.0, TAU, 28, r_col, 1.3)

	# Range ring + animated radar sweep when selected
	if is_selected:
		var sel_fill := Color(0.32, 0.96, 0.88, 0.09) if is_pure_support_tower() else Color(0.30, 0.72, 1.0, 0.07)
		var sel_edge := Color(1.0, 0.88, 0.38, 0.85) if tower_type == "relay+relay" else (Color(0.35, 0.98, 0.88, 0.82) if is_pure_support_tower() else Color(0.45, 0.86, 1.0, 0.75))
		draw_circle(Vector2.ZERO, eff_range, sel_fill)
		draw_arc(Vector2.ZERO, eff_range, 0.0, TAU, 36, sel_edge, 1.8)
		draw_arc(Vector2.ZERO, maxf(18.0, eff_range - 4.0), 0.0, TAU, 28, Color(sel_edge.r, sel_edge.g, sel_edge.b, 0.22), 1.0)
		var sweep_a: float = fmod(anim_time * 1.6, TAU)
		draw_line(Vector2.ZERO, Vector2(cos(sweep_a), sin(sweep_a)) * eff_range, Color(sel_edge.r, sel_edge.g, sel_edge.b, 0.22), 1.5)
		# Dual ring for hybrid Relays whose aura radius differs from weapon range (e.g. railgun+relay!)
		if is_relay and absf(aura_rad - eff_range) > 6.0:
			draw_circle(Vector2.ZERO, aura_rad, Color(0.35, 0.98, 0.88, 0.06))
			draw_arc(Vector2.ZERO, aura_rad, 0.0, TAU, 32, Color(1.0, 0.88, 0.38, 0.78), 1.8)
		if min_r > 0.0:
			draw_circle(Vector2.ZERO, min_r, Color(1.0, 0.30, 0.30, 0.08))
			draw_arc(Vector2.ZERO, min_r, 0.0, TAU, 22, Color(1.0, 0.45, 0.45, 0.75), 1.5)

	var half: float = 16.0
	var rect := Rect2(Vector2(-half, -half), Vector2(half * 2.0, half * 2.0))
	var using_sprite_node: bool = (_turret_sprite != null and _turret_sprite.visible)

	# Drop shadow beneath tower pedestal
	if not using_sprite_node:
		draw_circle(Vector2(1.5, 2.5), 17.5, Color(0.0, 0.0, 0.0, 0.42))

	if current_job != null:
		# Holographic blueprint chassis + hazard construction frame
		var base_oct := _make_octagon(15.5)
		draw_colored_polygon(base_oct, Color(0.14, 0.20, 0.28, 0.92))
		if not using_sprite_node:
			var bp_tex: Texture2D = SpriteLibrary.get_tower_texture(tower_type)
			if bp_tex != null:
				var bp_meta: Dictionary = SpriteLibrary.get_tower_meta(tower_type)
				var bp_size: Vector2 = SpriteLibrary.compute_tower_draw_size(bp_tex, bp_meta, 34.0, 56.0)
				var bp_piv := Vector2(float(bp_meta.get("pivot_x", 0.5)), float(bp_meta.get("pivot_y", 0.5)))
				SpriteLibrary.draw_sprite_oriented(self, bp_tex, Vector2.ZERO, aim_angle, bp_size, bp_piv, Color(0.45, 0.90, 1.0, 0.42))
		var pulse_a: float = 0.55 + 0.35 * sin(anim_time * 8.0)
		draw_circle(Vector2.ZERO, 9.5, Color(0.28, 0.75, 0.95, 0.25 * pulse_a))
		draw_rect(rect, Color(0.95, 0.82, 0.32, 0.85), false, 2.0)
		draw_line(Vector2(-half, -half), Vector2(half, half), Color(0.95, 0.82, 0.32, 0.55), 1.5)
		draw_line(Vector2(half, -half), Vector2(-half, half), Color(0.95, 0.82, 0.32, 0.55), 1.5)

		var prog: float = current_job.get_progress()
		var ring_col := Color(0.35, 1.0, 0.92) if GameState.is_haste_active else Color(0.38, 0.96, 0.65)
		draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 32, Color(0.12, 0.18, 0.24, 0.85), 4.0)
		if GameState.is_haste_active:
			draw_arc(Vector2.ZERO, 24.5, 0.0, TAU, 28, Color(0.35, 1.0, 0.92, 0.48), 2.0)
		draw_arc(Vector2.ZERO, 21.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 36, ring_col, 3.2)
		var sec_text: String = "%.1fs" % current_job.remaining_time
		draw_rect(Rect2(Vector2(-16, 17), Vector2(32, 13)), Color(0.06, 0.09, 0.14, 0.88))
		draw_string(font, Vector2(-13, 27), sec_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.92, 0.45))
		return

	# Haste active overclock aura
	if GameState.is_haste_active:
		var h_pulse: float = 0.5 + 0.35 * sin(anim_time * 10.0)
		draw_arc(Vector2.ZERO, 20.5, 0.0, TAU, 28, Color(0.35, 1.0, 0.82, h_pulse), 2.2)

	# Armored octagonal pedestal base (drawn procedurally only when no custom sprite; sprites include their own pedestal!)
	var accent_col: Color = Visuals.get_accent_color(tower_type)
	var has_sprite: bool = (SpriteLibrary.get_tower_texture(tower_type) != null)

	if is_combine_highlighted:
		var ch_pulse: float = 0.55 + 0.35 * sin(anim_time * 9.0)
		var hl_col := Color(0.32, 1.0, 0.64, ch_pulse) if (combine_badge_meets_ranks and combine_badge_affordable) else (
			Color(1.0, 0.44, 0.38, ch_pulse) if combine_badge_meets_ranks else Color(1.0, 0.78, 0.32, ch_pulse * 0.85)
		)
		draw_arc(Vector2.ZERO, 23.5, 0.0, TAU, 28, hl_col, 3.0)
		draw_circle(Vector2.ZERO, 21.0, Color(hl_col.r, hl_col.g, hl_col.b, 0.16 * ch_pulse))

	if not has_sprite:
		var outer_oct := _make_octagon(16.0)
		var inner_oct := _make_octagon(13.2)
		draw_colored_polygon(outer_oct, Color(0.11, 0.15, 0.22))
		draw_colored_polygon(inner_oct, Color(0.17, 0.22, 0.31))
		var rim_col: Color = Color(0.98, 0.90, 0.42) if (is_selected or is_combine_highlighted) else accent_col.darkened(0.15)
		for i in range(8):
			draw_line(outer_oct[i], outer_oct[(i + 1) % 8], rim_col, 2.2 if (is_selected or is_combine_highlighted) else 1.5)
		draw_circle(Vector2.ZERO, 10.5, Color(0.10, 0.13, 0.19))
		draw_arc(Vector2.ZERO, 10.5, 0.0, TAU, 24, accent_col.darkened(0.25), 1.2)
	elif is_selected:
		draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 28, Color(0.98, 0.90, 0.42, 0.92), 2.2)

	if Balance.is_combo_tower(tower_type):
		if apex_tier >= 2:
			# Tier-5 APEX OVERDRIVE: radiant prismatic counter-rotating star halo + 6 orbiting shards!
			var ap_pulse: float = 0.65 + 0.35 * sin(anim_time * 7.0)
			draw_circle(Vector2.ZERO, 22.0, Color(0.42, 0.95, 1.0, 0.12 * ap_pulse))
			draw_arc(Vector2.ZERO, 21.8, anim_time * 2.2, anim_time * 2.2 + PI * 1.4, 18, Color(0.45, 0.98, 1.0, 0.95), 2.4)
			draw_arc(Vector2.ZERO, 19.2, -anim_time * 2.8, -anim_time * 2.8 + PI * 1.4, 18, Color(1.0, 0.88, 0.32, 0.95), 2.2)
			for sh_i in range(6):
				var sha: float = anim_time * 2.4 + float(sh_i) * TAU / 6.0
				var sp: Vector2 = Vector2(cos(sha), sin(sha)) * 22.5
				draw_circle(sp, 2.3, Color(1.0, 0.92, 0.45) if sh_i % 2 == 0 else Color(0.48, 0.98, 1.0))
		elif apex_tier == 1:
			# Tier-4 Evolved: glowing golden orbital ring + 4 energy chevrons
			draw_arc(Vector2.ZERO, 19.6, anim_time * 1.6, anim_time * 1.6 + TAU, 16, Color(1.0, 0.86, 0.32, 0.86), 2.0)
			for sh_i in range(4):
				var sha: float = -anim_time * 2.0 + float(sh_i) * PI * 0.5
				draw_circle(Vector2(cos(sha), sin(sha)) * 20.5, 2.0, Color(1.0, 0.92, 0.45))
		else:
			draw_arc(Vector2.ZERO, 18.2, 0.0, TAU, 8, Color(1.0, 0.86, 0.36, 0.45), 1.2)

	var recoil: float = maxf(0.0, _recoil_spring) * 4.4
	var sq_x: float = clampf(1.0 - _recoil_spring * 0.14, 0.84, 1.10)
	var sq_y: float = clampf(1.0 + _recoil_spring * 0.13, 0.92, 1.16)
	var shot_period: float = 1.0 / maxf(0.05, get_effective_fire_rate())
	var ch_ratio: float = (1.0 - clampf(fire_cooldown / shot_period, 0.0, 1.0)) if (not is_pure_support_tower() and shot_period >= 1.2 and GameState.is_wave_active) else 0.0
	Visuals.draw_turret(self, tower_type, aim_angle, recoil, anim_time, muzzle_flash_timer, levels, ch_ratio, Vector2(sq_x, sq_y), using_sprite_node)

	# Draw ejected brass shell casings / mortar smoke puffs
	for c in _shell_casings:
		var ca: float = clampf(float(c["t"]) / maxf(0.01, float(c["max_t"])), 0.0, 1.0)
		var cp: Vector2 = c["pos"]
		if bool(c["smoke"]):
			draw_circle(cp, 3.0 + (1.0 - ca) * 5.0, Color(0.82, 0.86, 0.88, ca * 0.48))
		else:
			var cr: float = float(c["rot"])
			var d_v := Vector2(cos(cr), sin(cr)) * 2.6
			draw_line(cp - d_v, cp + d_v, Color(1.0, 0.86, 0.36, ca), 1.8)

	# Compact target mode pill at bottom of pedestal (or HUB badge on pure support Relays)
	var tgt_tag: String = "HUB" if is_pure_support_tower() else str(Balance.TARGETING_SHORT_TAGS.get(target_mode, "1ST"))
	draw_rect(Rect2(Vector2(-13, 8), Vector2(26, 11)), Color(0.05, 0.08, 0.13, 0.88))
	draw_rect(Rect2(Vector2(-13, 8), Vector2(26, 11)), accent_col.darkened(0.2), false, 1.0)
	draw_string(font, Vector2(-10, 17), tgt_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.38, 1.0, 0.90) if is_pure_support_tower() else Color(0.98, 0.95, 0.68))

	# Phase 5B: Icy frost ring while briefly paused by a rare Freezer-Moth
	if frost_pause_timer > 0.0:
		draw_circle(Vector2.ZERO, 20.5, Color(0.52, 0.90, 1.0, 0.28))
		draw_arc(Vector2.ZERO, 20.5, 0.0, TAU, 20, Color(0.72, 0.96, 1.0, 0.90), 2.2)
		for fi in range(6):
			var fa: float = float(fi) * TAU / 6.0 + anim_time * 0.4
			var fp: Vector2 = Vector2(cos(fa), sin(fa)) * 16.0
			draw_line(fp * 0.65, fp * 1.25, Color(0.82, 0.98, 1.0, 0.92), 1.8)

	# Command Relay linked-buff uplink pip on buffed combat towers!
	if aura_source_count > 0:
		var bp: float = 0.65 + 0.35 * sin(anim_time * 5.2)
		var b_col := Color(1.0, 0.88, 0.38, bp) if (aura_adaptive_mib or aura_discount_pct > 0.0) else Color(0.35, 1.0, 0.90, bp)
		draw_arc(Vector2.ZERO, 18.6, anim_time * 1.4, anim_time * 1.4 + PI * 0.65, 16, b_col, 1.8)
		draw_arc(Vector2.ZERO, 18.6, anim_time * 1.4 + PI, anim_time * 1.4 + PI * 1.65, 16, b_col, 1.8)
		var tri := PackedVector2Array([Vector2(-17.0, -4.0), Vector2(-13.5, -10.0), Vector2(-10.0, -4.0)])
		draw_colored_polygon(tri, b_col)

	# Individual color-coded upgrade pips (Damage=Red/Violet, Range=Cyan, FireRate=Gold) + total level / Apex badge
	var d_lvl: int = int(levels["damage"])
	var r_lvl: int = int(levels["range"])
	var s_lvl: int = int(levels["fire_rate"])
	var total_lvl: int = d_lvl + r_lvl + s_lvl
	if apex_tier >= 1:
		var badge_txt: String = "*T5" if apex_tier >= 2 else "T4"
		var badge_col := Color(0.45, 0.98, 1.0) if apex_tier >= 2 else Color(1.0, 0.88, 0.34)
		draw_rect(Rect2(Vector2(-18, -26), Vector2(26, 12)), Color(0.05, 0.08, 0.14, 0.94))
		draw_rect(Rect2(Vector2(-18, -26), Vector2(26, 12)), badge_col, false, 1.2)
		draw_string(font, Vector2(-16, -16), badge_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, badge_col)
	elif total_lvl > 0:
		draw_rect(Rect2(Vector2(-15, -24), Vector2(22, 11)), Color(0.06, 0.09, 0.14, 0.9))
		draw_string(font, Vector2(-13, -15), "+%d" % total_lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.90, 0.38))
	if total_lvl > 0:
		for i in range(d_lvl):
			draw_circle(Vector2(10.0, -13.0 + float(i) * 3.8), 1.6, Color(1.0, 0.45, 0.38))
		for i in range(r_lvl):
			draw_circle(Vector2(13.8, -13.0 + float(i) * 3.8), 1.6, Color(0.38, 0.92, 1.0))
		for i in range(s_lvl):
			draw_circle(Vector2(17.6, -13.0 + float(i) * 3.8), 1.6, Color(1.0, 0.88, 0.32))

	# Live Combine Partner Price Pill floating clearly above highlighted partner towers!
	if is_combine_highlighted and combine_badge_text != "":
		var pill_col := Color(0.32, 1.0, 0.64) if (combine_badge_meets_ranks and combine_badge_affordable) else (
			Color(1.0, 0.46, 0.40) if combine_badge_meets_ranks else Color(1.0, 0.80, 0.36)
		)
		var pill_bg := Color(0.04, 0.16, 0.11, 0.96) if (combine_badge_meets_ranks and combine_badge_affordable) else (
			Color(0.20, 0.05, 0.06, 0.96) if combine_badge_meets_ranks else Color(0.16, 0.11, 0.04, 0.94)
		)
		var bw: float = maxf(62.0, float(combine_badge_text.length()) * 7.2 + 14.0)
		var bx: float = -bw * 0.5
		var by: float = -45.0
		draw_rect(Rect2(Vector2(bx, by), Vector2(bw, 18.0)), pill_bg)
		draw_rect(Rect2(Vector2(bx, by), Vector2(bw, 18.0)), pill_col, false, 1.8)
		draw_string(font, Vector2(bx + 7.0, by + 13.5), combine_badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, pill_col)
