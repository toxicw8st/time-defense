extends Node

## Rendered QA capture (run WITHOUT --headless):
##   Godot --path . --resolution 1280x720 res://tests/qa_capture.tscn -- out_dir=C:/path tag=desk
## Saves build / tower / citadel / combinations screenshots for visual review.

var out_dir: String = "user://qa"
var tag: String = "desk"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out_dir="):
			out_dir = a.substr(8)
		elif a.begins_with("tag="):
			tag = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out_dir)
	if AnalyticsManager != null:
		AnalyticsManager.suppress_default_persistence = true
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
		hud._toggle_pause_menu()
	if hud.has_method("open_type_guide"):
		hud.open_type_guide("dmg_piercing")
		await _frames(6)
		await _shot("6_type_popover")
	print("QA_CAPTURE_DONE ", out_dir)
	get_tree().quit(0)


func _frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("%s/%s_%s.png" % [out_dir, tag, name])
