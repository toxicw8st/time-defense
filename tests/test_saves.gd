extends Node

## Headless verification for v3.2 Local Mid-Run Saves (Auto-Save + 8 Manual Slots) & Revamped Pause Menu:
## - 9 total slots listed: 1 Auto-Save ("auto") + 8 Manual Slots ("slot_1".."slot_8")
## - Auto-Save writes automatically after completing a wave (at the start of the next wave)
## - Mid-wave manual save stores the exact START of the current wave (not mid-wave damage/spending)
## - Full restore round-trip restores map, wave (in BUILD), cash, lives, fused/apex towers, upgrades,
##   targeting mode, Refineries + tech tier, Citadel stage + paid modules, and Time Ability tiers
## - Starting a different level rewrites the Auto-Save slot to the new level
## - Missing, truncated, malformed, and unknown-version save files fail safely without mutating live state
## - Revamped Pause Menu tabs ("menu", "saves", "settings", "guide") render Auto-Save + all 8 slots cleanly

const TEST_SAVE_DIR: String = "user://test_saves_v32"


func _cleanup_dir() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(TEST_SAVE_DIR)
	if DirAccess.dir_exists_absolute(abs_dir):
		var d: DirAccess = DirAccess.open(TEST_SAVE_DIR)
		if d != null:
			d.list_dir_begin()
			var fname: String = d.get_next()
			while fname != "":
				if not d.current_is_dir():
					DirAccess.remove_absolute(abs_dir + "/" + fname)
				fname = d.get_next()
			d.list_dir_end()
		DirAccess.remove_absolute(abs_dir)


