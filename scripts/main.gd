extends Node2D

@onready var map: GameMap = $Map
@onready var wave_manager: WaveManager = $WaveManager
@onready var economy_manager: EconomyManager = $EconomyManager
@onready var surge_manager: SurgeManager = $SurgeManager
@onready var mutation_manager: MutationManager = $MutationManager
@onready var time_powers_manager: TimePowersManager = $TimePowersManager
@onready var base_attack_manager: BaseAttackManager = $BaseAttackManager
@onready var hud: CanvasLayer = $HUD
@onready var background: ColorRect = $Background

var save_base_dir: String = SaveManager.DEFAULT_SAVES_DIR
var current_wave_start_snapshot: Dictionary = {}
var _wave_was_active_before_build: bool = false
var _last_autosaved_wave: int = 0


func _ready() -> void:
	wave_manager.setup(map)
	economy_manager.setup(map)
	surge_manager.setup(wave_manager)
	mutation_manager.setup()
	time_powers_manager.setup(map, wave_manager)
	base_attack_manager.setup(map)
	map.set_economy_ref(economy_manager)
	if AnalyticsManager != null:
		AnalyticsManager.set_map_ref(map)
	hud.set_references(map, wave_manager, economy_manager, surge_manager, time_powers_manager, base_attack_manager)
	if hud.has_method("set_main_ref"):
		hud.set_main_ref(self)
	hud.start_wave_requested.connect(_on_start_wave_requested)
	hud.restart_requested.connect(_on_restart_requested)
	if not GameState.wave_started.is_connected(_on_wave_started):
		GameState.wave_started.connect(_on_wave_started)
	if not wave_manager.state_changed.is_connected(_on_wave_state_changed):
		wave_manager.state_changed.connect(_on_wave_state_changed)
	if get_viewport() != null:
		get_viewport().size_changed.connect(_on_viewport_resized)
		_on_viewport_resized()

	# Handle pending load slot requested from the Title Screen
	if GameState.pending_load_slot != "":
		var req_slot: String = GameState.pending_load_slot
		var req_dir: String = GameState.pending_load_base_dir if GameState.pending_load_base_dir != "" else save_base_dir
		GameState.pending_load_slot = ""
		GameState.pending_load_base_dir = ""
		GameState.launched_from_title = false
		if req_dir != "":
			save_base_dir = req_dir
		if load_run_from_slot(req_slot):
			return

	# Handle direct launch from the standalone Title Screen (new level start!)
	if GameState.launched_from_title:
		GameState.launched_from_title = false
		map.load_level(GameState.selected_map_level)
		GameState.reset_mission()
		on_new_level_started()
		if hud != null:
			if GameState.is_sandbox_mode and hud.sandbox_panel != null:
				hud._sandbox_collapsed = false
				hud.sandbox_panel.visible = true
				hud._refresh_sandbox_ui()
			hud.close_start_menu()
		return

	# Capture initial wave-start snapshot cleanly
	current_wave_start_snapshot = SaveManager.capture_live_snapshot(map, time_powers_manager)
	if get_parent() == get_tree().root:
		hud.open_start_menu()


func _exit_tree() -> void:
	if GameState.wave_started.is_connected(_on_wave_started):
		GameState.wave_started.disconnect(_on_wave_started)
	if wave_manager != null and wave_manager.state_changed.is_connected(_on_wave_state_changed):
		wave_manager.state_changed.disconnect(_on_wave_state_changed)


func _on_viewport_resized() -> void:
	if background != null and get_viewport() != null:
		var vp_size: Vector2 = get_viewport().get_visible_rect().size
		background.position = Vector2.ZERO
		background.size = vp_size


func _on_start_wave_requested() -> void:
	wave_manager.start_wave()


func _on_restart_requested() -> void:
	on_new_level_started()


