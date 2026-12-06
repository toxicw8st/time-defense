extends Node

## Rendered QA capture (run WITHOUT --headless):
##   Godot --path . --resolution 1280x720 res://tests/qa_capture.tscn -- out_dir=C:/path tag=desk
## Saves build / tower / citadel / combinations screenshots for visual review.

var out_dir: String = "user://qa"
var tag: String = "desk"
var mode: String = "game"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out_dir="):
			out_dir = a.substr(8)
		elif a.begins_with("tag="):
			tag = a.substr(4)
		elif a.begins_with("mode="):
			mode = a.substr(5)
	DirAccess.make_dir_recursive_absolute(out_dir)
	if AnalyticsManager != null:
		AnalyticsManager.suppress_default_persistence = true
	if mode == "title":
		await _capture_title_screens()
		return
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.difficulty_key = "standard"
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	await _frames(6)
	var map: GameMap = inst.get_node("Map")
	var hud: CanvasLayer = inst.get_node("HUD")
	for ov_name in ["start_menu_overlay", "guide_panel", "between_levels_overlay"]:
		var ov = hud.get(ov_name)
		if ov != null and ov is Control:
			ov.visible = false
	get_tree().paused = false
	hud._refresh_all()
	await _frames(8)
	await _shot("1_build")

	GameState.mission.economy["money"] = 640
	var b: TowerUnit = map.build_tower_on_pad(4, "blaster")
	if b != null:
		b.current_job = null
		b.is_built = true
		map.select_tower_unit(b)
	hud._refresh_all()
	await _frames(8)
	await _shot("2_tower")

	map.select_citadel()
	hud._refresh_all()
	await _frames(8)
	await _shot("3_citadel")

	map.clear_selection()
	if hud.has_method("open_recipes_overlay"):
		hud.open_recipes_overlay()
		await _frames(8)
		await _shot("4_combinations")
		hud.recipes_overlay.visible = false
	if hud.has_method("_toggle_pause_menu"):
		hud._toggle_pause_menu()
		await _frames(6)
		await _shot("5_menu")
		if hud.has_method("_switch_pause_tab"):
			hud._switch_pause_tab("saves")
			await _frames(6)
			await _shot("5b_menu_saves")
		hud._toggle_pause_menu()
	if hud.has_method("open_type_guide"):
		hud.open_type_guide("dmg_piercing")
		await _frames(6)
		await _shot("6_type_popover")
	print("QA_CAPTURE_DONE ", out_dir)
	get_tree().quit(0)


func _capture_title_screens() -> void:
	var tmp_dir: String = "user://qa_title_saves_tmp"
	for sid in SaveManager.get_all_slot_ids():
		SaveManager.delete_slot(sid, tmp_dir)
	GameState.reset_meta_progression()
	GameState.meta_research = 250
	var snap: Dictionary = {
		"schema_version": SaveManager.SCHEMA_VERSION,
		"slot_id": "",
		"is_autosave": false,
		"saved_at_unix": 1700000000,
		"saved_at_text": "2026-12-06 13:00",
		"map_level": 2,
		"map_name": "Verdant-9",
		"difficulty": "standard",
		"is_endless": false,
		"is_sandbox": false,
		"wave_number": 9,
		"lives": 18,
		"money": 625,
		"refineries_owned": 1,
		"refinery_tier": 1,
		"citadel_stage": 1,
		"citadel_modules": {"kinetic": 0, "explosive": 0, "energy": 0, "chrono": 0, "economy": 0},
		"citadel_total_damage": 0.0,
		"citadel_total_kills": 0,
		"ability_levels": {"pause": 1, "haste": 1, "rewind": 1},
		"ability_cooldowns": {"pause": 0.0, "haste": 0.0, "rewind": 0.0},
		"cleared_waves": [],
		"total_assets_spent": 340,
		"mission_elapsed_seconds": 120.0,
		"stats": {"waves_completed": 8, "money_earned": 800, "research_earned": 40, "powers_used": {"rewind": 0, "pause": 0, "haste": 0}},
		"towers": [],
	}
	SaveManager.save_snapshot_to_slot(SaveManager.AUTOSAVE_SLOT_ID, snap, tmp_dir)
	SaveManager.save_snapshot_to_slot("slot_1", snap, tmp_dir)

	var ts_scene: PackedScene = load("res://scenes/title_screen.tscn")
	var ts: TitleScreen = ts_scene.instantiate() as TitleScreen
	ts.save_base_dir = tmp_dir
	add_child(ts)
	await _frames(8)
	for pg in ["home", "levels", "recipes", "lab", "saves", "settings"]:
		ts.open_page(pg)
		await _frames(6)
		await _shot("title_" + pg)
	for sid in SaveManager.get_all_slot_ids():
		SaveManager.delete_slot(sid, tmp_dir)
	print("QA_TITLE_CAPTURE_DONE ", out_dir)
	get_tree().quit(0)


func _frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("%s/%s_%s.png" % [out_dir, tag, name])
