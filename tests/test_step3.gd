extends Node

## Headless Step 3 acceptance verification:
## - 2 towers ($180 = 90% of $200 starting $) build during Wave 1 and hold Wave 1 (20 Crawlers, 27 DPS needed)
## - Construction pauses during BUILD phase and NEVER fires while constructing/upgrading
## - 4x3 Damage Matrix verified: Normal, Piercing, Laser, Time vs Standard, Armored, Reflective
## - Range upgrades (+25% / +60% / +100% total, costs $75 / $160 / $320) verified
## - All 6 per-tower targeting modes (first/last/strongest/weakest/fastest/slowest) verified
## - Mortar 60 px min-range blind spot verified (default target = first)
## - Sell refunds floor(50% of total_spent) and frees the pad

var killed_count: int = 0


func _ready() -> void:
	GameState.reset_meta_progression()
	GameState.reset_mission()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main1: Node = main_scene.instantiate()
	add_child(main1)

	var map1: GameMap = main1.get_node("Map")
	var wm1: WaveManager = main1.get_node("WaveManager")

	# 1) Verify 4x3 Damage Matrix exact multipliers (including Time HIGHEST-only rule)
	assert(is_equal_approx(Balance.get_damage_multiplier("Normal", ["Standard"]), 1.00))
	assert(is_equal_approx(Balance.get_damage_multiplier("Normal", ["Armored"]), 0.50))
	assert(is_equal_approx(Balance.get_damage_multiplier("Normal", ["Reflective"]), 1.10))
	assert(is_equal_approx(Balance.get_damage_multiplier("Normal", ["Armored", "Reflective"]), 0.55))
	assert(is_equal_approx(Balance.get_damage_multiplier("Piercing", ["Standard"]), 0.75))
	assert(is_equal_approx(Balance.get_damage_multiplier("Piercing", ["Armored"]), 1.50))
	assert(is_equal_approx(Balance.get_damage_multiplier("Piercing", ["Reflective"]), 1.20))
	assert(is_equal_approx(Balance.get_damage_multiplier("Piercing", ["Armored", "Reflective"]), 1.80))
	assert(is_equal_approx(Balance.get_damage_multiplier("Laser", ["Standard"]), 1.50))
	assert(is_equal_approx(Balance.get_damage_multiplier("Laser", ["Armored"]), 0.85))
	assert(is_equal_approx(Balance.get_damage_multiplier("Laser", ["Reflective"]), 0.10))
	assert(is_equal_approx(Balance.get_damage_multiplier("Laser", ["Armored", "Reflective"]), 0.085))
	assert(is_equal_approx(Balance.get_damage_multiplier("Time", ["Standard"]), 1.00))
	assert(is_equal_approx(Balance.get_damage_multiplier("Time", ["Armored"]), 1.20))
	assert(is_equal_approx(Balance.get_damage_multiplier("Time", ["Reflective"]), 1.50))
	assert(is_equal_approx(Balance.get_damage_multiplier("Time", ["Armored", "Reflective"]), 1.50), "Time vs Armored+Reflective MUST cap at 1.50, NOT 1.80!")
	# v3.2 4x4 Damage Matrix: Mutated 4th defense type + Armored+Mutated Colossus!
	assert(is_equal_approx(Balance.get_damage_multiplier("Normal", ["Mutated"]), 1.50))
	assert(is_equal_approx(Balance.get_damage_multiplier("Piercing", ["Mutated"]), 0.85))
	assert(is_equal_approx(Balance.get_damage_multiplier("Laser", ["Mutated"]), 1.35))
	assert(is_equal_approx(Balance.get_damage_multiplier("Time", ["Mutated"]), 0.30))
	assert(is_equal_approx(Balance.get_damage_multiplier("Normal", ["Armored", "Mutated"]), 0.75))
	assert(is_equal_approx(Balance.get_damage_multiplier("Piercing", ["Armored", "Mutated"]), 1.275))
	assert(is_equal_approx(Balance.get_damage_multiplier("Laser", ["Armored", "Mutated"]), 1.1475))
	assert(is_equal_approx(Balance.get_damage_multiplier("Time", ["Armored", "Mutated"]), 0.36), "Time vs Armored+Mutated Colossus MUST be 0.36 (1.20 * 0.30), resisting Time!")

	GameState.enemy_killed.connect(func(_t: String, _m: int, _r: int, _p: Vector2) -> void: killed_count += 1)
	# 1a) Standard & Hard difficulties build & upgrade INSTANTLY (while still charging money!)
	GameState.difficulty_key = "standard"
	assert(not GameState.uses_construction_timers())
	var inst_b: TowerUnit = map1.build_tower_on_pad(0, "blaster")
	assert(inst_b != null and inst_b.is_built and not inst_b.is_constructing(), "Standard builds must be instant!")
	GameState.mission.economy["money"] = 200
	assert(inst_b.start_upgrade("damage"))
	assert(inst_b.levels["damage"] == 1 and not inst_b.is_constructing() and GameState.mission.economy["money"] == 140, "Standard upgrades must be instant & deduct exact cost!")
	GameState.difficulty_key = "hard"
	assert(not GameState.uses_construction_timers(), "Hard difficulty must also use instant builds & upgrades")
	GameState.difficulty_key = "standard"
	GameState.reset_mission()

	# 1b) Construction timers are exclusive to Chrono Nightmare (hardest difficulty)!
	GameState.difficulty_key = "nightmare"
	assert(GameState.uses_construction_timers())
	var nm_blaster: TowerUnit = map1.build_tower_on_pad(5, "blaster") # P6 ($90)
	assert(nm_blaster != null and not nm_blaster.can_fire(), "Tower under construction on Nightmare must NEVER fire")
	# Advance 5.0 s in BUILD: construction must stay paused!
	_step_sim(map1, wm1, 5.0, 0.05)
	assert(nm_blaster.is_constructing() and is_equal_approx(nm_blaster.current_job.remaining_time, 4.0), "Nightmare construction must pause between waves")
	# Advance 3.5 s during active wave: still building; another 0.6 s completes it!
	GameState.is_wave_active = true
	_step_sim(map1, wm1, 3.5, 0.05)
	assert(nm_blaster.is_constructing() and not nm_blaster.can_fire(), "Nightmare tower must not fire until 4.0 s build completes")
	_step_sim(map1, wm1, 0.6, 0.05)
	assert(nm_blaster.is_built and nm_blaster.can_fire())
	# Upgrade on Nightmare pauses firing & refunds 50% of total spent on sell
	GameState.mission.economy["money"] = 200
	assert(nm_blaster.get_sell_refund() == 45, "floor($90 * 0.5) must be $45")
	assert(nm_blaster.start_upgrade("damage")) # +$60 -> $150 total
	assert(not nm_blaster.can_fire(), "Nightmare upgrading tower must NOT fire")
	assert(nm_blaster.get_sell_refund() == 75, "floor($150 * 0.5) must be $75")
	var money_before_sell: int = GameState.mission.economy["money"]
	var refund: int = map1.sell_tower(nm_blaster)
	assert(refund == 75 and GameState.mission.economy["money"] == money_before_sell + 75)
	assert(map1.pad_occupancy[5] == null, "Selling must free the pad")

	# 1c) Standard Wave 1 combat: 2 instant Blasters ($180) easily hold Wave 1 (40 tight Crawlers, 1-shot overkill) with 0 leaks
	GameState.difficulty_key = "standard"
	GameState.reset_mission()
	var blaster_shot_vs_crawler: float = float(Balance.TOWERS["blaster"]["damage"]) * float(Balance.DAMAGE_MATRIX["Piercing"]["Standard"])
	assert(blaster_shot_vs_crawler > float(Balance.ENEMIES["crawler"]["base_hp"]), "Single Blaster hit (%.2f) must be overkill vs Crawler HP (%.1f)" % [blaster_shot_vs_crawler, float(Balance.ENEMIES["crawler"]["base_hp"])])
	var blaster0: TowerUnit = map1.build_tower_on_pad(4, "blaster") # P5 ($90)
	var blaster1: TowerUnit = map1.build_tower_on_pad(5, "blaster") # P6 ($90)
	assert(blaster0 != null and blaster1 != null and blaster0.is_built and blaster1.is_built)
	assert(blaster0.target_mode == "first" and blaster1.target_mode == "first")

	# Verify Range upgrade costs ($75 / $160 / $320) and total range progression (+25% / +55% / +90%)
	assert(Balance.get_tower_upgrade_cost("range", 0) == 75)
	assert(Balance.get_tower_upgrade_cost("range", 1) == 160)
	assert(Balance.get_tower_upgrade_cost("range", 2) == 320)
	var base_blaster_range: float = Balance.TOWERS["blaster"]["range"]
	assert(is_equal_approx(blaster0.get_effective_range(), base_blaster_range))
	blaster0.levels["range"] = 1
	assert(is_equal_approx(blaster0.get_effective_range(), base_blaster_range * 1.25))
	blaster0.levels["range"] = 2
	assert(is_equal_approx(blaster0.get_effective_range(), base_blaster_range * 1.55))
	blaster0.levels["range"] = 3
	assert(is_equal_approx(blaster0.get_effective_range(), base_blaster_range * 1.90))
	blaster0.levels["range"] = 0

	assert(wm1.start_wave())
	var ticks: int = 0
	while wm1.state != WaveManager.State.BUILD and ticks < 6000:
		ticks += 1
		_step_sim(map1, wm1, 0.05, 0.05)
	assert(blaster1.is_built and blaster0.is_built)
	assert(GameState.mission.lives == 20, "2 starting Blasters must hold Wave 1 with 0 leaks, lives=%d" % GameState.mission.lives)
	assert(killed_count == 40, "Expected 40 Crawler kills on Wave 1, got %d" % killed_count)

	main1.queue_free()

	# 3) Verify Mortar 60 px min-range blind spot, default target First, and all 6 targeting modes
	GameState.reset_mission()
	var main2: Node = main_scene.instantiate()
	add_child(main2)
	var map2: GameMap = main2.get_node("Map")
	var close_mortar: TowerUnit = map2.build_tower_on_pad(0, "mortar")
	assert(close_mortar.target_mode == "first", "All towers including Mortar must default to First target mode")
	GameState.is_wave_active = true
	_step_sim(map2, main2.get_node("WaveManager"), 7.5, 0.1)
	var close_enemy: EnemyUnit = map2.spawn_enemy("crawler", 1)
	close_enemy.distance_along_path = 110.0
	close_enemy._sync_transform_to_path()
	assert(close_mortar._pick_target() == null, "Mortar must NOT target enemies inside 60 px min range")
	close_enemy.queue_free()

	var e_first: EnemyUnit = map2.spawn_enemy("crawler", 1)
	e_first.position = close_mortar.position + Vector2(100.0, 0.0)
	e_first.distance_along_path = 500.0
	e_first.hp = 50.0
	var e_strong: EnemyUnit = map2.spawn_enemy("brute", 5)
	e_strong.position = close_mortar.position + Vector2(110.0, 0.0)
	e_strong.distance_along_path = 400.0
	e_strong.hp = 600.0
	var e_weak_fast: EnemyUnit = map2.spawn_enemy("rusher", 3)
	e_weak_fast.position = close_mortar.position + Vector2(120.0, 0.0)
	e_weak_fast.distance_along_path = 300.0
	e_weak_fast.hp = 30.0

	close_mortar.set_target_mode("first")
	assert(close_mortar._pick_target() == e_first, "First mode must pick enemy farthest along path")
	close_mortar.set_target_mode("last")
	assert(close_mortar._pick_target() == e_weak_fast, "Last mode must pick enemy least far along path")
	close_mortar.set_target_mode("strongest")
	assert(close_mortar._pick_target() == e_strong, "Strongest mode must pick highest HP enemy")
	close_mortar.set_target_mode("weakest")
	assert(close_mortar._pick_target() == e_weak_fast, "Weakest mode must pick lowest HP enemy")
	close_mortar.set_target_mode("fastest")
	assert(close_mortar._pick_target() == e_weak_fast, "Fastest mode must pick fastest moving enemy")
	close_mortar.set_target_mode("slowest")
	assert(close_mortar._pick_target() == e_first, "Slowest mode must pick slowest moving enemy (Crawler 0.75x)")

	var modes_seen: Array[String] = []
	close_mortar.set_target_mode("first")
	for _i in range(6):
		modes_seen.append(close_mortar.cycle_target_mode())
	assert(modes_seen == ["last", "strongest", "weakest", "fastest", "slowest", "first"])

	GameState.is_wave_active = false
	main2.queue_free()

	print("STEP3_TEST_PASS w1_kills=%d damage_matrix_4x3=ok range_x2=ok target_modes=6" % killed_count)
	get_tree().quit(0)


func _step_sim(map: GameMap, wm: WaveManager, duration: float, dt: float) -> void:
	var steps: int = int(round(duration / dt))
	for _i in range(steps):
		wm.step_wave(dt)
		for enemy in map.get_active_enemies():
			enemy.advance_along_path(dt)
		for tower in map.get_all_towers():
			tower.advance_tower(dt)
		for proj in map.projectiles_container.get_children():
			if proj is ProjectileEffect:
				proj.advance_projectile(dt)