## Called whenever a level starts fresh (or restarts). Rewrites Auto-Save if starting a different level.
func on_new_level_started() -> void:
	_wave_was_active_before_build = false
	_last_autosaved_wave = 0
	current_wave_start_snapshot = SaveManager.capture_live_snapshot(map, time_powers_manager)
	if GameState.is_sandbox_mode:
		return
	var existing_auto: Dictionary = SaveManager.get_slot_summary(SaveManager.AUTOSAVE_SLOT_ID, save_base_dir)
	if bool(existing_auto.get("exists", false)) and int(existing_auto.get("map_level", -1)) != GameState.selected_map_level:
		SaveManager.save_snapshot_to_slot(SaveManager.AUTOSAVE_SLOT_ID, current_wave_start_snapshot, save_base_dir)
		_last_autosaved_wave = 1


func _on_wave_started(wave_num: int) -> void:
	_wave_was_active_before_build = true
	# Freeze exact start-of-wave snapshot before any aliens spawn or take damage
	current_wave_start_snapshot = SaveManager.capture_live_snapshot(map, time_powers_manager)
	# Also persist Auto-Save on early-called waves (when BUILD phase was skipped)
	if wave_num > 1 and _last_autosaved_wave != wave_num and not GameState.is_sandbox_mode:
		SaveManager.save_snapshot_to_slot(SaveManager.AUTOSAVE_SLOT_ID, current_wave_start_snapshot, save_base_dir)
		_last_autosaved_wave = wave_num


func _on_wave_state_changed(new_state: int) -> void:
	if new_state == WaveManager.State.BUILD and _wave_was_active_before_build:
		_wave_was_active_before_build = false
		if GameState.mission != null and not GameState.mission.is_over:
			current_wave_start_snapshot = SaveManager.capture_live_snapshot(map, time_powers_manager)
			if not GameState.is_sandbox_mode:
				SaveManager.save_snapshot_to_slot(SaveManager.AUTOSAVE_SLOT_ID, current_wave_start_snapshot, save_base_dir)
				_last_autosaved_wave = int(GameState.mission.wave_number)


## Saves the current run into a manual slot ("slot_1".."slot_8").
## Both BUILD-phase and mid-wave saves always store the clean start of the current wave!
func save_run_to_slot(slot_id: String) -> bool:
	if GameState.mission == null or GameState.mission.is_over:
		return false
	if not SaveManager.is_valid_slot_id(slot_id):
		return false
	var snap: Dictionary = {}
	if wave_manager != null and wave_manager.is_wave_active() and not current_wave_start_snapshot.is_empty():
		snap = current_wave_start_snapshot.duplicate(true)
	else:
		snap = SaveManager.capture_live_snapshot(map, time_powers_manager)
		current_wave_start_snapshot = snap.duplicate(true)
	return SaveManager.save_snapshot_to_slot(slot_id, snap, save_base_dir)


func load_run_from_slot(slot_id: String) -> bool:
	var snap: Dictionary = SaveManager.load_slot(slot_id, save_base_dir)
	if snap.is_empty():
		return false
	return restore_from_snapshot(snap)


