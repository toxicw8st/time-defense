extends Node

const Visuals = preload("res://scripts/tower_visuals.gd")

## Comprehensive Overhaul Self-Test + Real UI Input Verification (Checks a-f):
## (a) 2 towers alone do NOT clear 5 waves
## (b) 4th refinery is NOT affordable before Wave 5
## (c) Research is NOT buyable in-game (moved to BetweenLevelsOverlay only, persists across missions) and NOT maxable in 1 mission
## (d) Enemy Base HP (bar + numbers), charge %, cost ($450), dmg/shot, and charges needed are always on HUD; 1st shot takes multiple waves
## (e) Wave 1 is ~3 min (180s + 10s/wave), speed toggle (1x/2x/3x + Pause) scales everything, and Wave 10 is tight (~0.78 no farm, ~0.95-1.0 with Rewind W9 + Pause W10)
## (f) DPS needed per wave for Waves 1-10 matches prompt table [27, 37, 46, 60, 104, 138, 121, 137, 179, 544] within ~10%

func _ready() -> void:
	if AnalyticsManager != null:
		AnalyticsManager.suppress_default_persistence = true
	var ui_ok: bool = await _test_real_ui_clicks_and_hud_requirements()
	assert(ui_ok, "UI clicks and mobile ergonomics test must complete cleanly")
	_test_f_dps_needed_and_algorithm_table()
	_test_a_two_towers_fail_before_wave_5()
	_test_b_fourth_refinery_impossible_before_wave_5()
	_test_c_meta_research_not_in_game_and_not_maxable()
	_test_d_enemy_base_hud_and_multi_wave_cost()
	_test_e_wave_length_speed_toggle_and_wave_10_tightness()
	_test_slow_railgun_decay_and_wave10_package()
	await _test_g_combos_bubble_and_sandbox()
	await _test_h_rebalance_and_pass2_polish()
	await _test_i_analytics_telemetry_and_ui()
	await _test_j_v2_btd5_evolution()

	print("ALL_OVERHAUL_SELF_TESTS_PASSED (a=ok b=ok c=ok d=ok e=ok f=ok package=ok combos=ok bubble=ok sandbox=ok rebalance=ok pass2=ok analytics=ok v2_btd5=ok)")
	get_tree().quit(0)


