extends Node

## Step 9 — Fast Full 40-Wave + Endless (Waves 41-42) Integration & Performance Benchmark!
## Plays a 100% REAL Standard mission on Aegis Prime (zero sandbox cheating!) using diverse
## base towers, Command Relays, Fusions, Tier-4/Tier-5 Apex Overdrives, Refineries & Bank Tech,
## Paid Time Abilities (Freeze/Overclock/Rewind), and Chrono-Citadel Ascension.
##
## Runs fast (~10-20s) by stepping calm simulation frames deterministically while sampling REAL
## wall-clock process_frame bursts on heavy milestone waves (W10, W20, W30, W35, W40, W41) so
## it works identically in BOTH headless CI and real GPU benchmark mode (`tools/run_40wave_perf.ps1`).

const MainScene := preload("res://scenes/main.tscn")
const PERF_SAMPLE_WAVES: Array[int] = [10, 20, 30, 35, 40, 41]
const SIM_STEP_DT: float = 0.08

var _failures: Array[String] = []
var _min_engine_time_scale: float = 1.0
var _wave_perf_log: Array[Dictionary] = []
var _distinct_towers_built: Dictionary = {}
var _fusions_built: int = 0
var _apex_evolutions: int = 0
var _powers_cast: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("TEST_STEP9_FAIL: " + msg)