## Validates and restores a complete saved run cleanly into BUILD phase at the start of the saved wave.
func restore_from_snapshot(snap: Dictionary) -> bool:
	if not SaveManager.validate_snapshot(snap):
		return false
	var map_lvl: int = clampi(int(snap["map_level"]), 1, Balance.MAX_MISSION_LEVELS)
	var diff_k: String = str(snap["difficulty"])
	var is_sb: bool = bool(snap.get("is_sandbox", false))
	var is_endless: bool = bool(snap.get("is_endless", false))

	GameState.difficulty_key = diff_k
	GameState.select_level(map_lvl)
	GameState.is_sandbox_mode = is_sb
	GameState.reset_mission()
	GameState.is_endless_mode = is_endless

	map.clear_all_enemies()
	map.clear_all_projectiles()
	map.load_level(map_lvl)

	var m := GameState.mission
	m.wave_number = maxi(1, int(snap["wave_number"]))
	m.lives = clampi(int(snap["lives"]), 1, Balance.PLAYER_STARTING_LIVES)
	m.economy["money"] = maxi(0, int(snap["money"]))
	m.economy["refineries_owned"] = clampi(int(snap.get("refineries_owned", 0)), 0, Balance.REFINERY_MAX_OWNED)
	m.economy["refinery_tier"] = clampi(int(snap.get("refinery_tier", 1)), 1, Balance.REFINERY_MAX_TIER)
	m.citadel_stage = clampi(int(snap.get("citadel_stage", 0)), 0, Balance.CITADEL_MAX_STAGE)
	var mods_in: Dictionary = snap.get("citadel_modules", {}) if snap.get("citadel_modules", {}) is Dictionary else {}
	for mk in ["kinetic", "explosive", "energy", "chrono", "economy"]:
		m.citadel_sacrifices[mk] = clampi(int(mods_in.get(mk, 0)), 0, Balance.CITADEL_MODULE_MAX_LEVEL)
	m.citadel_total_damage = maxf(0.0, float(snap.get("citadel_total_damage", 0.0)))
	m.citadel_total_kills = maxi(0, int(snap.get("citadel_total_kills", 0)))
	var ab_in: Dictionary = snap.get("ability_levels", {}) if snap.get("ability_levels", {}) is Dictionary else {}
	for ak in ["pause", "haste", "rewind"]:
		m.ability_levels[ak] = clampi(int(ab_in.get(ak, 1)), 1, Balance.TIME_ABILITY_MAX_TIER)

	m.cleared_waves.clear()
	for cw in snap.get("cleared_waves", []):
		m.cleared_waves[int(cw)] = true
	m.total_assets_spent = maxi(0, int(snap.get("total_assets_spent", 0)))
	GameState.mission_elapsed_seconds = maxf(0.0, float(snap.get("mission_elapsed_seconds", 0.0)))

	var stats_in: Dictionary = snap.get("stats", {}) if snap.get("stats", {}) is Dictionary else {}
	m.stats["waves_completed"] = maxi(0, int(stats_in.get("waves_completed", m.cleared_waves.size())))
	m.stats["money_earned"] = maxi(0, int(stats_in.get("money_earned", 0)))
	m.stats["research_earned"] = maxi(0, int(stats_in.get("research_earned", 0)))
	var pu_in: Dictionary = stats_in.get("powers_used", {}) if stats_in.get("powers_used", {}) is Dictionary else {}
	for ak in ["rewind", "pause", "haste"]:
		m.stats["powers_used"][ak] = maxi(0, int(pu_in.get(ak, 0)))

	# Restore time power cooldowns (never mid-freeze/mid-overclock at wave start)
	if time_powers_manager != null:
		time_powers_manager.pause_remaining = 0.0
		time_powers_manager.haste_remaining = 0.0
		var cd_in: Dictionary = snap.get("ability_cooldowns", {}) if snap.get("ability_cooldowns", {}) is Dictionary else {}
		for ak in ["pause", "haste", "rewind"]:
			time_powers_manager.cooldowns[ak] = maxf(0.0, float(cd_in.get(ak, 0.0)))
	GameState.is_enemies_frozen = false
	GameState.is_haste_active = false
	GameState.is_wave_active = false
	GameState.is_clock_paused = false
	GameState.is_speed_paused = false

	# Restore all saved towers with exact upgrades, combos, apex tiers, and sprites
	for tv in snap.get("towers", []):
		if tv is Dictionary:
			map.restore_tower_from_snapshot(tv as Dictionary)
	map.recompute_support_auras()
	map.clear_selection()
	map.queue_redraw()

	# Place WaveManager cleanly at BUILD phase for the restored wave
	wave_manager.state = WaveManager.State.BUILD
	wave_manager._schedule.clear()
	wave_manager._spawn_index = 0
	wave_manager._wave_elapsed = 0.0
	wave_manager._last_cleared_wave = maxi(0, m.wave_number - 1)
	wave_manager.state_changed.emit(wave_manager.state)

	_wave_was_active_before_build = false
	current_wave_start_snapshot = SaveManager.capture_live_snapshot(map, time_powers_manager)
	GameState.lives_changed.emit(m.lives)
	GameState.economy_changed.emit()
	get_tree().paused = false
	if hud != null:
		if hud.has_method("close_all_modals"):
			hud.close_all_modals()
		hud._refresh_all()
	GameState.event_logged.emit("Loaded save: %s Wave %d ($%d, %d lives)." % [
		str(snap.get("map_name", "Planet %d" % map_lvl)), m.wave_number, int(m.economy["money"]), m.lives
	])
	return true