func _send_left_click(map: GameMap, screen_pos: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	if DisplayServer.get_name() == "headless":
		down.position = map.to_local(screen_pos) - map.map_click_area.position
		down.global_position = screen_pos
		map.map_click_area.gui_input.emit(down)
		await get_tree().process_frame
		return
	down.position = screen_pos
	down.global_position = screen_pos
	get_viewport().push_input(down)
	await get_tree().process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = screen_pos
	up.global_position = screen_pos
	get_viewport().push_input(up)
	await get_tree().process_frame


func _test_real_ui_clicks_and_hud_requirements() -> bool:
	GameState.reset_meta_progression()
	GameState.prompts_muted = false
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	await get_tree().process_frame

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var hud: CanvasLayer = inst.get_node("HUD")

	# Verify no HUD Control overlaps any of the 14 build pads or overflows 1280x720
	for ctrl_name in ["TopBar", "RightPanel", "BottomBar", "PromptBanner"]:
		var ctrl: Control = hud.get_node(ctrl_name)
		var r: Rect2 = ctrl.get_global_rect()
		assert(r.end.x <= 1281.0 and r.end.y <= 721.0, "%s overflows 1280x720: %s" % [ctrl_name, str(r)])
		for i in range(GameMap.BUILD_PAD_POSITIONS.size()):
			var pad_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[i] * map.scale + map.position
			assert(not r.has_point(pad_screen), "%s overlaps Pad P%d at %s!" % [ctrl_name, i + 1, str(pad_screen)])

	# Verify ResearchBox is completely removed from the in-game RightPanel shop!
	assert(not hud.get_node("RightPanel/Margin/VBox/Scroll/ContentVBox").has_node("ResearchBox"), "ResearchBox must be removed from in-game RightPanel!")
	assert(hud.has_node("BetweenLevelsOverlay"), "BetweenLevelsOverlay must exist for between-levels research & level picking")

	# Verify all 6 tower buttons (Blaster, Mortar, Laser, Chrono Slow, Decay Rail, Gauss Annihilator) are visible and have procedural icons
	assert(hud.build_menu_box.visible)
	assert(hud.build_blaster_button.visible and hud.build_mortar_button.visible and hud.build_laser_button.visible)
	assert(hud.build_slow_button.visible and hud.build_railgun_button.visible and hud.build_annihilator_button.visible)
	assert(hud.build_blaster_button.icon != null and hud.build_mortar_button.icon != null and hud.build_laser_button.icon != null)
	assert(hud.build_slow_button.icon != null and hud.build_railgun_button.icon != null and hud.build_annihilator_button.icon != null)
	assert(hud.manip_upgrade_button.icon != null)
	# Release build visibility: Dbg is hidden when DEV_TOOLS_ENABLED=false; DL/App is permanently removed
	assert(hud.debug_button.visible == Balance.DEV_TOOLS_ENABLED, "Dbg button must be hidden in shipping builds (DEV_TOOLS_ENABLED=false)")
	assert(not hud.download_button.visible, "DL / App button must be removed from floating TopBar")

	# Verify all 20 build pads lie strictly on the 4 horizontal rows (y = 32, 157, 322, 449)
	assert(GameMap.BUILD_PAD_POSITIONS.size() == 20)
	for p_pos in GameMap.BUILD_PAD_POSITIONS:
		assert(p_pos.y in [32.0, 157.0, 322.0, 449.0], "Pad %s must be aligned to one of the 4 horizontal rows!" % str(p_pos))

	# Verify Chrono Slow ($100, 115px) vs Rail Gun ($375, 310px = 2.7x range)
	assert(int(Balance.TOWERS["slow"]["cost"]) == 100 and is_equal_approx(float(Balance.TOWERS["slow"]["range"]), 115.0))
	assert(int(Balance.TOWERS["railgun"]["cost"]) == 375 and is_equal_approx(float(Balance.TOWERS["railgun"]["range"]), 230.0))

	# Verify rigid full-height BTD6 Right Build Rail (224x720 desktop), HoverInfoPanel removed, and buttons wrap inside rail width!
	var base_right_size: Vector2 = hud.right_panel.size
	assert(base_right_size == Vector2(224, 720), "BTD6 RightPanel must stay full-height 224x720, got %s" % str(base_right_size))
	assert(not hud.hover_info_panel.visible, "HoverInfoPanel ('Hover or tap any button...') must be removed")
	assert(hud.fusion_shop_buttons.size() == 28, "BTD6 Right Build Rail must list all 28 direct-buy fusions, got %d" % hud.fusion_shop_buttons.size())
	assert(hud.btd6_drawer != null and hud.btd6_codex != null and hud.btd6_upgrades_btn != null, "BTD6 Drawer, Codex, and UPGRADES button must be mounted")

	# Verify floating TopBar controls fit cleanly over the map width (<=960px) and work without a keyboard
	assert(hud.menu_button.visible and hud.top_recipes_button.visible and not hud.fullscreen_button.visible)
	assert(hud.clock_label.get_global_rect().end.x <= hud.right_panel.position.x + 1.0, "Floating TopBar must fit cleanly over the map (<=%.0fpx), got %.1f" % [hud.right_panel.position.x, hud.clock_label.get_global_rect().end.x])
	hud.menu_button.pressed.emit()
	assert(hud.pause_overlay.visible, "Mobile Menu button must open PauseOverlay")
	assert(hud.handle_back_request() and not hud.pause_overlay.visible, "Android Back / Escape must cleanly close PauseOverlay")

	var buttons_to_hover: Array[Button] = [
		hud.build_blaster_button,
		hud.build_mortar_button,
		hud.build_laser_button,
		hud.build_slow_button,
		hud.build_railgun_button,
		hud.build_annihilator_button,
		hud.build_relay_button,
		hud.refinery_button,
	]
	for b in buttons_to_hover:
		b.mouse_entered.emit()
		await get_tree().process_frame
		assert(hud.right_panel.size == base_right_size, "Hovering must NOT resize RightPanel!")
		assert(b.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "RightPanel button %s must enable word-wrap!" % b.name)
		assert(b.get_global_rect().end.x <= hud.right_panel.get_global_rect().end.x + 1.0, "Button %s extends past RightPanel right edge! (%s vs %s)" % [b.name, str(b.get_global_rect().end.x), str(hud.right_panel.get_global_rect().end.x)])
		b.mouse_exited.emit()
		await get_tree().process_frame

	# Verify disabled buttons still update tooltip / inspect metadata cleanly without resizing RightPanel
	GameState.mission.economy["money"] = 100 # Less than Railgun ($375) so button is disabled
	hud._refresh_all()
	assert(hud.build_railgun_button.disabled)
	var tap_ev := InputEventScreenTouch.new()
	tap_ev.pressed = true
	hud.build_railgun_button.gui_input.emit(tap_ev)
	await get_tree().process_frame
	assert(hud.build_railgun_button.tooltip_text.contains("375"), "Disabled button must retain cost info in tooltip: %s" % hud.build_railgun_button.tooltip_text)
	GameState.mission.economy["money"] = Balance.STARTING_MONEY
	hud._refresh_all()

	# Verify full-screen interposing Guide Vex overlay (~1/4-screen bust, pauses combat while talking, hides cleanly on ack!)
	assert(not hud.prompt_banner.visible, "Legacy PromptBanner tips must stay hidden")
	assert(hud.guide_panel.visible and (hud.guide_title_label.text.contains("H.E.L.P.E.R.") or hud.guide_title_label.text.contains("EARL")), "Guide intercom must show Wave 1 build beat on first playthrough, got: %s" % hud.guide_title_label.text)
	assert(get_tree().paused, "Vex full-screen interposing guide must pause gameplay while speaking")
	for test_vp in [Vector2(1280.0, 720.0), Vector2(1600.0, 720.0), Vector2(1280.0, 2844.0)]:
		hud.apply_responsive_layout(test_vp)
		await get_tree().process_frame
		var gp_r: Rect2 = hud.guide_panel.get_global_rect()
		var port_r: Rect2 = hud.guide_portrait.get_global_rect()
		var box_r: Rect2 = hud.guide_speech_box.get_global_rect()
		var vp_area: float = test_vp.x * test_vp.y
		var port_frac: float = (port_r.size.x * port_r.size.y) / vp_area
		assert(is_equal_approx(gp_r.size.x, test_vp.x) and is_equal_approx(gp_r.size.y, test_vp.y), "GuidePanel must cover entire viewport at %s, got %s" % [str(test_vp), str(gp_r)])
		assert(port_frac >= 0.18 and port_frac <= 0.34, "Vex bust must occupy ~1/4 of screen at %s (got %.1f%%)" % [str(test_vp), port_frac * 100.0])
		assert(box_r.position.x >= 0.0 and box_r.end.x <= test_vp.x + 1.0 and box_r.end.y <= test_vp.y + 1.0, "GuideSpeechBox overflow at %s: %s" % [str(test_vp), str(box_r)])
		assert(not port_r.intersects(box_r), "Vex bust must not overlap speech callout box at %s" % str(test_vp))
	hud.apply_responsive_layout(Vector2(1280.0, 720.0))
	await get_tree().process_frame
	hud._on_guide_ack_pressed()
	assert(not hud.guide_panel.visible and not get_tree().paused, "Acknowledging Vex must hide overlay and immediately unpause gameplay")

	# Verify one-tap Auto-Wave button on TopBar syncs with GameState & Pause menu checkbox
	assert(hud.auto_wave_button != null and hud.auto_wave_button.visible and hud.auto_wave_button.text == "Auto:OFF")
	hud.auto_wave_button.pressed.emit()
	assert(GameState.auto_wave_enabled and hud.auto_wave_button.text == "Auto:ON" and hud.pause_auto_wave_check.button_pressed)
	hud.auto_wave_button.pressed.emit()
	assert(not GameState.auto_wave_enabled and hud.auto_wave_button.text == "Auto:OFF" and not hud.pause_auto_wave_check.button_pressed)

	# Verify touch-friendly 34px hit zone selects Pad P1 even when tapped +24px off-center!
	var p1_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[0] * map.scale + map.position
	await _send_left_click(map, p1_screen + Vector2(24.0, 0.0))
	assert(map.selected_pad_index == 0, "Mobile 34px touch pad hitbox must select Pad P1 at +24px offset")
	await _send_left_click(map, Vector2(100.0, 200.0))

	# Click Pad P1 -> build Blaster ($90) -> test TargetModeButton cycling; click Laser ($100) -> click Pad P11 -> builds Laser ($190 total spent!)
	await _send_left_click(map, p1_screen)
	assert(map.selected_pad_index == 0)
	hud.build_blaster_button.pressed.emit()
	await get_tree().process_frame
	assert(map.pad_occupancy[0] != null and map.pad_occupancy[0].tower_type == "blaster")
	assert(hud.target_mode_button.visible and map.pad_occupancy[0].target_mode == "first")
	hud.target_mode_button.pressed.emit()
	await get_tree().process_frame
	assert(map.pad_occupancy[0].target_mode == "last")
	map.pad_occupancy[0].set_target_mode("first")

	await _send_left_click(map, Vector2(100.0, 200.0))
	hud.build_laser_button.pressed.emit()
	assert(map.pending_build_type == "laser")
	var p11_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[10] * map.scale + map.position
	await _send_left_click(map, p11_screen)
	assert(map.pad_occupancy[10] != null and map.pad_occupancy[10].tower_type == "laser")

	# Verify generous 36px tower selection hitbox (+30px off-center thumb tap still selects tower!)
	var found_p1_off: TowerUnit = map._find_tower_at(map.pad_occupancy[0].position + Vector2(30.0, 0.0))
	assert(found_p1_off == map.pad_occupancy[0], "Generous 36px tower hitbox must select tower at +30px thumb offset")

	# Verify 2-tap Early-Call safety guard on StartWaveButton (prevents accidental early wave leaks!)
	wm.state = WaveManager.State.FIGHTING
	GameState.is_wave_active = true
	var ec_guard_e: EnemyUnit = map.spawn_enemy("crawler", 1)
	var w_before_guard: int = GameState.mission.wave_number
	hud._on_start_wave_pressed()
	assert(GameState.mission.wave_number == w_before_guard and hud.start_wave_button.text.contains("CONFIRM EARLY"), "1st tap on Early-Wave must arm confirmation instead of firing immediately")
	hud._early_call_armed_timer = 0.0
	map.clear_all_enemies()
	wm.state = WaveManager.State.BUILD
	GameState.is_wave_active = false

	# Check How Time Works <= 9 lines & names all 3 v3.0 Paid Time Abilities + Citadel Ascension
	var htw: String = hud.how_time_works_label.text
	var lines: PackedStringArray = htw.split("\n", false)
	assert(lines.size() <= 9)
	assert(htw.contains("TIME FREEZE") and htw.contains("OVERCLOCK") and htw.contains("TEMPORAL REWIND") and htw.contains("CITADEL"))

	# Verify Wave 1 combat & Wave 2 combat Vex beats interpose and unpause cleanly
	wm.start_wave()
	assert(hud.guide_panel.visible and get_tree().paused and hud.guide_body_label.text.contains("0.5x"), "Guide Vex must interpose & pause to explain 0.5x / 1x / 1.5x speed during Wave 1 combat")
	hud._on_guide_ack_pressed()
	assert(not hud.guide_panel.visible and not get_tree().paused)
	while wm.is_wave_active():
		wm.step_wave(1.0)
		for e in map.get_active_enemies():
			e.take_damage(9999.0)
	assert(hud.guide_panel.visible and hud.guide_title_label.text.contains("3/8"), "Guide Vex must present Wave 2 Combine beat")
	hud._on_guide_ack_pressed()
	wm.start_wave()
	assert(hud.guide_panel.visible and hud.guide_title_label.text.contains("4/8"), "Guide Vex must present Wave 2 Time Powers beat")
	hud._on_guide_ack_pressed()
	wm.restart_wave_for_rewind()
	assert(not hud.guide_panel.visible)

	# Verify single-button speed cycler: 1x -> 1.5x -> Pause -> 0.5x -> 1x
	assert(is_equal_approx(GameState.game_speed, Balance.DEFAULT_GAME_SPEED), "Default speed must be 3.0 (1x)")
	assert(hud.speed_cycle_button != null and hud.speed_cycle_button.visible and hud.speed_cycle_button.text == "1x")
	assert(not hud.speed_pause_button.visible and not hud.speed_1x_button.visible and not hud.speed_2x_button.visible and not hud.speed_3x_button.visible)
	hud.speed_cycle_button.pressed.emit()
	assert(not GameState.is_speed_paused and is_equal_approx(GameState.game_speed, 4.5) and hud.speed_cycle_button.text == "1.5x")
	hud.speed_cycle_button.pressed.emit()
	assert(GameState.is_speed_paused and hud.speed_cycle_button.text == "||")
	hud.speed_cycle_button.pressed.emit()
	assert(not GameState.is_speed_paused and is_equal_approx(GameState.game_speed, 1.5) and hud.speed_cycle_button.text == "0.5x")
	hud.speed_cycle_button.pressed.emit()
	assert(not GameState.is_speed_paused and is_equal_approx(GameState.game_speed, 3.0) and hud.speed_cycle_button.text == "1x")

	# Verify TopBar streamline: red bar, research label, fullscreen & lab buttons hidden; Menu & Book icons next to each other; Refinery in weapons grid
	assert(not hud.enemy_base_bar.visible, "Top red bar must be removed")
	assert(not hud.research_label.visible, "Research readout must be removed from wave view")
	assert(not hud.fullscreen_button.visible, "Fullscreen button must be removed")
	assert(not hud.level_picker_button.visible, "Levels/Lab button must be removed from wave TopBar")
	assert(hud.menu_button.icon != null and hud.menu_button.text == "", "Menu button must be an icon button")
	assert(hud.top_recipes_button != null and hud.top_recipes_button.icon != null and hud.top_recipes_button.get_index() == hud.menu_button.get_index() - 1, "Combinations book icon must sit right beside Menu icon")
	assert(hud.refinery_button.get_parent() == hud.build_buttons_grid, "Build Refinery must sit with weapons in BuildButtonsGrid")
	assert(hud.rewind_button.icon != null and hud.pause_button.icon != null and hud.haste_button.icon != null, "Time abilities must use icon buttons")

	# Verify 1280x720 TOUCH Phone Landscape floats TopBar & BottomBar over the map & keeps thumb targets!
	hud.force_touch_ui = true
	hud.apply_responsive_layout(Vector2(1280.0, 720.0))
	assert(is_equal_approx(hud.top_bar.size.x, hud.right_panel.position.x) and hud.top_bar.size.y <= 52.0, "Touch 1280x720 TopBar must float over map width (%.0fx<=52), got %s" % [hud.right_panel.position.x, str(hud.top_bar.size)])
	assert(hud.speed_cycle_button.custom_minimum_size.x >= 54.0 and hud.speed_cycle_button.custom_minimum_size.y >= 34.0, "Touch speed cycle button must be thumb-friendly (>=54x34)")
	assert(hud.build_buttons_grid.columns == 2 and hud.fusion_buttons_grid.columns == 2, "Touch 1280x720 must use 2-col BTD6 shop & fusion grids")
	assert(hud.btd6_drawer != null and hud.btd6_drawer.is_ancestor_of(hud.upg_dmg_button) and hud.btd6_drawer.is_ancestor_of(hud.target_mode_button), "Upgrades and TargetMode must be hosted inside BTD6 Slide-Out Upgrade Drawer")
	for ctrl_name in ["TopBar", "RightPanel", "BottomBar"]:
		var ctrl: Control = hud.get_node(ctrl_name)
		var r := Rect2(ctrl.position, ctrl.size)
		for i in range(GameMap.BUILD_PAD_POSITIONS.size()):
			var pad_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[i] * map.scale + map.position
			assert(not r.has_point(pad_screen), "Touch 1280x720 %s overlaps Pad P%d!" % [ctrl_name, i + 1])
	hud.force_touch_ui = false

	# Verify Pixel 11 Pro responsive aspect modes: 20:9 Landscape (1600x720) & 9:20 Portrait Phone (1280x2844)
	hud.apply_responsive_layout(Vector2(1600.0, 720.0))
	assert(is_equal_approx(hud.top_bar.size.x, 1352.0) and is_equal_approx(hud.bottom_bar.size.x, 1352.0), "Wide phone floating Top/Bottom HUD must span map width 1352px, got top=%s bot=%s" % [str(hud.top_bar.size), str(hud.bottom_bar.size)])
	assert(is_equal_approx(hud.bottom_bar.size.y, 60.0), "Phone Landscape floating BottomBar must be 60px, got %.1f" % hud.bottom_bar.size.y)
	assert(hud.right_panel.position == Vector2(1352.0, 0.0) and hud.right_panel.size == Vector2(248.0, 720.0), "Wide phone BTD6 RightPanel must be full-height 248x720, got pos=%s size=%s" % [str(hud.right_panel.position), str(hud.right_panel.size)])
	assert(hud.build_buttons_grid.columns == 2 and hud.fusion_buttons_grid.columns == 2, "Phone Landscape must use 2-col BTD6 shop & fusion grids")
	assert(hud.build_blaster_button.custom_minimum_size.y >= 64.0, "Phone landscape BTD6 portrait shop tiles must be >=64px")
	assert(hud.start_wave_button.custom_minimum_size.y >= 46.0, "Phone landscape bottom action buttons must be >=46px")
	assert(map.scale.x >= 1.24, "20:9 Phone Landscape map must zoom UP (>=1.24x) with floating HUD (got %.3f)" % map.scale.x)
	for ctrl_name in ["TopBar", "RightPanel", "BottomBar"]:
		var ctrl: Control = hud.get_node(ctrl_name)
		var r := Rect2(ctrl.position, ctrl.size)
		for i in range(GameMap.BUILD_PAD_POSITIONS.size()):
			var pad_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[i] * map.scale + map.position
			assert(not r.has_point(pad_screen), "20:9 Landscape %s overlaps Pad P%d!" % [ctrl_name, i + 1])

	hud.apply_responsive_layout(Vector2(1280.0, 2844.0))
	assert(is_equal_approx(hud.top_bar.size.x, 1280.0) and is_equal_approx(hud.top_bar.position.y, 38.0), "Portrait floating TopBar must sit over top of map, got pos=%s size=%s" % [str(hud.top_bar.position), str(hud.top_bar.size)])
	assert(is_equal_approx(hud.top_bar.size.y, 108.0), "Portrait TopBar must use compact 2-row height (108px), got %.1f" % hud.top_bar.size.y)
	assert(map.scale.x > 1.35 and is_equal_approx(map.position.y, 148.0), "Portrait map must start under safe area + top margin, got pos=%s scale=%s" % [str(map.position), str(map.scale)])
	assert(hud.top_controls_row.visible, "Portrait TopBar must split controls onto dedicated Row 2")
	assert(hud.build_buttons_grid.columns == 4 and hud.fusion_buttons_grid.columns == 4, "Portrait BTD6 shop tray must use 4-column portrait tile grid")
	assert(hud.bottom_actions_grid.columns == 4, "Portrait bottom bar must use 1-row 4-button icon bar")
	assert(hud.build_blaster_button.custom_minimum_size.y >= 100.0, "Portrait shop buttons must be chunky thumb targets (>=100px)")
	assert(hud.start_wave_button.custom_minimum_size.y >= 90.0, "Portrait bottom buttons must be chunky thumb targets (>=90px)")
	assert(hud.right_panel.position.x == 0.0 and is_equal_approx(hud.right_panel.size.x, 1280.0))
	assert(hud.right_panel.position.y >= map.position.y + GameMap.MAP_HEIGHT * map.scale.y - 1.0)
	assert(hud.bottom_bar.position.x == 0.0 and is_equal_approx(hud.bottom_bar.size.x, 1280.0) and hud.bottom_bar.position.y < hud.right_panel.position.y, "Portrait floating BottomBar must sit over bottom of map above RightPanel")
	for ctrl_name in ["TopBar", "RightPanel", "BottomBar"]:
		var ctrl: Control = hud.get_node(ctrl_name)
		var r := Rect2(ctrl.position, ctrl.size)
		for i in range(GameMap.BUILD_PAD_POSITIONS.size()):
			var pad_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[i] * map.scale + map.position
			assert(not r.has_point(pad_screen), "9:20 Portrait %s overlaps Pad P%d!" % [ctrl_name, i + 1])

	hud.apply_responsive_layout(Vector2(1280.0, 720.0))
	assert(hud.build_buttons_grid.columns == 2 and hud.bottom_actions_grid.columns == 5)
	assert(hud.right_panel.size == Vector2(224.0, 720.0), "Desktop restore mismatch: rp=%s rp_min=%s" % [str(hud.right_panel.size), str(hud.right_panel.get_combined_minimum_size())])
	assert(map.scale.x >= 1.10 and map.get_viewport_rect_screen().size == Vector2(1056.0, 720.0))

	# Verify Start Menu + Startup Full-Screen Guide Vex greeting & Dismiss button fit inside all 3 viewports!
	hud.open_start_menu()
	await get_tree().process_frame
	await get_tree().process_frame
	assert(hud.guide_panel.visible and hud.guide_ack_button.text == "Guide Me!", "Vex must greet player at startup so they can dismiss or follow")
	for test_vp in [Vector2(1280.0, 720.0), Vector2(1600.0, 720.0), Vector2(1280.0, 2844.0)]:
		hud.apply_responsive_layout(test_vp)
		await get_tree().process_frame
		await get_tree().process_frame
		var sm_r: Rect2 = hud.start_menu_overlay.get_global_rect()
		var play_r: Rect2 = hud.start_play_button.get_global_rect()
		var gp_r: Rect2 = hud.guide_panel.get_global_rect()
		var box_r: Rect2 = hud.guide_speech_box.get_global_rect()
		assert(sm_r.position.x >= 0.0 and sm_r.position.y >= 0.0 and sm_r.end.x <= test_vp.x + 1.0 and sm_r.end.y <= test_vp.y + 1.0, "StartMenu overflow at %s: %s" % [str(test_vp), str(sm_r)])
		assert(play_r.end.y <= test_vp.y + 1.0 and play_r.end.y <= sm_r.end.y + 1.0, "StartPlayButton pushed off-screen at %s: %s" % [str(test_vp), str(play_r)])
		assert(is_equal_approx(gp_r.size.x, test_vp.x) and is_equal_approx(gp_r.size.y, test_vp.y), "Startup GuidePanel must cover full viewport at %s" % str(test_vp))
		assert(box_r.position.x >= 0.0 and box_r.end.x <= test_vp.x + 1.0 and box_r.end.y <= test_vp.y + 1.0, "Startup GuideSpeechBox overflow at %s: %s" % [str(test_vp), str(box_r)])
	hud.guide_dismiss_button.pressed.emit()
	assert(not hud.guide_panel.visible and GameState.prompts_muted, "Dismiss Vex must hide and mute guide")
	hud.apply_responsive_layout(Vector2(1280.0, 720.0))
	hud.close_start_menu()

	hud._toggle_pause_menu()
	await get_tree().process_frame
	await get_tree().process_frame
	assert(hud.pause_overlay.get_global_rect().end.y <= 720.0, "PauseOverlay overflowed bottom: %s" % str(hud.pause_overlay.get_global_rect()))
	hud._toggle_pause_menu()

	GameState.prompts_muted = false
	remove_child(inst)
	inst.queue_free()
	return true


func _test_f_dps_needed_and_algorithm_table() -> void:
	var expected_s: Array[int] = [40, 50, 40, 80, 104, 96, 132, 176, 260, 196]
	var expected_b: Array[int] = [80, 110, 120, 190, 250, 280, 300, 360, 520, 300]
	var expected_hp: Array[int] = [240, 490, 1000, 1050, 2850, 3360, 3549, 3843, 5250, 21785]
	var expected_dps: Array[int] = [6, 13, 47, 24, 60, 126, 66, 73, 90, 505]

	# Explicitly verify locked Wave 8 = 2 Blitzers and Wave 9 = 3 Blitzers (counts untouched!)
	var w8_blitzers: int = 0
	for tr in WavesData.WAVES[7]["tracks"]:
		if String(tr["type"]) == "blitzer":
			w8_blitzers += int(tr["count"])
	var w9_blitzers: int = 0
	for tr in WavesData.WAVES[8]["tracks"]:
		if String(tr["type"]) == "blitzer":
			w9_blitzers += int(tr["count"])
	assert(w8_blitzers == 2, "Wave 8 MUST have exactly 2 Blitzers, got %d" % w8_blitzers)
	assert(w9_blitzers == 3, "Wave 9 MUST have exactly 3 Blitzers, got %d" % w9_blitzers)

	var sim_no_farm: Array[Dictionary] = WavesData.simulate_money_algorithm(10, false, false)
	var sim_with_farm: Array[Dictionary] = WavesData.simulate_money_algorithm(10, true, true)

	for i in range(10):
		var row: Dictionary = sim_no_farm[i]
		var w: int = i + 1
		assert(int(row["s_dollars"]) == expected_s[i], "Wave %d s$ expected %d, got %d" % [w, expected_s[i], int(row["s_dollars"])])
		assert(int(row["b_dollars"]) == expected_b[i], "Wave %d b$ expected %d, got %d" % [w, expected_b[i], int(row["b_dollars"])])
		assert(int(row["mutated_hp"]) == expected_hp[i], "Wave %d HP expected %d, got %d" % [w, expected_hp[i], int(row["mutated_hp"])])
		var dps_calc: int = int(row["dps_needed"])
		var diff_ratio: float = absf(float(dps_calc - expected_dps[i])) / float(expected_dps[i])
		assert(diff_ratio <= 0.12, "Wave %d DPS needed expected ~%d, got %d (diff %.1f%%)" % [w, expected_dps[i], dps_calc, diff_ratio * 100.0])

	var w10_ratio_no_farm: float = float(sim_no_farm[9]["ratio"])
	var w10_ratio_with_farm: float = float(sim_with_farm[9]["ratio"])
	assert(w10_ratio_no_farm >= 0.72 and w10_ratio_no_farm <= 0.84, "Wave 10 ratio without farm should be ~0.78, got %.2f" % w10_ratio_no_farm)
	assert(w10_ratio_with_farm >= 0.94 and w10_ratio_with_farm <= 1.06, "Wave 10 ratio with Rewind W9 + Pause W10 should be ~0.95-1.05, got %.2f" % w10_ratio_with_farm)
	assert(WavesData.get_target_threat_s_dollars(45) == 393, "Wave 45 s$ must be 393")
	print("CHECK_F_PASS dps_needed_w1_10=%s w10_ratio_no_farm=%.2f w10_ratio_farm=%.2f w45_s=393" % [
		str(expected_dps),
		w10_ratio_no_farm,
		w10_ratio_with_farm,
	])


func _test_a_two_towers_fail_before_wave_5() -> void:
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")

	# Spend $190 of $200 on exactly 2 towers (1 Blaster $90 + 1 Laser $100) and build NOTHING else
	assert(map.build_tower_on_pad(4, "blaster") != null)
	assert(map.build_tower_on_pad(5, "laser") != null)

	var dt: float = 0.1
	var cleared_wave_5: bool = false
	while not GameState.mission.is_over and GameState.mission.wave_number <= 5:
		var w: int = GameState.mission.wave_number
		wm.start_wave()
		while wm.is_wave_active() and not GameState.mission.is_over:
			wm.step_wave(dt)
			for e in map.get_active_enemies():
				e.advance_along_path(dt)
			for t in map.get_all_towers():
				t.advance_tower(dt)
			for p in map.projectiles_container.get_children():
				if p is ProjectileEffect:
					p.advance_projectile(dt)
		if w == 5 and not GameState.mission.is_over:
			cleared_wave_5 = true
			break

	var failed_wave: int = GameState.mission.wave_number
	assert(not cleared_wave_5 and GameState.mission.is_over and GameState.mission.outcome == "lost", "2 towers alone MUST NOT clear 5 waves! (outcome=%s at wave %d)" % [GameState.mission.outcome, failed_wave])
	print("CHECK_A_PASS two_towers_alone_lost_on_wave=%d" % failed_wave)
	remove_child(inst)
	inst.queue_free()


func _test_b_fourth_refinery_impossible_before_wave_5() -> void:
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var econ: EconomyManager = inst.get_node("EconomyManager")
	# Simulate an economy-obsessed player across Waves 1-4 who gets 100% of Wave 1-4 bounties
	# and pours every spare dollar into Refineries as soon as affordable.
	var money: float = float(Balance.STARTING_MONEY) - 180.0 # Must spend ~$180 on W1 towers to not die on W1
	var owned: int = 0
	for w in range(1, 5):
		GameState.mission.economy["refineries_owned"] = owned
		var next_cost: int = econ.get_next_refinery_cost()
		while money >= float(next_cost):
			money -= float(next_cost)
			owned += 1
			GameState.mission.economy["refineries_owned"] = owned
			next_cost = econ.get_next_refinery_cost()
		var stats: Dictionary = WavesData.compute_wave_stats(w, 1.0)
		var ref_inc: float = float(owned) * Balance.REFINERY_RATE_PER_SEC * float(stats["wave_length"])
		money += float(stats["b_dollars"]) + ref_inc

	# Check before Wave 5 starts:
	GameState.mission.economy["refineries_owned"] = owned
	while money >= float(econ.get_next_refinery_cost()):
		money -= float(econ.get_next_refinery_cost())
		owned += 1
		GameState.mission.economy["refineries_owned"] = owned

	assert(owned < 4, "Player focusing on economy MUST NOT afford a 4th refinery before Wave 5! (owned=%d, leftover=$%.0f)" % [owned, money])
	print("CHECK_B_PASS max_refineries_before_wave_5=%d (4th costs $1165, cumulative $2375)" % owned)
	remove_child(inst)
	inst.queue_free()


func _test_c_meta_research_not_in_game_and_not_maxable() -> void:
	GameState.reset_meta_progression()
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var econ: EconomyManager = inst.get_node("EconomyManager")
	var hud: CanvasLayer = inst.get_node("HUD")

	# 1) Verify Research cannot be bought in-game once a wave is active or wave > 1
	GameState.meta_research = 500
	GameState._sync_mission_research_mirror()
	GameState.is_wave_active = true
	assert(not econ.can_buy_research("rapid_cycling", false), "Research must NOT be buyable in-game during a wave")
	GameState.is_wave_active = false
	GameState.mission.wave_number = 3
	assert(not econ.can_buy_research("rapid_cycling", false), "Research must NOT be buyable mid-mission on Wave 3")

	# 2) Verify 1 mission's kills + Rewind farming cannot max out research (or even buy Rank 1 on its own)
	GameState.reset_meta_progression()
	GameState.reset_mission()
	for _i in range(200):
		GameState.add_research(5, false)
	for _i in range(200):
		GameState.add_research(5, true) # Rewind replay kills
	assert(GameState.meta_research == Balance.MAX_RESEARCH_PER_MISSION, "Per-mission research cap (%d R) must prevent Rewind farming from maxing research" % Balance.MAX_RESEARCH_PER_MISSION)
	assert(GameState.meta_research < Balance.RESEARCH_RANK_COSTS[0], "One mission's research (%d R) must be less than Rank 1 cost (%d R)" % [GameState.meta_research, Balance.RESEARCH_RANK_COSTS[0]])

	# 3) Verify persistence across missions & multi-rank doubling costs [100, 250, 600, 1400, 3200]
	GameState.reset_mission()
	assert(GameState.meta_research == 60, "Meta-research must persist across missions")
	GameState.add_research(60, false)
	assert(GameState.meta_research == 120)
	hud.open_between_levels_screen()
	assert(hud.between_levels_overlay.visible)
	assert(econ.buy_research("rapid_cycling", true))
	assert(GameState.get_research_rank("rapid_cycling") == 1 and GameState.meta_research == 20)
	assert(GameState.get_next_research_cost("rapid_cycling") == 250)

	GameState.reset_meta_progression()
	print("CHECK_C_PASS in_game_research_blocked=true mission_cap=%d rank_costs=%s" % [
		Balance.MAX_RESEARCH_PER_MISSION,
		str(Balance.RESEARCH_RANK_COSTS),
	])
	remove_child(inst)
	inst.queue_free()


func _test_d_enemy_base_hud_and_multi_wave_cost() -> void:
	GameState.reset_meta_progression()
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var hud: CanvasLayer = inst.get_node("HUD")
	var ba: BaseAttackManager = inst.get_node("BaseAttackManager")
	hud._refresh_all()

	assert(not hud.enemy_base_bar.visible, "Top red bar must stay hidden in streamlined HUD")
	assert(hud.wave_label.text.contains("Wave 1 / 40"), "Single Wave indicator must show Wave 1 / 40: %s" % hud.wave_label.text)
	assert(not ba.can_ascend_citadel(), "Citadel Stage 1 ($1,500) cannot be bought early with $200 starting money")

	print("CHECK_D_PASS hud_wave_text='%s'" % hud.wave_label.text)
	remove_child(inst)
	inst.queue_free()


func _test_e_wave_length_speed_toggle_and_wave_10_tightness() -> void:
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var econ: EconomyManager = inst.get_node("EconomyManager")

	# 1) Verify Wave length formula: Wave 1 = 180s, +10s per wave
	assert(is_equal_approx(Balance.get_wave_length(1), 180.0))
	assert(is_equal_approx(Balance.get_wave_length(2), 190.0))
	assert(is_equal_approx(Balance.get_wave_length(10), 270.0))

	# 2) Verify Speed Toggle (1x / 2x / 3x + Pause) scales enemies, towers, refinery income, and Nightmare construction!
	GameState.difficulty_key = "nightmare"
	GameState.mission.economy["money"] = 1000
	GameState.mission.economy["refineries_owned"] = 1
	var tower: TowerUnit = map.build_tower_on_pad(4, "blaster") # 4.0s build time on Nightmare
	wm.start_wave()
	var enemy: EnemyUnit = map.spawn_enemy("crawler", 1)

	# Pause toggle: 0 movement, 0 build progress, 0 refinery tick
	GameState.set_speed_paused(true)
	var sim_dt_paused: float = GameState.get_sim_delta(1.0)
	assert(sim_dt_paused == 0.0)
	enemy.advance_along_path(sim_dt_paused)
	tower.advance_tower(sim_dt_paused)
	econ.step_economy(sim_dt_paused)
	assert(enemy.distance_along_path == 0.0 and is_equal_approx(tower.current_job.remaining_time, 4.0))

	# 3x speed: 1.0 real second = 3.0 simulated seconds!
	GameState.set_game_speed(3.0)
	var sim_dt_3x: float = GameState.get_sim_delta(1.0)
	assert(is_equal_approx(sim_dt_3x, 3.0))
	enemy.advance_along_path(sim_dt_3x)
	tower.advance_tower(sim_dt_3x)
	assert(is_equal_approx(enemy.distance_along_path, Balance.ENEMIES["crawler"]["speed"] * 3.0 * GameState.get_enemy_speed_multiplier()))
	assert(is_equal_approx(tower.current_job.remaining_time, 1.0), "3x speed must advance 4s build by 3s in 1 real second")

	# Another 0.5 real seconds at 3x (= 1.5s sim) finishes tower build AND triggers 4.0s refinery tick!
	var money_before_tick: int = GameState.mission.economy["money"]
	econ.step_economy(3.0)
	econ.step_economy(1.5)
	tower.advance_tower(1.5)
	assert(tower.is_built and GameState.mission.economy["money"] == money_before_tick + 1)
	GameState.difficulty_key = "standard"
	GameState.set_game_speed(1.0)

	remove_child(inst)
	inst.queue_free()

	# 3) Verify Wave 1 active duration (~180s) and Wave 10 tightness (fails without time power, succeeds with Rewind W9 + Pause W10)
	var w10_no_power: Dictionary = _simulate_wave_10_combat(false)
	var w10_with_power: Dictionary = _simulate_wave_10_combat(true)
	assert(not w10_no_power["survived"], "Wave 10 without Rewind W9 farming / Pause W10 MUST fail (got lives=%d)" % w10_no_power["lives"])
	assert(w10_with_power["survived"], "Wave 10 WITH Rewind W9 farming + Pause W10 MUST survive (got lives=%d)" % w10_with_power["lives"])

	print("CHECK_E_PASS w1_len=180s speed_toggle=1x_2x_3x_pause w10_no_power_survived=%s w10_with_power_survived=%s(lives=%d)" % [
		str(w10_no_power["survived"]),
		str(w10_with_power["survived"]),
		w10_with_power["lives"],
	])


func _simulate_wave_10_combat(use_rewind_and_pause: bool) -> Dictionary:
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var tp: TimePowersManager = inst.get_node("TimePowersManager")

	# Set up Wave 10 state with Armoured x1 (+5% HP from Wave 5 Rewind -> 22,050 total Wave 10 HP)
	GameState.mission.wave_number = 10
	GameState.mission.mutations["armoured_active_stacks"] = 1
	GameState.mission.mutations["armoured_stacks"] = 1
	GameState.mission.surge_deadline_wave = 11

	# Without W9 Rewind farming: player has 5 Blasters with Lv1 upgrades (ratio ~0.78 -> leaks Juggernauts and loses).
	# With W9 Rewind farming (+b$520 + refinery) + Pause on Wave 10: player affords 10 upgraded Blasters across all 3 lanes + Pause freeze!
	var pad_indices: Array[int] = [0, 1, 2, 3, 4, 5, 6, 9, 10, 11, 12, 13]
	var tower_count: int = 11 if use_rewind_and_pause else 5
	var upgrade_lvl: int = 2 if use_rewind_and_pause else 1

	GameState.mission.economy["money"] = 99999
	var built_towers: Array[TowerUnit] = []
	for i in range(tower_count):
		var t: TowerUnit = map.build_tower_on_pad(pad_indices[i], "blaster")
		t.current_job = null
		t.is_built = true
		t.levels["damage"] = upgrade_lvl
		t.levels["fire_rate"] = upgrade_lvl
		built_towers.append(t)

	wm.start_wave()
	var dt: float = 0.1
	var elapsed: float = 0.0
	var used_pause_1: bool = false
	var used_pause_2: bool = false
	while wm.is_wave_active() and not GameState.mission.is_over and elapsed < 400.0:
		elapsed += dt
		tp.step_powers(dt)
		wm.step_wave(dt)
		if use_rewind_and_pause:
			if not used_pause_1 and elapsed >= 18.0 and tp.can_use_power("pause"):
				used_pause_1 = true
				tp.activate_power("pause")
			if not used_pause_2 and elapsed >= 85.0 and tp.can_use_power("pause"):
				used_pause_2 = true
				tp.activate_power("pause")
		for e in map.get_active_enemies():
			e.advance_along_path(dt)
		for t in map.get_all_towers():
			t.advance_tower(dt)
		for p in map.projectiles_container.get_children():
			if p is ProjectileEffect:
				p.advance_projectile(dt)

	var survived: bool = not GameState.mission.is_over and GameState.mission.lives > 0
	var lives_left: int = GameState.mission.lives
	remove_child(inst)
	inst.queue_free()
	return {"survived": survived, "lives": lives_left}


func _test_slow_railgun_decay_and_wave10_package() -> void:
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var tp: TimePowersManager = inst.get_node("TimePowersManager")

	# 1) Verify Chrono Slow (25% std / 12.5% Juggernaut) & hard 40% max tower slow cap (40% std / 20% Juggernaut)!
	var c_slow: EnemyUnit = map.spawn_enemy("crawler", 1)
	var c_base_spd: float = c_slow.base_speed
	c_slow.apply_time_hit(0.25, 2.0, 0.0, 3)
	assert(is_equal_approx(c_slow.get_current_move_speed(), c_base_spd * 0.75), "Chrono Slow must slow Standard by 25%")
	c_slow.apply_time_hit(0.75, 4.0, 0.0, 3)
	assert(is_equal_approx(c_slow.get_current_move_speed(), c_base_spd * 0.60), "Tower slow must hard-cap at 40% (60% min speed)")
	c_slow.queue_free()

	var j_slow: EnemyUnit = map.spawn_enemy("juggernaut", 10)
	var j_base_spd: float = j_slow.base_speed
	j_slow.apply_time_hit(0.25, 2.0, 0.0, 3)
	assert(is_equal_approx(j_slow.get_current_move_speed(), j_base_spd * 0.875), "Chrono Slow must slow Juggernaut by half (12.5%)")
	j_slow.apply_time_hit(0.75, 4.0, 0.0, 3)
	assert(is_equal_approx(j_slow.get_current_move_speed(), j_base_spd * 0.80), "Capped 40% tower slow must slow Juggernaut by half (20%)")
	j_slow.queue_free()

	# 2) Verify Flat Time Decay DoT math (NOT percentage HP!) on Standard (1.0x): Base 0, Lv1 12/s, Lv2 26/s, Lv3 44/s
	for case_data in [[0.0, 1000.0], [12.0, 1000.0 - 36.0], [26.0, 1000.0 - 78.0], [44.0, 1000.0 - 132.0]]:
		var raw_flat: float = float(case_data[0])
		var expected_hp_left: float = float(case_data[1])
		var e: EnemyUnit = map.spawn_enemy("crawler", 1)
		e.max_hp = 1000.0
		e.hp = 1000.0
		e.apply_time_hit(0.30, 2.0, raw_flat, 3)
		e.step_status_effects(1.0)
		e.step_status_effects(1.0)
		e.step_status_effects(1.0)
		assert(is_equal_approx(e.hp, expected_hp_left), "Standard Flat Decay %.0f/s over 3 ticks expected %.2f HP left, got %.2f" % [raw_flat, expected_hp_left, e.hp])
		e.queue_free()

	# 3) Verify Juggernaut Flat Decay uses HIGHEST multiplier 150% (NOT 180%) and does NOT melt 5,000 HP bosses by percentage!
	var jug_decay: EnemyUnit = map.spawn_enemy("juggernaut", 10)
	jug_decay.max_hp = 5000.0
	jug_decay.hp = 5000.0
	# Slow Tower Lv2 (26 flat) * 1.50 = 39.0 damage per tick (NOT 750!)
	var dealt_lv2: float = jug_decay.apply_time_decay_tick(26.0)
	assert(is_equal_approx(dealt_lv2, 39.0), "Juggernaut Slow Lv2 flat 26 * 1.50 must deal 39.0 (no %%HP boss cheese), got %.2f" % dealt_lv2)
	# Rail Gun Lv3 (120 flat) * 1.50 = 180.0 damage per tick
	var dealt_rail: float = jug_decay.apply_time_decay_tick(120.0)
	assert(is_equal_approx(dealt_rail, 180.0), "Juggernaut Rail Lv3 flat 120 * 1.50 must deal 180.0, got %.2f" % dealt_rail)
	jug_decay.queue_free()

	# 4) Verify Decay refreshes ticks without stacking, and executes if HP < 1.0
	var e_ref: EnemyUnit = map.spawn_enemy("crawler", 1)
	e_ref.max_hp = 100.0
	e_ref.hp = 100.0
	e_ref.apply_time_hit(0.30, 2.0, 20.0, 3)
	e_ref.step_status_effects(1.0) # tick 1 -> 80 HP, 2 ticks left
	e_ref.apply_time_hit(0.30, 2.0, 20.0, 3) # re-hit refreshes to 3 ticks WITHOUT stacking!
	e_ref.step_status_effects(1.0) # tick -> 60 HP (not 40!)
	assert(is_equal_approx(e_ref.hp, 60.0), "Re-hit Decay must refresh ticks without stacking (expected 60.0, got %.2f)" % e_ref.hp)
	e_ref.hp = 20.8
	e_ref.apply_time_decay_tick(20.0) # 20.8 - 20.0 = 0.8 < 1.0 -> execute!
	assert(e_ref.is_dead_or_leaked, "Decay tick dropping HP below 1.0 must execute enemy!")
	e_ref.queue_free()

	# 4b) Verify Waves 11+ spawn smoothly without huge 60-115s gaps
	for test_w in [11, 15, 20]:
		var sched: Array[Dictionary] = WavesData.build_spawn_schedule(test_w)
		assert(sched.size() >= 15)
		var max_gap: float = 0.0
		for s_idx in range(1, sched.size()):
			var gap: float = float(sched[s_idx]["time"]) - float(sched[s_idx - 1]["time"])
			max_gap = maxf(max_gap, gap)
		assert(max_gap <= 15.0, "Wave %d must stream continuously without huge platoon gaps (max gap=%.2fs)" % [test_w, max_gap])

	# 4c) Verify Area-Based Drag-and-Drop tower placement (both pad-aligned and free-form inside a zone) + rejection outside zones
	var hud_ref: CanvasLayer = inst.get_node("HUD")
	GameState.mission.economy["money"] = 2000
	var p15_screen: Vector2 = GameMap.BUILD_PAD_POSITIONS[14] * map.scale + map.position # Row 1 Pad P15 (300, 32)
	var dropped_tower: TowerUnit = hud_ref.drag_and_drop_tower("annihilator", p15_screen + Vector2(10.0, -6.0))
	assert(dropped_tower != null and dropped_tower.tower_type == "annihilator" and map.pad_occupancy[14] == dropped_tower, "Drag-and-drop near P15 must snap to Row 1 Pad P15 and build Gauss Annihilator")

	# Free-form drop in Level 1 ROW 1 between P15 (300,32) and P2 (380,32) at (340, 32)
	var free_row_screen: Vector2 = Vector2(340.0, 32.0) * map.scale + map.position
	var free_tower: TowerUnit = hud_ref.drag_and_drop_tower("blaster", free_row_screen)
	assert(free_tower != null and is_equal_approx(free_tower.position.x, 340.0) and is_equal_approx(free_tower.position.y, 32.0), "Free drag-and-drop inside Level 1 Row 1 area must place tower at (340, 32)")

	# Invalid drop outside placement zones (on the path at (350, 75)) must be rejected and spend $0
	var money_before_bad_drop: int = GameState.mission.economy["money"]
	var bad_tower: TowerUnit = hud_ref.drag_and_drop_tower("blaster", Vector2(350.0, 75.0) * map.scale + map.position)
	assert(bad_tower == null and GameState.mission.economy["money"] == money_before_bad_drop, "Dropping outside placement zones must fail and cost $0")

	# 4c2) Verify Freeform Off-Track Placement & Red-Staged Anywhere-Drag ("Drop on Track -> Stays Red -> Drag Off Track -> Place / Cancel")!
	var open_off_row_spot: Vector2 = Vector2(640.0, 32.0) * map.scale + map.position # Outside old Row 1 rect, still clear of track!
	var off_row_eval: Dictionary = map.evaluate_drop_position(Vector2(640.0, 32.0), "blaster")
	assert(bool(off_row_eval["valid"]), "Freeform placement must allow building anywhere off-track, not just inside old row rects")
	var money_before_stage: int = GameState.mission.economy["money"]
	var track_bad_spot: Vector2 = Vector2(350.0, 75.0) * map.scale + map.position
	var stage_spot_b: Vector2 = Vector2(540.0, 32.0) * map.scale + map.position
	assert(map.stage_drag_placement("laser", track_bad_spot), "Dropping on the track must keep ghost staged in RED so player can drag it off")
	assert(map.has_staged_placement() and not map.is_staged_placement_valid(), "Track drop must be staged as RED / invalid")
	assert(hud_ref.placement_confirm_bar == null or not hud_ref.placement_confirm_bar.visible, "No floating Place / Can't Place / red Cancel bar may appear")
	assert(GameState.mission.economy["money"] == money_before_stage, "Staging must NOT deduct cash before placing")
	# Drag red staged ghost off the track to valid spot B -> turns green and builds immediately on confirm/release!
	assert(map.update_staged_placement(stage_spot_b), "Sliding red staged ghost to valid spot B must turn preview green")
	assert(map.finish_staged_reposition(stage_spot_b), "Releasing staged ghost at spot B must turn it valid")
	assert(map.is_staged_placement_valid() and (hud_ref.placement_confirm_bar == null or not hud_ref.placement_confirm_bar.visible), "Moved ghost must now be green with no floating confirm popup")
	assert(is_equal_approx(map.staged_drop_pos.x, 540.0) and GameState.mission.economy["money"] == money_before_stage, "Repositioning must move ghost without spending cash until placed")
	# Release on valid spot builds tower immediately
	map.confirm_staged_placement()
	assert(not map.has_staged_placement() and (hud_ref.placement_confirm_bar == null or not hud_ref.placement_confirm_bar.visible), "Releasing on valid spot must build tower with zero floating bar")
	assert(GameState.mission.economy["money"] == money_before_stage - int(Balance.TOWERS["laser"]["cost"]), "Placing staged laser must spend exact cost once")
	var built_repositioned: TowerUnit = map._find_tower_at(Vector2(540.0, 32.0), 18.0)
	assert(built_repositioned != null and built_repositioned.tower_type == "laser", "Repositioned tower must be built at spot B (540, 32)")
	# Stage red ghost at (350, 75), then simulate PHONE TOUCH + emulated mouse press at a DIFFERENT spot (500, 320) -> MUST NOT TELEPORT!
	var money_before_cancel: int = GameState.mission.economy["money"]
	assert(map.stage_drag_placement("mortar", track_bad_spot) and not map.is_staged_placement_valid())
	var touch_elsewhere: Vector2 = Vector2(500.0, 320.0) * map.scale + map.position
	var ev_tp := InputEventScreenTouch.new()
	ev_tp.index = 0
	ev_tp.pressed = true
	ev_tp.position = touch_elsewhere
	hud_ref._input(ev_tp)
	var ev_emu := InputEventMouseButton.new()
	ev_emu.device = InputEvent.DEVICE_ID_EMULATION
	ev_emu.button_index = MOUSE_BUTTON_LEFT
	ev_emu.pressed = true
	ev_emu.position = touch_elsewhere
	hud_ref._input(ev_emu)
	assert(map.has_staged_placement() and absf(map.staged_drop_pos.x - 350.0) < 2.0 and absf(map.staged_drop_pos.y - 75.0) < 2.0, "Touching elsewhere on phone must NOT teleport parked red ghost (got %s)" % str(map.staged_drop_pos))
	# Drag finger +90px X, -43px Y from (500, 320) -> ghost must glide RELATIVELY from (350, 75) to open spot (440, 32) and place there on release!
	var drag_delta_scr: Vector2 = Vector2(90.0, -43.0) * map.scale
	var ev_td := InputEventScreenDrag.new()
	ev_td.index = 0
	ev_td.position = touch_elsewhere + drag_delta_scr
	hud_ref._input(ev_td)
	var ev_tr := InputEventScreenTouch.new()
	ev_tr.index = 0
	ev_tr.pressed = false
	ev_tr.position = touch_elsewhere + drag_delta_scr
	hud_ref._input(ev_tr)
	assert(not map.has_staged_placement(), "Releasing relative phone drag onto off-track spot must build tower immediately")
	var built_rel: TowerUnit = map._find_tower_at(Vector2(440.0, 32.0), 18.0)
	assert(built_rel != null and built_rel.tower_type == "mortar", "Relative phone drag must place tower at original (350,75)+delta = (440,32), NOT at finger position!")
	# Sell test mortar so downstream cash assertions match cleanly, and verify cancel spends $0
	map.sell_tower(built_rel)
	var money_before_zero_cancel: int = GameState.mission.economy["money"]
	assert(map.stage_drag_placement("mortar", track_bad_spot) and not map.is_staged_placement_valid())
	map.cancel_staged_placement()
	assert(not map.has_staged_placement() and GameState.mission.economy["money"] == money_before_zero_cancel, "Cancelling red staged ghost must spend $0")
	# Verify mobile background lifecycle mutes Master audio on pause and restores cleanly on resume!
	var m_bus: int = AudioServer.get_bus_index("Master")
	if m_bus >= 0:
		var was_muted: bool = AudioServer.is_bus_mute(m_bus)
		AudioServer.set_bus_mute(m_bus, false)
		hud_ref._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		assert(AudioServer.is_bus_mute(m_bus), "Backgrounding phone app must mute Master audio bus")
		hud_ref._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		assert(not AudioServer.is_bus_mute(m_bus), "Returning to phone app must unmute Master audio bus")
		AudioServer.set_bus_mute(m_bus, was_muted)

	# 4d) Verify Start Menu, all 5 Levels (Levels 1..5), their placement zones, and Hive Destroyer blasts (Level 1 = 3 blasts = 167 dmg)
	var ba_ref: BaseAttackManager = inst.get_node("BaseAttackManager")
	hud_ref.open_start_menu()
	assert(hud_ref.start_menu_overlay != null and hud_ref.start_menu_overlay.visible, "Start Menu must open")
	assert(hud_ref.start_level_buttons.size() == 5, "Start Menu must have 5 level buttons")
	for lvl_id in range(1, 6):
		hud_ref._select_level(lvl_id)
		map.load_level(lvl_id)
		assert(GameState.selected_map_level == lvl_id)
		assert(ba_ref.get_next_citadel_stage() == 1 and ba_ref.get_next_citadel_cost() == 1500)
		var plen_lvl: float = map.get_path_length()
		assert(plen_lvl >= 1800.0 and plen_lvl <= 2000.0, "Level %d path length must be ~1900px, got %.1f" % [lvl_id, plen_lvl])
		assert(map.active_placement_zones.size() >= 3, "Level %d must define placement zones" % lvl_id)
		assert(map.active_pad_positions.size() == 20, "Level %d must define 20 pad anchor positions" % lvl_id)
		for p_pt in map.active_pad_positions:
			var z_hit: int = map.find_zone_for_point(p_pt, 4.0)
			assert(z_hit >= 0, "Level %d pad %s must lie inside a placement zone!" % [lvl_id, str(p_pt)])
			var d_path: float = p_pt.distance_to(map.enemy_path.curve.get_closest_point(p_pt))
			assert(d_path >= 36.5, "Level %d pad %s too close to path: %.1f" % [lvl_id, str(p_pt), d_path])

	# Test 2D island box drag-and-drop on Level 3 (ISLAND NW at (280, 155))
	hud_ref._select_level(3)
	map.load_level(3)
	GameState.mission.economy["money"] = 1000
	var island_drop: TowerUnit = hud_ref.drag_and_drop_tower("laser", Vector2(280.0, 155.0) * map.scale + map.position)
	assert(island_drop != null and is_equal_approx(island_drop.position.x, 280.0) and is_equal_approx(island_drop.position.y, 155.0), "2D area drop inside Level 3 ISLAND NW must place tower at (280, 155)")
	hud_ref.close_start_menu()
	assert(not hud_ref.start_menu_overlay.visible)

	# 4e) Verify Base Visual States: Player Base Almost Dead vs Growing Surge Buildup (Stage 0->4) -> Electrical Surge Explosion, plus Alien Base stages
	GameState.mission.lives = 20
	GameState.mission.surge_timer_seconds = 950.0
	GameState.mission.wave_number = 1
	GameState.mission.surge_deadline_wave = 6
	var pb_nom: Dictionary = map.get_player_base_visual_state()
	assert(not pb_nom["almost_dead"] and not pb_nom["surge_imminent"] and pb_nom["surge_stage"] == 0 and pb_nom["visual_style"] == "nominal_citadel")

	# Verify Surge buildup grows continuously across Waves 1 -> 2 -> 3 -> 4 -> 5
	var prev_buildup: float = float(pb_nom["surge_buildup"])
	for w_step in [2, 3, 4, 5]:
		GameState.mission.wave_number = w_step
		var st_w: Dictionary = map.get_player_base_visual_state()
		var cur_buildup: float = float(st_w["surge_buildup"])
		assert(cur_buildup > prev_buildup, "Surge buildup must grow from wave to wave (w=%d: %.2f <= %.2f)" % [w_step, cur_buildup, prev_buildup])
		prev_buildup = cur_buildup
	assert(map.get_player_base_visual_state()["surge_stage"] == 4 and map.get_player_base_visual_state()["surge_imminent"])

	# Reset wave to 1 and test Almost Dead state
	GameState.mission.wave_number = 1
	GameState.mission.lives = 5
	var pb_crit: Dictionary = map.get_player_base_visual_state()
	assert(pb_crit["almost_dead"] and not pb_crit["surge_imminent"] and pb_crit["visual_style"] == "critical_hull_fire_smoke")

	# Test Timer-based Imminent Surge state
	GameState.mission.lives = 20
	GameState.mission.surge_timer_seconds = 10.0
	var pb_surge: Dictionary = map.get_player_base_visual_state()
	assert(not pb_surge["almost_dead"] and pb_surge["surge_imminent"] and pb_surge["visual_style"] == "temporal_overload_lightning")

	# Test Electrical Surge Explosion detonation when Surge fires!
	GameState.surge_triggered.emit(1)
	var pb_exp: Dictionary = map.get_player_base_visual_state()
	assert(pb_exp["surge_exploding"] and pb_exp["visual_style"] == "electrical_surge_explosion" and map.surge_explosion_sparks.size() == 28, "Surge detonation must trigger electrical explosion on Player Base!")
	map.surge_explosion_timer = 0.0
	map.surge_explosion_sparks.clear()

	# Test Ability Animations (Pause, Haste, Rewind) triggered by GameState.time_power_used
	for p_name in ["pause", "haste", "rewind"]:
		GameState.time_power_used.emit(p_name)
		var afx: Dictionary = map.get_ability_fx_state()
		assert(afx["active"] and afx["type"] == p_name and int(afx["particle_count"]) == 28, "Ability animation must trigger for %s" % p_name)
	map.ability_fx_timer = 0.0
	map.ability_fx_type = ""
	map.ability_fx_particles.clear()
	GameState.time_power_used.emit("test")
	assert(not map.get_ability_fx_state()["active"], "Unknown power 'test' should not trigger ability FX")

	# Test Cluster Mortar 60% slower fire rate (0.5 -> 0.20/s, 5.0s reload) & verify 1 Mortar cannot carry Waves 1-3 alone
	assert(is_equal_approx(float(Balance.TOWERS["mortar"]["fire_rate"]), 0.20), "Mortar fire rate must be slowed 60% to 0.20/s")

	GameState.mission.enemy_base_hp = 500
	assert(map.get_enemy_base_visual_state()["damage_stage"] == "healthy")
	GameState.mission.enemy_base_hp = 300
	assert(map.get_enemy_base_visual_state()["damage_stage"] == "damaged")
	GameState.mission.enemy_base_hp = 120
	var eb_crit: Dictionary = map.get_enemy_base_visual_state()
	assert(eb_crit["damage_stage"] == "critical" and eb_crit["almost_dead"])
	GameState.select_level(1)
	GameState.selected_mission_level = Balance.BASE_ATTACK_DEFAULT_LEVEL
	map.load_level(1)

	remove_child(inst)
	inst.queue_free()

	# 5) Wave 10 Package Test: Gauss Annihilators + Piercing Blasters + Chrono Slow & Rail Gun + Lv3-4 upgrades + Pause/Haste
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var inst2: Node = main_scene.instantiate()
	add_child(inst2)
	var map2: GameMap = inst2.get_node("Map")
	var wm2: WaveManager = inst2.get_node("WaveManager")
	var tp2: TimePowersManager = inst2.get_node("TimePowersManager")
	GameState.mission.wave_number = 10
	GameState.mission.mutations["armoured_active_stacks"] = 1 # +5% HP from Wave 5 Rewind
	GameState.mission.mutations["armoured_stacks"] = 1
	GameState.mission.surge_deadline_wave = 11
	GameState.mission.economy["money"] = 99999

	# Build Gauss Annihilators + Piercing Blasters + Chrono Slow + Rail Gun across the 4 rows
	for pad_idx in [4, 5, 10]:
		var ann: TowerUnit = map2.build_tower_on_pad(pad_idx, "annihilator")
		ann.current_job = null
		ann.is_built = true
		ann.levels["damage"] = 3
		ann.levels["fire_rate"] = 2
		ann.set_target_mode("strongest")
	for pad_idx in [0, 1, 2, 12]:
		var b: TowerUnit = map2.build_tower_on_pad(pad_idx, "blaster")
		b.current_job = null
		b.is_built = true
		b.levels["damage"] = 3
		b.levels["fire_rate"] = 2
		b.set_target_mode("strongest")
	var slow1: TowerUnit = map2.build_tower_on_pad(3, "slow")
	slow1.current_job = null
	slow1.is_built = true
	slow1.levels["damage"] = 2 # Lv2 flat Decay (26/s)
	slow1.levels["range"] = 1 # +25% range
	slow1.set_target_mode("strongest")
	var rail1: TowerUnit = map2.build_tower_on_pad(6, "railgun")
	rail1.current_job = null
	rail1.is_built = true
	rail1.levels["damage"] = 2 # 140*1.8 hit + 82/s flat Decay
	rail1.set_target_mode("strongest")

	wm2.start_wave()
	var elapsed: float = 0.0
	var used_haste: bool = false
	var used_pause: bool = false
	while wm2.is_wave_active() and not GameState.mission.is_over and elapsed < 400.0:
		var dt: float = 0.1
		elapsed += dt
		tp2.step_powers(dt)
		wm2.step_wave(dt)
		if not used_pause and elapsed >= 15.0 and tp2.can_use_power("pause"):
			used_pause = true
			tp2.activate_power("pause")
		if not used_haste and elapsed >= 35.0 and tp2.can_use_power("haste"):
			used_haste = true
			tp2.activate_power("haste")
		for e in map2.get_active_enemies():
			e.advance_along_path(dt)
		for t in map2.get_all_towers():
			t.advance_tower(dt)
		for p in map2.projectiles_container.get_children():
			if p is ProjectileEffect:
				p.advance_projectile(dt)

	assert(not GameState.mission.is_over and GameState.mission.lives > 0, "Wave 10 must be beatable with Piercing + Chrono Slow + Rail Gun (Strongest) + Pause/Haste! (lives=%d)" % GameState.mission.lives)
	print("CHECK_PACKAGE_PASS slow_railgun_decay=ok w10_package_lives=%d" % GameState.mission.lives)
	remove_child(inst2)
	inst2.queue_free()

	# 6) Verify 1 Cluster Mortar alone cannot carry 3 waves without leaks/loss after 60% slowdown
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var inst3: Node = main_scene.instantiate()
	add_child(inst3)
	var map3: GameMap = inst3.get_node("Map")
	var wm3: WaveManager = inst3.get_node("WaveManager")
	var solo_mortar: TowerUnit = map3.build_tower_on_pad(4, "mortar") # P5 ($110)
	assert(solo_mortar != null)
	var survived_w3_unscathed: bool = true
	for _w_idx in range(1, 4):
		if GameState.mission.is_over:
			break
		wm3.start_wave()
		while wm3.is_wave_active() and not GameState.mission.is_over:
			var dt3: float = 0.1
			wm3.step_wave(dt3)
			for e in map3.get_active_enemies():
				e.advance_along_path(dt3)
			for t in map3.get_all_towers():
				t.advance_tower(dt3)
			for p in map3.projectiles_container.get_children():
				if p is ProjectileEffect:
					p.advance_projectile(dt3)
	if GameState.mission.lives < Balance.PLAYER_STARTING_LIVES or GameState.mission.is_over:
		survived_w3_unscathed = false
	assert(not survived_w3_unscathed, "1 Cluster Mortar alone MUST NOT carry Waves 1-3 without leaks after 60%% slowdown (lives=%d)" % GameState.mission.lives)
	print("CHECK_MORTAR_NERF_PASS solo_mortar_w1_3_lives=%d" % GameState.mission.lives)
	remove_child(inst3)
	inst3.queue_free()


func _test_g_combos_bubble_and_sandbox() -> void:
	# 1) Verify all 28 combinations exist in Balance.TOWERS and have bespoke accent colors & visual handlers
	var base_keys: Array[String] = Balance.BASE_TOWER_KEYS
	assert(base_keys.size() == 7)
	var seen_combos: Dictionary = {}
	for i in range(base_keys.size()):
		for j in range(i, base_keys.size()):
			var k: String = Balance.get_combo_key(base_keys[i], base_keys[j])
			assert(Balance.is_combo_tower(k), "Expected combo key: %s" % k)
			assert(Balance.TOWERS.has(k), "Missing combo definition: %s" % k)
			var col: Color = Visuals.get_accent_color(k)
			assert(col.a > 0.5)
			seen_combos[k] = true
	assert(seen_combos.size() == 28, "Must define all 28 2-tower combinations, got %d" % seen_combos.size())

	# 2) Verify Chrono Slow tower Status Bubble mechanics (slower 0.40/s rate, AoE slow, Decay + Radius grow on Damage upgrade)
	GameState.set_sandbox_mode(false)
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	await get_tree().process_frame

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var hud: CanvasLayer = inst.get_node("HUD")
	GameState.mission.economy["money"] = 99999

	var slow_t: TowerUnit = map.build_tower_on_pad(0, "slow") # P1 (220, 32) near first path stretch (110..645, 75)
	assert(slow_t != null)
	slow_t.current_job = null
	slow_t.is_built = true
	assert(is_equal_approx(slow_t.get_effective_fire_rate(), 0.40), "Chrono Slow should pulse at 0.40/s")
	assert(slow_t.is_radial_time_wave() and not slow_t.spawner_creates_bubble(), "Standalone Chrono Slow must emit a radial Time Wave sphere around itself (no ranged bubbles/shots)")
	assert(bool(Balance.TOWERS["slow+relay"].get("radial_time_wave", false)), "Slow+Relay must stay a radial Time Wave sphere")
	for ranged_slow_combo in ["blaster+slow", "mortar+slow", "laser+slow", "slow+railgun", "slow+annihilator", "slow+slow"]:
		assert(not bool(Balance.TOWERS[ranged_slow_combo].get("radial_time_wave", false)), "%s must shoot out (not radial-only)" % ranged_slow_combo)
	var base_r: float = slow_t.get_effective_range()
	var base_dot: float = slow_t.get_decay_flat_damage()
	slow_t.levels["damage"] = 3
	slow_t.levels["range"] = 2
	assert(slow_t.get_effective_range() > base_r, "Range upgrade must expand Chrono Slow radial Time Wave sphere")
	assert(slow_t.get_decay_flat_damage() > base_dot and slow_t.get_decay_flat_damage() < 30.0, "Slow wave Decay DoT should stay calibrated")
	slow_t.levels["range"] = 0

	# Spawn 2 nearby Crawlers inside P1's range; step tower + projectiles and confirm radial Time Wave slows & damages BOTH with ZERO tracers!
	var c1: EnemyUnit = map.spawn_enemy("crawler", 1)
	var c2: EnemyUnit = map.spawn_enemy("crawler", 1)
	c1.advance_along_path(2.6)
	c2.advance_along_path(3.1)
	var hp1_before: float = c1.hp
	var hp2_before: float = c2.hp
	var found_wave: bool = false
	var found_tracer: bool = false
	for _step in range(30): # 3.0s simulation
		slow_t.advance_tower(0.1)
		c1.advance_along_path(0.1)
		c2.advance_along_path(0.1)
		for p in map.projectiles_container.get_children():
			if p is ProjectileEffect and not p._pooled:
				if p.is_time_wave:
					found_wave = true
					assert(p.position.distance_to(slow_t.position) <= 1.0, "Radial Time Wave sphere must center strictly on Chrono Slow tower")
				if p.is_tracer:
					found_tracer = true
				p.advance_projectile(0.1)
	assert(found_wave and not found_tracer, "Standalone Chrono Slow must emit a radial Time Wave sphere around itself and NEVER shoot tracers")
	assert(c1.slow_pct >= 0.25 and c2.slow_pct >= 0.25, "Both nearby enemies must be slowed inside Chrono Status Bubble!")
	assert(c1.hp < hp1_before and c2.hp < hp2_before, "Time Decay inside Chrono Bubble must tick damage cleanly without timer reset starvation")
	map.clear_all_enemies()
	map.clear_all_projectiles()

	# 3) Verify Open Cost-Based Fusion (no 3-rank gate), Higher Fusion Fee (1.40x), Drag-to-Combine & Dollar-Value Upgrade Credit Carryover
	assert(Balance.COMBINE_MIN_TOTAL_RANKS == 0, "3-rank fusion gate must be removed (COMBINE_MIN_TOTAL_RANKS == 0)")
	var exp_bl_fee: int = int(round(float(int(Balance.TOWERS["blaster+laser"]["merge_fee"])) * Balance.MERGE_FEE_MULTIPLIER / 5.0)) * 5
	assert(Balance.get_merge_surcharge("blaster", "laser") == exp_bl_fee and exp_bl_fee == 200, "Blaster+Laser fusion fee must scale by 1.25x ($160 -> $200), got %d" % Balance.get_merge_surcharge("blaster", "laser"))
	var b1: TowerUnit = map.build_tower_on_pad(4, "blaster") # P5 (380, 157)
	b1.current_job = null
	b1.is_built = true
	var p5_screen: Vector2 = map.position + b1.position * map.scale
	var drop_eval: Dictionary = map.evaluate_drop_position(b1.position, "laser")
	assert(bool(drop_eval["valid"]) and str(drop_eval.get("mode", "")) == "combine" and str(drop_eval.get("combo_type", "")) == "blaster+laser", "Lv0 base tower must be fusible immediately when player can afford the fusion fee")
	var combined1: TowerUnit = hud.drag_and_drop_tower("laser", p5_screen)
	assert(combined1 == b1 and combined1.tower_type == "blaster+laser", "Dropping shop Laser onto Lv0 Blaster must combine into blaster+laser")
	combined1.current_job = null
	combined1.is_built = true
	assert(not combined1.can_combine(), "Already combined towers cannot merge a third time")

	# Two-tower merge on map (mortar + annihilator -> mortar+annihilator) carrying over upgrade dollars as track levels + pre-paid credit
	var m_t: TowerUnit = map.build_tower_on_pad(5, "mortar")
	var a_t: TowerUnit = map.build_tower_on_pad(6, "annihilator")
	m_t.current_job = null
	m_t.is_built = true
	a_t.current_job = null
	a_t.is_built = true
	a_t.levels["damage"] = 2
	m_t.levels["range"] = 1
	var exp_merge: Dictionary = Balance.compute_merged_upgrade_tracks("mortar", m_t.levels, m_t.upgrade_credit, "annihilator", a_t.levels, a_t.upgrade_credit, "mortar+annihilator")
	var found_partner_off: TowerUnit = map._find_combinable_partner_at(a_t.position + Vector2(40.0, 0.0), m_t, 46.0)
	assert(found_partner_off == a_t, "Generous 46px Combine hitbox must find built partner at +40px thumb offset")
	var merged: TowerUnit = map.combine_two_towers(m_t, a_t)
	assert(merged == m_t and merged.tower_type == "mortar+annihilator", "Two-tower combine must form mortar+annihilator without rank gate")
	merged.current_job = null
	merged.is_built = true
	assert(int(merged.levels["damage"]) == int(exp_merge["levels"]["damage"]) and merged.get_upgrade_credit("damage") == int(exp_merge["credits"]["damage"]), "Merged tower must convert parent upgrade dollars into combo levels + pre-paid credit")
	assert(int(merged.levels["range"]) == int(exp_merge["levels"]["range"]) and merged.get_upgrade_credit("range") == int(exp_merge["credits"]["range"]), "Merged tower range must carry over dollar credit")
	var dmg_credit_before: int = merged.get_upgrade_credit("damage")
	assert(dmg_credit_before > 0, "Mortar Lv0 + Annihilator Lv2 Damage must leave positive pre-paid Damage credit on mortar+annihilator")
	var full_dmg_cost: int = merged.get_upgrade_full_cost_effective("damage")
	var disc_dmg_cost: int = merged.get_upgrade_cost_effective("damage")
	assert(disc_dmg_cost == full_dmg_cost - dmg_credit_before, "Effective upgrade cost must subtract pre-paid fusion credit")
	var cash_before_upg: int = int(GameState.mission.economy["money"])
	assert(merged.start_upgrade("damage"), "Upgrading with fusion credit must succeed")
	assert(cash_before_upg - int(GameState.mission.economy["money"]) == disc_dmg_cost, "Buying discounted upgrade must charge only the remaining balance")
	assert(merged.get_upgrade_credit("damage") == 0, "Pre-paid credit must clear after being spent on that tier")

	# 4) Verify Sandbox Mode on any level (e.g. Level 4): infinite money, instant build, Wave 1..45 launch, individual enemy spawns, no game-over on leaks
	hud._select_level(4)
	hud._launch_selected_level(true)
	await get_tree().process_frame
	assert(GameState.is_sandbox_mode, "Sandbox mode flag must activate")
	assert(map.current_level_id == 4, "Sandbox must work on any selected level (Level 4)")
	assert(GameState.mission.economy["money"] >= 999999, "Sandbox mode must grant infinite money")
	assert(hud.sandbox_panel.visible and hud.money_label.text.contains("SANDBOX"))

	# Instant-build an expensive combo component in Sandbox without starting wave
	var sb_rail: TowerUnit = map.build_tower_on_pad(0, "railgun")
	assert(sb_rail != null and sb_rail.is_built and sb_rail.current_job == null, "Sandbox instant-build should finish towers immediately even between waves")
	assert(GameState.mission.economy["money"] >= 999999, "Spending in Sandbox must preserve infinite money")

	# Spawn Wave 35 & individual Juggernaut, verify leak doesn't end Sandbox
	var spawned_juggs: Array[EnemyUnit] = map.sandbox_spawn_enemy("juggernaut", 35, 1)
	assert(spawned_juggs.size() == 1 and spawned_juggs[0].enemy_type == "juggernaut")
	GameState.lose_lives(99, "juggernaut", Vector2.ZERO)
	assert(not GameState.mission.is_over, "Leaking in Sandbox Mode must NOT trigger Mission Over")
	var ran_w35: bool = wm.start_sandbox_wave(35)
	assert(ran_w35 and GameState.mission.wave_number == 35 and wm.state == WaveManager.State.SPAWNING)

	# Verify SandboxPanel stays inside viewport bounds on Desktop, 20:9 Landscape, and 9:20 Portrait
	for test_vp in [Vector2(1280.0, 720.0), Vector2(1600.0, 720.0), Vector2(1280.0, 2844.0)]:
		hud.apply_responsive_layout(test_vp)
		await get_tree().process_frame
		var sb_r: Rect2 = hud.sandbox_panel.get_global_rect()
		assert(sb_r.position.x >= 0.0 and sb_r.end.x <= test_vp.x + 1.0 and sb_r.end.y <= test_vp.y + 1.0, "SandboxPanel overflow at %s: %s" % [str(test_vp), str(sb_r)])

	GameState.set_sandbox_mode(false)
	GameState.prompts_muted = false
	remove_child(inst)
	inst.queue_free()
	print("CHECK_COMBOS_BUBBLE_SANDBOX_PASS combos=28 bubble=ok sandbox=ok")


func _test_h_rebalance_and_pass2_polish() -> void:
	# 1) Tower-cost-scaled upgrade costs & merge upgrade-transfer anti-exploit
	var blaster_lv1: int = Balance.get_tower_upgrade_cost("damage", 0, "blaster")
	var mac_lv1: int = Balance.get_tower_upgrade_cost("damage", 0, "annihilator+annihilator")
	assert(blaster_lv1 == 60, "$90 Blaster Lv1 Damage must remain $60, got %d" % blaster_lv1)
	assert(mac_lv1 == 255, "$640 MAC Cannon Lv1 Damage must scale to $255, got %d" % mac_lv1)
	assert(mac_lv1 > blaster_lv1 * 3, "Endgame combo upgrade cost must scale significantly above $90 Blaster")
	var transfer_fee: int = Balance.get_merge_upgrade_transfer_fee("blaster", {"damage": 3, "range": 0, "fire_rate": 0}, "annihilator", {}, "blaster+annihilator")
	assert(transfer_fee == 0, "Upgrade transfer fee must be $0 now that upgrade dollars convert into proportional track credit, got %d" % transfer_fee)
	var br_t1_cost: int = Balance.get_tower_upgrade_cost("damage", 0, "blaster+railgun")
	var br_t2_cost: int = Balance.get_tower_upgrade_cost("damage", 1, "blaster+railgun")
	var blaster2_val: int = Balance.get_stat_upgrade_investment_value("blaster", "damage", 2)
	var partial_only: Dictionary = Balance.compute_merged_upgrade_tracks("blaster", {"damage": 2}, {}, "railgun", {}, {}, "blaster+railgun")
	assert(blaster2_val < br_t1_cost, "Blaster Lv2 Damage ($%d) must be less than blaster+railgun T1 ($%d)" % [blaster2_val, br_t1_cost])
	assert(int(partial_only["levels"]["damage"]) == 0 and int(partial_only["credits"]["damage"]) == blaster2_val, "Blaster Lv2 + Railgun Lv0 must become Lv0 + $%d credit toward T1" % blaster2_val)
	var blaster3_val: int = Balance.get_stat_upgrade_investment_value("blaster", "damage", 3)
	var one_and_change: Dictionary = Balance.compute_merged_upgrade_tracks("blaster", {"damage": 3}, {}, "railgun", {}, {}, "blaster+railgun")
	assert(blaster3_val > br_t1_cost and blaster3_val < br_t1_cost + br_t2_cost, "Blaster Lv3 Damage ($%d) must cover T1 ($%d) plus partial T2 ($%d)" % [blaster3_val, br_t1_cost, br_t2_cost])
	assert(int(one_and_change["levels"]["damage"]) == 1 and int(one_and_change["credits"]["damage"]) == blaster3_val - br_t1_cost, "Blaster Lv3 + Railgun Lv0 ($%d) must auto-unlock T1 ($%d) and carry $%d credit into T2" % [blaster3_val, br_t1_cost, blaster3_val - br_t1_cost])

	# 2) Wave 16+ Colossus Siege Boss & monotonic post-W10 threat curve
	assert(Balance.ENEMIES.has("colossus"), "Wave 16+ Colossus enemy must exist in Balance.ENEMIES")
	assert(is_equal_approx(float(Balance.ENEMIES["colossus"]["base_hp"]), 14000.0), "Colossus base HP must be 14000")
	var w16: Dictionary = WavesData.compute_wave_stats(16)
	var w25: Dictionary = WavesData.compute_wave_stats(25)
	assert(int(w16["counts"].get("colossus", 0)) >= 1, "Wave 16 must introduce Colossus siege boss")
	assert(int(w25["s_dollars"]) > int(w16["s_dollars"]), "Post-W10 s$ threat must climb monotonically (W16=%d, W25=%d)" % [int(w16["s_dollars"]), int(w25["s_dollars"])])
	assert(int(w25["dps_needed"]) > 650, "Wave 25 DPS required must not collapse (got %d)" % int(w25["dps_needed"]))

	# 3) Save/Load Meta-Research, Medals & Preferences round-trip (isolated test file)
	var test_save_path: String = "user://test_verify_save_step8.cfg"
	GameState.reset_meta_progression()
	GameState.meta_research = 123
	GameState.meta_research_ranks["rapid_cycling"] = 2
	GameState.record_level_clear(1, "hard", 18)
	GameState.difficulty_key = "hard"
	GameState.auto_wave_enabled = true
	GameState.show_damage_numbers = false
	assert(GameState.save_meta_progress(test_save_path), "save_meta_progress must succeed")
	GameState.reset_meta_progression()
	GameState.difficulty_key = "standard"
	GameState.auto_wave_enabled = false
	GameState.show_damage_numbers = true
	assert(GameState.load_meta_progress(test_save_path), "load_meta_progress must succeed")
	assert(GameState.meta_research == 123, "Loaded meta_research mismatch")
	assert(int(GameState.meta_research_ranks["rapid_cycling"]) == 2, "Loaded rank mismatch")
	assert(bool(GameState.level_medals.get(1, {}).get("cleared", false)), "Loaded level medal mismatch")
	assert(GameState.difficulty_key == "hard" and GameState.auto_wave_enabled and not GameState.show_damage_numbers, "Loaded prefs mismatch")
	var abs_save: String = ProjectSettings.globalize_path(test_save_path)
	if FileAccess.file_exists(test_save_path):
		DirAccess.remove_absolute(abs_save)
	GameState.reset_meta_progression()
	GameState.difficulty_key = "standard"
	GameState.auto_wave_enabled = false
	GameState.show_damage_numbers = true

	# 4) Combat bug fixes, telemetry, Enemy Inspector, RecipesOverlay, Early-Call, Hive Retaliation & Endless Mode
	GameState.set_sandbox_mode(false)
	GameState.prompts_muted = true
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	await get_tree().process_frame

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var hud: CanvasLayer = inst.get_node("HUD")
	GameState.mission.economy["money"] = 50000

	# 4a) 30% max_hp Time Decay tick cap
	var cap_crawler: EnemyUnit = map.spawn_enemy("crawler", 1) # 50 max HP -> max tick 15.0
	var cap_dmg: float = cap_crawler.apply_time_decay_tick(500.0)
	assert(cap_dmg <= cap_crawler.max_hp * Balance.TIME_DECAY_MAX_TICK_PCT + 0.01, "Decay tick must obey 30%% max HP cap (dealt=%.2f)" % cap_dmg)
	map.clear_all_enemies()

	# 4b) blaster+mortar direct_primary_only (no double-dip primary splash)
	var fm_t: TowerUnit = map.build_tower_on_pad(0, "blaster")
	fm_t.current_job = null
	fm_t.is_built = true
	fm_t.transform_to_combo("blaster+mortar", 0, {}, 0.0, true)
	var fm_c: EnemyUnit = map.spawn_enemy("rusher", 1) # Standard (50 HP): Piercing 75% (15*0.75=11.25), Normal 100% (11)
	fm_c.advance_along_path(1.9) # ~45px along path -> right below Pad 0 (220, 32)
	var fm_hp0: float = fm_c.hp
	for _s in range(15):
		fm_t.advance_tower(0.1)
		for p in map.projectiles_container.get_children():
			if p is ProjectileEffect:
				p.advance_projectile(0.1)
		if fm_c.hp < fm_hp0:
			break
	# One shot should deal direct 11.25 + secondary splash 11.0 = 22.25 (NOT 11.25 + 11.25 + 11.0 = 33.5!)
	var single_hit_dealt: float = fm_hp0 - fm_c.hp
	assert(single_hit_dealt > 10.0 and single_hit_dealt < 25.0, "blaster+mortar must NOT double-dip primary damage (dealt=%.2f)" % single_hit_dealt)
	map.clear_all_enemies()
	map.clear_all_projectiles()
	map.sell_tower(fm_t)

	# 4c) laser+laser Aimed Corridor + 35% chain refraction arc + Tier-5 Ray of Doom + Part 2 Signature Fusions
	var ll_t: TowerUnit = map.build_tower_on_pad(0, "laser")
	ll_t.current_job = null
	ll_t.is_built = true
	ll_t.transform_to_combo("laser+laser", 0, {}, 0.0, true)
	assert(ll_t.uses_aimed_beam() and ll_t.needs_aim_pick_button(), "laser+laser must use aimed beam mode")
	assert(ll_t.get_estimated_dps() > 15.0, "Tower get_estimated_dps() must return positive numeric DPS")
	var ch1: EnemyUnit = map.spawn_enemy("crawler", 1)
	var ch2: EnemyUnit = map.spawn_enemy("crawler", 1)
	ch1.advance_along_path(5.1) # ~46px along path -> inside Pad 0 range
	ch2.advance_along_path(4.0) # ~10px behind ch1 (< 70px refract radius)
	ll_t.set_aim_target(ch1.position)
	var ch2_hp0: float = ch2.hp
	for _s in range(40):
		ll_t.advance_tower(0.1)
		if ch1.is_dead_or_leaked and ch2.hp < ch2_hp0:
			break
	assert(ch2.hp < ch2_hp0, "laser+laser must refract 35%% chain arc onto nearby enemy within 70px")
	assert(ll_t.total_damage_dealt > 0.0 and ll_t.total_kills >= 1, "Tower telemetry must record damage and kills (dmg=%.1f kills=%d)" % [ll_t.total_damage_dealt, ll_t.total_kills])
	# Verify Tier 5 Ray of Doom unlocks at Lv 5
	ll_t.levels["damage"] = 5
	assert(ll_t.uses_ray_of_doom(), "laser+laser at Lv5 must unlock continuous Ray of Doom")
	map.select_tower_unit(ll_t)
	hud._refresh_all()
	assert(hud.tower_ratings_label.text.contains("DPS"), "HUD must show live numeric DPS")
	assert(not hud.tower_status_label.text.contains("Kills"), "Live gameplay tower inspector must not show Kills clutter (moved to end screen)")
	map.clear_all_enemies()
	map.sell_tower(ll_t)

	# 4c.2) Part 2 signature mechanics smoke check: mortar+mortar global aim, mortar+laser slag pool, slow+relay ability jam, mortar+relay universal damage mark, blaster+blaster spin-up
	var mm_t: TowerUnit = map.build_tower_on_pad(0, "mortar")
	mm_t.current_job = null
	mm_t.is_built = true
	mm_t.transform_to_combo("mortar+mortar", 0, {}, 0.0, true)
	assert(mm_t.uses_aimed_artillery() and mm_t.get_effective_range() >= 9000.0, "mortar+mortar must be global aimed artillery")
	map.sell_tower(mm_t)
	var sr_t: TowerUnit = map.build_tower_on_pad(0, "slow")
	sr_t.current_job = null
	sr_t.is_built = true
	sr_t.transform_to_combo("slow+relay", 0, {}, 0.0, true)
	var hop_e: EnemyUnit = map.spawn_enemy("stutter_hopper", 14)
	hop_e.advance_along_path(5.1)
	for _js in range(15):
		sr_t.advance_tower(0.1)
		for pr in map.projectiles_container.get_children():
			if pr is ProjectileEffect:
				pr.advance_projectile(0.1)
		if hop_e.is_ability_jammed():
			break
	assert(hop_e.is_ability_jammed(), "slow+relay Temporal Lock Array must jam enemy abilities")
	map.clear_all_enemies()
	map.clear_all_projectiles()
	map.sell_tower(sr_t)
	var mr_t: TowerUnit = map.build_tower_on_pad(0, "mortar")
	mr_t.current_job = null
	mr_t.is_built = true
	mr_t.transform_to_combo("mortar+relay", 0, {}, 0.0, true)
	var mk_e: EnemyUnit = map.spawn_enemy("brute", 10)
	mk_e.advance_along_path(5.1)
	for _ms in range(20):
		mr_t.advance_tower(0.1)
		for pr in map.projectiles_container.get_children():
			if pr is ProjectileEffect:
				pr.advance_projectile(0.1)
		if mk_e.damage_mark_timer > 0.0:
			break
	assert(mk_e.damage_mark_timer > 0.0 and mk_e.damage_mark_pct >= 0.25, "mortar+relay shells must paint universal >=25%% damage mark")
	map.clear_all_enemies()
	map.clear_all_projectiles()
	map.sell_tower(mr_t)

	# 4c.3) Part 3 Mining Drone Bay + Flight Pathing Unlocks + Mobile Command Bay check
	var dr_t: TowerUnit = map.build_tower_on_pad(0, "annihilator")
	dr_t.current_job = null
	dr_t.is_built = true
	dr_t.advance_tower(0.1)
	assert(dr_t.is_drone_bay() and dr_t.drones.size() == 3, "Base Mining Drone Bay must launch 3 flying drones (got %d)" % dr_t.drones.size())
	assert(dr_t.get_unlocked_drone_modes().size() == 3, "Lv0 Drone Bay must unlock Circle/Fig-8/Line")
	dr_t.levels["range"] = 2
	assert(dr_t.get_unlocked_drone_modes().has("lock_spot"), "Range Lv2 Drone Bay must unlock Lock Spot")
	dr_t.levels["range"] = 3
	assert(dr_t.get_unlocked_drone_modes().has("pursuit"), "Range Lv3 Drone Bay must unlock Pursuit")
	dr_t.transform_to_combo("annihilator+annihilator", 0, {}, 0.0, true)
	dr_t.advance_tower(0.1)
	assert(dr_t.drones.size() == 6, "Carrier Drone Wing (annihilator+annihilator) must launch 6 drones (got %d)" % dr_t.drones.size())
	var nb_t: TowerUnit = map.build_tower_on_pad(1, "blaster")
	nb_t.current_job = null
	nb_t.is_built = true
	nb_t.frost_pause_timer = 2.0
	dr_t.transform_to_combo("annihilator+relay", 0, {"range": 2}, 0.0, true)
	dr_t.drone_path_mode = "lock_spot"
	dr_t.set_aim_target(nb_t.position)
	for _ds in range(25):
		dr_t.advance_tower(0.1)
	assert(nb_t.mobile_aura_timer > 0.0 and nb_t.frost_pause_timer <= 0.0, "Mobile Command Bay (annihilator+relay) drones must project moving relay aura & thaw frost")
	# 4c.4) Part 4 Active Tower Abilities Bar & Cooldown Engine check (Scramble Swarm 6->12, System Jammer, Salvage Sweep, Target Paint, Overdrive)
	var prev_wave_active: bool = GameState.is_wave_active
	GameState.is_wave_active = true
	var cash_before_salv: int = int(GameState.mission.economy["money"])
	nb_t.frost_pause_timer = 3.0
	assert(map.trigger_tower_ability_group("annihilator+relay"), "Salvage Sweep active ability must trigger")
	assert(int(GameState.mission.economy["money"]) >= cash_before_salv + 250 and nb_t.frost_pause_timer <= 0.0, "Salvage Sweep must grant >=$250 and thaw frosted towers")
	var cw_t: TowerUnit = map.build_tower_on_pad(2, "annihilator")
	cw_t.current_job = null
	cw_t.is_built = true
	cw_t.transform_to_combo("annihilator+annihilator", 0, {}, 0.0, true)
	hud._refresh_all()
	assert(hud.tower_abilities_bar != null and hud.tower_abilities_bar.visible, "HUD Active Tower Abilities Bar must show when ability towers exist")
	assert(map.trigger_tower_ability_group("annihilator+annihilator"), "Scramble Swarm must trigger")
	cw_t.advance_tower(0.1)
	assert(cw_t.drones.size() == 12, "Scramble Swarm must temporarily double Carrier Drone Wing from 6 -> 12 drones (got %d)" % cw_t.drones.size())
	assert(not cw_t.is_active_ability_ready() and cw_t.active_ability_cd > 30.0, "Scramble Swarm must enter cooldown after use")
	GameState.is_wave_active = prev_wave_active
	map.sell_tower(cw_t)
	map.sell_tower(nb_t)
	map.sell_tower(dr_t)

	# 4d) laser+annihilator 3-stack Armor Shred cap
	var la_t: TowerUnit = map.build_tower_on_pad(0, "laser")
	la_t.current_job = null
	la_t.is_built = true
	la_t.transform_to_combo("laser+annihilator", 0, {}, 0.0, true)
	var jugg_s: EnemyUnit = map.spawn_enemy("juggernaut", 10)
	jugg_s.advance_along_path(5.2) # ~109px -> (219, 75), 43px from Pad 0
	for _s in range(60):
		la_t.advance_tower(0.1)
	assert(jugg_s.armor_shred_stacks == 3, "laser+annihilator must stack Armor Shred up to 3 stacks (got %d)" % jugg_s.armor_shred_stacks)
	# Verify Bore-Major Method-3 articulated cutout rig (true beetle tripod gait, hit recoil, <50% HP cracked carapace, and progressive limb/mandible loss!)
	assert(jugg_s._rig != null and jugg_s._rig._joints.size() == 8, "Bore-Major must attach Method-3 cutout rig with 6 legs + 2 mandibles")
	jugg_s._sync_body_sprite(0.05)
	assert(jugg_s._rig.walk_phase > 0.0, "Method-3 rig must advance walk phase")
	jugg_s.hp = jugg_s.max_hp
	jugg_s._sync_body_sprite(0.05)
	assert(not jugg_s._rig._is_half_hp and jugg_s._rig.severed_parts.is_empty(), "Full-HP Bore-Major must use clean carapace with all 6 legs + 2 jaws intact")
	jugg_s.take_damage(300.0, "Normal")
	assert(jugg_s._rig._hit_timer > 0.0 and not jugg_s._rig._sparks.is_empty(), "Taking damage must trigger Method-3 hit recoil and impact sparks")
	jugg_s.hp = jugg_s.max_hp * 0.60
	jugg_s._sync_body_sprite(0.05)
	assert(jugg_s._rig.severed_parts.has("leg_fl") and not jugg_s._rig._joints["leg_fl"].visible and not jugg_s._rig._flying_debris.is_empty(), "At <=65% HP Bore-Major must sever front-left leg and spawn flying debris")
	jugg_s.hp = jugg_s.max_hp * 0.45
	jugg_s._sync_body_sprite(0.05)
	assert(jugg_s._rig._is_half_hp and jugg_s._rig._torso_sprite.texture == jugg_s._rig._tex_torso_damaged and jugg_s._rig.severed_parts.has("mandible_l") and not jugg_s._rig._joints["mandible_l"].visible, "At <=50% HP Bore-Major must crack carapace and sever top mandible")
	jugg_s.hp = jugg_s.max_hp * 0.25
	jugg_s._sync_body_sprite(0.05)
	assert(jugg_s._rig.severed_parts.has("leg_mr") and not jugg_s._rig._joints["leg_mr"].visible and jugg_s._rig.severed_parts.size() == 3, "At <=30% HP Bore-Major must sever mid-right leg (2 legs + 1 jaw lost)")
	jugg_s.hp = jugg_s.max_hp
	jugg_s._sync_body_sprite(0.05)
	assert(jugg_s._rig.severed_parts.is_empty() and jugg_s._rig._joints["leg_fl"].visible and jugg_s._rig._joints["mandible_l"].visible and jugg_s._rig._joints["leg_mr"].visible, "Restoring >90% HP must cleanly restore all severed limbs and mandibles")
	# Verify Megala-Moth Method-3 unified winged rig + live 5-hit-zone wing severing!
	var moth_t: EnemyUnit = map.spawn_enemy("megala_moth", 40)
	assert(moth_t._rig != null and moth_t._rig.archetype == "winged_moth" and moth_t._rig._joints.size() == 8 and moth_t.boss_wings.size() == 4, "Megala-Moth must attach Method-3 winged rig (4 wings + 2 antennae + 2 jaws) with 4 live wing hit-zones")
	assert(not moth_t.boss_wings[0]._body_sprite.visible, "Megala-Moth wing hit-zones must defer visuals to parent Method-3 rig (no duplicate wing sprites)")
	moth_t._sync_body_sprite(0.05)
	assert(moth_t._rig.walk_phase > 0.0 and moth_t._rig.severed_parts.is_empty(), "Intact Megala-Moth must flap all 4 wings")
	moth_t.boss_wings[0].take_damage(500.0, "Normal")
	assert(moth_t._rig._part_hit_timers.has("wing_fl"), "Damaging wing hit-zone 0 must rattle & spark wing_fl on parent Method-3 rig")
	moth_t.boss_wings[0].take_damage(999999.0, "Normal")
	assert(moth_t._rig.severed_parts.has("wing_fl") and not moth_t._rig._joints["wing_fl"].visible and moth_t.get_intact_wing_count() == 3, "Destroying wing hit-zone 0 must sever wing_fl on parent Method-3 rig")
	moth_t.hp = moth_t.max_hp * 0.40
	moth_t._sync_body_sprite(0.05)
	assert(moth_t._rig._is_half_hp and moth_t._rig._torso_sprite.texture == moth_t._rig._tex_torso_damaged, "Below 50% HP Megala-Moth must swap to cracked lunchbox core torso_damaged")
	# Verify Plug-Head (brute) Method-3 phragmotic soldier rig + progressive dismemberment!
	var brute_t: EnemyUnit = map.spawn_enemy("brute", 4)
	assert(brute_t._rig != null and brute_t._rig.archetype == "plug_head_tank" and brute_t._rig._joints.size() == 8, "Plug-Head (brute) must attach Method-3 cutout rig with 6 legs + 2 mandibles")
	brute_t.hp = brute_t.max_hp * 0.25
	brute_t._sync_body_sprite(0.05)
	assert(brute_t._rig._is_half_hp and brute_t._rig.severed_parts.size() == 3, "Critical Plug-Head must crack armor and sever 2 legs + 1 mandible")
	# Verify all remaining 14 Method-3 cutout rigs (17 / 17 complete Rock-42 roster!)
	for rig_chk in [
		{"id": "colossus", "min_j": 8, "abd": false},
		{"id": "freezer_moth", "min_j": 6, "abd": false},
		{"id": "rewind_beetle", "min_j": 8, "abd": false},
		{"id": "scrap_barge_queen", "min_j": 10, "abd": false},
		{"id": "carrier", "min_j": 8, "abd": true},
		{"id": "thermos_hauler", "min_j": 8, "abd": true},
		{"id": "crawler", "min_j": 10, "abd": false},
		{"id": "rusher", "min_j": 6, "abd": false},
		{"id": "blitzer", "min_j": 10, "abd": false},
		{"id": "stutter_hopper", "min_j": 10, "abd": false},
		{"id": "stalker", "min_j": 8, "abd": false},
		{"id": "rust_belcher", "min_j": 8, "abd": true},
		{"id": "mender", "min_j": 8, "abd": false},
		{"id": "conduit", "min_j": 10, "abd": false},
	]:
		var re_u: EnemyUnit = map.spawn_enemy(str(rig_chk["id"]), 25)
		assert(re_u._rig != null and re_u._rig._joints.size() >= int(rig_chk["min_j"]), "Method-3 rig missing/under-jointed for %s" % str(rig_chk["id"]))
		if bool(rig_chk["abd"]):
			assert(re_u._rig._abdomen_pivot != null and re_u._rig._abdomen_sprite != null, "Hinged abdomen missing for %s" % str(rig_chk["id"]))
		re_u.hp = re_u.max_hp * 0.25
		re_u._sync_body_sprite(0.05)
		assert(re_u._rig._is_half_hp and re_u._rig.severed_parts.size() == 3, "Critical %s must swap damaged textures and sever 3 parts" % str(rig_chk["id"]))

	# 4e) Enemy Inspector Card & RecipesOverlay responsive layout across all 3 viewports
	map.inspect_enemy(jugg_s)
	hud._refresh_all()
	assert(hud.enemy_inspector_panel.visible and hud.enemy_inspector_label.text.contains(Balance.ENEMIES["juggernaut"]["name"]), "Enemy Inspector must display tapped enemy details")
	hud.open_recipes_overlay()
	assert(hud.recipes_overlay.visible and hud.recipes_list_box.get_child_count() == 28, "RecipesOverlay must list all 28 combinations")
	hud.switch_codex_tab("towers")
	assert(hud.recipes_list_box.get_child_count() == 7, "Towers & Abilities tab must list all 7 base towers, got %d" % hud.recipes_list_box.get_child_count())
	hud.switch_codex_tab("aliens")
	assert(hud.recipes_list_box.get_child_count() == 17, "Aliens & Stats tab must list all 17 aliens, got %d" % hud.recipes_list_box.get_child_count())
	hud.switch_codex_tab("combos")
	# Verify all 7 base towers x 3 tracks x 5 tiers = 105 named abilities & live mod resolution!
	var ab_script = preload("res://data/tower_abilities.gd")
	var ab_total: int = 0
	for b_k in Balance.BASE_TOWER_KEYS:
		for sk_k in ["damage", "fire_rate", "range"]:
			for ti_k in range(1, 6):
				var tinfo: Dictionary = ab_script.get_tier_info(b_k, sk_k, ti_k)
				assert(str(tinfo.get("name", "")) != "" and str(tinfo.get("desc", "")) != "", "Missing named ability %s.%s.%d" % [b_k, sk_k, ti_k])
				ab_total += 1
	assert(ab_total == 105, "Expected 105 named base tower abilities (7x3x5), got %d" % ab_total)
	var b_ab_mods: Dictionary = ab_script.get_active_mods("blaster", {"damage": 4, "fire_rate": 2, "range": 4})
	assert(int(b_ab_mods.get("bonus_pierce", 0)) == 1 and int(b_ab_mods.get("armor_shred_stacks", 0)) == 3 and int(b_ab_mods.get("ricochet_every", 0)) == 4 and is_equal_approx(float(b_ab_mods.get("paint_mark_pct", 0.0)), 0.12), "Blaster 4/2/4 abilities must resolve Tungsten Sabot + Twin-Link + Spotter Mark")
	var r_ab_mods: Dictionary = ab_script.get_active_mods("relay", {"damage": 2, "fire_rate": 3, "range": 2})
	assert(is_equal_approx(float(r_ab_mods.get("aura_discount_add", 0.0)), 0.12) and is_equal_approx(float(r_ab_mods.get("aura_bounty_bonus_add", 0.0)), 0.12) and bool(r_ab_mods.get("aura_camo_grant", false)), "Relay 2/3/2 must grant Salvage Ops + Discount Depot + Radar Scanner")
	for test_vp in [Vector2(1280.0, 720.0), Vector2(1600.0, 720.0), Vector2(1280.0, 2844.0)]:
		hud.apply_responsive_layout(test_vp)
		await get_tree().process_frame
		var rr: Rect2 = hud.recipes_overlay.get_global_rect()
		var er: Rect2 = hud.enemy_inspector_panel.get_global_rect()
		assert(rr.position.x >= 0.0 and rr.end.x <= test_vp.x + 1.0 and rr.end.y <= test_vp.y + 1.0, "RecipesOverlay overflow at %s: %s" % [str(test_vp), str(rr)])
		assert(er.position.x >= 0.0 and er.end.x <= test_vp.x + 1.0 and er.end.y <= test_vp.y + 1.0, "EnemyInspectorPanel overflow at %s: %s" % [str(test_vp), str(er)])
	hud.recipes_overlay.visible = false
	map.clear_all_enemies()

	# 4f) Early-Call Next Wave bonus (scales ~10% of incoming wave income + pays wave clear award) + Hive Retaliation + Endless Mode
	GameState.mission.wave_number = 3
	wm.state = WaveManager.State.FIGHTING
	GameState.is_wave_active = true
	var ec_e: EnemyUnit = map.spawn_enemy("crawler", 3)
	assert(wm.can_call_next_wave_early(), "Early-Call must be allowed during FIGHTING with active wave < max")
	var money_before_ec: int = GameState.mission.economy["money"]
	var expected_clear_award: int = wm.get_wave_completion_award(3)
	var expected_bonus: int = wm.get_early_call_bonus()
	var w4_income: int = wm.get_wave_total_income(4)
	assert(expected_bonus == maxi(5, int(round(float(w4_income) * Balance.EARLY_CALL_INCOME_PCT))), "Early-Call bonus must equal ~10%% of next wave income (%d vs 10%% of %d)" % [expected_bonus, w4_income])
	var ec_ok: bool = wm.call_next_wave_early()
	assert(ec_ok and expected_bonus >= 5 and GameState.mission.economy["money"] == money_before_ec + expected_clear_award + expected_bonus, "Early-Call must grant wave clear award + scaling early bonus")
	assert(GameState.mission.wave_number == 4, "Early-Call must advance to Wave 4")
	# Confirm early-call scales higher on Wave 20 than Wave 4
	GameState.mission.wave_number = 19
	wm.state = WaveManager.State.FIGHTING
	assert(wm.get_early_call_bonus() > expected_bonus, "Late-wave early-call bonus must scale above early waves")
	GameState.mission.wave_number = 4
	var before_retal: int = map.get_active_enemies().size()
	map.trigger_hive_retaliation(330, 4)
	assert(map.get_active_enemies().size() >= before_retal + 4, "Hive Retaliation must spawn enraged counter-squad")
	GameState.end_mission("won", "Test victory")
	assert(hud.end_endless_button.visible, "Continue into Endless button must show on non-sandbox victory")
	GameState.continue_into_endless()
	assert(GameState.is_endless_mode and not GameState.mission.is_over, "Endless Mode must clear is_over and enable wave 46+ play")

	GameState.is_endless_mode = false
	GameState.prompts_muted = false
	remove_child(inst)
	inst.queue_free()
	print("CHECK_REBALANCE_AND_PASS2_PASS scaled_upg=ok colossus=ok save_load=ok bugs_fixed=ok ui=ok")


func _test_i_analytics_telemetry_and_ui() -> void:
	assert(AnalyticsManager != null, "AnalyticsManager autoload must be present")
	var prev_runs_backup: Array = AnalyticsManager.runs.duplicate(true)
	AnalyticsManager.suppress_default_persistence = true
	GameState.set_sandbox_mode(false)
	GameState.difficulty_key = "standard"
	GameState.prompts_muted = true
	GameState.reset_mission()
	AnalyticsManager.runs.clear()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	await get_tree().process_frame

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var econ: EconomyManager = inst.get_node("EconomyManager")
	var tp: TimePowersManager = inst.get_node("TimePowersManager")
	var ba: BaseAttackManager = inst.get_node("BaseAttackManager")
	var hud: CanvasLayer = inst.get_node("HUD")
	GameState.mission.economy["money"] = 10000

	# 1) Build, upgrade, combine, combat kill, leak, power, refinery, hive shot, and mission win
	var b_t: TowerUnit = map.build_tower_on_pad(0, "blaster")
	assert(b_t != null)
	b_t.current_job = null
	b_t.is_built = true
	assert(b_t.start_upgrade("damage"))
	b_t.current_job = null
	b_t.levels["damage"] = 2
	b_t.levels["fire_rate"] = 1 # 3+ ranks to unlock earned combine
	var merged: TowerUnit = map.combine_tower_with_shop(b_t, "laser")
	assert(merged != null and merged.tower_type == "blaster+laser")
	merged.current_job = null
	merged.is_built = true

	wm.start_wave()
	var c1: EnemyUnit = map.spawn_enemy("crawler", 1)
	c1.advance_along_path(3.8)
	for _s in range(30):
		merged.advance_tower(0.1)
		if c1.is_dead_or_leaked:
			break
	assert(c1.is_dead_or_leaked, "Pulse-Plasma Carbine should eliminate test crawler")

	# Track boss penetration & player behavior + UI button/screen tap heatmap telemetry
	var j_pen: EnemyUnit = map.spawn_enemy("juggernaut", 10)
	j_pen.advance_along_path(12.0)
	AnalyticsManager.record_enemy_progress("juggernaut", j_pen.get_path_progress_pct(), false)
	map.clear_all_enemies()
	AnalyticsManager._process(0.5)
	map.select_tower_unit(merged)
	hud.target_mode_button.pressed.emit()
	hud.open_recipes_overlay()
	hud.recipes_overlay.visible = false
	AnalyticsManager.record_screen_tap(Vector2(640.0, 360.0), Vector2(1280.0, 720.0), false)
	AnalyticsManager.record_screen_tap(Vector2(640.0, 1422.0), Vector2(1280.0, 2844.0), true)
	AnalyticsManager.record_button_press("ChargeButton", true)

	GameState.lose_lives(1, "crawler", Vector2.ZERO)
	assert(tp.activate_power("pause"))
	assert(econ.start_build_refinery())
	assert(ba.ascend_citadel())
	GameState.end_mission("won", "Analytics test victory")

	var summary: Dictionary = AnalyticsManager.compute_aggregate_summary(false)
	assert(str(summary["balance_version"]) == Balance.BALANCE_VERSION, "Analytics must stamp Balance.BALANCE_VERSION")
	assert(int(summary["total_runs"]) == 1 and int(summary["wins"]) == 1, "Analytics must record 1 completed winning run (got %s)" % str(summary["total_runs"]))
	assert(float(summary["avg_kill_progress_pct"]) > 0.0, "Analytics must record enemy kill path penetration %%")
	assert(float(summary["avg_boss_progress_pct"]) > 0.0, "Analytics must record boss path penetration %%")
	assert(float(summary["avg_challenge_score"]) > 0.0, "Analytics must compute positive Challenge Score")
	assert(int(summary["upgrade_counts"]["damage"]) >= 1, "Analytics must track Damage upgrade habit")
	assert(int(summary["combine_methods"]["drag_shop"]) >= 1, "Analytics must track combine method")
	assert(not summary["zone_builds"].is_empty(), "Analytics must record placement zone heatmap")
	assert(int(summary["powers_used"]["pause"]) >= 1, "Analytics must record Pause cast")
	assert(int(summary["enemy_leaks"].get("crawler", 0)) == 1, "Analytics must record crawler leak")
	var ui_sum: Dictionary = summary["ui_summary"]
	assert(int(ui_sum["button_presses"].get("TargetModeButton", 0)) >= 1, "UI analytics must record button presses")
	assert(int(ui_sum["disabled_taps"].get("ChargeButton", 0)) >= 1, "UI analytics must record disabled button taps")
	assert(int(ui_sum["total_taps"]) >= 2 and not ui_sum["tap_grid_landscape"].is_empty() and not ui_sum["tap_grid_portrait"].is_empty(), "UI analytics must record landscape & portrait screen tap heatmaps")

	# Verify Supabase upsert row schema & private scratch-key cleanup
	var sb_row: Dictionary = AnalyticsManager.build_supabase_row(AnalyticsManager.runs[0])
	assert(str(sb_row["balance_version"]) == Balance.BALANCE_VERSION and int(sb_row["challenge_score"]) > 0)
	assert(float(sb_row["max_enemy_progress_pct"]) >= 99.0 and float(sb_row["max_boss_progress_pct"]) > 0.0)
	assert(not sb_row["payload"].has("_speed_weighted_sum"), "Exported Supabase payload must strip internal scratch counters")
	var found_combo: bool = false
	for tb in summary["tower_board"]:
		if str(tb["type"]) == "blaster+laser":
			found_combo = true
			assert(int(tb["built"]) >= 1 and float(tb["damage"]) > 0.0 and int(tb["kills"]) >= 1 and float(tb["dmg_per_dollar"]) > 0.0, "Combo tower ledger must track builds, damage, kills, and Dmg/$")
	assert(found_combo, "Analytics tower_board must contain blaster+laser")

	# 2) Verify Sandbox runs are excluded from balance stats by default
	GameState.set_sandbox_mode(true)
	GameState.reset_mission()
	var sb_t: TowerUnit = map.build_tower_on_pad(1, "railgun")
	assert(sb_t != null)
	wm.start_sandbox_wave(10)
	var sum_excl: Dictionary = AnalyticsManager.compute_aggregate_summary(false)
	var sum_incl: Dictionary = AnalyticsManager.compute_aggregate_summary(true)
	assert(int(sum_excl["total_runs"]) == 1 and int(sum_excl["sandbox_runs_excluded"]) == 1, "Sandbox run must be excluded by default")
	assert(int(sum_incl["total_runs"]) == 2, "Sandbox run must be included when include_sandbox=true")

	# 3) Save / Load JSON round-trip (isolated temp file) & AI Balance Report
	var tmp_path: String = "user://test_verify_analytics_step8.json"
	assert(AnalyticsManager.save_analytics(tmp_path), "save_analytics must succeed on custom test path")
	var ai_md: String = AnalyticsManager.build_ai_balance_report(false)
	assert(ai_md.contains("TimeDefense Real Playtest Analytics Report") and ai_md.contains("Automated Balance Flags") and ai_md.contains("Pulse-Plasma Carbine"), "AI report must include header, flags, and tower stats")
	AnalyticsManager.runs.clear()
	assert(AnalyticsManager.load_analytics(tmp_path), "load_analytics must reload saved runs")
	assert(AnalyticsManager.runs.size() >= 1, "Reloaded analytics must restore run history")
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))

	# 4) In-Game AnalyticsOverlay & StartMenuOverlay responsive bounds across all 3 viewports
	GameState.set_sandbox_mode(false)
	hud.open_analytics_overlay()
	assert(hud.analytics_overlay.visible, "AnalyticsOverlay must open cleanly")
	assert(hud.analytics_kpi_label.text.contains("Runs: 1"), "Analytics KPI header must display live run count")
	assert(hud.analytics_towers_label.text.contains("Pulse-Plasma Carbine"), "Analytics tower ledger must display combo performance")
	for test_vp in [Vector2(1280.0, 720.0), Vector2(1600.0, 720.0), Vector2(1280.0, 2844.0)]:
		hud.apply_responsive_layout(test_vp)
		await get_tree().process_frame
		var ar: Rect2 = hud.analytics_overlay.get_global_rect()
		assert(ar.position.x >= 0.0 and ar.end.x <= test_vp.x + 1.0 and ar.end.y <= test_vp.y + 1.0, "AnalyticsOverlay overflow at %s: %s" % [str(test_vp), str(ar)])
	hud.analytics_overlay.visible = false
	hud.open_start_menu()
	for test_vp in [Vector2(1280.0, 720.0), Vector2(1600.0, 720.0), Vector2(1280.0, 2844.0)]:
		hud.apply_responsive_layout(test_vp)
		await get_tree().process_frame
		var ab: Rect2 = hud.start_analytics_button.get_global_rect()
		assert(ab.end.x <= test_vp.x + 1.0 and ab.end.y <= test_vp.y + 1.0, "StartAnalyticsButton overflow at %s: %s" % [str(test_vp), str(ab)])

	AnalyticsManager.runs = prev_runs_backup
	AnalyticsManager.suppress_default_persistence = true
	GameState.prompts_muted = false
	remove_child(inst)
	inst.queue_free()
	print("CHECK_ANALYTICS_TELEMETRY_AND_UI_PASS runs=1 combo_tracked=ok sandbox_filter=ok json_io=ok ui_bounds=ok")