func _ready() -> void:
	var run_start_msec: int = Time.get_ticks_msec()
	if AnalyticsManager != null:
		AnalyticsManager.suppress_default_persistence = true
		AnalyticsManager.clear_analytics_history()
	if SfxManager != null:
		SfxManager.reset_sfx_counters()
		SfxManager.set_muted(false)
		SfxManager.set_volume_linear(0.85)

	GameState.reset_meta_progression()
	# Simulate a realistic player pushing for Wave 40 Sector Clear with mid-campaign Lab upgrades (Rank 2/5)
	GameState.meta_research_ranks["rapid_cycling"] = 2
	GameState.meta_research_ranks["reinforced_shots"] = 2
	GameState.meta_research_ranks["extended_optics"] = 2
	GameState.guide_completed = true
	GameState.prompts_muted = true
	GameState.select_level(1)
	GameState.difficulty_key = "standard"
	GameState.is_sandbox_mode = false

	var main: Node = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var map: GameMap = main.get_node("Map")
	var wm: WaveManager = main.get_node("WaveManager")
	var econ: EconomyManager = main.get_node("EconomyManager")
	var tp: TimePowersManager = main.get_node("TimePowersManager")
	var ba: BaseAttackManager = main.get_node("BaseAttackManager")
	var hud = main.get_node("HUD")
	hud.start_menu_overlay.visible = false
	if hud.guide_panel != null:
		hud.guide_panel.visible = false

	# Tactical multi-archetype build plan centered on Aegis Prime's high-coverage Row 2 / Row 3 S-bend killbox!
	# Early W1-W10: high-efficiency Piercing + Smart-Matrix [CAMO] + Chrono Bubble [CAMO] + AoE fusions!
	# Mid/Late W11-W42: Command Relays, Railguns, Annihilators, 10+ distinct Fusions, T4/T5 Apex & Citadel!
	var build_blueprint: Array[Dictionary] = [
		{"pad": 5, "base": "blaster", "partner": "blaster", "target": "first"},
		{"pad": 4, "base": "laser", "partner": "blaster", "target": "first"},
		{"pad": 6, "base": "mortar", "partner": "slow", "target": "first"},
		{"pad": 11, "base": "slow", "partner": "blaster", "target": "first"},
		{"pad": 10, "base": "relay", "partner": "relay", "target": "first"},
		{"pad": 3, "base": "annihilator", "partner": "blaster", "target": "first"},
		{"pad": 12, "base": "railgun", "partner": "relay", "target": "strongest"},
		{"pad": 2, "base": "laser", "partner": "laser", "target": "first"},
		{"pad": 9, "base": "mortar", "partner": "relay", "target": "first"},
		{"pad": 7, "base": "annihilator", "partner": "annihilator", "target": "strongest"},
		{"pad": 1, "base": "railgun", "partner": "annihilator", "target": "strongest"},
		{"pad": 13, "base": "slow", "partner": "slow", "target": "first"},
		{"pad": 0, "base": "blaster", "partner": "relay", "target": "first"},
		{"pad": 8, "base": "laser", "partner": "annihilator", "target": "strongest"},
		{"pad": 14, "base": "mortar", "partner": "mortar", "target": "first"},
		{"pad": 15, "base": "railgun", "partner": "slow", "target": "strongest"},
	]

	# Pause wall-clock frame sampling during synthetic fast-forward steps (re-enabled during real GPU bursts!)
	if AnalyticsManager != null:
		AnalyticsManager.perf_sampling_paused = true

	# =========================================================================
	# PHASE 1: PLAY REAL WAVES 1 -> 40 (NO CHEATS, REAL EARNED ECONOMY!)
	# =========================================================================
	for target_wave in range(1, 41):
		_run_commander_build_phase(target_wave, map, econ, tp, ba, build_blueprint)
		var started: bool = wm.start_wave(false)
		_check(started, "Wave %d failed to start (state=%d, is_over=%s)" % [target_wave, wm.state, str(GameState.mission.is_over)])
		if not started:
			break
		var cleared: bool = await _simulate_active_wave(target_wave, map, wm, econ, tp, ba)
		_check(cleared, "Wave %d failed to clear cleanly (lives=%d, is_over=%s, outcome=%s)" % [
			target_wave, GameState.mission.lives, str(GameState.mission.is_over), GameState.mission.outcome
		])
		if not cleared:
			var t_desc: Array[String] = []
			for tt in map.get_all_towers():
				t_desc.append("%s(d%d/r%d/s%d)" % [tt.tower_type, int(tt.levels["damage"]), int(tt.levels["range"]), int(tt.levels["fire_rate"])])
			print("  [DEBUG FAIL W%02d] cash=$%d end_reason=%s towers=%s" % [target_wave, int(GameState.mission.economy["money"]), GameState.mission.end_reason, ", ".join(t_desc)])
			break
		if target_wave % 10 == 0:
			print("  [Milestone W%02d Cleared] Lives=%d/20 Cash=$%d Towers=%d Fusions=%d Apex=%d Citadel=S%d" % [
				target_wave, GameState.mission.lives, int(GameState.mission.economy["money"]),
				map.get_all_towers().size(), _fusions_built, _apex_evolutions, GameState.mission.citadel_stage
			])
		if target_wave < 40 and GameState.mission.is_over:
			_check(false, "Mission ended early on Wave %d: %s (%s)" % [target_wave, GameState.mission.outcome, GameState.mission.end_reason])
			break

	# =========================================================================
	# PHASE 2: VERIFY WAVE 40 VICTORY POP-UP (END OVERLAY) ACROSS ALL VIEWPORTS
	# =========================================================================
	await get_tree().process_frame
	await get_tree().process_frame
	_check(GameState.mission.is_over, "Mission must be marked over upon clearing Wave 40")
	_check(GameState.mission.outcome == "won", "Wave 40 clear outcome must be 'won' (got '%s')" % GameState.mission.outcome)
	_check(hud.end_overlay.visible, "Wave 40 Victory EndOverlay must be visible")
	_check(hud.end_overlay.get_index() == hud.get_child_count() - 1, "EndOverlay must sit at top Z-order of HUD")
	_check(hud.end_title_label.text.strip_edges().length() >= 10, "EndTitleLabel text must be populated")
	_check(hud.end_stats_label.text.strip_edges().length() >= 120, "EndStatsLabel text must be populated and non-empty")
	_check(hud.end_endless_button != null and hud.end_endless_button.visible, "EndEndlessButton must be visible on Wave 40 victory")

	var end_scroll: Control = hud.get_node("EndOverlay/Margin/VBox/StatsScroll")
	# Check Desktop (1280x720), Phone Landscape (1608x720), and Phone Portrait (1280x2844) layout geometry!
	var vp_checks: Array[Dictionary] = [
		{"name": "Desktop", "size": Vector2(1280.0, 720.0), "touch": false, "min_scroll_h": 180.0},
		{"name": "Landscape", "size": Vector2(1608.0, 720.0), "touch": true, "min_scroll_h": 200.0},
		{"name": "Portrait", "size": Vector2(1280.0, 2844.0), "touch": true, "min_scroll_h": 420.0},
	]
	for vc in vp_checks:
		hud.force_touch_ui = bool(vc["touch"])
		hud.apply_responsive_layout(vc["size"])
		await get_tree().process_frame
		await get_tree().process_frame
		var ov_r: Rect2 = hud.end_overlay.get_global_rect()
		var ss_r: Rect2 = end_scroll.get_global_rect()
		var eb_r: Rect2 = hud.end_endless_button.get_global_rect()
		_check(ss_r.size.y >= float(vc["min_scroll_h"]), "%s EndOverlay StatsScroll too short: %.1fpx (expected >= %.1fpx)" % [str(vc["name"]), ss_r.size.y, float(vc["min_scroll_h"])])
		_check(eb_r.size.y >= 34.0 and eb_r.end.y <= ov_r.end.y + 2.0, "%s EndEndlessButton clipped or collapsed: btn=%s ov=%s" % [str(vc["name"]), str(eb_r), str(ov_r)])
	# Restore Desktop layout
	hud.force_touch_ui = false
	hud.apply_responsive_layout(Vector2(1280.0, 720.0))
	await get_tree().process_frame

	# =========================================================================
	# PHASE 3: PRESS CONTINUE ENDLESS & ACTUALLY PLAY + CLEAR WAVES 41 & 42!
	# =========================================================================
	hud.end_endless_button.emit_signal("pressed")
	await get_tree().process_frame
	_check(not hud.end_overlay.visible, "EndOverlay must hide after pressing Continue Endless")
	_check(GameState.is_endless_mode, "GameState.is_endless_mode must be true after pressing Continue Endless")
	_check(not GameState.mission.is_over, "GameState.mission.is_over must be false in Endless Mode")
	_check(wm.state == WaveManager.State.BUILD, "WaveManager.state must reset to BUILD for Endless Mode (got %d)" % wm.state)
	_check(GameState.mission.wave_number == 41, "Next Endless wave must be Wave 41 (got %d)" % GameState.mission.wave_number)
	_check(not hud.start_wave_button.disabled, "StartWaveButton must be enabled for Endless Wave 41")
	_check(hud.start_wave_button.text.contains("41"), "StartWaveButton must prompt Wave 41 (got '%s')" % hud.start_wave_button.text)
	if hud.comms_toast_panel != null and hud.comms_toast_panel.visible:
		_check(hud.comms_toast_panel.size.y <= 90.0 and hud.comms_toast_panel.position.y >= 44.0 and hud.comms_toast_panel.position.y <= 180.0,
			"ChronoCommsToast must stay a compact top-left on-screen banner (pos=%s size=%s)" % [str(hud.comms_toast_panel.position), str(hud.comms_toast_panel.size)])

	for endless_w in [41, 42]:
		_run_commander_build_phase(endless_w, map, econ, tp, ba, build_blueprint)
		var e_started: bool = wm.start_wave(false)
		_check(e_started, "Endless Wave %d failed to start!" % endless_w)
		if not e_started:
			break
		var e_cleared: bool = await _simulate_active_wave(endless_w, map, wm, econ, tp, ba)
		_check(e_cleared, "Endless Wave %d failed to clear cleanly!" % endless_w)
		if not e_cleared:
			break
	_check(GameState.mission.wave_number == 43, "After clearing Endless W41-42, wave_number must advance to 43 (got %d)" % GameState.mission.wave_number)

	# =========================================================================
	# PHASE 3b: VERIFY WAVE 41+ ALIEN RIFT SURGE SPECIES MUTATIONS, PACING & CAP
	# =========================================================================
	var p40: Dictionary = Balance.get_endless_mutation_profile("blitzer", 40)
	_check(not bool(p40["active"]) and int(p40["tier"]) == 0 and is_equal_approx(float(p40["hp_mult"]), 1.0),
		"Wave 40 must NEVER trigger Endless Rift Surge mutations")
	var p51_blz: Dictionary = Balance.get_endless_mutation_profile("blitzer", 51)
	var p51_rsh: Dictionary = Balance.get_endless_mutation_profile("rusher", 51)
	var p51_brt: Dictionary = Balance.get_endless_mutation_profile("brute", 51)
	var p51_mnd: Dictionary = Balance.get_endless_mutation_profile("mender", 51)
	var p51_cnd: Dictionary = Balance.get_endless_mutation_profile("conduit", 51)
	var p51_stk: Dictionary = Balance.get_endless_mutation_profile("stalker", 51)
	var p91_blz: Dictionary = Balance.get_endless_mutation_profile("blitzer", 91)
	_check(bool(p51_blz["active"]) and int(p51_blz["tier"]) == 2 and Balance.get_rift_surge_tier(91) == 6, "Rift Surges must repeat every 10 waves forever (T2@W51, T6@W91)")
	_check(float(p51_blz["speed_mult"]) > float(p51_brt["speed_mult"]) + 0.30, "Blitzers must specialize in Hyper-Speed over Brutes in Endless")
	_check(float(p51_rsh["speed_mult"]) > float(p51_brt["speed_mult"]) + 0.25, "Rushers must specialize in Adrenal Speed over Brutes in Endless")
	_check(float(p51_brt["dr_pct"]) >= 0.25 and float(p51_brt["hp_mult"]) > float(p51_blz["hp_mult"]), "Brutes must specialize in heavy HP + Armor DR over Blitzers")
	_check(float(p51_mnd["regen_add"]) >= 0.04, "Bio-Menders must gain amplified regeneration in Endless")
	_check(float(p51_cnd["shield_reduction_add"]) >= 0.10 and float(p51_cnd["shield_radius_add"]) >= 20.0, "Aegis Conduits must gain stronger/wider Shield Auras in Endless")
	_check(float(p51_stk["reveal_dur_mult"]) <= 0.70, "Phase Stalkers must re-cloak faster in Endless")
	_check(float(p91_blz["speed_mult"]) <= 2.36 and float(p91_blz["hp_mult"]) > 50.0, "Wave 91 Blitzer speed must stay capped while HP keeps compounding into an unbeatable wall")
	# Verify live combat Rift DR + Armor Shred counterplay on Wave 51 Brute AND hard speed ceiling on Wave 121 Blitzer
	var mut_brute: EnemyUnit = map.spawn_enemy("brute", 51)
	_check(mut_brute.rift_mutation_tier == 2 and mut_brute.rift_dr_pct >= 0.25, "Spawned Wave 51 Brute must carry Rift Surge T2 Armor DR")
	var raw_hit: float = mut_brute.take_damage(100.0, "", null)
	mut_brute.apply_armor_shred(3, 5.0)
	mut_brute.apply_armor_shred(3, 5.0)
	mut_brute.apply_armor_shred(3, 5.0)
	var shredded_hit: float = mut_brute.take_damage(100.0, "", null)
	_check(raw_hit < 80.0 and shredded_hit > raw_hit * 1.25, "Rift DR must cut raw damage (%.1f) and Armor Shred must pierce it (%.1f)" % [raw_hit, shredded_hit])
	var mut_blz_121: EnemyUnit = map.spawn_enemy("blitzer", 121)
	_check(mut_blz_121.get_current_move_speed() <= Balance.MAX_ENDLESS_ENEMY_SPEED_PX + 0.01, "Even a Wave 121 Blitzer must obey hard absolute speed ceiling <= %.1f px/s (got %.1f)" % [Balance.MAX_ENDLESS_ENEMY_SPEED_PX, mut_blz_121.get_current_move_speed()])
	map.clear_all_enemies()
	# Verify Endless Wave 61 spawn span stays punchy (<= 110s sim instead of 2,160s slog!)
	var w61_sched: Array[Dictionary] = WavesData.build_spawn_schedule(61)
	var w61_span: float = float(w61_sched[w61_sched.size() - 1]["time"]) if not w61_sched.is_empty() else 9999.0
	_check(w61_span <= 110.0, "Endless Wave 61 spawn span must stay punchy <= 110s sim (got %.1fs)" % w61_span)
	# Verify Refinery cap (REFINERY_MAX_OWNED = 8)
	var saved_refs: int = int(GameState.mission.economy.get("refineries_owned", 0))
	GameState.mission.economy["refineries_owned"] = Balance.REFINERY_MAX_OWNED
	GameState.mission.economy["money"] = 999999
	_check(not econ.can_build_refinery(), "EconomyManager must enforce REFINERY_MAX_OWNED=%d cap" % Balance.REFINERY_MAX_OWNED)
	GameState.mission.economy["refineries_owned"] = saved_refs

	# =========================================================================
	# PHASE 4: AUDIO, TIME_SCALE, DIVERSITY & FPS TELEMETRY ASSERTIONS
	# =========================================================================
	_check(is_equal_approx(_min_engine_time_scale, 1.0) and is_equal_approx(Engine.time_scale, 1.0),
		"Engine.time_scale must NEVER drop below 1.0 (min=%.3f, cur=%.3f)" % [_min_engine_time_scale, Engine.time_scale])
	_check(_distinct_towers_built.size() >= 8, "Integration run must deploy >= 8 distinct tower/fusion types (got %d)" % _distinct_towers_built.size())
	_check(_fusions_built >= 6, "Integration run must forge >= 6 tower fusions (got %d)" % _fusions_built)
	_check(_apex_evolutions >= 2, "Integration run must unlock >= 2 Tier-4/5 Apex evolutions (got %d)" % _apex_evolutions)
	_check(_powers_cast >= 3, "Integration run must cast >= 3 Paid Time Abilities (got %d)" % _powers_cast)
	_check(GameState.mission.citadel_stage >= 1, "Integration run must awaken Chrono-Citadel >= Stage 1 (got %d)" % GameState.mission.citadel_stage)

	if SfxManager != null:
		_check(SfxManager.get_cue_play_count("blaster") > 0, "Blaster gun SFX must fire during playthrough")
		_check(SfxManager.get_cue_play_count("laser") > 0, "Laser gun SFX must fire during playthrough")
		_check(SfxManager.get_cue_play_count("mortar") > 0, "Mortar blast SFX must fire during playthrough")
		_check(SfxManager.get_cue_play_count("bubble") > 0, "Chrono bubble SFX must fire during playthrough")
		_check(SfxManager.get_cue_play_count("railgun") > 0, "Railgun/Annihilator SFX must fire during playthrough")
		_check(SfxManager.get_cue_play_count("kill") > 0, "Kill SFX must fire during playthrough")
		_check(SfxManager.get_cue_play_count("boss_kill") > 0, "Boss kill SFX must fire during playthrough")
		var mus_bus_idx: int = AudioServer.get_bus_index(&"Music")
		var duck_bus_idx: int = AudioServer.get_bus_index(&"MusicDuck")
		_check(mus_bus_idx != -1 and duck_bus_idx != -1, "Music and MusicDuck buses must exist")
		_check(AudioServer.get_bus_send(mus_bus_idx) == &"MusicDuck", "Music bus must route through MusicDuck")
		_check(AudioServer.get_bus_send(duck_bus_idx) == &"Master", "MusicDuck bus must route to Master")
		for stem_path in SfxManager.MUSIC_STEM_PATHS:
			_check(FileAccess.file_exists(stem_path + ".import"), "Missing .import for adaptive music stem %s" % stem_path)
			var st_ogg := ResourceLoader.load(stem_path) as AudioStreamOggVorbis
			_check(st_ogg != null and st_ogg.loop, "Music stem %s must import as looping AudioStreamOggVorbis" % stem_path)
			_check(st_ogg != null and st_ogg.get_length() >= 180.0, "Music stem %s must be full ~3-minute progression (got %.1fs)" % [stem_path, st_ogg.get_length() if st_ogg != null else 0.0])

	# Verify all two-layer animated towers keep BaseSprite at z_index=0 before TurretSprite (never occluded under StaticBackdropLayer!)
	for tk in ["blaster", "mortar", "laser", "slow", "railgun", "annihilator", "relay", "blaster+blaster", "mortar+mortar", "laser+laser", "slow+slow", "railgun+railgun", "annihilator+annihilator", "relay+relay", "blaster+mortar", "blaster+laser", "blaster+slow", "blaster+railgun", "blaster+annihilator", "blaster+relay", "mortar+laser", "mortar+slow", "mortar+railgun", "mortar+annihilator"]:
		var fk: String = tk.replace("+", "_")
		var anim_cfg: Dictionary = SpriteLibrary.get_tower_anim_sheets(tk)
		_check(not anim_cfg.is_empty(), "Two-layer animated sheet config missing for %s" % tk)
		_check(FileAccess.file_exists("res://assets/sprites/towers/%s_base_sheet.png.import" % fk), "Missing .import for %s_base_sheet.png" % fk)
		_check(FileAccess.file_exists("res://assets/sprites/towers/%s_turret_sheet.png.import" % fk), "Missing .import for %s_turret_sheet.png" % fk)
		var vt := TowerUnit.new()
		vt.tower_type = tk
		vt.is_built = true
		vt.aim_angle = 0.65
		add_child(vt)
		vt._sync_turret_sprite()
		_check(vt._base_sprite != null and vt._base_sprite.visible, "%s BaseSprite must be visible" % tk)
		_check(vt._base_sprite.z_index == 0, "%s BaseSprite z_index must be 0 (never negative behind map terrain)" % tk)
		_check(vt._turret_sprite != null and vt._turret_sprite.z_index == 0, "%s TurretSprite z_index must be 0" % tk)
		_check(vt._base_sprite.get_index() < vt._turret_sprite.get_index(), "%s BaseSprite must precede TurretSprite in tree order" % tk)
		_check(is_equal_approx(vt._base_sprite.rotation, 0.0), "%s BaseSprite must stay stationary at rotation 0" % tk)
		if ["blaster", "blaster+blaster", "blaster+mortar", "blaster+slow", "blaster+relay"].has(tk):
			_check(bool(anim_cfg.get("is_twin_barrel", false)) and vt._turret_sprite.hframes == 5, "%s must use 5-col alternating twin-barrel animation" % tk)
		elif Balance.TOWERS.get(tk, {}).get("is_drone_bay", false):
			_check(bool(anim_cfg.get("is_radial", false)) and SpriteLibrary.get_drone_sprite(tk) != null, "%s Drone Bay must use radial launch pad sheet and painted drone sprite" % tk)
		vt.queue_free()

	var agg: Dictionary = AnalyticsManager.compute_aggregate_summary(false)
	var pfs: Dictionary = agg.get("perf_summary", {})
	_check(int(pfs.get("runs_sampled", 0)) >= 1, "AnalyticsManager must aggregate FPS perf telemetry for completed run")
	_check(float(pfs.get("avg_fps", 0.0)) > 0.0, "AnalyticsManager avg_fps must be > 0")
	_check(float(pfs.get("p95_frame_ms", 0.0)) > 0.0, "AnalyticsManager p95_frame_ms must be > 0")
	var ai_rep: String = AnalyticsManager.build_ai_balance_report(false)
	_check(ai_rep.contains("## Performance & FPS Telemetry"), "AI balance report must include Performance & FPS Telemetry section")
	if DisplayServer.get_name() != "headless":
		_check(float(pfs.get("avg_fps", 0.0)) >= 45.0, "GPU Avg FPS across milestone waves must be >= 45 (got %.1f)" % float(pfs.get("avg_fps", 0.0)))
		_check(float(pfs.get("p95_frame_ms", 0.0)) <= 33.33, "GPU p95 frame time must be <= 33.33ms (got %.2fms)" % float(pfs.get("p95_frame_ms", 0.0)))

	var elapsed_sec: float = float(Time.get_ticks_msec() - run_start_msec) / 1000.0
	print("=== STEP 9: 40-WAVE + ENDLESS INTEGRATION & PERF SUMMARY (%.2fs real time, renderer=%s) ===" % [elapsed_sec, DisplayServer.get_name()])
	print("  Waves Cleared: 1..40 + Endless 41..42 | Lives Left: %d/%d | Cash: $%d | Citadel: Stage %d" % [
		GameState.mission.lives, Balance.PLAYER_STARTING_LIVES, int(GameState.mission.economy["money"]), GameState.mission.citadel_stage
	])
	print("  Roster Diversity: %d distinct types | %d Fusions | %d Apex Evos | %d Refineries (T%d) | %d Time Powers Cast" % [
		_distinct_towers_built.size(), _fusions_built, _apex_evolutions,
		int(GameState.mission.economy.get("refineries_owned", 0)), GameState.get_refinery_tier(), _powers_cast
	])
	if SfxManager != null:
		print("  Audio Health: Engine.time_scale min=%.3f | Total SFX=%d (blaster=%d laser=%d mortar=%d bubble=%d railgun=%d kill=%d boss=%d)" % [
			_min_engine_time_scale, SfxManager.get_total_sfx_played(),
			SfxManager.get_cue_play_count("blaster"), SfxManager.get_cue_play_count("laser"),
			SfxManager.get_cue_play_count("mortar"), SfxManager.get_cue_play_count("bubble"),
			SfxManager.get_cue_play_count("railgun"), SfxManager.get_cue_play_count("kill"),
			SfxManager.get_cue_play_count("boss_kill"),
		])
	for wp in _wave_perf_log:
		print("  Perf W%02d: enemies_peak=%2d proj_peak=%2d bub=%d avg=%.2fms (%.0f FPS) p95=%.2fms max=%.2fms dc=%d nodes=%d" % [
			int(wp["wave"]), int(wp["peak_e"]), int(wp["peak_p"]), int(wp["bub"]),
			float(wp["avg_ms"]), float(wp["avg_fps"]), float(wp["p95_ms"]), float(wp["max_ms"]), int(wp["dc"]), int(wp["nodes"])
		])
	print("  Analytics Perf Rollup: avg_fps=%.1f | p95=%.2fms | worst_wave=W%d (%.1f FPS) | peak_enemies=%d" % [
		float(pfs.get("avg_fps", 0.0)), float(pfs.get("p95_frame_ms", 0.0)),
		int(pfs.get("worst_wave", 0)), float(pfs.get("worst_wave_fps", 0.0)), int(pfs.get("peak_enemies", 0))
	])

	if _failures.is_empty():
		print("STEP9_40WAVE_ENDLESS_PERF_PASSED (42_waves=ok endless=ok popup=ok audio=ok fps_telemetry=ok)")
		get_tree().quit(0)
	else:
		print("STEP9_FAILED_COUNT=%d" % _failures.size())
		for f in _failures:
			print("  FAIL: " + f)
		get_tree().quit(1)


