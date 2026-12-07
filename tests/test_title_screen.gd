extends Node

const TITLE_SCENE: PackedScene = preload("res://scenes/title_screen.tscn")
const TEST_SAVE_DIR: String = "user://test_title_saves_tmp"


func _ready() -> void:
	call_deferred("_run_tests")


func _cleanup_test_saves() -> void:
	for sid in SaveManager.get_all_slot_ids():
		SaveManager.delete_slot(sid, TEST_SAVE_DIR)


func _make_dummy_snap(map_lvl: int, wave_n: int, money_val: int) -> Dictionary:
	return {
		"schema_version": SaveManager.SCHEMA_VERSION,
		"slot_id": "",
		"is_autosave": false,
		"saved_at_unix": 1700000000,
		"saved_at_text": "2026-12-06 12:00",
		"map_level": map_lvl,
		"map_name": str(Balance.LEVELS[map_lvl]["planet_name"]),
		"difficulty": "standard",
		"is_endless": false,
		"is_sandbox": false,
		"wave_number": wave_n,
		"lives": 19,
		"money": money_val,
		"refineries_owned": 1,
		"refinery_tier": 1,
		"citadel_stage": 1,
		"citadel_modules": {"kinetic": 0, "explosive": 0, "energy": 0, "chrono": 0, "economy": 0},
		"citadel_total_damage": 0.0,
		"citadel_total_kills": 0,
		"ability_levels": {"pause": 1, "haste": 1, "rewind": 1},
		"ability_cooldowns": {"pause": 0.0, "haste": 0.0, "rewind": 0.0},
		"cleared_waves": [],
		"total_assets_spent": 200,
		"mission_elapsed_seconds": 60.0,
		"stats": {"waves_completed": wave_n - 1, "money_earned": 400, "research_earned": 20, "powers_used": {"rewind": 0, "pause": 0, "haste": 0}},
		"towers": [],
	}


func _run_tests() -> void:
	_cleanup_test_saves()
	GameState.reset_meta_progression()
	GameState.meta_research = 250
	GameState.pending_title_page = "home"

	assert(SaveManager.save_snapshot_to_slot(SaveManager.AUTOSAVE_SLOT_ID, _make_dummy_snap(2, 7, 540), TEST_SAVE_DIR), "Failed to seed autosave")
	assert(SaveManager.save_snapshot_to_slot("slot_2", _make_dummy_snap(1, 4, 310), TEST_SAVE_DIR), "Failed to seed slot_2")

	var ts := TITLE_SCENE.instantiate() as TitleScreen
	assert(ts != null, "TitleScreen failed to instantiate")
	ts.save_base_dir = TEST_SAVE_DIR
	add_child(ts)
	await get_tree().process_frame

	# Re-refresh home with overridden test save dir
	ts.open_page("home")
	await get_tree().process_frame
	assert(ts.current_page == "home", "Expected home page on start")
	assert(not ts.sub_header.visible, "Sub-page header should be hidden on Home")
	assert(ts.home_continue_btn.visible, "Continue Auto-Save banner should appear when autosave exists")
	var expected_map2: String = str(Balance.LEVELS[2].get("planet_name", "Utility Decks"))
	assert(ts.home_continue_btn.text.contains(expected_map2) and ts.home_continue_btn.text.contains("Wave 7"), "Continue button should show %s Wave 7" % expected_map2)
	assert(get_viewport().gui_get_focus_owner() != null, "Home page should establish initial keyboard/gamepad focus")

	# 2) Choose Level page
	ts.open_page("levels")
	await get_tree().process_frame
	assert(ts.sub_header.visible, "Sub-page header should show on Levels")
	ts.levels_planet_buttons[3].pressed.emit()
	ts.levels_diff_buttons["hard"].pressed.emit()
	assert(GameState.selected_map_level == 3, "Selecting Planet 3 should update GameState.selected_map_level")
	assert(GameState.difficulty_key == "hard", "Selecting Hard should update GameState.difficulty_key")

	# 3) Saved Games page (Auto-Save + 8 manual slots)
	ts.open_page("saves")
	await get_tree().process_frame
	assert(ts.saves_auto_box.get_child_count() == 1, "Expected 1 Auto-Save card")
	assert(ts.saves_grid.get_child_count() == SaveManager.MANUAL_SLOT_COUNT, "Expected 8 manual save slot cards")
	var slot2_card: Control = ts.saves_grid.get_node_or_null("SaveCard_slot_2")
	assert(slot2_card != null, "SaveCard_slot_2 should exist")
	var del2 := slot2_card.find_child("DelBtn_slot_2", true, false) as Button
	assert(del2 != null, "DelBtn_slot_2 should exist on populated slot_2")
	del2.pressed.emit()
	assert(SaveManager.load_slot("slot_2", TEST_SAVE_DIR).is_empty(), "Deleting slot_2 should remove it from disk")

	# 4) Detailed Combinations Book (all 28 + filters + search + T4/T5 Apex)
	ts.open_page("recipes")
	await get_tree().process_frame
	assert(ts.recipes_cards_grid.get_child_count() == 28, "Expected all 28 combination cards, got %d" % ts.recipes_cards_grid.get_child_count())
	ts.recipes_filter_buttons["laser"].pressed.emit()
	assert(ts.recipes_cards_grid.get_child_count() == 7, "Filtering by laser should show 7 combos, got %d" % ts.recipes_cards_grid.get_child_count())
	ts.recipes_filter_buttons["all"].pressed.emit()
	ts.recipes_search_edit.text = "Storm-Wall"
	ts.recipes_search_edit.text_changed.emit("Storm-Wall")
	assert(ts.recipes_cards_grid.get_child_count() == 1, "Searching Apex name 'Storm-Wall' should match Blaster+Blaster card")

	# 5) Research Lab outside levels
	ts.open_page("lab")
	await get_tree().process_frame
	assert(ts.lab_cards_vbox.get_child_count() == 5, "Expected 5 permanent Research Lab upgrade cards")
	var buy_rc := ts.lab_cards_vbox.find_child("LabBuyBtn_rapid_cycling", true, false) as Button
	assert(buy_rc != null and not buy_rc.disabled, "Rapid Cycling should be affordable with 250 R")
	buy_rc.pressed.emit()
	assert(GameState.get_research_rank("rapid_cycling") == 1, "Buying Rapid Cycling should increment rank to 1")
	assert(GameState.meta_research == 150, "Buying Rapid Cycling rank 1 should spend 100 R (250 -> 150)")

	# 6) Settings page & responsive layout breakpoints
	ts.open_page("settings")
	await get_tree().process_frame
	ts.settings_autowave_cb.toggled.emit(true)
	assert(GameState.auto_wave_enabled, "Auto-wave toggle should update GameState")

	for vp in [Vector2(1280, 720), Vector2(1600, 720), Vector2(1280, 2844)]:
		ts.apply_responsive_layout(vp)
		await get_tree().process_frame
		var expected_cols: int = 1 if vp.y > vp.x else 2
		assert(ts.home_cards_grid.columns == expected_cols, "Home grid cols mismatch for %s" % str(vp))
		assert(ts.recipes_cards_grid.columns == expected_cols, "Recipes grid cols mismatch for %s" % str(vp))
		assert(ts.saves_grid.columns == expected_cols, "Saves grid cols mismatch for %s" % str(vp))
		assert(ts.levels_split_box.vertical == (vp.y > vp.x), "Levels split orientation mismatch for %s" % str(vp))

	_cleanup_test_saves()
	GameState.reset_meta_progression()
	print("TITLE_SCREEN_TEST_PASSED")
	get_tree().quit(0)