func _ready() -> void:
	_cleanup_dir()
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.guide_completed = true
	GameState.difficulty_key = "standard"
	GameState.select_level(2)
	GameState.reset_mission()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node = main_scene.instantiate()
	add_child(main)
	await get_tree().process_frame

	main.save_base_dir = TEST_SAVE_DIR
	var map: GameMap = main.get_node("Map")
	var wm: WaveManager = main.get_node("WaveManager")
	var ba: BaseAttackManager = main.get_node("BaseAttackManager")
	var tp: TimePowersManager = main.get_node("TimePowersManager")
	var hud: CanvasLayer = main.get_node("HUD")
	map.load_level(2)
	main.on_new_level_started()

	# 1) Fresh directory has 9 empty slots (auto + slot_1..slot_8)
	var init_slots: Array[Dictionary] = SaveManager.list_all_slots(TEST_SAVE_DIR)
	assert(init_slots.size() == 9, "Must expose 1 Auto-Save + 8 Manual Slots (got %d)" % init_slots.size())
	assert(not SaveManager.has_autosave(TEST_SAVE_DIR), "Fresh run has no autosave before Wave 1 clears")

	# 2) Build a tower, clear Wave 1 -> Auto-Save must trigger automatically at Wave 2 start!
	var t0: TowerUnit = map.build_tower_on_pad(4, "blaster")
	assert(t0 != null)
	t0.current_job = null
	t0.is_built = true
	assert(wm.start_wave())
	var ticks: int = 0
	while wm.state != WaveManager.State.BUILD and ticks < 1000:
		ticks += 1
		wm.step_wave(0.5)
		for e in map.get_active_enemies():
			e.take_damage(9999.0)
	assert(GameState.mission.wave_number == 2, "Wave 1 must clear to Wave 2")
	assert(SaveManager.has_autosave(TEST_SAVE_DIR), "Clearing a wave must automatically write Auto-Save")
	var auto_w2: Dictionary = SaveManager.get_slot_summary(SaveManager.AUTOSAVE_SLOT_ID, TEST_SAVE_DIR)
	assert(int(auto_w2["map_level"]) == 2 and int(auto_w2["wave_number"]) == 2 and int(auto_w2["tower_count"]) == 1)

	# 3) Setup rich state in Wave 2 BUILD phase: fused Apex tower, Citadel Stage 1 + Sunbeam module, Refineries T2, Ability T2
	GameState.mission.economy["money"] = 25000
	var t1: TowerUnit = map.build_tower_on_pad(5, "laser")
	assert(t1 != null)
	t1.current_job = null
	t1.is_built = true
	t1.transform_to_combo("blaster+laser", 400, {"damage": 3, "range": 2, "fire_rate": 4}, 0.0, true, {"damage": 145, "range": 45, "fire_rate": 0})
	t1.apex_tier = 2
	t1.set_target_mode("strongest")
	t1.total_damage_dealt = 1234.5
	t1.total_kills = 42
	GameState.mission.economy["refineries_owned"] = 3
	GameState.mission.economy["refinery_tier"] = 2
	assert(ba.ascend_citadel()) # Stage 1 Defense Turret
	assert(ba.buy_module("energy")) # Sunbeam Array Lv 1
	assert(tp.upgrade_ability("pause")) # Freeze T2
	GameState.mission.economy["money"] = 777
	GameState.mission.lives = 17

	# Start Wave 2 -> spend money & lose lives MID-WAVE -> save to slot_3 MUST capture Wave 2 START!
	assert(wm.start_wave())
	GameState.mission.economy["money"] = 12
	GameState.mission.lives = 9
	assert(main.save_run_to_slot("slot_3"), "Mid-wave manual save to Slot 3 must succeed")
	var s3_sum: Dictionary = SaveManager.get_slot_summary("slot_3", TEST_SAVE_DIR)
	assert(bool(s3_sum["exists"]) and int(s3_sum["wave_number"]) == 2 and int(s3_sum["money"]) == 777 and int(s3_sum["lives"]) == 17,
		"Mid-wave save MUST capture start of current wave ($777, 17 lives), got %s" % str(s3_sum))

	# 4) Verify all 8 manual slots work independently + overwrite + delete
	for i in range(1, 9):
		assert(main.save_run_to_slot("slot_%d" % i), "Must save to slot_%d" % i)
	assert(SaveManager.delete_slot("slot_8", TEST_SAVE_DIR))
	assert(not bool(SaveManager.get_slot_summary("slot_8", TEST_SAVE_DIR)["exists"]))

	# 5) Reset to a completely different level & load Slot 3 -> full state round-trip!
	map.clear_all_enemies()
	GameState.select_level(5)
	map.load_level(5)
	GameState.reset_mission()
	assert(main.load_run_from_slot("slot_3"), "Loading Slot 3 must succeed")
	assert(GameState.selected_map_level == 2 and map.current_level_id == 2)
	assert(GameState.mission.wave_number == 2 and wm.state == WaveManager.State.BUILD and not GameState.is_wave_active)
	assert(int(GameState.mission.economy["money"]) == 777 and GameState.mission.lives == 17)
	assert(int(GameState.mission.economy["refineries_owned"]) == 3 and GameState.get_refinery_tier() == 2)
	assert(GameState.mission.citadel_stage == 1 and ba.get_module_level("energy") == 1)
	assert(GameState.get_ability_level("pause") == 2)
	assert(map.get_all_towers().size() == 2, "Must restore both towers (got %d)" % map.get_all_towers().size())
	var restored_combo: TowerUnit = map.pad_occupancy[5]
	assert(restored_combo != null and restored_combo.tower_type == "blaster+laser" and restored_combo.apex_tier == 2)
	assert(restored_combo.levels["damage"] == 3 and restored_combo.levels["range"] == 2 and restored_combo.levels["fire_rate"] == 4)
	assert(restored_combo.get_upgrade_credit("damage") == 145 and restored_combo.get_upgrade_credit("range") == 45 and restored_combo.get_upgrade_credit("fire_rate") == 0)
	assert(restored_combo.target_mode == "strongest" and restored_combo.total_kills == 42)

	# 6) Starting a different level rewrites Auto-Save slot!
	GameState.select_level(4)
	map.load_level(4)
	GameState.reset_mission()
	main.on_new_level_started()
	var auto_after_switch: Dictionary = SaveManager.get_slot_summary(SaveManager.AUTOSAVE_SLOT_ID, TEST_SAVE_DIR)
	assert(bool(auto_after_switch["exists"]) and int(auto_after_switch["map_level"]) == 4 and int(auto_after_switch["wave_number"]) == 1,
		"Starting a different level must rewrite Auto-Save to the new level (got %s)" % str(auto_after_switch))

	# 7) Corruption & schema version resilience (must reject safely without mutating live state!)
	var bad_path: String = SaveManager.get_slot_path("slot_7", TEST_SAVE_DIR)
	var bf := FileAccess.open(bad_path, FileAccess.WRITE)
	bf.store_string("{truncated_bad_json!!!")
	bf.close()
	assert(not main.load_run_from_slot("slot_7"), "Malformed JSON save must be rejected safely")
	var bad_ver := FileAccess.open(bad_path, FileAccess.WRITE)
	bad_ver.store_string(JSON.stringify({"schema_version": 999, "map_level": 1, "wave_number": 5}))
	bad_ver.close()
	assert(not main.load_run_from_slot("slot_7"), "Unknown schema version save must be rejected safely")
	assert(GameState.selected_map_level == 4 and GameState.mission.wave_number == 1, "Failed loads must never mutate live state")

	# 8) Verify revamped Pause Menu tabs & 8-slot UI render cleanly
	hud._toggle_pause_menu()
	assert(hud.pause_overlay.visible and hud.pause_current_tab == "menu")
	hud._switch_pause_tab("saves")
	assert(hud.pause_current_tab == "saves" and hud.pause_saves_grid != null and hud.pause_saves_grid.get_child_count() == 8)
	hud._switch_pause_tab("settings")
	assert(hud.pause_current_tab == "settings")
	hud._switch_pause_tab("guide")
	assert(hud.pause_current_tab == "guide")
	hud._toggle_pause_menu()
	assert(not hud.pause_overlay.visible and not get_tree().paused)

	_cleanup_dir()
	GameState.reset_meta_progression()
	print("SAVES_AND_PAUSE_MENU_TEST_PASSED slots=8 autosave=ok wave_start=ok corruption=ok pause_tabs=ok")
	get_tree().quit(0)