func _run_commander_build_phase(
	wave_num: int,
	map: GameMap,
	econ: EconomyManager,
	tp: TimePowersManager,
	ba: BaseAttackManager,
	blueprint: Array[Dictionary]
) -> void:
	# Reserve emergency cash for Time Abilities on Boss/Exam waves
	var reserve_cash: int = 240 if (wave_num >= 10 and (wave_num % 5 == 0 or wave_num >= 40)) else 0
	# Once Temporal Bank (Refinery Tech T3+) is online, keep a smart cash float for compound wave interest!
	var r_tier: int = GameState.get_refinery_tier()
	var bank_float: int = 0
	if r_tier >= 3 and wave_num >= 18 and wave_num < 38 and GameState.mission.lives >= 12:
		bank_float = 1800 if r_tier == 3 else 3500

	# 0) Mid-game Economy & Chrono-Citadel Milestones (after W20 Boss Exam is cleared!)
	var ref_owned: int = int(GameState.mission.economy.get("refineries_owned", 0))
	if wave_num >= 22 and _fusions_built >= 4:
		var ref_target: int = 2 if wave_num < 28 else 4
		while ref_owned < ref_target and econ.can_build_refinery() and int(GameState.mission.economy["money"]) >= econ.get_next_refinery_cost() + reserve_cash + 300:
			if econ.start_build_refinery():
				ref_owned += 1
			else:
				break
		if ref_owned >= 1 and econ.can_upgrade_refinery_tier() and int(GameState.mission.economy["money"]) >= econ.get_next_refinery_tier_cost() + reserve_cash + 300:
			econ.start_upgrade_refinery_tier()
	if wave_num >= 25 and _fusions_built >= 4 and ba.can_ascend_citadel():
		var next_st: int = ba.get_next_citadel_stage()
		var c_cost: int = int(Balance.CITADEL_STAGES[next_st]["cost"])
		if int(GameState.mission.economy["money"]) >= c_cost + 200:
			ba.ascend_citadel([], false)

	# 1) COMBAT FIRST: upgrade & fuse evenly by tier — build core killbox, then scale evenly up to cap!
	var desired_slots: int = 3 if wave_num <= 8 else (4 if wave_num <= 11 else clampi(4 + int((wave_num - 10) / 2), 4, blueprint.size()))
	var cap: int = 2 if wave_num < 12 else (3 if wave_num < 18 else (4 if wave_num < 26 else 5))
	var rng_cap: int = mini(cap, 2) if wave_num < 22 else cap
	for _pass in range(10):
		var did_action: bool = false
		# 1a) Ensure core slots have base towers placed
		for bi in range(desired_slots):
			var slot: Dictionary = blueprint[bi]
			var pad_idx: int = int(slot["pad"])
			if pad_idx >= map.pad_occupancy.size():
				continue
			if map.pad_occupancy[pad_idx] == null:
				var btype: String = str(slot["base"])
				var avail_cash: int = int(GameState.mission.economy["money"]) - reserve_cash - (bank_float if bi >= 5 else 0)
				if avail_cash >= int(Balance.TOWERS[btype]["cost"]):
					var nt: TowerUnit = map.build_tower_on_pad(pad_idx, btype)
					if nt != null:
						nt.set_target_mode(str(slot["target"]))
						_distinct_towers_built[btype] = true
						did_action = true
		# 1b) Upgrade existing fusions up to Lv2 (and Relay to r2 for shared Cloak!) BEFORE fusing extra slots past 3
		for bi in range(desired_slots):
			var pad_idx_u: int = int(blueprint[bi]["pad"])
			if pad_idx_u >= map.pad_occupancy.size():
				continue
			var tu: TowerUnit = map.pad_occupancy[pad_idx_u]
			if tu == null or not Balance.is_combo_tower(tu.tower_type):
				continue
			var avail_u: int = int(GameState.mission.economy["money"]) - reserve_cash - (bank_float if bi >= 5 else 0)
			var core_target: int = mini(cap, 2)
			var stat_order: Array = ["range", "damage", "fire_rate"] if tu.is_pure_support_tower() else ["damage", "fire_rate", "range"]
			for sk in stat_order:
				var sk_target: int = mini(core_target, rng_cap) if sk == "range" else core_target
				if int(tu.levels[sk]) < sk_target and tu.can_start_upgrade(sk) and avail_u >= tu.get_upgrade_cost_effective(sk):
					if tu.start_upgrade(sk):
						did_action = true
						break
		# 1c) Fuse ready base towers across active blueprint
		for bi in range(desired_slots):
			var slot_f: Dictionary = blueprint[bi]
			var pad_idx_f: int = int(slot_f["pad"])
			if pad_idx_f >= map.pad_occupancy.size():
				continue
			var existing: TowerUnit = map.pad_occupancy[pad_idx_f]
			if existing == null or Balance.is_combo_tower(existing.tower_type):
				continue
			var avail_f: int = int(GameState.mission.economy["money"]) - reserve_cash - (bank_float if bi >= 5 else 0)
			var partner_t: String = str(slot_f["partner"])
			var combo_key: String = Balance.get_combo_key(existing.tower_type, partner_t)
			var c_cost: int = int(Balance.TOWERS.get(partner_t, {}).get("cost", 999999)) + Balance.get_merge_surcharge(existing.tower_type, partner_t)
			if combo_key != "" and avail_f >= c_cost:
				var fused: TowerUnit = map.combine_tower_with_shop(existing, partner_t)
				if fused != null:
					_fusions_built += 1
					_distinct_towers_built[fused.tower_type] = true
					did_action = true
		# 1d) Push fusions past Lv2 up to wave cap + unlock Tier-4/5 Apex once core fusions are online
		for bi in range(desired_slots):
			var pad_idx2: int = int(blueprint[bi]["pad"])
			if pad_idx2 >= map.pad_occupancy.size():
				continue
			var t_u: TowerUnit = map.pad_occupancy[pad_idx2]
			if t_u == null or not Balance.is_combo_tower(t_u.tower_type):
				continue
			var avail_cash2: int = int(GameState.mission.economy["money"]) - reserve_cash - (bank_float if bi >= 5 else 0)
			for sk in ["damage", "fire_rate", "range"]:
				var sk_cap: int = rng_cap if sk == "range" else cap
				if int(t_u.levels[sk]) < sk_cap and t_u.can_start_upgrade(sk) and avail_cash2 >= t_u.get_upgrade_cost_effective(sk):
					if t_u.start_upgrade(sk):
						avail_cash2 = int(GameState.mission.economy["money"]) - reserve_cash - (bank_float if bi >= 5 else 0)
						did_action = true
						break
			if wave_num >= 18 and _fusions_built >= 5 and t_u.can_evolve_apex():
				var evo_cost: int = t_u.get_apex_cost_effective()
				if avail_cash2 >= evo_cost and t_u.start_apex_evolution():
					_apex_evolutions += 1
					did_action = true
		if not did_action:
			break

	# 2) ECONOMY SECOND (with surplus cash once combat core is established!): Refineries -> Temporal Bank T3 -> Singularity Mint T4!
	ref_owned = int(GameState.mission.economy.get("refineries_owned", 0))
	var ref_target2: int = 0 if wave_num < 12 else (1 if wave_num < 16 else (3 if wave_num < 22 else 5))
	while ref_owned < ref_target2 and econ.can_build_refinery() and int(GameState.mission.economy["money"]) >= econ.get_next_refinery_cost() + reserve_cash + 250:
		if econ.start_build_refinery():
			ref_owned += 1
		else:
			break
	if ref_owned >= 1 and wave_num >= 14 and econ.can_upgrade_refinery_tier() and int(GameState.mission.economy["money"]) >= econ.get_next_refinery_tier_cost() + reserve_cash + 300:
		econ.start_upgrade_refinery_tier()

	# 3) Upgrade Time Abilities & Awaken Chrono-Citadel Stages 1 -> 3!
	if wave_num >= 16:
		for ak in ["pause", "haste", "rewind"]:
			var target_t: int = 2 if wave_num < 24 else (3 if wave_num < 34 else 4)
			if GameState.get_ability_level(ak) < target_t and tp.can_upgrade_ability(ak) and int(GameState.mission.economy["money"]) >= tp.get_next_upgrade_cost(ak) + reserve_cash + 400:
				tp.upgrade_ability(ak)
	if wave_num >= 20 and ba.can_ascend_citadel():
		var next_st: int = ba.get_next_citadel_stage()
		var c_cost: int = int(Balance.CITADEL_STAGES[next_st]["cost"])
		if int(GameState.mission.economy["money"]) >= c_cost + 500:
			ba.ascend_citadel([], false)


