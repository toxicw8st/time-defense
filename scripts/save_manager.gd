extends RefCounted
class_name SaveManager

## Versioned local mid-run save system (1 Auto-Save slot + 8 Manual Save slots).
## Pure snapshot persistence boundary under user://saves/ (never saves nodes or callables).
## Both auto-saves and manual saves capture a clean wave-start snapshot so restoring
## always resumes cleanly in BUILD phase at the start of the saved wave.

const SCHEMA_VERSION: int = 1
const MANUAL_SLOT_COUNT: int = 8
const AUTOSAVE_SLOT_ID: String = "auto"
const DEFAULT_SAVES_DIR: String = "user://saves"


static func get_all_slot_ids() -> Array[String]:
	var out: Array[String] = [AUTOSAVE_SLOT_ID]
	for i in range(1, MANUAL_SLOT_COUNT + 1):
		out.append("slot_%d" % i)
	return out


static func is_valid_slot_id(slot_id: String) -> bool:
	if slot_id == AUTOSAVE_SLOT_ID:
		return true
	if slot_id.begins_with("slot_"):
		var num_str: String = slot_id.substr(5)
		if num_str.is_valid_int():
			var idx: int = int(num_str)
			return idx >= 1 and idx <= MANUAL_SLOT_COUNT
	return false


static func get_slot_path(slot_id: String, base_dir: String = DEFAULT_SAVES_DIR) -> String:
	var clean_dir: String = base_dir.trim_suffix("/")
	if slot_id == AUTOSAVE_SLOT_ID:
		return "%s/autosave.json" % clean_dir
	return "%s/%s.json" % [clean_dir, slot_id]


static func _ensure_dir(base_dir: String) -> void:
	var abs_dir: String = ProjectSettings.globalize_path(base_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)


static func _format_timestamp() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d %02d:%02d" % [
		int(dt.get("year", 2026)),
		int(dt.get("month", 1)),
		int(dt.get("day", 1)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
	]


## Captures a pure primitive dictionary snapshot of the live mission state (suitable for wave-start saves).
static func capture_live_snapshot(map_ref: GameMap, time_powers_ref: TimePowersManager = null) -> Dictionary:
	var m := GameState.mission
	if m == null:
		return {}
	var lvl_cfg: Dictionary = GameState.get_level_cfg()
	var cleared_list: Array[int] = []
	for wk in m.cleared_waves.keys():
		if bool(m.cleared_waves[wk]):
			cleared_list.append(int(wk))
	cleared_list.sort()

	var towers_data: Array[Dictionary] = []
	if map_ref != null:
		for t in map_ref.get_all_towers():
			if t == null or not is_instance_valid(t):
				continue
			towers_data.append({
				"tower_type": str(t.tower_type),
				"pad_index": int(t.pad_index),
				"pos_x": float(t.position.x),
				"pos_y": float(t.position.y),
				"total_spent": int(t.total_spent),
				"target_mode": str(t.target_mode),
				"levels": {
					"damage": int(t.levels.get("damage", 0)),
					"range": int(t.levels.get("range", 0)),
					"fire_rate": int(t.levels.get("fire_rate", 0)),
				},
				"upgrade_credit": {
					"damage": t.get_upgrade_credit("damage"),
					"range": t.get_upgrade_credit("range"),
					"fire_rate": t.get_upgrade_credit("fire_rate"),
				},
				"apex_tier": int(t.apex_tier),
				"placed_wave": int(t.placed_wave),
				"total_damage_dealt": float(t.total_damage_dealt),
				"total_kills": int(t.total_kills),
				"total_enemies_slowed": int(t.total_enemies_slowed),
			})

	var cd_copy: Dictionary = {"pause": 0.0, "haste": 0.0, "rewind": 0.0}
	if time_powers_ref != null:
		for ak in ["pause", "haste", "rewind"]:
			cd_copy[ak] = maxf(0.0, float(time_powers_ref.cooldowns.get(ak, 0.0)))

	var mods_copy: Dictionary = {}
	for mk in ["kinetic", "explosive", "energy", "chrono", "economy"]:
		mods_copy[mk] = int(m.citadel_sacrifices.get(mk, 0))

	var ab_copy: Dictionary = {}
	for ak in ["pause", "haste", "rewind"]:
		ab_copy[ak] = clampi(int(m.ability_levels.get(ak, 1)), 1, Balance.TIME_ABILITY_MAX_TIER)

	return {
		"schema_version": SCHEMA_VERSION,
		"slot_id": "",
		"is_autosave": false,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"saved_at_text": _format_timestamp(),
		"map_level": clampi(GameState.selected_map_level, 1, Balance.MAX_MISSION_LEVELS),
		"map_name": str(lvl_cfg.get("planet_name", "Planet %d" % GameState.selected_map_level)),
		"difficulty": str(GameState.difficulty_key),
		"is_endless": bool(GameState.is_endless_mode),
		"is_sandbox": bool(GameState.is_sandbox_mode),
		"wave_number": maxi(1, int(m.wave_number)),
		"lives": clampi(int(m.lives), 1, Balance.PLAYER_STARTING_LIVES),
		"money": maxi(0, int(m.economy.get("money", Balance.STARTING_MONEY))),
		"refineries_owned": clampi(int(m.economy.get("refineries_owned", 0)), 0, Balance.REFINERY_MAX_OWNED),
		"refinery_tier": clampi(int(m.economy.get("refinery_tier", 1)), 1, Balance.REFINERY_MAX_TIER),
		"citadel_stage": clampi(int(m.citadel_stage), 0, Balance.CITADEL_MAX_STAGE),
		"citadel_modules": mods_copy,
		"citadel_total_damage": maxf(0.0, float(m.citadel_total_damage)),
		"citadel_total_kills": maxi(0, int(m.citadel_total_kills)),
		"ability_levels": ab_copy,
		"ability_cooldowns": cd_copy,
		"cleared_waves": cleared_list,
		"total_assets_spent": maxi(0, int(m.total_assets_spent)),
		"mission_elapsed_seconds": maxf(0.0, float(GameState.mission_elapsed_seconds)),
		"stats": {
			"waves_completed": maxi(0, int(m.stats.get("waves_completed", 0))),
			"money_earned": maxi(0, int(m.stats.get("money_earned", 0))),
			"research_earned": maxi(0, int(m.stats.get("research_earned", 0))),
			"powers_used": {
				"rewind": maxi(0, int(m.stats.get("powers_used", {}).get("rewind", 0))),
				"pause": maxi(0, int(m.stats.get("powers_used", {}).get("pause", 0))),
				"haste": maxi(0, int(m.stats.get("powers_used", {}).get("haste", 0))),
			},
		},
		"towers": towers_data,
	}


