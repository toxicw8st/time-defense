extends Node

## Playtest feedback Part 2 checks: Wave 1 economy gate, build-phase undo refund,
## Fuse gating, 1-Apex-per-kind cap, Citadel inline inspector, and max range cap.

func _ready() -> void:
	GameState.reset_meta_progression()
	GameState.difficulty_key = "standard"
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main1: Node = main_scene.instantiate()
	add_child(main1)
	await get_tree().process_frame
	var map: GameMap = main1.get_node("Map")
	var hud: CanvasLayer = main1.get_node("HUD")
	var econ: EconomyManager = main1.get_node("EconomyManager")

	# 1) Wave 1 cash ($200) cannot afford a Refinery or any T2 Time Ability / Manipulator L2
	assert(Balance.STARTING_MONEY == 200)
	assert(econ.get_next_refinery_cost() > Balance.STARTING_MONEY, "Refinery must cost more than Wave 1 cash")
	for ak in ["pause", "haste", "rewind"]:
		var t2: Dictionary = Balance.get_time_ability_tier_cfg(ak, 2)
		assert(int(t2.get("upgrade_cost", 0)) > Balance.STARTING_MONEY, "%s T2 must cost more than Wave 1 cash" % ak)
	assert(int(Balance.MANIPULATOR_UPGRADES[2]["cost"]) > Balance.STARTING_MONEY)

	# 2) Undo: fresh build-phase tower refunds 100%; after the wave advances it refunds the normal ratio
	GameState.is_wave_active = false
	var b1: TowerUnit = map.build_tower_on_pad(4, "blaster")
	assert(b1 != null)
	b1.current_job = null
	b1.is_built = true
	assert(b1.can_undo_placement(), "Fresh build-phase tower must be undoable")
	assert(b1.get_sell_refund() == b1.total_spent, "Undo must refund 100%%, got %d of %d" % [b1.get_sell_refund(), b1.total_spent])
	GameState.mission.wave_number += 1
	assert(not b1.can_undo_placement())
	assert(b1.get_sell_refund() == int(floor(float(b1.total_spent) * Balance.TOWER_SELL_REFUND_RATIO)))
	GameState.mission.wave_number -= 1

	# 3) Fuse button hidden when no partner meets requirements
	map.select_tower_unit(b1)
	hud._refresh_selection_panel()
	assert(not map.has_eligible_fuse_option(b1))
	assert(not hud.combine_button.visible, "Fuse button must stay hidden until a fusion is possible")

	# 4) 1 Apex (T5) of each kind on the map
	GameState.mission.economy["money"] = 999999
	var a1: TowerUnit = map.build_tower_on_pad(5, "blaster")
	var a2: TowerUnit = map.build_tower_on_pad(6, "blaster")
	assert(a1 != null and a2 != null)
	for t in [a1, a2]:
		t.current_job = null
		t.is_built = true
		t.tower_type = "blaster+blaster"
	a1.apex_tier = 2
	a2.apex_tier = 1
	GameState.mission.economy["money"] = 999999
	assert(a2.is_apex_blocked_by_map_limit(), "Second tower of the same combo must be blocked from Apex")
	assert(not a2.can_evolve_apex())
	a1.apex_tier = 1
	assert(not a2.is_apex_blocked_by_map_limit(), "Cap must lift once no other Apex of that kind exists")

	# 5) Range cap: maxed sniper never exceeds MAX_TOWER_EFFECTIVE_RANGE
	var rg: TowerUnit = map.build_tower_on_pad(7, "railgun")
	rg.current_job = null
	rg.is_built = true
	rg.levels["range"] = Balance.TOWER_RANGE_TOTAL_BONUSES.size() - 1
	assert(rg.get_effective_range() <= Balance.MAX_TOWER_EFFECTIVE_RANGE + 0.01, "Range cap broken: %.1f" % rg.get_effective_range())

	# 6) Clicking the Citadel opens the tower-style inline Citadel panel; bottom ChargeButton stays hidden
	hud._refresh_all()
	assert(not hud.charge_button.visible, "Citadel upgrade button must be removed from BottomBar")
	map.select_citadel()
	await get_tree().process_frame
	assert(hud._citadel_selected and hud.citadel_panel_box != null and hud.citadel_panel_box.visible, "Citadel click must open inline panel")
	assert(hud.citadel_panel_ascend_btn.text.contains("Defense Turret"), "Base Citadel upgrade must be Add Defense Turret")
	assert(hud.citadel_panel_module_btns.size() == 5, "Citadel panel must list 5 paid Option C weapon modules")
	assert(not hud.tower_panel_box.visible and hud.build_menu_box.visible and hud.btd6_drawer.visible)
	map.clear_selection()
	assert(not hud._citadel_selected and not hud.citadel_panel_box.visible)

	print("PLAYTEST_PART2_PASSED")
	get_tree().quit(0)