func _simulate_active_wave(
	wave_num: int,
	map: GameMap,
	wm: WaveManager,
	econ: EconomyManager,
	tp: TimePowersManager,
	ba: BaseAttackManager
) -> bool:
	var max_sim_sec: float = 240.0
	var sim_elapsed: float = 0.0
	var sampled_perf_this_wave: bool = false
	var should_sample_perf: bool = PERF_SAMPLE_WAVES.has(wave_num)
	var cast_pause_this_wave: bool = false
	var cast_haste_this_wave: bool = false
	var cast_rewind_this_wave: bool = false
	var wave_towers: Array[TowerUnit] = map.get_all_towers()

	while wm.is_wave_active() and not GameState.mission.is_over and sim_elapsed < max_sim_sec:
		_min_engine_time_scale = minf(_min_engine_time_scale, Engine.time_scale)

		# Cast Paid Time Abilities strategically on Boss/Exam waves or genuine late-lane emergencies (don't waste cash W1-W9!)
		var active_e: Array[EnemyUnit] = map.get_active_enemies()
		if not active_e.is_empty():
			var max_prog: float = 0.0
			for e in active_e:
				if is_instance_valid(e) and e.is_alive():
					max_prog = maxf(max_prog, e.get_path_progress_pct())
			var is_climax: bool = (wave_num == 10 or wave_num == 20 or wave_num == 30 or wave_num == 40 or wave_num == 41)
			if not cast_haste_this_wave and is_climax and (max_prog >= 15.0 or sim_elapsed >= 3.0) and tp.can_use_power("haste"):
				if tp.activate_power("haste"):
					cast_haste_this_wave = true
					_powers_cast += 1
			if not cast_pause_this_wave and (max_prog >= 82.0 or (is_climax and max_prog >= 58.0)) and tp.can_use_power("pause"):
				if tp.activate_power("pause"):
					cast_pause_this_wave = true
					_powers_cast += 1
			if not cast_rewind_this_wave and (max_prog >= 88.0 or (is_climax and max_prog >= 70.0)) and tp.can_use_power("rewind"):
				if tp.activate_power("rewind"):
					cast_rewind_this_wave = true
					_powers_cast += 1

		# On milestone waves, once a big enemy pack is live, pump 40 REAL frames to capture true FPS & draw calls!
		if should_sample_perf and not sampled_perf_this_wave and (active_e.size() >= 14 or sim_elapsed >= 12.0):
			sampled_perf_this_wave = true
			await _capture_real_wave_perf_burst(wave_num, map, 40)

		# Fast deterministic simulation step (drives WaveManager, Economy, TimePowers, Citadel, Enemies, Towers, Projectiles)
		var dt: float = SIM_STEP_DT
		sim_elapsed += dt
		GameState.mission_elapsed_seconds += dt
		wm.step_wave(dt)
		econ.step_economy(dt)
		tp.step_powers(dt)
		ba.step_base_attack(dt)
		for e in map.get_active_enemies():
			if is_instance_valid(e) and e.is_alive():
				e.advance_along_path(dt)
		for t in wave_towers:
			if is_instance_valid(t):
				t.advance_tower(dt)
		if map.projectiles_container != null:
			for p in map.projectiles_container.get_children():
				if p is ProjectileEffect and not p._pooled:
					p.advance_projectile(dt)

		# Yield briefly every ~140 sim steps so deferred frees and signals process cleanly
		if int(round(sim_elapsed / dt)) % 140 == 0:
			await get_tree().process_frame

	# If milestone wave ended fast before burst threshold, still record a quick real burst so telemetry is always populated!
	if should_sample_perf and not sampled_perf_this_wave:
		await _capture_real_wave_perf_burst(wave_num, map, 12)

	if sim_elapsed >= max_sim_sec:
		return false
	return (not wm.is_wave_active()) and (GameState.mission.outcome != "lost")