## Validates parsed JSON data before allowing any live state mutation.
static func validate_snapshot(data: Variant) -> bool:
	if not (data is Dictionary):
		return false
	var d: Dictionary = data as Dictionary
	if int(d.get("schema_version", -1)) != SCHEMA_VERSION:
		return false
	var ml: int = int(d.get("map_level", -1))
	if ml < 1 or ml > Balance.MAX_MISSION_LEVELS:
		return false
	if int(d.get("wave_number", 0)) < 1:
		return false
	if int(d.get("lives", 0)) < 1 or int(d.get("lives", 0)) > Balance.PLAYER_STARTING_LIVES:
		return false
	if int(d.get("money", -1)) < 0:
		return false
	var diff_k: String = str(d.get("difficulty", ""))
	if not Balance.DIFFICULTY_PRESETS.has(diff_k):
		return false
	var towers_v: Variant = d.get("towers", null)
	if not (towers_v is Array):
		return false
	for tv in (towers_v as Array):
		if not (tv is Dictionary):
			return false
		var td: Dictionary = tv as Dictionary
		var ttype: String = str(td.get("tower_type", ""))
		if not Balance.TOWERS.has(ttype):
			return false
	return true


static func save_snapshot_to_slot(slot_id: String, snapshot: Dictionary, base_dir: String = DEFAULT_SAVES_DIR) -> bool:
	if not is_valid_slot_id(slot_id) or snapshot.is_empty():
		return false
	if DisplayServer.get_name() == "headless" and base_dir == DEFAULT_SAVES_DIR:
		return false
	var to_write: Dictionary = snapshot.duplicate(true)
	to_write["schema_version"] = SCHEMA_VERSION
	to_write["slot_id"] = slot_id
	to_write["is_autosave"] = (slot_id == AUTOSAVE_SLOT_ID)
	to_write["saved_at_unix"] = int(Time.get_unix_time_from_system())
	to_write["saved_at_text"] = _format_timestamp()
	if not validate_snapshot(to_write):
		return false
	_ensure_dir(base_dir)
	var path: String = get_slot_path(slot_id, base_dir)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_write, "\t"))
	f.close()
	return true


static func load_slot(slot_id: String, base_dir: String = DEFAULT_SAVES_DIR) -> Dictionary:
	if not is_valid_slot_id(slot_id):
		return {}
	var path: String = get_slot_path(slot_id, base_dir)
	if not FileAccess.file_exists(path):
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var raw: String = f.get_as_text()
	f.close()
	if raw.strip_edges().is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(raw)
	if not validate_snapshot(parsed):
		return {}
	return parsed as Dictionary


static func delete_slot(slot_id: String, base_dir: String = DEFAULT_SAVES_DIR) -> bool:
	if not is_valid_slot_id(slot_id):
		return false
	var path: String = get_slot_path(slot_id, base_dir)
	if not FileAccess.file_exists(path):
		return false
	var abs_p: String = ProjectSettings.globalize_path(path)
	return DirAccess.remove_absolute(abs_p) == OK


static func has_autosave(base_dir: String = DEFAULT_SAVES_DIR) -> bool:
	return not load_slot(AUTOSAVE_SLOT_ID, base_dir).is_empty()


static func get_slot_summary(slot_id: String, base_dir: String = DEFAULT_SAVES_DIR) -> Dictionary:
	var snap: Dictionary = load_slot(slot_id, base_dir)
	if snap.is_empty():
		return {
			"exists": false,
			"slot_id": slot_id,
			"is_autosave": slot_id == AUTOSAVE_SLOT_ID,
		}
	var towers_arr: Array = snap.get("towers", [])
	return {
		"exists": true,
		"slot_id": slot_id,
		"is_autosave": slot_id == AUTOSAVE_SLOT_ID,
		"map_level": int(snap.get("map_level", 1)),
		"map_name": str(snap.get("map_name", "Planet 1")),
		"wave_number": int(snap.get("wave_number", 1)),
		"difficulty": str(snap.get("difficulty", "standard")),
		"lives": int(snap.get("lives", Balance.PLAYER_STARTING_LIVES)),
		"money": int(snap.get("money", 0)),
		"tower_count": towers_arr.size(),
		"citadel_stage": int(snap.get("citadel_stage", 0)),
		"is_endless": bool(snap.get("is_endless", false)),
		"is_sandbox": bool(snap.get("is_sandbox", false)),
		"saved_at_text": str(snap.get("saved_at_text", "")),
		"saved_at_unix": int(snap.get("saved_at_unix", 0)),
	}


static func list_all_slots(base_dir: String = DEFAULT_SAVES_DIR) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sid in get_all_slot_ids():
		out.append(get_slot_summary(sid, base_dir))
	return out