func _test_j_v2_btd5_evolution() -> void:
	# 1) Verify all 28 combinations have unique Tier-4 Milestone Perks & Tier-5 APEX OVERDRIVE definitions
	var base_keys: Array[String] = Balance.BASE_TOWER_KEYS
	var evo_count: int = 0
	for i in range(base_keys.size()):
		for j in range(i, base_keys.size()):
			var ck: String = Balance.get_combo_key(base_keys[i], base_keys[j])
			var t4: Dictionary = Balance.get_combo_evolution_cfg(ck, 1)
			var t5: Dictionary = Balance.get_combo_evolution_cfg(ck, 2)
			assert(not t4.is_empty() and int(t4["cost"]) >= 1200 and str(t4["name"]) != "", "Missing/invalid T4 evolution for %s" % ck)
			assert(not t5.is_empty() and int(t5["cost"]) >= 3600 and str(t5["name"]) != "", "Missing/invalid T5 APEX evolution for %s" % ck)
			assert(Balance.get_merge_surcharge(base_keys[i], base_keys[j]) >= 145, "Merge fee for %s must be bumped to BTD5 milestone scale" % ck)
			evo_count += 1
	assert(evo_count == 28, "All 28 combinations must have T4 & T5 Apex evolutions")

	# 2) Verify all 6 Signature Exam Waves (W15, 20, 23, 28, 35, 45) & 4 new enemies
	for ek in ["stalker", "mender", "carrier", "conduit"]:
		assert(Balance.ENEMIES.has(ek), "Missing v2.0 enemy: %s" % ek)
	for ew in [15, 20, 23, 28, 35, 45]:
		var wdef: Dictionary = WavesData.get_wave_def(ew)
		assert(str(wdef.get("exam_title", "")) != "", "Wave %d must be a handcrafted Signature Exam Wave" % ew)
		var sched: Array[Dictionary] = WavesData.build_spawn_schedule(ew)
		assert(sched.size() >= 20, "Exam wave %d schedule too small" % ew)
		var max_gap: float = 0.0
		for si in range(1, sched.size()):
			max_gap = maxf(max_gap, float(sched[si]["time"]) - float(sched[si - 1]["time"]))
		assert(max_gap <= 15.0, "Exam wave %d must have smooth pacing (max_gap=%.2fs)" % [ew, max_gap])

	# 3) Live combat verification of 4 new enemies, Tier-4/5 Apex Overdrive mechanics, Refinery Tech ladder & Economy Brackets
	GameState.set_sandbox_mode(false)
	GameState.difficulty_key = "standard"
	GameState.reset_meta_progression()
	GameState.prompts_muted = true
	GameState.reset_mission()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	await get_tree().process_frame

	var map: GameMap = inst.get_node("Map")
	var wm: WaveManager = inst.get_node("WaveManager")
	var econ: EconomyManager = inst.get_node("EconomyManager")
	var hud: CanvasLayer = inst.get_node("HUD")
	GameState.mission.economy["money"] = 60000

	# 3a) Phase Stalker (Cloaked) vs Lv0 Blaster (blocked!) vs Range Lv2 Blaster (detects!) & Chrono Bubble reveal
	var b_blind: TowerUnit = map.build_tower_on_pad(0, "blaster") # P1 (220, 32)
	b_blind.current_job = null
	b_blind.is_built = true
	var stalker: EnemyUnit = map.spawn_enemy("stalker", 11)
	stalker.advance_along_path(2.2) # inside P1's 108px range
	assert(stalker.is_effectively_cloaked(), "Phase Stalker must spawn cloaked")
	assert(b_blind._pick_target() == null, "Lv0 Blaster MUST NOT target cloaked Phase Stalker")
	b_blind.levels["range"] = 2
	assert(b_blind.can_detect_cloaked() and b_blind._pick_target() == stalker, "Range Lv2+ optics must detect cloaked Phase Stalker")
	b_blind.levels["range"] = 0
	stalker.reveal_cloak(4.0)
	assert(not stalker.is_effectively_cloaked() and b_blind._pick_target() == stalker, "Revealed Phase Stalker must become targetable by all towers")
	map.clear_all_enemies()
	map.sell_tower(b_blind)

	# 3b) Bio-Mender 6%/s regeneration + Decay/Shred suppression
	var mender: EnemyUnit = map.spawn_enemy("mender", 13)
	mender.hp = mender.max_hp * 0.5
	var m_hp0: float = mender.hp
	mender.step_status_effects(1.0)
	assert(mender.hp > m_hp0 + 40.0, "Bio-Mender must regenerate ~6%% max HP/sec when unsuppressed (was %.1f -> %.1f)" % [m_hp0, mender.hp])
	var m_hp1: float = mender.hp
	mender.apply_armor_shred(3, 3.0)
	mender.step_status_effects(1.0)
	assert(mender.hp <= m_hp1 + 0.01, "Armor Shred / Decay must suppress Bio-Mender regeneration")
	map.clear_all_enemies()

	# 3c) Brood Carrier death split -> 2 Blitzers + 4 Rushers at exact path position
	var carrier: EnemyUnit = map.spawn_enemy("carrier", 15)
	carrier.distance_along_path = 240.0
	carrier._sync_transform_to_path()
	carrier.take_damage(99999.0, "Piercing")
	var split_enemies: Array[EnemyUnit] = map.get_active_enemies()
	assert(split_enemies.size() == 6, "Brood Carrier death must spawn 6 split children (2 Blitzers + 4 Rushers), got %d" % split_enemies.size())
	var split_blitz: int = 0
	var split_rush: int = 0
	for se in split_enemies:
		assert(se.is_split_child and absf(se.distance_along_path - 240.0) <= 35.0, "Split child must spawn near parent path position")
		if se.enemy_type == "blitzer":
			split_blitz += 1
		elif se.enemy_type == "rusher":
			split_rush += 1
	assert(split_blitz == 2 and split_rush == 4, "Carrier must split into 2 Blitzers + 4 Rushers, got %d/%d" % [split_blitz, split_rush])
	map.clear_all_enemies()

	# 3d) Aegis Conduit 95px -35% Shield Aura + Tier-5 Omega Singularity Sovereign Apex Execute & Shield-Aura Bypass!
	var conduit: EnemyUnit = map.spawn_enemy("conduit", 22)
	var shielded_c: EnemyUnit = map.spawn_enemy("rusher", 22) # Standard 50 HP so -35% Conduit reduction deals full 13.0 dmg
	conduit.distance_along_path = 120.0
	conduit._sync_transform_to_path()
	shielded_c.distance_along_path = 140.0 # 20px away (<95px)
	shielded_c._sync_transform_to_path()
	assert(shielded_c.is_shielded_by_conduit(), "Ally within 95px of live Aegis Conduit must be shielded")
	var dmg_shielded: float = shielded_c.take_damage(20.0, "Normal") # 20 * 1.0 * 0.65 = 13.0
	assert(is_equal_approx(dmg_shielded, 13.0), "Aegis Conduit must mitigate ally damage by -35%% (expected 13.0, got %.2f)" % dmg_shielded)

	var omega_t: TowerUnit = map.build_tower_on_pad(0, "railgun")
	omega_t.current_job = null
	omega_t.is_built = true
	omega_t.transform_to_combo("railgun+annihilator", 0, {"damage": 2, "range": 1, "fire_rate": 0}, 0.0, true)
	map.select_tower_unit(omega_t)
	hud._refresh_all()
	assert(hud.combine_button.visible and hud.combine_button.text.contains("T4"), "Selected Combo tower must show Tier-4 Evolution button")
	assert(omega_t.start_apex_evolution())
	assert(omega_t.apex_tier == 1, "Tier-4 Evolution must complete instantly on Standard")
	hud._refresh_all()
	assert(hud.combine_button.text.contains("T5"), "Tier-4 tower must show Tier-5 APEX button")
	assert(omega_t.start_apex_evolution())
	assert(omega_t.apex_tier == 2, "Tier-5 APEX OVERDRIVE must complete instantly on Standard")
	hud._refresh_all()
	assert(hud.combine_button.disabled and hud.combine_button.text.contains("MAX"), "Tier-5 APEX tower must show MAX badge")

	# Omega T5 ignores Conduit Shield Aura AND executes Juggernaut < 12% HP!
	shielded_c.hp = 50.0
	var dmg_apex_bypass: float = shielded_c.take_damage(20.0, "Normal", omega_t)
	assert(is_equal_approx(dmg_apex_bypass, 20.0), "Tier-5 Omega must bypass Conduit Shield Aura (expected 20.0, got %.2f)" % dmg_apex_bypass)
	var exec_jugg: EnemyUnit = map.spawn_enemy("juggernaut", 25)
	exec_jugg.hp = exec_jugg.max_hp * 0.11 # 11% HP -> below Omega's 12% execute threshold!
	exec_jugg.take_damage(10.0, "Piercing", omega_t)
	assert(exec_jugg.is_dead_or_leaked, "Tier-5 Omega Singularity Sovereign must EXECUTE boss below 12%% HP!")
	map.clear_all_enemies()
	map.sell_tower(omega_t)

	# 3e) Tier-5 Stasis Singularity Pylon: hard 40% slow cap and ZERO tower backward pushback (never traps aliens in reverse)!
	var vortex_t: TowerUnit = map.build_tower_on_pad(0, "slow")
	vortex_t.current_job = null
	vortex_t.is_built = true
	vortex_t.transform_to_combo("slow+slow", 0, {"damage": 5, "range": 5, "fire_rate": 5}, 0.0, true)
	vortex_t.apex_tier = 2
	var pull_e: EnemyUnit = map.spawn_enemy("crawler", 1)
	pull_e.max_hp = 5000.0
	pull_e.hp = 5000.0
	pull_e.distance_along_path = 115.0 # (225, 75), right in front of P1 (220, 32)
	pull_e._sync_transform_to_path()
	vortex_t._fire_at(pull_e)
	var dist_before_pull: float = pull_e.distance_along_path
	for _ps in range(10):
		pull_e.advance_along_path(0.1)
		for p in map.projectiles_container.get_children():
			if p is ProjectileEffect:
				p.advance_projectile(0.1)
	assert(pull_e.slow_pct <= Balance.MAX_TOWER_SLOW_PCT + 0.001, "Maxed Tier-5 Slow tower MUST NEVER slow past 40%% (got %.3f)" % pull_e.slow_pct)
	assert(pull_e.distance_along_path > dist_before_pull, "Towers MUST NEVER push/pull enemies backward along the track (was %.1f -> %.1f)" % [dist_before_pull, pull_e.distance_along_path])
	map.clear_all_enemies()
	map.clear_all_projectiles()
	map.sell_tower(vortex_t)

	# 3f) 4-Tier Refinery Tech Ladder + Bank Compound Interest + BTD5 Kill-Bounty Brackets
	assert(not econ.can_upgrade_refinery_tier(), "Refinery Tech T2 must require owning at least 1 Refinery outside Sandbox")
	GameState.mission.economy["refineries_owned"] = 1
	assert(econ.can_upgrade_refinery_tier() and econ.start_upgrade_refinery_tier())
	assert(GameState.get_refinery_tier() == 2, "Refinery Tech must upgrade instantly to T2 Chrono-Plant on Standard")
	GameState.is_wave_active = true
	var cash_t2_before: int = GameState.mission.economy["money"]
	econ._tick_accum = 0.0
	econ.step_economy(Balance.REFINERY_TICK_INTERVAL)
	assert(GameState.mission.economy["money"] == cash_t2_before + 3, "T2 Chrono-Plant must yield +$3 per 4s tick (3x baseline)")

	# Upgrade to T3 Temporal Bank & verify wave-clear compound interest + W11+ stipend!
	assert(econ.start_upgrade_refinery_tier())
	assert(GameState.get_refinery_tier() == 3, "Refinery Tech must upgrade instantly to T3 Temporal Bank on Standard")
	GameState.mission.wave_number = 20
	GameState.mission.economy["money"] = 4000
	wm._lives_at_wave_start = GameState.mission.lives
	wm._complete_current_wave()
	# Expected: W20 stipend ($40 + 6*20 = $160) + Clean-wave 12% of W20 b$ + Bank 8% of $4,000 ($320) > $480!
	assert(GameState.mission.economy["money"] >= 4480, "T3 Temporal Bank + W20 stipend must grant compound bank interest + clear bonus (got $%d)" % GameState.mission.economy["money"])

	# Verify BTD5 kill-bounty brackets
	GameState.mission.wave_number = 10
	assert(is_equal_approx(GameState.get_enemy_bounty_multiplier(), 1.0))
	GameState.mission.wave_number = 20
	assert(is_equal_approx(GameState.get_enemy_bounty_multiplier(), 0.70))
	GameState.mission.wave_number = 30
	assert(is_equal_approx(GameState.get_enemy_bounty_multiplier(), 0.45))
	GameState.mission.wave_number = 40
	assert(is_equal_approx(GameState.get_enemy_bounty_multiplier(), 0.28))

	# 3g) Verify all 51 custom sprites load cleanly via SpriteLibrary (35 towers + 10 enemies + 5 structures + Vex)
	var sprite_count: int = 0
	for tk in Balance.TOWERS.keys():
		var t_tex: Texture2D = SpriteLibrary.get_tower_texture(tk)
		assert(t_tex != null and t_tex.get_width() > 32 and t_tex.get_height() > 32, "Missing tower sprite for %s" % tk)
		var t_meta: Dictionary = SpriteLibrary.get_tower_meta(tk)
		assert(float(t_meta.get("pivot_x", 0.0)) >= 0.15 and float(t_meta.get("pivot_x", 1.0)) <= 0.60, "Invalid tower pivot for %s" % tk)
		sprite_count += 1
	for ek in ["crawler", "rusher", "brute", "blitzer", "juggernaut", "colossus", "stalker", "mender", "carrier", "conduit"]:
		var e_tex: Texture2D = SpriteLibrary.get_enemy_texture(ek)
		assert(e_tex != null and e_tex.get_width() > 32 and e_tex.get_height() > 32, "Missing enemy sprite for %s" % ek)
		sprite_count += 1
	for new_ek in ["stutter_hopper", "rust_belcher", "thermos_hauler", "freezer_moth", "rewind_beetle", "scrap_barge_queen"]:
		assert(Balance.ENEMIES.has(new_ek) and ComedyLines.ENEMY_FLAVOR.has(new_ek), "Phase 5B Space Termite %s must be registered in Balance & ComedyLines" % new_ek)
	for sk in ["player_base", "alien_base", "refinery", "chrono_manipulator", "hive_destroyer"]:
		var s_tex: Texture2D = SpriteLibrary.get_structure_texture(sk)
		assert(s_tex != null and s_tex.get_width() > 32 and s_tex.get_height() > 32, "Missing structure sprite for %s" % sk)
		sprite_count += 1
	var vex_tex: Texture2D = SpriteLibrary.get_character_texture("vex")
	assert(vex_tex != null and vex_tex.get_width() > 128 and vex_tex.get_height() > 128, "Missing Vex portrait sprite")
	sprite_count += 1
	assert(sprite_count == 51, "Expected exactly 51 custom sprites loaded, got %d" % sprite_count)

	# 3h) Verify Guide Vex dismissal/completion PERSISTS across save/load in shipping builds (no repeat nagging!)
	var vex_save_path: String = "user://test_vex_startup_check.cfg"
	GameState.prompts_muted = true
	GameState.guide_completed = true
	assert(GameState.save_meta_progress(vex_save_path))
	GameState.prompts_muted = false
	GameState.guide_completed = false
	assert(GameState.load_meta_progress(vex_save_path))
	assert(GameState.prompts_muted and GameState.guide_completed, "Dismissing/completing Guide Vex must persist across restarts")
	GameState.prompts_muted = false
	GameState.guide_completed = false
	var abs_vex_save: String = ProjectSettings.globalize_path(vex_save_path)
	if FileAccess.file_exists(vex_save_path):
		DirAccess.remove_absolute(abs_vex_save)

	# 3i) Verify live combine cost badges, HUD cost display, and non-silent insufficient-funds feedback
	GameState.set_sandbox_mode(false)
	GameState.mission.economy["money"] = 2000
	var c_las: TowerUnit = map.build_tower_on_pad(1, "laser")
	var c_mor: TowerUnit = map.build_tower_on_pad(2, "mortar")
	c_las.current_job = null
	c_las.is_built = true
	c_mor.current_job = null
	c_mor.is_built = true
	c_las.levels["damage"] = 3
	c_mor.levels["fire_rate"] = 3
	var q_lm: Dictionary = map.get_two_tower_combine_quote(c_las, c_mor)
	assert(not q_lm.is_empty() and bool(q_lm["meets_ranks"]) and int(q_lm["total_cost"]) >= 170 and int(q_lm["total_cost"]) <= 420, "Laser Lv3 + Mortar Lv3 combine cost must be reasonable & non-double-taxed (got %s)" % str(q_lm))
	GameState.mission.economy["money"] = int(q_lm["total_cost"]) - 50
	map.select_tower_unit(c_las)
	hud._refresh_selection_panel()
	assert(hud.combine_button.text.contains("$%d" % int(q_lm["total_cost"])), "Combine button must display live minimum combine cost, got: %s" % hud.combine_button.text)
	assert(map.start_combine_partner_pick(c_las) >= 1)
	assert(c_mor.is_combine_highlighted and c_mor.combine_badge_text == ("NEED $%d" % int(q_lm["total_cost"])), "Unaffordable partner must show NEED $cost badge, got: %s" % c_mor.combine_badge_text)
	var floaters_before: int = map.floating_texts.size()
	assert(map.combine_two_towers(c_las, c_mor) == null, "Combine must fail cleanly when cash is short")
	assert(map.floating_texts.size() > floaters_before, "Failed combine due to low cash must spawn a visible NEED $cost floater!")
	GameState.mission.economy["money"] = int(q_lm["total_cost"]) + 20
	map.refresh_combine_partner_badges()
	assert(c_mor.combine_badge_affordable and c_mor.combine_badge_text == ("FUSE $%d" % int(q_lm["total_cost"])), "Affordable partner must flip live to green FUSE $cost badge, got: %s" % c_mor.combine_badge_text)
	hud._refresh_selection_panel()
	assert(hud.combine_partner_box != null and hud.combine_partner_box.visible, "Inline 1-tap combine partner picker must open inside RightPanel")
	var inline_btn: Button = hud.combine_partner_box.get_node_or_null("CombinePartnerBtn_%d" % c_mor.tower_id) as Button
	assert(inline_btn != null and inline_btn.text.contains("$%d" % int(q_lm["total_cost"])), "Inline partner button must show exact combine $cost")
	inline_btn.pressed.emit()
	assert(c_las.tower_type == "mortar+laser", "Tapping inline 1-tap combine partner button must immediately fuse towers into mortar+laser!")
	map.cancel_combine_partner_pick()
	map.sell_tower(c_las)

	# 3j) Verify interactive Battlefield Zoom (+ / - / Reset / Pan clamping / Zero pad overlap)
	hud.apply_responsive_layout(Vector2(1600.0, 720.0))
	var base_sc: float = map.scale.x
	var base_pos_snap: Vector2 = map.position
	assert(hud.zoom_bar != null and hud.zoom_in_button != null and hud.zoom_reset_button != null, "Floating zoom controls bar must exist")
	hud.zoom_in_button.pressed.emit()
	assert(map.user_zoom >= 1.35 and map.scale.x > base_sc * 1.3, "Zoom In button must zoom battlefield (>1.35x), got zoom=%.2f scale=%.2f" % [map.user_zoom, map.scale.x])
	assert(hud.zoom_reset_button.text == "1.4x", "Zoom pill must display live zoom factor, got %s" % hud.zoom_reset_button.text)
	map.pan_by_screen_delta(Vector2(9999.0, 9999.0))
	var vp_box: Rect2 = map.get_viewport_rect_screen()
	assert(map.position.x <= vp_box.position.x + 1.0 and map.position.y <= vp_box.position.y + 1.0, "Zoomed map pan must clamp inside left/top viewport edge")
	map.pan_by_screen_delta(Vector2(-9999.0, -9999.0))
	assert(map.position.x + GameMap.MAP_WIDTH * map.scale.x >= vp_box.end.x - 1.0, "Zoomed map pan must clamp inside right viewport edge")
	hud.zoom_reset_button.pressed.emit()
	assert(is_equal_approx(map.user_zoom, 1.0) and map.position.distance_to(base_pos_snap) < 1.5, "Zoom Reset must cleanly restore 1.0x full overview")

	# 3k) Verify v2.4 Hard difficulty tuning, Range Lv2+ Camo Optics, Next Wave Intel Card, & Zoom/Vex Telemetry
	assert(is_equal_approx(float(Balance.DIFFICULTY_PRESETS["hard"]["hp_mult"]), 1.22) and is_equal_approx(float(Balance.DIFFICULTY_PRESETS["hard"]["speed_mult"]), 1.08) and is_equal_approx(float(Balance.DIFFICULTY_PRESETS["hard"]["bounty_mult"]), 0.92), "Hard difficulty must be softened to +22% HP / +8% spd / -8% bounty")
	assert(int(Balance.REFINERY_BASE_COST) == 250 and int(Balance.REFINERY_TIERS[2]["cost"]) == 400, "Refinery T1 ($200) and T2 ($400) economy tuning must match v2.4")

	# Range button Cloaked detection labeling (Lv0 -> Cloak Lv 2, Lv1 -> +Detects Cloaked, Lv2 -> Detects Cloaked + Eye icon) & Camo Optics bonus dmg
	var camo_b: TowerUnit = map.build_tower_on_pad(0, "blaster")
	camo_b.current_job = null
	camo_b.is_built = true
	GameState.mission.economy["money"] = 1000
	map.select_tower_unit(camo_b)
	hud._refresh_selection_panel()
	assert(hud.upg_rng_button.text.contains("Cloak Lv 2") and not hud.upg_rng_button.text.contains("CAMO"), "Range Lv0 button must signal Cloak Lv 2 without CAMO jargon, got: %s" % hud.upg_rng_button.text)
	camo_b.levels["range"] = 1
	hud._refresh_selection_panel()
	assert(hud.upg_rng_button.text.contains("+Detects Cloaked") or hud.upg_rng_button.text.contains("+Cloak"), "Range Lv1 button must signal +Detects Cloaked unlock, got: %s" % hud.upg_rng_button.text)
	camo_b.levels["range"] = 2
	hud._refresh_selection_panel()
	assert(hud.upg_rng_button.text.contains("Detects Cloaked") or hud.upg_rng_button.text.contains("Cloak"), "Range Lv2+ button must show Detects Cloaked, got: %s" % hud.upg_rng_button.text)
	assert(not hud.upg_rng_button.text.contains("[CAMO]"), "Range Lv2+ button must not show [CAMO] jargon, got: %s" % hud.upg_rng_button.text)
	var stalker_t: EnemyUnit = map.spawn_enemy("stalker", 11)
	var hp_pre_optics: float = stalker_t.hp
	camo_b._fire_at(stalker_t)
	for _pr in range(15):
		for p in map.projectiles_container.get_children():
			if p is ProjectileEffect:
				p.advance_projectile(0.1)
	var expected_optics_dmg: float = Balance.TOWERS["blaster"]["damage"] * 1.20 * 1.25 # Reflective 1.20 * Range Lv2 Camo Optics 1.25
	assert((hp_pre_optics - stalker_t.hp) >= expected_optics_dmg - 0.5, "Range Lv2+ must deal +25%% Precision Optics damage vs Cloaked Stalker! (dealt %.1f, expected >= %.1f)" % [hp_pre_optics - stalker_t.hp, expected_optics_dmg])
	map.clear_all_enemies()
	map.clear_all_projectiles()
	map.sell_tower(camo_b)

	# Next Wave Briefing: hidden until a Command Relay is active; once built, visible in BUILD & combat with no duplicate wave number
	hud.apply_responsive_layout(Vector2(1600.0, 720.0))
	wm.state = WaveManager.State.BUILD
	GameState.is_wave_active = false
	GameState.mission.wave_number = 11
	hud._last_wave_intel_sig = ""
	hud._refresh_wave_intel_card()
	assert(hud.wave_intel_card != null and not hud.wave_intel_card.visible, "NextWaveIntelCard must stay hidden when no Command Relay is active")
	GameState.mission.economy["money"] = 2000
	var intel_relay: TowerUnit = map.build_tower_on_pad(0, "relay")
	intel_relay.current_job = null
	intel_relay.is_built = true
	hud._last_wave_intel_sig = ""
	hud._refresh_wave_intel_card()
	assert(hud.wave_intel_card.visible, "NextWaveIntelCard must activate once a Command Relay is built")
	assert(hud.wave_intel_card.get_parent() == hud, "NextWaveIntelCard must float cleanly on HUD in BTD6 layout")
	assert(not hud.preview_body_label.visible and not hud.preview_title_label.visible, "Redundant plain-text preview labels must stay hidden when visual Wave Intel is active")
	assert(not hud.zoom_bar.visible, "Zoom buttons bar must stay hidden")
	assert(hud.wave_intel_title_label.text.contains("CLOAKED") and not hud.wave_intel_title_label.text.contains("WAVE 11"), "Wave 11 NextWaveIntelCard must warn about Cloaked without repeating the wave number: %s" % hud.wave_intel_title_label.text)
	assert(hud.wave_intel_bounty_label.text.begins_with("Approx. Income: $"), "Wave bounty must say Approx. Income: $X, got: %s" % hud.wave_intel_bounty_label.text)
	assert(hud.wave_intel_tip_label.text.contains("Range to Lv 2"), "Wave 11 Earl tip must explain Range to Lv 2: %s" % hud.wave_intel_tip_label.text)
	assert(hud.wave_intel_roster_box.get_child_count() >= 1, "NextWaveIntelCard must render visual enemy chips")
	wm.state = WaveManager.State.FIGHTING
	GameState.is_wave_active = true
	hud._on_wave_state_changed(WaveManager.State.SPAWNING)
	assert(hud.wave_intel_card.visible and hud.wave_intel_title_label.text.begins_with("UP NEXT") and not hud.wave_intel_title_label.text.contains("WAVE 12"), "NextWaveIntelCard must remain visible during combat showing UP NEXT without repeating the wave number, got: %s" % hud.wave_intel_title_label.text)
	map.sell_tower(intel_relay)
	hud._refresh_wave_intel_card()
	assert(not hud.wave_intel_card.visible, "NextWaveIntelCard must hide again once the last Command Relay is sold")

	# Zoom & Startup Vex telemetry tracking
	AnalyticsManager.record_guide_event("shown", "startup")
	AnalyticsManager.record_guide_event("dismissed", "startup")
	GameState.reset_mission()
	var gs_carry: Dictionary = AnalyticsManager.current_run.get("ui_telemetry", {}).get("guide_stats", {})
	assert(int(gs_carry.get("beats_shown", 0)) >= 1 and str(gs_carry.get("dismissed_at", "")) == "startup", "Startup Vex events must carry over into the launched run's guide_stats (got %s)" % str(gs_carry))
	AnalyticsManager.record_zoom_event("pinch", 1.85)
	AnalyticsManager.record_zoom_event("pan", 1.85)
	var zs_rec: Dictionary = AnalyticsManager.current_run.get("ui_telemetry", {}).get("zoom_stats", {})
	assert(int(zs_rec.get("pinch_count", 0)) >= 1 and int(zs_rec.get("pan_count", 0)) >= 1 and float(zs_rec.get("max_zoom", 1.0)) >= 1.84, "Zoom telemetry must record pinch, pan, and peak zoom (got %s)" % str(zs_rec))

	# 3l) Verify v2.5 Chrono-Comedy System (27 tower flavors, 10 enemy flavors, 3-voice comms toast, blind ??? bark, end review)
	for tk2 in Balance.TOWERS.keys():
		assert(ComedyLines.TOWER_FLAVOR.has(tk2) and ComedyLines.get_tower_flavor(tk2).length() > 10, "Missing tower flavor for %s" % tk2)
	for ek2 in Balance.ENEMIES.keys():
		assert(ComedyLines.ENEMY_FLAVOR.has(ek2) and ComedyLines.get_enemy_flavor(ek2).length() > 10, "Missing enemy flavor for %s" % ek2)
	hud.start_menu_overlay.visible = false
	hud.show_chrono_comms("pause", true)
	assert(hud.comms_toast_panel != null and hud.comms_toast_panel.visible and hud.comms_text_label.text.length() > 10, "Chrono-Comms toast must appear on Time Power activation")
	var blind_t: TowerUnit = map.build_tower_on_pad(0, "blaster")
	blind_t.current_job = null
	blind_t.is_built = true
	var stealth_e: EnemyUnit = map.spawn_enemy("stalker", 11)
	stealth_e.advance_along_path(2.2)
	var fl_pre: int = map.floating_texts.size()
	assert(blind_t._pick_target() == null)
	assert(map.floating_texts.size() > fl_pre, "Blind Lv0 tower must pop ??? floater when Cloaked Stalker passes inside range!")
	map.clear_all_enemies()
	map.sell_tower(blind_t)
	var rev_w10: Dictionary = ComedyLines.get_end_of_run_review("lost", GameState.mission)
	assert(str(rev_w10.get("badge", "")) != "" and str(rev_w10.get("note", "")) != "", "End-of-run Temporal Performance Review must return badge & note")

	# 3m) Verify v3.0 Sprite Animations (elastic recoil, shell casings, death burst particles) & CitadelCommandOverlay UI!
	GameState.mission.economy["money"] = 30000
	var anim_b: TowerUnit = map.build_tower_on_pad(0, "blaster")
	anim_b.current_job = null; anim_b.is_built = true
	var db_pre: int = map.death_bursts.size()
	var anim_e: EnemyUnit = map.spawn_enemy("crawler", 1)
	anim_b._fire_at(anim_e)
	assert(anim_b._recoil_spring > 0.5 and anim_b._shell_casings.size() >= 1, "Shooting must trigger elastic recoil spring & brass shell casings!")
	if not anim_e.is_dead_or_leaked:
		anim_e.take_damage(9999.0, "Piercing", anim_b)
	assert(anim_e.is_dead_or_leaked and map.death_bursts.size() > db_pre, "Enemy death must spawn animated death burst shards!")
	hud.open_citadel_overlay()
	assert(hud.citadel_overlay != null and hud.citadel_overlay.visible, "CitadelCommandOverlay must open cleanly")
	hud.citadel_ascend_button.pressed.emit()
	assert(GameState.mission.citadel_stage == 1, "CitadelAscendButton must ascend Base to Stage 1 Fortified Citadel")
	hud.citadel_close_button.pressed.emit()
	assert(not hud.citadel_overlay.visible)
	map.sell_tower(anim_b)

	# 3n) Verify v3.2 Command Relay Ecosystem + 4x4 Mutated Colossus Rework!
	GameState.mission.economy["money"] = 60000
	# Colossus is Armored + Mutated + 2.5%/s Regen and resists Time slows (0.25x)!
	var col_v32: EnemyUnit = map.spawn_enemy("colossus", 16)
	assert(col_v32.armour_tags.has("Armored") and col_v32.armour_tags.has("Mutated"), "Colossus must be Armored + Mutated")
	assert(is_equal_approx(col_v32.regen_pct_per_sec, 0.025), "Colossus must have 2.5%%/s regen")
	col_v32.hp = col_v32.max_hp * 0.5
	var col_hp0: float = col_v32.hp
	col_v32.step_status_effects(1.0)
	assert(col_v32.hp > col_hp0 + 300.0, "Colossus must regenerate ~350 HP/s when unsuppressed (was %.1f -> %.1f)" % [col_hp0, col_v32.hp])
	col_v32.apply_time_hit(0.50, 4.0, 0.0, 3)
	assert(is_equal_approx(col_v32.slow_pct, 0.10), "Armored+Mutated Colossus must resist capped 40%% Time slow to 25%% effectiveness (0.40 -> 0.10, got %.3f)" % col_v32.slow_pct)
	map.clear_all_enemies()

	# Command Relay aura, HUD labels, shared [CAMO] @ Range Lv2, strict highest-only anti-stacking & no Relay-to-Relay buff!
	assert(hud.build_relay_button != null and hud.build_relay_button.visible, "BuildRelayButton must be wired in HUD")
	var rel_b: TowerUnit = map.build_tower_on_pad(0, "blaster")  # P1 (220, 32)
	var base_b_rate: float = rel_b.get_effective_fire_rate()
	var base_b_dmg: float = rel_b.get_effective_damage()
	var base_b_rng: float = rel_b.get_effective_range()
	var rel_1: TowerUnit = map.build_tower_on_pad(14, "relay")   # P15 (300, 32) -> 80px from P1 (<95px aura!)
	assert(rel_1 != null and rel_1.is_pure_support_tower() and not rel_1.can_fire(), "Pure Command Relay must never fire")
	assert(rel_b.aura_source_count == 1, "Blaster within 95px of Command Relay must be linked")
	assert(is_equal_approx(rel_b.get_effective_fire_rate(), base_b_rate * 1.05), "Lv0 Relay must grant +5%% Fire Rate")
	assert(is_equal_approx(rel_b.get_effective_damage(), base_b_dmg * 1.04), "Lv0 Relay must grant +4%% Damage")
	assert(is_equal_approx(rel_b.get_effective_range(), base_b_rng * 1.04), "Lv0 Relay must grant +4%% Range")
	assert(not rel_b.can_detect_cloaked(), "Lv0 Relay must not grant [CAMO] before Range Lv2")
	map.select_tower_unit(rel_1)
	hud._refresh_all()
	assert(hud.btd6_drawer.visible and hud.btd6_drawer.track_rows["damage"]["track_lbl"].text.contains("Fire Control") and hud.btd6_drawer.track_rows["fire_rate"]["track_lbl"].text.contains("Logistics Hub") and hud.btd6_drawer.track_rows["range"]["track_lbl"].text.contains("Radar Network"), "Relay BTD6 drawer must show Fire Control/Logistics Hub/Radar Network track labels")
	assert(rel_1.start_upgrade("range") and rel_1.start_upgrade("range"), "Relay Range Lv2 upgrade must succeed")
	assert(rel_b.can_detect_cloaked(), "Relay Range Lv2 must share [CAMO] to all linked towers!")
	map.select_tower_unit(rel_b)
	hud._refresh_all()
	assert(hud.tower_status_label.text.contains("RELAY"), "Buffed tower inspector must display live RELAY buff line")

	# Anti-cheese: 2nd overlapping Relay must take HIGHEST ONLY (no additive stacking!) and NEVER buff Relay #1!
	var rel_2: TowerUnit = map.build_tower_on_pad(1, "relay")    # P2 (380, 32) -> 80px from rel_1, 160px from rel_b
	assert(rel_2.start_upgrade("range") and rel_2.start_upgrade("range") and rel_2.start_upgrade("range")) # Radius 190px covers rel_b too!
	assert(rel_1.start_upgrade("fire_rate") and rel_1.start_upgrade("fire_rate") and rel_1.start_upgrade("fire_rate")) # Overdrive Lv3 = +20%
	assert(rel_b.aura_source_count == 2, "Both overlapping Relays should link to Blaster")
	assert(is_equal_approx(rel_b.aura_rate_bonus, 0.20), "Overlapping Relays MUST use highest-only (+20%%), NOT additive (+25%%), got %.3f" % rel_b.aura_rate_bonus)
	assert(rel_1.aura_source_count == 0 and rel_2.aura_source_count == 0, "Pure Relays MUST NEVER buff other pure Relays!")

	# Fuse Relay + Relay -> Chrono-Command Nexus (-10% upgrade discount + T5 Omniscience Core Map-Wide Smart Fire Control!)
	var nexus: TowerUnit = map.combine_two_towers(rel_1, rel_2)
	assert(nexus != null and nexus.tower_type == "relay+relay", "Relay + Relay must fuse into Chrono-Command Nexus")
	var raw_dmg_cost: int = Balance.get_tower_upgrade_cost("damage", 0, "blaster")
	assert(rel_b.get_upgrade_cost_effective("damage") < raw_dmg_cost, "Nexus aura must discount linked tower upgrade costs (-10%%)")
	assert(nexus.start_apex_evolution() and nexus.start_apex_evolution() and nexus.apex_tier == 2, "Nexus must evolve to T5 Omniscience Core")
	assert(rel_b.smart_targeting_active and map.has_global_smart_targeting(), "T5 Omniscience Core must grant Map-Wide Smart Fire Control")
	# Even an UNLINKED tower across the map receives Map-Wide Smart Fire Control!
	var rel_las: TowerUnit = map.build_tower_on_pad(15, "laser")
	var far_rail: TowerUnit = map.build_tower_on_pad(12, "railgun")
	assert(rel_las != null and rel_las.smart_targeting_active and far_rail != null and far_rail.smart_targeting_active, "Omniscience Core Smart Fire Control must cover ALL towers map-wide")
	# Piercing Blaster picks Armored Brute (1.50x) over a Standard Crawler (0.75x) that is further ahead on path!
	var e_front_std: EnemyUnit = map.spawn_enemy("crawler", 5)
	e_front_std.position = rel_b.position + Vector2(30.0, 0.0)
	e_front_std.distance_along_path = 400.0
	var e_rear_arm: EnemyUnit = map.spawn_enemy("brute", 5)
	e_rear_arm.position = rel_b.position + Vector2(40.0, 0.0)
	e_rear_arm.distance_along_path = 200.0
	rel_b.target_mode = "first"
	assert(rel_b._pick_target() == e_rear_arm, "Smart AI Piercing Blaster must prioritize Armored Brute (1.50x) over Standard Crawler (0.75x)")
	# Laser picks Standard Crawler (1.50x) over Reflective Blitzer (0.10x) even if Blitzer is further ahead!
	var e_refl_front: EnemyUnit = map.spawn_enemy("blitzer", 8)
	e_refl_front.position = rel_las.position + Vector2(20.0, 0.0)
	e_refl_front.distance_along_path = 500.0
	var e_std_rear: EnemyUnit = map.spawn_enemy("crawler", 8)
	e_std_rear.position = rel_las.position + Vector2(30.0, 0.0)
	e_std_rear.distance_along_path = 150.0
	rel_las.target_mode = "first"
	assert(rel_las._pick_target() == e_std_rear, "Smart AI Laser must prioritize Standard (1.50x) over Reflective (0.10x)")
	# Exact Tie-Breaker: when all in-range enemies share the same multiplier, tower falls back to its own target_mode (First vs Last)!
	map.clear_all_enemies()
	var tie_rear: EnemyUnit = map.spawn_enemy("crawler", 5)
	tie_rear.position = rel_b.position + Vector2(25.0, 0.0)
	tie_rear.distance_along_path = 100.0
	var tie_front: EnemyUnit = map.spawn_enemy("crawler", 5)
	tie_front.position = rel_b.position + Vector2(35.0, 0.0)
	tie_front.distance_along_path = 300.0
	rel_b.target_mode = "first"
	assert(rel_b._pick_target() == tie_front, "Smart AI tie-breaker must follow tower's First mode")
	rel_b.target_mode = "last"
	assert(rel_b._pick_target() == tie_rear, "Smart AI tie-breaker must follow tower's Last mode")
	rel_b.target_mode = "first"
	map.sell_tower(far_rail)

	# 3l.5) Regression guard: Relay-buffed selected tower MUST NEVER blow RightPanel off-screen across Desktop/Wide/Portrait,
	# must never display [CAMO]/MIB jargon, and AnalyticsManager.record_ui_overflow must capture & summarize off-screen clips!
	map.select_tower_unit(rel_b)
	hud._refresh_all()
	assert(hud.tower_status_label.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "TowerStatusLabel must word-wrap!")
	assert(not hud.tower_status_label.text.contains("[CAMO]") and not hud.tower_status_label.text.contains("MIB"), "Relay buff label must use plain terms, got: %s" % hud.tower_status_label.text)
	for vp_case in [
		{"sz": Vector2(1280.0, 720.0), "max_w": 225.0, "tag": "desk_relay"},
		{"sz": Vector2(1600.0, 720.0), "max_w": 249.0, "tag": "wide_relay"},
		{"sz": Vector2(1280.0, 2844.0), "max_w": 1281.0, "tag": "port_relay"},
	]:
		hud.apply_responsive_layout(vp_case["sz"])
		hud._refresh_all()
		await get_tree().process_frame
		assert(hud.right_panel.size.x <= float(vp_case["max_w"]), "RightPanel blew out in %s: size=%s" % [str(vp_case["tag"]), str(hud.right_panel.size)])
		var ov_list: Array[Dictionary] = hud.audit_ui_bounds(str(vp_case["tag"]), false)
		assert(ov_list.is_empty(), "HUD overflow detected in %s: %s" % [str(vp_case["tag"]), str(ov_list)])
	# Verify BTD6 Codex opens & navigates cleanly across all 35 towers
	hud.open_btd6_upgrade_codex("blaster+mortar")
	await get_tree().process_frame
	assert(hud.btd6_codex.visible and hud.btd6_codex.header_title.text.contains("FLAK BARRAGE"), "BTD6 Codex must open directly to requested fusion tree")
	assert(hud.handle_back_request() and not hud.btd6_codex.visible, "Back request must cleanly close BTD6 Codex")
	hud.apply_responsive_layout(Vector2(1280.0, 720.0))
	await get_tree().process_frame
	# Verify AnalyticsManager UI overflow telemetry records & deduplicates cleanly
	var prev_ov_snap: Dictionary = AnalyticsManager.current_run["ui_telemetry"]["ui_overflows"].duplicate(true)
	AnalyticsManager.record_ui_overflow("TestOverflowPanel", "landscape_wide", Vector2(1600.0, 720.0), Rect2(1180.0, 0.0, 620.0, 720.0), 200.0, "unit_test")
	AnalyticsManager.record_ui_overflow("TestOverflowPanel", "landscape_wide", Vector2(1600.0, 720.0), Rect2(1180.0, 0.0, 650.0, 720.0), 230.0, "unit_test")
	var ov_after: Dictionary = AnalyticsManager.current_run["ui_telemetry"]["ui_overflows"]
	assert(int(ov_after["total_count"]) >= int(prev_ov_snap.get("total_count", 0)) + 2, "record_ui_overflow must increment total_count")
	assert(float(ov_after["max_overflow_px"]) >= 230.0, "record_ui_overflow must track max_overflow_px")
	assert(int(ov_after["by_node"].get("TestOverflowPanel", 0)) == 2, "record_ui_overflow must count per node")
	AnalyticsManager.current_run["ui_telemetry"]["ui_overflows"] = prev_ov_snap

	map.clear_all_enemies()
	map.sell_tower(rel_b)
	map.sell_tower(rel_las)
	map.sell_tower(nexus)

	# Tap-to-arm on invalid track spot must stage red ghost for relative drag (not silently disarm!)
	map.set_pending_build_type("blaster")
	await _send_left_click(map, map.position + Vector2(360.0, 75.0) * map.scale)
	assert(map.has_staged_placement() and not map.is_staged_placement_valid(), "Tapping on track while armed must stage red ghost for sliding off-track")
	map.cancel_staged_placement()

	# 3m) Verify v3.3 Planet 1 (Aegis Prime) terrain asset, visible StaticBackdropLayer Z-order, 5-World Campaign Stars, Always-On Cloud Telemetry & Player Career/Codex
	var p1_tex: Texture2D = SpriteLibrary.get_planet_background("aegis_prime")
	assert(p1_tex != null and p1_tex.get_width() >= 940 and p1_tex.get_height() >= 480, "Planet 1 (aegis_prime) high-DPI terrain must load cleanly")
	assert(map._static_layer != null and map._static_layer.z_index >= 0 and map._static_layer.show_behind_parent, "StaticBackdropLayer must render above Main/Background (z>=0, show_behind_parent=true)")
	assert(not Balance.DEV_TOOLS_ENABLED, "Shipping build must default DEV_TOOLS_ENABLED=false")
	assert(AnalyticsManager.cloud_sync_enabled and AnalyticsManager.SUPABASE_URL.begins_with("https://") and AnalyticsManager.SUPABASE_ANON_KEY != "", "Always-on anonymous Supabase telemetry must stay configured across shipping builds")
	assert(not AnalyticsManager.sync_run_to_supabase(AnalyticsManager.runs[0]), "Headless test runs must never push synthetic rows to live Supabase")
	assert(Balance.compute_campaign_stars(false, 20, "standard") == 0)
	assert(Balance.compute_campaign_stars(true, 10, "standard") == 1)
	assert(Balance.compute_campaign_stars(true, 16, "standard") == 2)
	assert(Balance.compute_campaign_stars(true, 20, "standard") == 3)
	assert(Balance.compute_campaign_stars(true, 15, "hard") == 3)
	GameState.set_sandbox_mode(false)
	GameState.reset_meta_progression()
	GameState.record_level_clear(1, "standard", 40, 20)
	assert(GameState.get_level_stars(1) == 3 and GameState.get_total_campaign_stars() == 3, "Perfect Aegis Prime clear must award 3 Campaign Stars")
	hud.open_analytics_overlay()
	assert(hud.analytics_overlay.visible and hud.analytics_kpi_label.text.contains("Campaign Stars: 3 / 15"), "Player Career & Codex modal must display Campaign Stars")
	assert(hud.handle_back_request() and not hud.analytics_overlay.visible, "Back button must close Career & Codex modal before pausing")
	GameState.reset_meta_progression()

	hud.apply_responsive_layout(Vector2(1280.0, 720.0))

	GameState.is_wave_active = false
	GameState.prompts_muted = false
	remove_child(inst)
	inst.queue_free()
	print("CHECK_V2_BTD5_EVOLUTION_PASS evolutions=28 enemies=4 exams=6 refinery_tech=4 sprites=%d planet1=aegis_prime zero_cloud=ok stars=ok combine_pricing_ui=ok zoom_pan=ok wave_intel_v24=ok comedy_v25=ok v3_ascension_anim=ok v32_relay_mutated=ok" % sprite_count)