func _capture_real_wave_perf_burst(wave_num: int, map: GameMap, frame_count: int) -> void:
	# Flush 2 warm frames so fast-forward batch overhead is excluded from pure single-frame timing!
	await get_tree().process_frame
	await get_tree().process_frame
	if AnalyticsManager != null:
		AnalyticsManager._reset_wave_perf_accum()
		AnalyticsManager.perf_sampling_paused = false
	var samples: Array[float] = []
	var dc_sum: float = 0.0
	var peak_e: int = 0
	var peak_p: int = 0
	var prev_us: int = Time.get_ticks_usec()
	for _i in range(frame_count):
		await get_tree().process_frame
		var now_us: int = Time.get_ticks_usec()
		var fms: float = maxf(0.1, float(now_us - prev_us) / 1000.0)
		prev_us = now_us
		samples.append(fms)
		var ec: int = map.get_active_enemies().size()
		var pc: int = map.get_active_projectile_count()
		peak_e = maxi(peak_e, ec)
		peak_p = maxi(peak_p, pc)
		dc_sum += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		_min_engine_time_scale = minf(_min_engine_time_scale, Engine.time_scale)
		if AnalyticsManager != null and (DisplayServer.get_name() == "headless" or (get_window() != null and not get_window().has_focus())):
			AnalyticsManager.record_frame_sample_ms(fms, ec, pc)
	if AnalyticsManager != null:
		AnalyticsManager.perf_sampling_paused = true
	samples.sort()
	var s: float = 0.0
	for v in samples:
		s += v
	var avg_ms: float = s / float(maxi(1, samples.size()))
	var p95_ms: float = samples[clampi(int(floor(float(samples.size() - 1) * 0.95)), 0, samples.size() - 1)]
	var max_ms: float = samples[samples.size() - 1]
	_wave_perf_log.append({
		"wave": wave_num,
		"peak_e": peak_e,
		"peak_p": peak_p,
		"bub": map._active_bubbles.size(),
		"avg_ms": avg_ms,
		"avg_fps": 1000.0 / maxf(0.5, avg_ms),
		"p95_ms": p95_ms,
		"max_ms": max_ms,
		"dc": int(round(dc_sum / float(maxi(1, frame_count)))),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
	})
