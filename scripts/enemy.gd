extends Node2D
class_name EnemyUnit

const EnemyRigScript = preload("res://scripts/enemy_rig.gd")

## Enemy unit on the Path2D curve with fixed base HP (scaled only by mutations) and 3x3 Damage Matrix armour tags.
## Notation:
## s$ = spawn_cost_s (threat cost to spawn)
## b$ = bounty_b / money_on_kill (player $ earned on kill)

signal leaked(enemy: EnemyUnit)
signal died(enemy: EnemyUnit)

var enemy_id: int = 0
static var _kill_sfx_last_ms: Dictionary = {}

func _play_kill_sfx(is_boss: bool) -> void:
	if SfxManager == null:
		return
	var sfx_name: String = "boss_kill" if is_boss else "kill"
	var gap_ms: int = 140 if is_boss else 95
	var now_ms: int = Time.get_ticks_msec()
	var last_ms: int = int(_kill_sfx_last_ms.get(sfx_name, -999999))
	if now_ms - last_ms < gap_ms:
		return
	_kill_sfx_last_ms[sfx_name] = now_ms
	SfxManager.play(sfx_name)
var enemy_type: String = "crawler"
var spawn_wave: int = 1
var spawn_cost_s: int = 1 # s$
var bounty_b: int = 4     # b$
var max_hp: float = 50.0
var hp: float = 50.0
var base_speed: float = 28.5
var leak_cost: int = 1
var money_on_kill: int = 4
var research_on_kill: int = 1
var armour_label: String = "Standard"
var armour_tags: Array = ["Standard"]

var path_curve: Curve2D = null
var path_length: float = 0.0
var distance_along_path: float = 0.0
var last_tangent: Vector2 = Vector2.RIGHT
var is_dead_or_leaked: bool = false
var swift_stacks_at_spawn: int = 0
var speed_multiplier_at_spawn: float = 1.0
var slow_pct: float = 0.0
var slow_remaining: float = 0.0
var decay_base_pct: float = 0.0
var decay_ticks_remaining: int = 0
var decay_tick_timer: float = 0.0
var armor_shred_stacks: int = 0
var armor_shred_timer: float = 0.0
var anim_time: float = 0.0
var hit_flash_timer: float = 0.0
var is_inspected: bool = false
var _rig: Node2D = null
var _rig_lod_accum: float = 0.0
var _rig_lod_tick: int = 0
var _decay_source_ref: WeakRef = null
var map_ref: Node = null

# v2.0 BTD5-inspired enemy mechanics & Apex status flags
var is_cloaked_type: bool = false
var revealed_timer: float = 0.0
var regen_pct_per_sec: float = 0.0
var regen_suppressed_timer: float = 0.0
var shield_aura_radius: float = 0.0
var shield_aura_reduction: float = 0.0
var stun_remaining: float = 0.0
var is_split_child: bool = false
var _slag_nova_dmg: float = 0.0
var _slag_nova_source_ref: WeakRef = null
var _shiny_ping_cd: float = 0.0
var _hit_squish_timer: float = 0.0
var _cached_conduit_shielded: bool = false
var _cached_conduit_reduction: float = 0.35
var _conduit_cache_frame: int = -1

# v3.3.3 Wave 41+ Alien Rift Overdrive species-specific mutation stats (zero effect on W1-40!)
var rift_mutation_tier: int = 0
var rift_mutation_title: String = ""
var rift_mutation_tag: String = ""
var rift_dr_pct: float = 0.0
var rift_slow_resist: float = 0.0
var rift_stun_resist_mult: float = 1.0
var rift_reveal_dur_mult: float = 1.0
var rift_extra_split_rushers: int = 0
var rift_speed_mult: float = 1.0

# v3.2 Command Relay combat marks & bounty hooks
var damage_mark_pct: float = 0.0
var damage_mark_timer: float = 0.0
var splash_mark_pct: float = 0.0
var splash_mark_timer: float = 0.0
var ability_jam_timer: float = 0.0
var last_killer_bounty_bonus: float = 0.0

# Phase 5B: 6 New Space Termite mechanic state
var is_time_echo: bool = false
var _stutter_timer: float = 0.0
var _stutter_step: int = 0 # 0 = walk -> blink +48px, 1 = short walk -> glitch -20px
var _frost_pulse_used: bool = false
var _rewind_timer: float = 0.0
var _rewind_sample_accum: float = 0.0
var _rewind_hp_history: Array[float] = [] # ~2.0s HP ring buffer (8 samples at 0.25s)
var _drop_pods_triggered: int = 0 # Scrap-Barge Queen: drops at 75%, 50%, 25% HP

# Phase 5C: Wave 40 Megala-Moth 5-hit-zone boss linkage
var boss_wings: Array = [] # On megala_moth body: up to 4 linked wing EnemyUnits
var boss_parent_ref: WeakRef = null # On megala_moth_wing: WeakRef to parent body
var wing_slot: int = -1 # 0=Front-Left, 1=Front-Right, 2=Rear-Left, 3=Rear-Right
var wing_path_offset: float = 0.0
var wing_lateral_offset: float = 0.0

# v3.3.1 High-FPS Sprite2D child & dirty-only redraw tracking
var _body_sprite: Sprite2D = null
var _body_base_scale: Vector2 = Vector2.ONE
var _body_target_max: float = 34.0
var _last_draw_sig: int = -1
var _fx_redraw_accum: float = 0.0


func setup(p_id: int, p_type: String, p_wave: int, p_curve: Curve2D, p_map: Node = null) -> void:
	enemy_id = p_id
	enemy_type = GameState.normalize_enemy_type(p_type)
	spawn_wave = p_wave
	path_curve = p_curve
	map_ref = p_map
	path_length = p_curve.get_baked_length()

	var cfg: Dictionary = Balance.ENEMIES[enemy_type]
	spawn_cost_s = int(cfg["spawn_cost_s"])
	bounty_b = int(cfg["bounty_b"])
	base_speed = float(cfg["speed"])
	if enemy_type == "blitzer":
		base_speed *= (1.0 + float(GameState.get_level_cfg().get("blitzer_speed_bonus", 0.0)))
	leak_cost = int(cfg["leak_cost"])
	var raw_kill_b: float = float(cfg["money_on_kill"])
	var full_b: int = maxi(1, int(round(raw_kill_b * GameState.get_enemy_bounty_multiplier(p_wave))))
	var split_b: int = maxi(1, int(round(raw_kill_b * GameState.get_enemy_kill_bounty_multiplier(p_wave))))
	if full_b >= 2 and Balance.KILL_BOUNTY_SHARE < 1.0:
		split_b = mini(full_b - 1, split_b)
	money_on_kill = split_b
	research_on_kill = int(cfg["research_on_kill"])
	armour_label = str(cfg.get("armour_label", "Standard"))
	armour_tags = cfg.get("armour_tags", ["Standard"]).duplicate()

	is_cloaked_type = bool(cfg.get("is_cloaked", false))
	revealed_timer = 0.0
	regen_pct_per_sec = float(cfg.get("regen_pct_per_sec", 0.0))
	regen_suppressed_timer = 0.0
	shield_aura_radius = float(cfg.get("shield_aura_radius", 0.0))
	shield_aura_reduction = float(cfg.get("shield_aura_reduction", 0.0))
	stun_remaining = 0.0
	is_split_child = false
	_slag_nova_dmg = 0.0
	_slag_nova_source_ref = null

	swift_stacks_at_spawn = GameState.mission.mutations.get("swift_stacks", 0)
	var diff_spd: float = float(GameState.get_difficulty_cfg().get("speed_mult", 1.0))
	var rift_prof: Dictionary = Balance.get_endless_mutation_profile(enemy_type, spawn_wave)
	rift_mutation_tier = int(rift_prof["tier"])
	rift_mutation_title = str(rift_prof["title"])
	rift_mutation_tag = str(rift_prof["short_tag"])
	rift_dr_pct = float(rift_prof["dr_pct"])
	rift_slow_resist = float(rift_prof["slow_resist_add"])
	rift_stun_resist_mult = float(rift_prof["stun_resist_mult"])
	rift_reveal_dur_mult = float(rift_prof["reveal_dur_mult"])
	rift_extra_split_rushers = int(rift_prof["extra_split_rushers"])
	rift_speed_mult = float(rift_prof["speed_mult"])
	if rift_mutation_tier > 0:
		regen_pct_per_sec += float(rift_prof["regen_add"])
		if shield_aura_radius > 0.0:
			shield_aura_radius += float(rift_prof["shield_radius_add"])
			shield_aura_reduction = minf(0.60, shield_aura_reduction + float(rift_prof["shield_reduction_add"]))
	speed_multiplier_at_spawn = pow(1.0 + Balance.TIME_POWERS["haste"]["speed_bonus_per_stack"], swift_stacks_at_spawn) * diff_spd * rift_speed_mult
	max_hp = float(cfg["base_hp"]) * GameState.get_enemy_hp_multiplier() * float(rift_prof["hp_mult"])
	hp = max_hp
	distance_along_path = 0.0
	is_dead_or_leaked = false
	is_inspected = false
	_decay_source_ref = null
	slow_pct = 0.0
	slow_remaining = 0.0
	decay_base_pct = 0.0
	decay_ticks_remaining = 0
	decay_tick_timer = 0.0
	armor_shred_stacks = 0
	armor_shred_timer = 0.0
	damage_mark_pct = 0.0
	damage_mark_timer = 0.0
	splash_mark_pct = 0.0
	splash_mark_timer = 0.0
	last_killer_bounty_bonus = 0.0
	is_time_echo = false
	_stutter_timer = 0.0
	_stutter_step = 0
	_frost_pulse_used = false
	_rewind_timer = 0.0
	_rewind_sample_accum = 0.0
	_rewind_hp_history.clear()
	_drop_pods_triggered = 0
	boss_wings.clear()
	boss_parent_ref = null
	wing_slot = -1
	wing_path_offset = 0.0
	wing_lateral_offset = 0.0
	_last_draw_sig = -1
	_fx_redraw_accum = 0.0
	_setup_body_sprite()
	_sync_transform_to_path()
	_sync_body_sprite()
	queue_redraw()


func _setup_body_sprite() -> void:
	if _body_sprite == null:
		_body_sprite = Sprite2D.new()
		_body_sprite.name = "BodySprite"
		_body_sprite.centered = false
		_body_sprite.show_behind_parent = true
		add_child(_body_sprite)
	match enemy_type:
		"rusher":
			_body_target_max = 24.0
			z_index = 2
		"crawler":
			_body_target_max = 20.0
			z_index = 1
		"blitzer":
			_body_target_max = 34.0
			z_index = 3
		"stalker":
			_body_target_max = 36.0
			z_index = 4
		"mender":
			_body_target_max = 42.0
			z_index = 5
		"conduit":
			_body_target_max = 50.0
			z_index = 6
		"stutter_hopper":
			_body_target_max = 32.0
			z_index = 4
		"freezer_moth":
			_body_target_max = 36.0
			z_index = 5
		"rust_belcher":
			_body_target_max = 46.0
			z_index = 6
		"thermos_hauler":
			_body_target_max = 66.0
			z_index = 8
		"rewind_beetle":
			_body_target_max = 74.0
			z_index = 9
		"scrap_barge_queen":
			_body_target_max = 92.0
			z_index = 9
		"megala_moth_wing":
			_body_target_max = 128.0
			z_index = 11
		"megala_moth":
			_body_target_max = 128.0
			z_index = 12
		"brute":
			_body_target_max = 56.0
			z_index = 7
		"carrier":
			_body_target_max = 68.0
			z_index = 8
		"juggernaut":
			_body_target_max = 84.0
			z_index = 9
		"colossus":
			_body_target_max = 112.0
			z_index = 10
		_:
			_body_target_max = 34.0
			z_index = 1
	if _rig != null and is_instance_valid(_rig):
		_rig.queue_free()
		_rig = null
	if EnemyRigScript.has_rig_for(enemy_type):
		var new_rig: Node2D = EnemyRigScript.new()
		new_rig.name = "ArticulatedRig"
		if new_rig.setup(enemy_type, _body_target_max):
			if enemy_type == "megala_moth":
				new_rig.set_external_dismember(true)
			add_child(new_rig)
			_rig = new_rig
			_body_sprite.texture = null
			_body_sprite.visible = false
			return
		new_rig.queue_free()
	if enemy_type == "megala_moth_wing" and EnemyRigScript.has_rig_for("megala_moth"):
		# Wing hit-zones are invisible targetable proxies; parent Megala-Moth's Method-3 rig renders & severs all 4 wings!
		_body_sprite.texture = null
		_body_sprite.visible = false
		return
	var tex: Texture2D = SpriteLibrary.get_enemy_texture(enemy_type)
	_body_sprite.texture = tex
	if tex != null:
		var sw: float = maxf(1.0, float(tex.get_width()))
		var sh: float = maxf(1.0, float(tex.get_height()))
		var sc: float = _body_target_max / maxf(sw, sh)
		_body_sprite.offset = Vector2(-sw * 0.5, -sh * 0.5)
		_body_base_scale = Vector2(sc, sc)
		_body_sprite.scale = _body_base_scale
		_body_sprite.visible = true
	else:
		_body_sprite.visible = false


func refresh_boss_wing_sprite() -> void:
	_setup_body_sprite()
	_sync_body_sprite()


func _sync_body_sprite(dt: float = 0.016) -> void:
	if _rig != null and is_instance_valid(_rig) and _rig.visible:
		var r_mod := Color(1.16, 0.84, 1.18, 1.0) if rift_mutation_tier > 0 else Color.WHITE
		if GameState.is_enemies_frozen:
			r_mod = Color(0.58, 0.92, 1.0, 1.0)
		elif enemy_type == "mender" and (regen_suppressed_timer > 0.0 or decay_ticks_remaining > 0 or armor_shred_stacks > 0):
			r_mod = Color(0.78, 0.72, 0.62, 1.0)
		if enemy_type == "stalker" and is_effectively_cloaked():
			r_mod.a = 0.34 + 0.14 * sin(anim_time * 9.0)
		if enemy_type == "thermos_hauler" and is_time_echo:
			r_mod = Color(0.55, 0.94, 1.0, 0.62)
		var is_stopped_r: bool = GameState.is_enemies_frozen or stun_remaining > 0.0
		var spd_ratio: float = clampf(get_current_move_speed() / maxf(1.0, base_speed), 0.12, 2.5)
		if enemy_type == "crawler":
			var side_r := Vector2(-last_tangent.y, last_tangent.x)
			_rig.position = side_r * (float((enemy_id % 5) - 2) * 3.4)
		_rig.rotation = last_tangent.angle()
		# Dense-swarm LOD: when >24 bugs are live, stagger non-boss limb kinematics across alternating frames
		# (staggered by enemy_id so CPU load stays flat and walk speed stays 100% exact via accumulated dt!).
		_rig_lod_accum += dt
		_rig_lod_tick += 1
		var dense_swarm: bool = (map_ref != null and map_ref.enemies_container != null and map_ref.enemies_container.get_child_count() > 24 and not armour_tags.has("Boss") and hit_flash_timer <= 0.0)
		if dense_swarm and ((enemy_id + _rig_lod_tick) & 1) != 0 and _rig_lod_accum < 0.055:
			return
		var step_dt: float = _rig_lod_accum
		_rig_lod_accum = 0.0
		_rig.update_rig(step_dt, spd_ratio, hp / maxf(1.0, max_hp), r_mod, is_stopped_r, false)
		return
	if _body_sprite == null or not _body_sprite.visible:
		return
	var ang: float = last_tangent.angle()
	var fwd: Vector2 = last_tangent
	var side := Vector2(-fwd.y, fwd.x)
	var mod_col := Color(1.16, 0.84, 1.18, 1.0) if rift_mutation_tier > 0 else Color.WHITE
	if GameState.is_enemies_frozen:
		mod_col = Color(0.58, 0.92, 1.0, 1.0)
	elif enemy_type == "mender" and (regen_suppressed_timer > 0.0 or decay_ticks_remaining > 0 or armor_shred_stacks > 0):
		mod_col = Color(0.78, 0.72, 0.62, 1.0)
	if hit_flash_timer > 0.0:
		mod_col = Color(1.55, 1.55, 1.55, 1.0)
	if enemy_type == "stalker" and is_effectively_cloaked():
		mod_col.a = 0.34 + 0.14 * sin(anim_time * 9.0)
	if enemy_type == "thermos_hauler" and is_time_echo:
		mod_col = Color(0.55, 0.94, 1.0, 0.62)

	var is_stopped: bool = GameState.is_enemies_frozen or stun_remaining > 0.0
	var phase_t: float = anim_time + float(enemy_id) * 1.13
	var stride_scale := Vector2.ONE
	var draw_off := Vector2.ZERO
	var wobble_ang: float = ang
	if enemy_type == "megala_moth_wing" and boss_parent_ref != null:
		var bp = boss_parent_ref.get_ref()
		if bp != null and is_instance_valid(bp):
			draw_off = bp.position - position
			if not is_stopped:
				var fl: float = sin(anim_time * (9.5 if wing_slot < 2 else 8.2) + float(wing_slot) * 0.5)
				stride_scale = Vector2(1.0, 1.0 + 0.06 * fl)
	elif enemy_type == "crawler":
		var lane_slot: float = float((enemy_id % 5) - 2) * 3.4
		draw_off = side * lane_slot
	if not is_stopped and enemy_type != "megala_moth_wing":
		if enemy_type in ["crawler", "brute", "carrier", "rust_belcher", "thermos_hauler", "rewind_beetle", "scrap_barge_queen"]:
			var leg_spd: float = 16.0 if enemy_type == "crawler" else (10.5 if enemy_type in ["brute", "rust_belcher"] else 8.0)
			var st_wave: float = sin(phase_t * leg_spd)
			stride_scale = Vector2(1.0 + 0.06 * st_wave, 1.0 - 0.05 * st_wave)
			wobble_ang = ang + cos(phase_t * leg_spd * 0.5) * 0.04
			if enemy_type == "crawler":
				draw_off += side * (sin(phase_t * 6.5) * 0.9)
		elif enemy_type in ["rusher", "blitzer", "conduit", "stutter_hopper", "freezer_moth"]:
			draw_off = side * (sin(phase_t * 7.5) * 1.8)
			stride_scale = Vector2(1.04 + 0.04 * sin(phase_t * 14.0), 0.96 - 0.03 * sin(phase_t * 14.0))
		elif enemy_type in ["juggernaut", "colossus", "megala_moth"]:
			var stomp_spd: float = 5.2 if enemy_type == "juggernaut" else 4.2
			var stomp_s: float = sin(phase_t * stomp_spd)
			stride_scale = Vector2(1.0 - 0.04 * absf(stomp_s), 1.0 + 0.04 * absf(stomp_s))
			wobble_ang = ang + stomp_s * 0.035
		elif enemy_type == "stalker":
			draw_off = side * (sin(phase_t * 22.0) * (2.6 if is_effectively_cloaked() else 0.6))
			stride_scale = Vector2(1.03, 0.97)
		elif enemy_type == "mender":
			var breath: float = sin(phase_t * 5.2)
			stride_scale = Vector2(1.0 + 0.07 * breath, 1.0 - 0.05 * breath)
	if _hit_squish_timer > 0.0:
		var hq: float = clampf(_hit_squish_timer / 0.12, 0.0, 1.0)
		stride_scale *= Vector2(1.0 - 0.16 * hq, 1.0 + 0.16 * hq)
		draw_off -= fwd * (2.4 * hq)

	_body_sprite.position = draw_off
	_body_sprite.rotation = wobble_ang
	_body_sprite.scale = Vector2(_body_base_scale.x * stride_scale.x, _body_base_scale.y * stride_scale.y)
	_body_sprite.modulate = mod_col


func _compute_draw_sig() -> int:
	var hp_bucket: int = clampi(int(round((hp / maxf(1.0, max_hp)) * 32.0)), 0, 32)
	var bits: int = hp_bucket
	if GameState.is_enemies_frozen:
		bits |= (1 << 6)
	if slow_remaining > 0.0:
		bits |= (1 << 7)
	if decay_ticks_remaining > 0:
		bits |= (1 << 8)
	if armor_shred_stacks > 0:
		bits |= (1 << 9)
	if damage_mark_timer > 0.0:
		bits |= (1 << 10)
	if splash_mark_timer > 0.0:
		bits |= (1 << 11)
	if stun_remaining > 0.0:
		bits |= (1 << 12)
	if is_inspected:
		bits |= (1 << 13)
	if is_effectively_cloaked():
		bits |= (1 << 14)
	if _cached_conduit_shielded:
		bits |= (1 << 15)
	return bits


func apply_damage_mark(pct: float, duration: float = 5.0) -> void:
	if is_dead_or_leaked or pct <= 0.0:
		return
	damage_mark_pct = maxf(damage_mark_pct, pct)
	damage_mark_timer = maxf(damage_mark_timer, duration)
	queue_redraw()


func apply_splash_mark(pct: float, duration: float = 4.5) -> void:
	if is_dead_or_leaked or pct <= 0.0:
		return
	splash_mark_pct = maxf(splash_mark_pct, pct)
	splash_mark_timer = maxf(splash_mark_timer, duration)
	queue_redraw()


func is_effectively_cloaked() -> bool:
	return is_cloaked_type and revealed_timer <= 0.0


func reveal_cloak(duration: float = 4.5) -> void:
	if not is_cloaked_type or is_dead_or_leaked:
		return
	var eff_dur: float = maxf(0.8, duration * rift_reveal_dur_mult)
	revealed_timer = maxf(revealed_timer, eff_dur)
	queue_redraw()


func suppress_regen(duration: float = 2.5) -> void:
	if is_dead_or_leaked:
		return
	regen_suppressed_timer = maxf(regen_suppressed_timer, duration)


func apply_stun(duration: float) -> void:
	if is_dead_or_leaked or duration <= 0.0:
		return
	var is_boss: bool = (enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "megala_moth")
	var eff_dur: float = duration * (0.45 if is_boss else 1.0) * rift_stun_resist_mult
	stun_remaining = maxf(stun_remaining, eff_dur)
	queue_redraw()


func apply_vortex_pull(_px_amount: float) -> void:
	# Tower pushback / backward pull disabled: towers must never trap aliens in reverse!
	return


func get_intact_wing_count() -> int:
	var alive_w: int = 0
	for w in boss_wings:
		if is_instance_valid(w) and w.is_alive():
			alive_w += 1
	return alive_w


func get_boss_wing_speed_mult() -> float:
	if enemy_type != "megala_moth":
		return 1.0
	var per_w: float = float(Balance.ENEMIES["megala_moth"].get("wing_speed_bonus_per_wing", 0.15))
	return clampf(0.40 + float(get_intact_wing_count()) * per_w, 0.40, 1.0)


func get_boss_wing_dr_pct() -> float:
	if enemy_type != "megala_moth":
		return 0.0
	var per_dr: float = float(Balance.ENEMIES["megala_moth"].get("wing_dr_bonus_per_wing", 0.10))
	return clampf(float(get_intact_wing_count()) * per_dr, 0.0, 0.50)


func sync_boss_wings() -> void:
	if enemy_type != "megala_moth":
		return
	var fwd: Vector2 = last_tangent if last_tangent.length_squared() > 0.001 else Vector2.RIGHT
	var side := Vector2(-fwd.y, fwd.x)
	for w in boss_wings:
		if not is_instance_valid(w) or not w.is_alive():
			continue
		w.last_tangent = fwd
		w.distance_along_path = distance_along_path + w.wing_path_offset
		w.position = position + fwd * w.wing_path_offset + side * w.wing_lateral_offset


func _notify_parent_moth_wing(severed: bool, heavy: bool = false) -> void:
	if enemy_type != "megala_moth_wing" or wing_slot < 0 or wing_slot > 3 or boss_parent_ref == null:
		return
	var bp = boss_parent_ref.get_ref()
	if bp == null or not is_instance_valid(bp) or bp._rig == null or not is_instance_valid(bp._rig):
		return
	var wk: String = EnemyRigScript.MOTH_WING_SLOTS[wing_slot]
	if severed:
		bp._rig.sever_part(wk)
	else:
		bp._rig.trigger_part_hit(wk, heavy)


func destroy_all_boss_wings(spawn_fx: bool = true) -> void:
	for w in boss_wings:
		if is_instance_valid(w) and not w.is_dead_or_leaked:
			w.hp = 0.0
			w.is_dead_or_leaked = true
			if spawn_fx and map_ref != null and map_ref.has_method("spawn_death_burst"):
				map_ref.spawn_death_burst(w.position, "megala_moth_wing")
			w.queue_free()
	boss_wings.clear()
	if map_ref != null:
		map_ref._enemies_cache_dirty = true


func mark_slag_nova(nova_dmg: float, source_tower: Node = null) -> void:
	if is_dead_or_leaked or nova_dmg <= 0.0:
		return
	if nova_dmg >= _slag_nova_dmg:
		_slag_nova_dmg = nova_dmg
		_slag_nova_source_ref = weakref(source_tower) if source_tower != null else null


func is_shielded_by_conduit() -> bool:
	if is_dead_or_leaked or enemy_type == "conduit" or map_ref == null:
		return false
	if map_ref.has_method("has_live_conduits") and not map_ref.has_live_conduits():
		_cached_conduit_shielded = false
		return false
	var cur_f: int = Engine.get_process_frames()
	if _conduit_cache_frame >= 0 and (cur_f - _conduit_cache_frame) <= 8:
		return _cached_conduit_shielded
	if map_ref.has_method("get_live_conduits"):
		var max_red: float = 0.0
		for c_unit in map_ref.get_live_conduits():
			if c_unit == self or not is_instance_valid(c_unit) or not c_unit.is_alive():
				continue
			var r: float = c_unit.shield_aura_radius
			if r > 0.0 and position.distance_squared_to(c_unit.position) <= r * r:
				max_red = maxf(max_red, c_unit.shield_aura_reduction)
		_cached_conduit_shielded = max_red > 0.0
		_cached_conduit_reduction = max_red if max_red > 0.0 else 0.35
		_conduit_cache_frame = cur_f
		return _cached_conduit_shielded
	if not map_ref.has_method("get_active_enemies"):
		return false
	for other in map_ref.get_active_enemies():
		if other == self or not is_instance_valid(other) or not other.is_alive():
			continue
		if other.enemy_type == "conduit" and other.shield_aura_radius > 0.0:
			var r2: float = other.shield_aura_radius * other.shield_aura_radius
			if position.distance_squared_to(other.position) <= r2:
				return true
	return false


func get_current_move_speed() -> float:
	if enemy_type == "megala_moth_wing":
		if boss_parent_ref != null:
			var p = boss_parent_ref.get_ref()
			if p != null and is_instance_valid(p) and p.is_alive():
				return float(p.get_current_move_speed())
		return 0.0
	if GameState.is_enemies_frozen or stun_remaining > 0.0:
		return 0.0
	var slow_mult: float = (1.0 - slow_pct) if slow_remaining > 0.0 else 1.0
	var raw_spd: float = base_speed * speed_multiplier_at_spawn
	if enemy_type == "megala_moth":
		raw_spd *= get_boss_wing_speed_mult()
	# Hard absolute Endless speed ceiling so even maxed Nightmare Verdant-9 Blitzers never rush the map in 0.5s!
	if rift_mutation_tier > 0:
		raw_spd = minf(raw_spd, Balance.MAX_ENDLESS_ENEMY_SPEED_PX)
	return raw_spd * slow_mult


func apply_time_hit(raw_slow_pct: float, slow_dur: float, raw_decay_flat: float, ticks: int = 3, source_tower: Node = null) -> void:
	if is_dead_or_leaked:
		return
	reveal_cloak(4.5)
	if raw_decay_flat > 0.0:
		suppress_regen(2.8)
	# Bosses (Juggernaut & Colossus), Mutated aliens, and Rift-Surged sprinters resist slows!
	var is_boss: bool = (enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "megala_moth")
	var slow_resist: float = 1.0
	if is_boss:
		slow_resist *= 0.5
	if armour_tags.has("Mutated"):
		slow_resist *= 0.5
	if rift_slow_resist > 0.0:
		slow_resist *= (1.0 - rift_slow_resist)
	var clamped_raw: float = clampf(raw_slow_pct, 0.0, Balance.MAX_TOWER_SLOW_PCT)
	var eff_slow: float = minf(Balance.MAX_TOWER_SLOW_PCT, clamped_raw * slow_resist)
	if slow_remaining <= 0.0 or eff_slow >= slow_pct:
		slow_pct = eff_slow
	slow_remaining = maxf(slow_remaining, slow_dur)
	if eff_slow > 0.01 and source_tower != null and is_instance_valid(source_tower) and source_tower.has_method("record_slow_applied"):
		source_tower.record_slow_applied(enemy_id)

	# Flat Time Decay DoT refreshes 3s / 3-tick timer on re-hit; NEVER stacks
	if raw_decay_flat > 0.0:
		if decay_ticks_remaining > 0:
			if raw_decay_flat >= decay_base_pct and source_tower != null:
				_decay_source_ref = weakref(source_tower)
			decay_base_pct = maxf(decay_base_pct, raw_decay_flat)
		else:
			decay_base_pct = raw_decay_flat
			if source_tower != null:
				_decay_source_ref = weakref(source_tower)
		decay_ticks_remaining = ticks
		decay_tick_timer = 1.0
	queue_redraw()


## Called continuously while inside a Chrono Slow Status Bubble: refreshes slow smoothly
## WITHOUT resetting decay_tick_timer so 1.0s DoT ticks still fire reliably inside the bubble!
func apply_bubble_aura(raw_slow_pct: float, slow_linger: float, raw_decay_flat: float, ticks: int = 3, source_tower: Node = null) -> void:
	if is_dead_or_leaked:
		return
	reveal_cloak(4.5)
	if raw_decay_flat > 0.0:
		suppress_regen(2.2)
	var is_boss: bool = (enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "megala_moth")
	var slow_resist: float = 1.0
	if is_boss:
		slow_resist *= 0.5
	if armour_tags.has("Mutated"):
		slow_resist *= 0.5
	if rift_slow_resist > 0.0:
		slow_resist *= (1.0 - rift_slow_resist)
	var clamped_raw: float = clampf(raw_slow_pct, 0.0, Balance.MAX_TOWER_SLOW_PCT)
	var eff_slow: float = minf(Balance.MAX_TOWER_SLOW_PCT, clamped_raw * slow_resist)
	if slow_remaining <= 0.0 or eff_slow >= slow_pct:
		slow_pct = eff_slow
	slow_remaining = maxf(slow_remaining, slow_linger)
	if eff_slow > 0.01 and source_tower != null and is_instance_valid(source_tower) and source_tower.has_method("record_slow_applied"):
		source_tower.record_slow_applied(enemy_id)

	if raw_decay_flat > 0.0:
		if decay_ticks_remaining <= 0:
			decay_base_pct = raw_decay_flat
			decay_ticks_remaining = ticks
			decay_tick_timer = 0.35 # Fast first tick on bubble entry so Chrono Slow / slow+slow registers immediate impact!
			if source_tower != null:
				_decay_source_ref = weakref(source_tower)
		else:
			if raw_decay_flat >= decay_base_pct and source_tower != null:
				_decay_source_ref = weakref(source_tower)
			decay_base_pct = maxf(decay_base_pct, raw_decay_flat)
			decay_ticks_remaining = maxi(decay_ticks_remaining, ticks)
	queue_redraw()


func apply_armor_shred(max_stacks: int = 3, duration: float = 3.0) -> void:
	if is_dead_or_leaked:
		return
	armor_shred_stacks = mini(max_stacks, armor_shred_stacks + 1)
	armor_shred_timer = duration
	suppress_regen(duration)
	queue_redraw()


func apply_ability_jam(duration: float) -> void:
	if is_dead_or_leaked or duration <= 0.0:
		return
	ability_jam_timer = maxf(ability_jam_timer, duration)
	regen_suppressed_timer = maxf(regen_suppressed_timer, duration)
	queue_redraw()


func is_ability_jammed() -> bool:
	return ability_jam_timer > 0.0


func step_status_effects(delta: float) -> void:
	if is_dead_or_leaked or delta <= 0.0:
		return
	if revealed_timer > 0.0:
		revealed_timer = maxf(0.0, revealed_timer - delta)
	if regen_suppressed_timer > 0.0:
		regen_suppressed_timer = maxf(0.0, regen_suppressed_timer - delta)
	if ability_jam_timer > 0.0:
		ability_jam_timer = maxf(0.0, ability_jam_timer - delta)
		if ability_jam_timer <= 0.0:
			queue_redraw()
	if not GameState.is_enemies_frozen and stun_remaining > 0.0:
		stun_remaining = maxf(0.0, stun_remaining - delta)
	if not GameState.is_enemies_frozen and slow_remaining > 0.0:
		slow_remaining = maxf(0.0, slow_remaining - delta)
		if slow_remaining <= 0.0:
			slow_pct = 0.0
			queue_redraw()

	if armor_shred_timer > 0.0:
		armor_shred_timer = maxf(0.0, armor_shred_timer - delta)
		if armor_shred_timer <= 0.0:
			armor_shred_stacks = 0
			queue_redraw()
	if damage_mark_timer > 0.0:
		damage_mark_timer = maxf(0.0, damage_mark_timer - delta)
		if damage_mark_timer <= 0.0:
			damage_mark_pct = 0.0
			queue_redraw()
	if splash_mark_timer > 0.0:
		splash_mark_timer = maxf(0.0, splash_mark_timer - delta)
		if splash_mark_timer <= 0.0:
			splash_mark_pct = 0.0
			queue_redraw()

	# Bio-Mender regeneration (heals 6% max HP/sec unless suppressed by Time Decay, Burn, Shred, Jam, or Pause!)
	if regen_pct_per_sec > 0.0 and regen_suppressed_timer <= 0.0 and ability_jam_timer <= 0.0 and decay_ticks_remaining <= 0 and armor_shred_stacks <= 0 and not GameState.is_enemies_frozen and hp < max_hp:
		hp = minf(max_hp, hp + max_hp * regen_pct_per_sec * delta)

	# Rewind-Beetle: tracks 2.0s HP history and rewinds recent damage every 5.5s unless slowed, frozen, stunned, jammed, or Time-Decaying!
	if enemy_type == "rewind_beetle" and not GameState.is_enemies_frozen:
		_rewind_sample_accum += delta
		while _rewind_sample_accum >= 0.25:
			_rewind_sample_accum -= 0.25
			_rewind_hp_history.append(hp)
			if _rewind_hp_history.size() > 8:
				_rewind_hp_history.pop_front()
		_rewind_timer += delta
		var rw_int: float = float(Balance.ENEMIES["rewind_beetle"].get("rewind_interval", 5.5))
		if _rewind_timer >= rw_int:
			_rewind_timer = 0.0
			var suppressed: bool = (slow_pct > 0.05 or stun_remaining > 0.0 or decay_ticks_remaining > 0 or ability_jam_timer > 0.0)
			if not suppressed and not _rewind_hp_history.is_empty():
				var hp_2s_ago: float = float(_rewind_hp_history[0])
				var lost_recent: float = maxf(0.0, hp_2s_ago - hp)
				if lost_recent > 40.0:
					var restore_ratio: float = float(Balance.ENEMIES["rewind_beetle"].get("rewind_restore_ratio", 0.50))
					var heal_amt: float = minf(lost_recent * restore_ratio, max_hp * 0.15)
					hp = minf(max_hp, hp + heal_amt)
					if map_ref != null and map_ref.has_method("spawn_floater"):
						map_ref.spawn_floater(position + Vector2(-24.0, -24.0), "REWIND +%d!" % int(round(heal_amt)), Color(1.0, 0.84, 0.34))
					queue_redraw()

	if decay_ticks_remaining > 0 and decay_base_pct > 0.0:
		decay_tick_timer -= delta
		while decay_ticks_remaining > 0 and decay_tick_timer <= 0.0 and not is_dead_or_leaked:
			decay_ticks_remaining -= 1
			if decay_ticks_remaining > 0:
				decay_tick_timer += 1.0
			else:
				decay_tick_timer = 0.0
			apply_time_decay_tick(decay_base_pct)
		if decay_ticks_remaining <= 0:
			decay_base_pct = 0.0


## Applies flat Time Decay damage per tick multiplied by the Time row of DAMAGE_MATRIX (100% Std, 120% Arm, 150% Refl/Jugg),
## capped at 30% of max HP per tick, with execute rule if remaining HP < 1.0.
func apply_time_decay_tick(raw_flat_dmg: float) -> float:
	if is_dead_or_leaked or raw_flat_dmg <= 0.0:
		return 0.0
	var matrix_mult: float = Balance.get_damage_multiplier("Time", armour_tags)
	var dmg: float = minf(raw_flat_dmg * matrix_mult, maxf(1.0, max_hp) * Balance.TIME_DECAY_MAX_TICK_PCT)
	var dealt: float = minf(hp, dmg)
	hp -= dmg
	var killed: bool = false
	# Scrap-Barge Queen: drops a mini-squad pod every 25% HP lost (75%, 50%, 25% thresholds -> 3 drop pods!)
	if enemy_type == "scrap_barge_queen" and hp > 0.0 and max_hp > 0.0 and map_ref != null and map_ref.has_method("spawn_barge_drop_pod"):
		var hp_pct_now: float = hp / max_hp
		while _drop_pods_triggered < 3 and hp_pct_now <= (0.75 - 0.25 * float(_drop_pods_triggered)):
			_drop_pods_triggered += 1
			map_ref.spawn_barge_drop_pod(self)
	# Rare Freezer-Moth: single-use frost puff when damaged below 50% HP (or on death), pausing 1 nearby tower briefly (blocked while Jammed!)
	if enemy_type == "freezer_moth" and not _frost_pulse_used and ability_jam_timer <= 0.0 and (hp <= max_hp * 0.50):
		_frost_pulse_used = true
		if map_ref != null and map_ref.has_method("trigger_freezer_moth_pulse"):
			map_ref.trigger_freezer_moth_pulse(position, null)
	# Execute rule: if remaining HP < 1.0 after a tick, kill immediately!
	if hp < 1.0:
		hp = 0.0
		is_dead_or_leaked = true
		killed = true
		if _decay_source_ref != null:
			var dsrc = _decay_source_ref.get_ref()
			if dsrc != null and is_instance_valid(dsrc) and dsrc.has_method("get_aura_bounty_bonus"):
				last_killer_bounty_bonus = maxf(last_killer_bounty_bonus, float(dsrc.get_aura_bounty_bonus()))
		_play_kill_sfx(enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "megala_moth")
		if enemy_type == "megala_moth":
			destroy_all_boss_wings(true)
		elif enemy_type == "megala_moth_wing":
			_notify_parent_moth_wing(true, true)
		died.emit(self)
		queue_free()
	else:
		hit_flash_timer = 0.09
		queue_redraw()
	if _decay_source_ref != null:
		var src = _decay_source_ref.get_ref()
		if src != null and is_instance_valid(src) and src.has_method("record_damage"):
			src.record_damage(dealt, killed)
	return dmg


func is_alive() -> bool:
	return not is_dead_or_leaked


func get_path_progress_pct() -> float:
	if path_length <= 0.01:
		return 0.0
	return clampf((distance_along_path / path_length) * 100.0, 0.0, 100.0)


func advance_along_path(delta: float) -> void:
	if is_dead_or_leaked or path_curve == null or GameState.mission.is_over or delta <= 0.0:
		return
	step_status_effects(delta)
	if is_dead_or_leaked or GameState.is_enemies_frozen:
		return
	if enemy_type == "megala_moth_wing":
		# Linked wings track their parent Megala-Moth body directly via sync_boss_wings()
		if boss_parent_ref == null or boss_parent_ref.get_ref() == null or not is_instance_valid(boss_parent_ref.get_ref()) or not boss_parent_ref.get_ref().is_alive():
			is_dead_or_leaked = true
			queue_free()
		return
	var eff_speed: float = get_current_move_speed()
	if eff_speed <= 0.0:
		return
	distance_along_path += eff_speed * delta
	# Stutter-Hopper time-skip cycle: scurry forward -> blink +48px ahead -> glitch -20px back -> repeat (suppressed by Slow/Stun/Jam!)
	if enemy_type == "stutter_hopper" and slow_pct <= 0.05 and stun_remaining <= 0.0 and ability_jam_timer <= 0.0:
		_stutter_timer += delta
		if _stutter_step == 0 and _stutter_timer >= 2.0:
			_stutter_timer = 0.0
			_stutter_step = 1
			var old_pos: Vector2 = position
			distance_along_path = minf(path_length - 12.0, distance_along_path + 48.0)
			_sync_transform_to_path()
			if map_ref != null and map_ref.has_method("spawn_rewind_trail"):
				map_ref.spawn_rewind_trail(old_pos, position)
		elif _stutter_step == 1 and _stutter_timer >= 0.65:
			_stutter_timer = 0.0
			_stutter_step = 0
			var old_pos2: Vector2 = position
			distance_along_path = maxf(0.0, distance_along_path - 20.0)
			_sync_transform_to_path()
			if map_ref != null and map_ref.has_method("spawn_rewind_trail"):
				map_ref.spawn_rewind_trail(old_pos2, position)
	if distance_along_path >= path_length:
		distance_along_path = path_length
		_sync_transform_to_path()
		if enemy_type == "megala_moth":
			destroy_all_boss_wings(false)
		is_dead_or_leaked = true
		leaked.emit(self)
		queue_free()
		return
	_sync_transform_to_path()
	if enemy_type == "megala_moth":
		sync_boss_wings()


func _process(delta: float) -> void:
	if not GameState.is_enemies_frozen:
		anim_time += delta
	if hit_flash_timer > 0.0:
		hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	if _shiny_ping_cd > 0.0:
		_shiny_ping_cd = maxf(0.0, _shiny_ping_cd - delta)
	if _hit_squish_timer > 0.0:
		_hit_squish_timer = maxf(0.0, _hit_squish_timer - delta)
	advance_along_path(GameState.get_sim_delta(delta))
	if is_dead_or_leaked:
		return
	_sync_body_sprite(delta)

	# When GameMap batches all enemy HP bars & status rings on one shared overlay, skip per-node _draw()!
	var has_visual_node: bool = (_body_sprite != null and _body_sprite.visible) or (_rig != null and _rig.visible)
	if has_visual_node and map_ref != null and map_ref.has_method("uses_batched_unit_overlays") and map_ref.uses_batched_unit_overlays():
		return

	# Standalone fallback: only rebuild CanvasItem overlay when HP/status changes or at 10 Hz for special units!
	var sig: int = _compute_draw_sig()
	if sig != _last_draw_sig or not has_visual_node:
		_last_draw_sig = sig
		_fx_redraw_accum = 0.0
		queue_redraw()
	else:
		var needs_fx_pulse: bool = (
			enemy_type == "conduit"
			or enemy_type == "colossus"
			or enemy_type == "juggernaut"
			or enemy_type == "stalker"
			or is_inspected
			or (regen_pct_per_sec > 0.0 and hp < max_hp and regen_suppressed_timer <= 0.0)
			or stun_remaining > 0.0
		)
		if needs_fx_pulse:
			_fx_redraw_accum += delta
			if _fx_redraw_accum >= 0.10:
				_fx_redraw_accum = 0.0
				queue_redraw()


func _sync_transform_to_path() -> void:
	if path_curve == null:
		return
	var clamped_d: float = clampf(distance_along_path, 0.0, path_length)
	position = path_curve.sample_baked(clamped_d, false)
	var ahead_d: float = minf(path_length, clamped_d + 4.0)
	var behind_d: float = maxf(0.0, clamped_d - 4.0)
	var delta_vec: Vector2 = path_curve.sample_baked(ahead_d, false) - path_curve.sample_baked(behind_d, false)
	if delta_vec.length_squared() > 0.001:
		last_tangent = delta_vec.normalized()


func take_damage(amount: float, damage_type: String = "", source_tower: Node = null, is_splash: bool = false) -> float:
	if is_dead_or_leaked:
		return 0.0
	var dmg: float = amount
	var adaptive_mib: bool = false
	var ignore_refl: bool = false
	var armor_pen_pct: float = 0.0
	var boss_bonus_pct: float = 0.0
	var laser_echo_pct: float = 0.0
	var ignores_aura: bool = false
	var exec_pct: float = 0.0
	if source_tower != null and is_instance_valid(source_tower):
		if source_tower.has_method("has_apex_mod") and source_tower.has_apex_mod("strip_shield_aura"):
			ignores_aura = true
		if source_tower.has_method("has_shield_strip") and source_tower.has_shield_strip():
			ignores_aura = true
		if source_tower.has_method("get_apex_execute_pct"):
			exec_pct = maxf(exec_pct, float(source_tower.get_apex_execute_pct()))
		if source_tower.has_method("get_aura_combat_flags"):
			var af: Dictionary = source_tower.get_aura_combat_flags()
			adaptive_mib = bool(af.get("adaptive_mib", false))
			ignore_refl = bool(af.get("ignore_reflective", false))
			armor_pen_pct = float(af.get("armor_pen_pct", 0.0))
			boss_bonus_pct = float(af.get("boss_dmg_bonus", 0.0))
			laser_echo_pct = float(af.get("laser_echo_pct", 0.0))
			if bool(af.get("strip_shield", false)):
				ignores_aura = true
			exec_pct = maxf(exec_pct, float(af.get("execute_hp_pct", 0.0)))

	if damage_type != "":
		var matrix_mult: float = Balance.get_damage_multiplier(damage_type, armour_tags)
		if ignore_refl and damage_type == "Laser" and armour_tags.has("Reflective"):
			var filtered_tags: Array = []
			for tg in armour_tags:
				if tg != "Reflective":
					filtered_tags.append(tg)
			matrix_mult = Balance.get_damage_multiplier("Laser", filtered_tags)
		if adaptive_mib:
			matrix_mult = maxf(1.0, matrix_mult)
		dmg *= matrix_mult
		if damage_type == "Laser" and armour_tags.has("Reflective") and not ignore_refl and not adaptive_mib and _shiny_ping_cd <= 0.0 and map_ref != null and map_ref.has_method("spawn_floater"):
			_shiny_ping_cd = 5.5
			if (enemy_id % 2) == 0:
				map_ref.spawn_floater(position + Vector2(-24.0, -22.0), "PING! (SHINY)", Color(0.62, 0.88, 1.0))

	# Relay Aura combat bonuses (Armor Penetration, Boss Damage, Laser Echo)
	if armor_pen_pct > 0.0 and armour_tags.has("Armored"):
		dmg *= (1.0 + armor_pen_pct)
	if boss_bonus_pct > 0.0 and (enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "carrier" or enemy_type == "megala_moth" or enemy_type == "scrap_barge_queen" or enemy_type == "rewind_beetle"):
		dmg *= (1.0 + boss_bonus_pct)
	if laser_echo_pct > 0.0:
		var echo_mult: float = Balance.get_damage_multiplier("Laser", armour_tags)
		if ignore_refl and armour_tags.has("Reflective"):
			var f_tags: Array = []
			for tg in armour_tags:
				if tg != "Reflective":
					f_tags.append(tg)
			echo_mult = Balance.get_damage_multiplier("Laser", f_tags)
		if adaptive_mib:
			echo_mult = maxf(1.0, echo_mult)
		dmg += amount * laser_echo_pct * echo_mult

	if armor_shred_stacks > 0 and damage_type != "Time":
		dmg *= (1.0 + 0.10 * float(armor_shred_stacks))
	if damage_mark_timer > 0.0 and damage_mark_pct > 0.0:
		dmg *= (1.0 + damage_mark_pct)
	if is_splash and splash_mark_timer > 0.0 and splash_mark_pct > 0.0:
		dmg *= (1.0 + splash_mark_pct)
	# Wave 41+ Alien Rift Surge Damage Resistance (heaviest on Brutes/Juggernauts/Colossi;
	# counterplayable via Armor Shred [-5% DR/stack], Time Freeze [halves DR], & Relay Armor Pen!)
	if rift_dr_pct > 0.0:
		var eff_dr: float = rift_dr_pct
		if armor_shred_stacks > 0:
			eff_dr = maxf(0.0, eff_dr - 0.05 * float(armor_shred_stacks))
		if armor_pen_pct > 0.0:
			eff_dr *= maxf(0.25, 1.0 - armor_pen_pct)
		if GameState.is_enemies_frozen:
			eff_dr *= 0.5
		if eff_dr > 0.001:
			dmg *= (1.0 - clampf(eff_dr, 0.0, 0.65))
	# Aegis Conduit Shield Aura (-35% base, up to -55% in Endless Rift Overdrive unless attacker has shield-strip!)
	if not ignores_aura and is_shielded_by_conduit():
		var sh_red: float = clampf(_cached_conduit_reduction, 0.10, 0.60)
		dmg *= (1.0 - sh_red)
	# Rust-Belcher death rust-cloud DR (+30% damage resistance inside lingering rust cloud; bypassed by shield-strip, softened by Shred!)
	if not ignores_aura and map_ref != null and map_ref.has_method("get_rust_cloud_dr_at"):
		var rust_dr: float = float(map_ref.get_rust_cloud_dr_at(position))
		if rust_dr > 0.001:
			if armor_shred_stacks > 0:
				rust_dr = maxf(0.0, rust_dr - 0.05 * float(armor_shred_stacks))
			dmg *= (1.0 - clampf(rust_dr, 0.0, 0.45))
	# Phase 5C: Megala-Moth intact wing armor boost (+10% Central Body DR per intact wing, up to 40% -> 0% when all wings clipped!)
	if enemy_type == "megala_moth":
		var wing_dr: float = get_boss_wing_dr_pct()
		if wing_dr > 0.001:
			dmg *= (1.0 - wing_dr)
	if GameState.is_enemies_frozen:
		var brittle_bonus: float = GameState.get_freeze_brittle_bonus()
		if brittle_bonus > 0.0:
			dmg *= (1.0 + brittle_bonus)
	_hit_squish_timer = 0.12
	if _rig != null and is_instance_valid(_rig):
		_rig.trigger_hit(dmg >= 120.0)
	elif enemy_type == "megala_moth_wing":
		_notify_parent_moth_wing(false, dmg >= 120.0)
	# Time/Laser/Reveal impacts strip Phase Stalker cloak
	if is_cloaked_type and (damage_type == "Time" or damage_type == "Laser" or damage_type == "Shock" or (source_tower != null and source_tower.has_method("has_apex_mod") and source_tower.has_apex_mod("reveals_cloaked"))):
		reveal_cloak(4.0)
	var dealt: float = minf(hp, dmg)
	hp -= dmg
	var killed: bool = false
	# Scrap-Barge Queen: drops a mini-squad pod every 25% HP lost (75%, 50%, 25% thresholds -> 3 drop pods!)
	if enemy_type == "scrap_barge_queen" and hp > 0.0 and max_hp > 0.0 and map_ref != null and map_ref.has_method("spawn_barge_drop_pod"):
		var hp_pct_now: float = hp / max_hp
		while _drop_pods_triggered < 3 and hp_pct_now <= (0.75 - 0.25 * float(_drop_pods_triggered)):
			_drop_pods_triggered += 1
			map_ref.spawn_barge_drop_pod(self)
	# Rare Freezer-Moth: single-use frost puff when damaged below 50% HP (or on death), pausing 1 nearby tower briefly (blocked while Jammed!)
	if enemy_type == "freezer_moth" and not _frost_pulse_used and ability_jam_timer <= 0.0 and (hp <= max_hp * 0.50):
		_frost_pulse_used = true
		if map_ref != null and map_ref.has_method("trigger_freezer_moth_pulse"):
			map_ref.trigger_freezer_moth_pulse(position, source_tower)
	# Tier-5 Apex or Dreadnought War-Core Execute threshold
	if hp > 0.0 and dealt > 0.0 and exec_pct > 0.0:
		if (hp / maxf(1.0, max_hp)) <= exec_pct:
			dealt += hp
			hp = 0.0
			if map_ref != null and map_ref.has_method("spawn_floater"):
				var exec_labels: Array[String] = ["TIME'S UP!", "DELETED!", "APEX EXECUTE!"]
				map_ref.spawn_floater(position + Vector2(-24.0, -26.0), exec_labels[enemy_id % exec_labels.size()], Color(1.0, 0.32, 0.65))
	if hp <= 0.0:
		hp = 0.0
		is_dead_or_leaked = true
		killed = true
		if source_tower != null and is_instance_valid(source_tower) and source_tower.has_method("get_aura_bounty_bonus"):
			last_killer_bounty_bonus = maxf(last_killer_bounty_bonus, float(source_tower.get_aura_bounty_bonus()))
		_play_kill_sfx(enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "carrier" or enemy_type == "megala_moth" or enemy_type == "megala_moth_wing" or enemy_type == "scrap_barge_queen")
		if enemy_type == "megala_moth":
			destroy_all_boss_wings(true)
		elif enemy_type == "megala_moth_wing":
			_notify_parent_moth_wing(true, true)
		died.emit(self)
		queue_free()
	else:
		hit_flash_timer = 0.09
		var has_vis_node: bool = (_body_sprite != null and _body_sprite.visible) or (_rig != null and _rig.visible)
		if not has_vis_node or map_ref == null or not map_ref.has_method("uses_batched_unit_overlays") or not map_ref.uses_batched_unit_overlays():
			queue_redraw()
	if source_tower != null and is_instance_valid(source_tower) and source_tower.has_method("record_damage"):
		source_tower.record_damage(dealt, killed)
	return dealt


func get_visual_radius() -> float:
	match enemy_type:
		"crawler": return 6.5
		"rusher": return 7.5
		"brute": return 16.5
		"blitzer": return 10.0
		"juggernaut": return 24.5
		"colossus": return 32.0
		"stalker": return 10.5
		"mender": return 12.5
		"carrier": return 20.0
		"conduit": return 15.0
		"stutter_hopper": return 10.0
		"freezer_moth": return 11.5
		"rust_belcher": return 14.5
		"thermos_hauler": return 19.5
		"rewind_beetle": return 22.0
		"scrap_barge_queen": return 26.5
		"megala_moth_wing": return 16.0
		"megala_moth": return 34.0
	return 9.5


func _draw_poly_oriented(local_pts: Array, ang: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for v in local_pts:
		pts.append((v as Vector2).rotated(ang))
	draw_colored_polygon(pts, col)


func _draw() -> void:
	if enemy_type == "megala_moth_wing" and EnemyRigScript.has_rig_for("megala_moth"):
		return
	var has_vis_node: bool = (_body_sprite != null and _body_sprite.visible) or (_rig != null and _rig.visible)
	if has_vis_node and map_ref != null and map_ref.has_method("uses_batched_unit_overlays") and map_ref.uses_batched_unit_overlays():
		return
	var radius: float = 9.5
	var fill_color := Color(0.92, 0.28, 0.24)
	match enemy_type:
		"crawler":
			radius = 6.5
			fill_color = Color(0.90, 0.26, 0.22)
		"rusher":
			radius = 7.5
			fill_color = Color(1.0, 0.62, 0.14)
		"brute":
			radius = 16.5
			fill_color = Color(0.76, 0.16, 0.34)
		"blitzer":
			radius = 10.0
			fill_color = Color(0.20, 0.88, 0.96)
		"juggernaut":
			radius = 24.5
			fill_color = Color(0.56, 0.16, 0.74)
		"colossus":
			radius = 32.0
			fill_color = Color(0.78, 0.12, 0.36)
		"stalker":
			radius = 10.5
			fill_color = Color(0.55, 0.32, 0.98)
		"mender":
			radius = 12.5
			fill_color = Color(0.18, 0.86, 0.48)
		"carrier":
			radius = 20.0
			fill_color = Color(0.84, 0.44, 0.14)
		"conduit":
			radius = 15.0
			fill_color = Color(0.28, 0.88, 0.98)
		"stutter_hopper":
			radius = 10.0
			fill_color = Color(0.22, 0.95, 0.88)
		"rust_belcher":
			radius = 14.5
			fill_color = Color(0.84, 0.40, 0.16)
		"thermos_hauler":
			radius = 19.5
			fill_color = Color(0.32, 0.82, 0.96) if is_time_echo else Color(0.88, 0.50, 0.18)
		"freezer_moth":
			radius = 11.5
			fill_color = Color(0.55, 0.92, 1.0)
		"rewind_beetle":
			radius = 22.0
			fill_color = Color(0.92, 0.72, 0.24)
		"scrap_barge_queen":
			radius = 26.5
			fill_color = Color(0.76, 0.44, 0.22)
		"megala_moth_wing":
			radius = 16.0
			fill_color = Color(0.28, 0.94, 0.98) if wing_slot < 2 else Color(1.0, 0.72, 0.24)
		"megala_moth":
			radius = 34.0
			fill_color = Color(0.86, 0.20, 0.34)

	var ang: float = last_tangent.angle()
	var fwd: Vector2 = last_tangent.normalized()
	var side: Vector2 = Vector2(-fwd.y, fwd.x)

	if GameState.is_enemies_frozen:
		var thaw_stacks: int = GameState.mission.mutations.get("thaw_stacks", 0)
		var frost_strength: float = clampf(0.38 + 0.12 * float(thaw_stacks), 0.38, 0.85)
		fill_color = fill_color.lerp(Color(0.48, 0.88, 1.0), frost_strength)
	if hit_flash_timer > 0.0:
		fill_color = fill_color.lerp(Color.WHITE, 0.65)

	var using_sprite_node: bool = (_body_sprite != null and _body_sprite.visible) or (_rig != null and _rig.visible)
	# Ground drop shadow (only for procedural fallback; Sprite2D child sits behind _draw!)
	if not using_sprite_node:
		draw_circle(Vector2(1.5, 2.5), radius * 0.95, Color(0.0, 0.0, 0.0, 0.38))

	# Armoured mutation visual cue: golden segmented shell aura
	var armoured_stacks: int = GameState.mission.mutations.get("armoured_stacks", 0)
	if armoured_stacks > 0:
		var shell_width: float = 2.0 + minf(3.5, float(armoured_stacks) * 1.1)
		draw_arc(Vector2.ZERO, radius + shell_width * 0.55 + 1.0, 0.0, TAU, 16, Color(0.98, 0.84, 0.32, 0.92), shell_width)

	# Swift mutation visual cue: glowing slipstream chevrons trailing behind
	if swift_stacks_at_spawn > 0:
		var back_dir: Vector2 = -fwd
		for i in range(min(3, swift_stacks_at_spawn)):
			var offset_perp: float = (float(i) - 1.0) * 5.0
			var start_p: Vector2 = side * offset_perp + back_dir * (radius + 2.5)
			var end_p: Vector2 = start_p + back_dir * (8.5 + float(swift_stacks_at_spawn) * 2.2)
			draw_line(start_p, end_p, Color(0.38, 0.98, 0.78, 0.88), 2.0)

	# Distinct custom sprite / Method-3 rig rendering (child nodes draw sprite itself; _draw adds overlays only if needed!)
	var has_rig_visual: bool = (_rig != null and _rig.visible)
	var sprite_tex: Texture2D = _body_sprite.texture if (_body_sprite != null and _body_sprite.visible) else (null if has_rig_visual else SpriteLibrary.get_enemy_texture(enemy_type))
	if sprite_tex != null or has_rig_visual:
		if enemy_type == "conduit":
			# Dish-Drummer pulsing radar-dish sonar sweep (3 segmented arcs + rotating dual scan beams — no flat yellow circle!)
			var dome_r: float = shield_aura_radius if shield_aura_radius > 0.0 else 95.0
			var sweep_a: float = anim_time * 1.85
			for s_i in range(3):
				var a0: float = sweep_a + float(s_i) * (TAU / 3.0)
				draw_arc(Vector2.ZERO, dome_r, a0, a0 + TAU * 0.16, 12, Color(0.98, 0.84, 0.34, 0.46), 1.8)
				draw_arc(Vector2.ZERO, dome_r - 5.0, a0 + 0.25, a0 + TAU * 0.14 + 0.25, 10, Color(0.38, 0.96, 1.0, 0.36), 1.2)
			# Expanding radar ping arc + subtle dual scan sector lines
			var ping_t: float = fmod(anim_time * 0.85, 1.0)
			draw_arc(Vector2.ZERO, lerpf(16.0, dome_r, ping_t), sweep_a - 0.5, sweep_a + 0.5, 10, Color(0.38, 0.96, 1.0, (1.0 - ping_t) * 0.52), 1.6)
			draw_line(Vector2.ZERO, Vector2(cos(sweep_a), sin(sweep_a)) * dome_r, Color(0.98, 0.88, 0.42, 0.24), 1.3)
		elif regen_pct_per_sec > 0.0:
			var regen_active: bool = (regen_suppressed_timer <= 0.0 and decay_ticks_remaining <= 0 and armor_shred_stacks <= 0 and not GameState.is_enemies_frozen)
			if regen_active and hp < max_hp:
				# Rising glowing green spore cross-motes instead of a plain ring!
				var base_r: float = maxf(10.0, radius * 0.72)
				for sp_i in range(4):
					var sp_p: float = fmod(anim_time * 1.15 + float(sp_i) * 0.25, 1.0)
					var sa: float = float(sp_i) * (TAU * 0.25) + anim_time * 0.9
					var mp := Vector2(cos(sa) * (base_r + sp_p * 10.0), sin(sa) * (base_r * 0.7) - sp_p * 12.0)
					var ma: float = sin(sp_p * PI) * 0.92
					var mc := Color(0.34, 1.0, 0.56, ma)
					draw_line(mp + Vector2(-3.2, 0.0), mp + Vector2(3.2, 0.0), mc, 1.5)
					draw_line(mp + Vector2(0.0, -3.2), mp + Vector2(0.0, 3.2), mc, 1.5)

		if not using_sprite_node and sprite_tex != null:
			var target_max: float = _body_target_max
			var sw: float = maxf(1.0, float(sprite_tex.get_width()))
			var sh: float = maxf(1.0, float(sprite_tex.get_height()))
			var sc: float = target_max / maxf(sw, sh)
			SpriteLibrary.draw_sprite_oriented(self, sprite_tex, Vector2.ZERO, ang, Vector2(sw * sc, sh * sc), Vector2(0.5, 0.5), Color.WHITE)

		if enemy_type == "stalker":
			if is_effectively_cloaked():
				draw_arc(Vector2.ZERO, 13.5, anim_time * 5.0, anim_time * 5.0 + PI * 1.1, 12, Color(0.68, 0.45, 1.0, 0.55), 1.4)
			else:
				draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 14, Color(0.35, 0.98, 1.0, 0.92), 1.8)
				draw_line(Vector2(-16, 0), Vector2(-11, 0), Color(0.35, 0.98, 1.0), 1.6)
				draw_line(Vector2(11, 0), Vector2(16, 0), Color(0.35, 0.98, 1.0), 1.6)
	else:
		# Procedural fallback morphology if custom sprite is missing
		match enemy_type:
			"crawler":
				# 6 animated insectoid chitin legs + segmented carapace + pincer mandibles
				for l_i in range(3):
					var swing: float = sin(anim_time * 14.0 + float(l_i) * 2.1) * 2.6
					var lx: float = (float(l_i) - 1.0) * 4.5
					var root_l: Vector2 = fwd * lx + side * 5.0
					var tip_l: Vector2 = fwd * (lx + swing) + side * (radius + 3.8)
					var root_r: Vector2 = fwd * lx - side * 5.0
					var tip_r: Vector2 = fwd * (lx - swing) - side * (radius + 3.8)
					draw_line(root_l, tip_l, Color(0.45, 0.12, 0.12), 1.8)
					draw_line(root_r, tip_r, Color(0.45, 0.12, 0.12), 1.8)
				draw_circle(-fwd * 3.0, radius * 0.78, fill_color.darkened(0.22))
				draw_circle(fwd * 1.5, radius * 0.82, fill_color)
				draw_line(fwd * 7.0 + side * 3.2, fwd * 12.0 + side * 1.2, Color(0.98, 0.85, 0.55), 1.8)
				draw_line(fwd * 7.0 - side * 3.2, fwd * 12.0 - side * 1.2, Color(0.98, 0.85, 0.55), 1.8)
				draw_circle(fwd * 5.5 + side * 2.8, 1.6, Color(0.75, 1.0, 0.35))
				draw_circle(fwd * 5.5 - side * 2.8, 1.6, Color(0.75, 1.0, 0.35))

			"rusher":
				# Swept-wing raptor swarmer with forward scythes & bio-thruster exhaust
				var exhaust_len: float = 5.0 + 2.5 * sin(anim_time * 22.0)
				draw_line(-fwd * 7.0, -fwd * (7.0 + exhaust_len), Color(0.45, 0.96, 1.0, 0.85), 3.2)
				var wing_pts := [Vector2(11.0, 0.0), Vector2(-6.0, -9.5), Vector2(-3.0, 0.0), Vector2(-6.0, 9.5)]
				_draw_poly_oriented(wing_pts, ang, fill_color)
				var core_pts := [Vector2(8.0, 0.0), Vector2(-4.0, -4.5), Vector2(-4.0, 4.5)]
				_draw_poly_oriented(core_pts, ang, fill_color.lightened(0.32))
				draw_line(fwd * 5.0 + side * 4.5, fwd * 12.5 + side * 2.0, Color(1.0, 0.95, 0.68), 1.8)
				draw_line(fwd * 5.0 - side * 4.5, fwd * 12.5 - side * 2.0, Color(1.0, 0.95, 0.68), 1.8)

			"brute":
				# Hulking armored goliath with heavy steel dorsal plates & battering-ram horns
				var body_pts := [
					Vector2(13.0, -6.0), Vector2(13.0, 6.0), Vector2(3.0, 14.5),
					Vector2(-11.0, 12.0), Vector2(-14.5, 0.0), Vector2(-11.0, -12.0), Vector2(3.0, -14.5)
				]
				_draw_poly_oriented(body_pts, ang, fill_color.darkened(0.18))
				var plate_pts := [
					Vector2(9.0, -4.5), Vector2(9.0, 4.5), Vector2(1.0, 10.5),
					Vector2(-9.0, 8.5), Vector2(-9.0, -8.5), Vector2(1.0, -10.5)
				]
				_draw_poly_oriented(plate_pts, ang, Color(0.55, 0.60, 0.68) if hit_flash_timer <= 0.0 else Color.WHITE)
				draw_circle(Vector2.ZERO, 6.5, fill_color)
				# Ram horns
				draw_line(fwd * 9.0 + side * 6.5, fwd * 17.5 + side * 3.5, Color(0.88, 0.90, 0.95), 3.0)
				draw_line(fwd * 9.0 - side * 6.5, fwd * 17.5 - side * 3.5, Color(0.88, 0.90, 0.95), 3.0)
				draw_line(fwd * 8.5 - side * 4.0, fwd * 8.5 + side * 4.0, Color(1.0, 0.25, 0.25), 2.4)

			"blitzer":
				# Prismatic diamond interceptor with rotating reflective energy hex-shield
				var diamond := [Vector2(12.5, 0.0), Vector2(0.0, -9.5), Vector2(-11.0, 0.0), Vector2(0.0, 9.5)]
				_draw_poly_oriented(diamond, ang, fill_color.darkened(0.15))
				var inner_d := [Vector2(8.5, 0.0), Vector2(0.0, -5.5), Vector2(-6.5, 0.0), Vector2(0.0, 5.5)]
				_draw_poly_oriented(inner_d, ang, Color(0.82, 0.98, 1.0))
				for s_i in range(6):
					var sa1: float = anim_time * 3.5 + float(s_i) * TAU / 6.0
					var sa2: float = sa1 + TAU / 6.0
					draw_line(Vector2(cos(sa1), sin(sa1)) * 12.2, Vector2(cos(sa2), sin(sa2)) * 12.2, Color(0.65, 0.98, 1.0, 0.85), 1.6)

			"juggernaut":
				# Boss Dreadnought Leviathan (Armored + Reflective)
				var hull := [
					Vector2(17.0, -7.5), Vector2(17.0, 7.5), Vector2(5.0, 18.0),
					Vector2(-13.0, 16.0), Vector2(-18.5, 0.0), Vector2(-13.0, -16.0), Vector2(5.0, -18.0)
				]
				_draw_poly_oriented(hull, ang, fill_color.darkened(0.25))
				var armor_chevron := [
					Vector2(13.0, -5.5), Vector2(13.0, 5.5), Vector2(3.0, 13.5),
					Vector2(-10.0, 11.5), Vector2(-10.0, -11.5), Vector2(3.0, -13.5)
				]
				_draw_poly_oriented(armor_chevron, ang, Color(0.72, 0.78, 0.88))
				draw_circle(Vector2.ZERO, 9.5, fill_color)
				# Pulsing dark-matter reactor core
				var core_r: float = 4.8 + 1.2 * sin(anim_time * 6.0)
				draw_circle(Vector2.ZERO, core_r, Color(0.95, 0.52, 1.0))
				draw_circle(Vector2.ZERO, 2.5, Color.WHITE)
				# 4 heavy siege tusks
				draw_line(fwd * 12.0 + side * 8.5, fwd * 22.5 + side * 5.0, Color(0.95, 0.88, 0.45), 3.4)
				draw_line(fwd * 12.0 - side * 8.5, fwd * 22.5 - side * 5.0, Color(0.95, 0.88, 0.45), 3.4)
				draw_line(fwd * 14.0 + side * 4.0, fwd * 20.0 + side * 2.0, Color(0.88, 0.94, 1.0), 2.4)
				draw_line(fwd * 14.0 - side * 4.0, fwd * 20.0 - side * 2.0, Color(0.88, 0.94, 1.0), 2.4)
				# Rotating outer Reflective prismatic shield
				for s_i in range(6):
					var sa1: float = -anim_time * 2.2 + float(s_i) * TAU / 6.0
					var sa2: float = sa1 + TAU / 6.0
					draw_line(Vector2(cos(sa1), sin(sa1)) * 20.2, Vector2(cos(sa2), sin(sa2)) * 20.2, Color(0.55, 0.96, 1.0, 0.82), 2.0)

			"colossus":
				# Wave 16+ Tier-2 Siege Boss Titan (Armored + Reflective)
				var c_hull := [
					Vector2(21.0, -9.0), Vector2(21.0, 9.0), Vector2(7.0, 21.5),
					Vector2(-15.0, 19.0), Vector2(-22.0, 0.0), Vector2(-15.0, -19.0), Vector2(7.0, -21.5)
				]
				_draw_poly_oriented(c_hull, ang, fill_color.darkened(0.28))
				var c_plate := [
					Vector2(16.0, -6.5), Vector2(16.0, 6.5), Vector2(4.0, 16.0),
					Vector2(-12.0, 14.0), Vector2(-12.0, -14.0), Vector2(4.0, -16.0)
				]
				_draw_poly_oriented(c_plate, ang, Color(0.88, 0.76, 0.42))
				draw_circle(Vector2.ZERO, 11.5, fill_color)
				var c_core: float = 5.5 + 1.6 * sin(anim_time * 7.5)
				draw_circle(Vector2.ZERO, c_core, Color(1.0, 0.82, 0.30))
				draw_circle(Vector2.ZERO, 2.8, Color.WHITE)
				# 6 heavy siege horns
				for h_side in [-1.0, 1.0]:
					draw_line(fwd * 14.0 + side * (11.0 * h_side), fwd * 27.0 + side * (7.0 * h_side), Color(1.0, 0.86, 0.38), 3.8)
					draw_line(fwd * 16.0 + side * (5.0 * h_side), fwd * 24.0 + side * (2.5 * h_side), Color(0.95, 0.96, 1.0), 2.6)
				# Dual counter-rotating prismatic shields
				for s_i in range(8):
					var sa1: float = anim_time * 2.0 + float(s_i) * TAU / 8.0
					var sa2: float = sa1 + TAU / 8.0
					draw_line(Vector2(cos(sa1), sin(sa1)) * 24.5, Vector2(cos(sa2), sin(sa2)) * 24.5, Color(0.48, 0.96, 1.0, 0.85), 2.2)
					var sb1: float = -anim_time * 1.6 + float(s_i) * TAU / 8.0
					var sb2: float = sb1 + TAU / 12.0
					draw_line(Vector2(cos(sb1), sin(sb1)) * 21.5, Vector2(cos(sb2), sin(sb2)) * 21.5, Color(1.0, 0.78, 0.30, 0.75), 1.8)

			"stalker":
				# Cloaked Stealth Phase-Mantis: translucent violet shimmer when cloaked, crisp lock reticle when revealed!
				var cloak_a: float = 0.34 + 0.14 * sin(anim_time * 9.0) if is_effectively_cloaked() else 0.96
				var s_col := Color(fill_color.r, fill_color.g, fill_color.b, cloak_a)
				var blade_pts := [Vector2(13.5, 0.0), Vector2(-3.0, -9.5), Vector2(-9.5, -4.5), Vector2(-5.5, 0.0), Vector2(-9.5, 4.5), Vector2(-3.0, 9.5)]
				_draw_poly_oriented(blade_pts, ang, s_col)
				var visor_pts := [Vector2(9.0, 0.0), Vector2(1.0, -4.0), Vector2(1.0, 4.0)]
				_draw_poly_oriented(visor_pts, ang, Color(0.72, 0.96, 1.0, cloak_a))
				if is_effectively_cloaked():
					draw_arc(Vector2.ZERO, 12.5, anim_time * 5.0, anim_time * 5.0 + PI * 1.1, 16, Color(0.68, 0.45, 1.0, 0.55), 1.4)
				else:
					# Revealed radar scan lock!
					draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 20, Color(0.35, 0.98, 1.0, 0.92), 1.8)
					draw_line(Vector2(-15, 0), Vector2(-10, 0), Color(0.35, 0.98, 1.0), 1.6)
					draw_line(Vector2(10, 0), Vector2(15, 0), Color(0.35, 0.98, 1.0), 1.6)

			"mender":
				# Organic Bio-Regenerator: glowing emerald bio-core + healing pulse rings
				var regen_active: bool = (regen_suppressed_timer <= 0.0 and decay_ticks_remaining <= 0 and armor_shred_stacks <= 0)
				if regen_active and hp < max_hp:
					var hp_wave: float = fmod(anim_time * 1.8, 1.0)
					draw_arc(Vector2.ZERO, lerpf(9.0, 21.0, hp_wave), 0.0, TAU, 22, Color(0.30, 1.0, 0.55, (1.0 - hp_wave) * 0.85), 2.0)
				var m_body := [Vector2(12.0, -4.0), Vector2(12.0, 4.0), Vector2(2.0, 11.5), Vector2(-10.5, 8.5), Vector2(-12.5, 0.0), Vector2(-10.5, -8.5), Vector2(2.0, -11.5)]
				_draw_poly_oriented(m_body, ang, fill_color.darkened(0.22))
				draw_circle(Vector2.ZERO, 7.5, fill_color if regen_active else fill_color.lerp(Color(0.65, 0.55, 0.35), 0.55))
				# Bio-plus emblem on carapace
				draw_line(Vector2(-4.5, 0.0), Vector2(4.5, 0.0), Color(0.85, 1.0, 0.88), 2.4)
				draw_line(Vector2(0.0, -4.5), Vector2(0.0, 4.5), Color(0.85, 1.0, 0.88), 2.4)

			"carrier":
				# Armored Brood Carrier: bulky bronze-amber hive hull cradling 6 glowing spawn sacs
				var hull_c := [Vector2(16.0, -6.5), Vector2(16.0, 6.5), Vector2(6.0, 16.0), Vector2(-12.0, 14.5), Vector2(-17.0, 0.0), Vector2(-12.0, -14.5), Vector2(6.0, -16.0)]
				_draw_poly_oriented(hull_c, ang, fill_color.darkened(0.28))
				var rib_c := [Vector2(11.5, -4.5), Vector2(11.5, 4.5), Vector2(2.0, 11.5), Vector2(-9.5, 10.0), Vector2(-9.5, -10.0), Vector2(2.0, -11.5)]
				_draw_poly_oriented(rib_c, ang, Color(0.52, 0.48, 0.44))
				for pod_i in range(6):
					var pa: float = float(pod_i) * TAU / 6.0 + ang
					var p_off: Vector2 = Vector2(cos(pa), sin(pa)) * 6.8
					var p_r: float = 2.6 + 0.6 * sin(anim_time * 7.0 + float(pod_i))
					draw_circle(p_off, p_r, Color(1.0, 0.72, 0.22) if pod_i % 2 == 0 else Color(0.28, 0.94, 1.0))
				draw_circle(Vector2.ZERO, 4.0, Color(1.0, 0.92, 0.65))

			"conduit":
				# Aegis Conduit: projects visible 95px golden-cyan protective shield dome to nearby allies!
				var dome_r: float = shield_aura_radius if shield_aura_radius > 0.0 else 95.0
				draw_circle(Vector2.ZERO, dome_r, Color(0.32, 0.88, 1.0, 0.07))
				draw_arc(Vector2.ZERO, dome_r, 0.0, TAU, 40, Color(0.98, 0.84, 0.34, 0.42), 1.8)
				draw_arc(Vector2.ZERO, dome_r - 3.5, anim_time * 1.4, anim_time * 1.4 + PI * 1.2, 32, Color(0.38, 0.96, 1.0, 0.52), 1.5)
				var hex_pts := PackedVector2Array()
				for hi in range(6):
					var ha: float = anim_time * 1.2 + float(hi) * TAU / 6.0
					hex_pts.append(Vector2(cos(ha), sin(ha)) * 13.5)
				draw_colored_polygon(hex_pts, Color(0.14, 0.32, 0.46))
				for hi in range(6):
					draw_line(hex_pts[hi], hex_pts[(hi + 1) % 6], Color(1.0, 0.88, 0.42), 2.0)
				draw_circle(Vector2.ZERO, 6.2 + 1.0 * sin(anim_time * 6.5), Color(0.45, 0.98, 1.0))
				draw_circle(Vector2.ZERO, 2.8, Color.WHITE)

			"stutter_hopper":
				# Glitchy locust-termite with jittering cyan ghost silhouette & hopped antennae
				var jx: float = sin(anim_time * 28.0) * 1.8
				var ghost := [Vector2(7.0, 0.0), Vector2(-4.0, -7.5), Vector2(-12.0, 0.0), Vector2(-4.0, 7.5)]
				_draw_poly_oriented(ghost, ang, Color(0.25, 0.95, 1.0, 0.32))
				var body_sh := [Vector2(12.5 + jx, 0.0), Vector2(2.0, -7.0), Vector2(-9.5, -5.0), Vector2(-11.0, 0.0), Vector2(-9.5, 5.0), Vector2(2.0, 7.0)]
				_draw_poly_oriented(body_sh, ang, Color(0.46, 0.34, 0.24))
				draw_circle(fwd * 2.0, 4.2, fill_color)
				draw_line(fwd * 7.0 + side * 3.5, fwd * 14.5 + side * 6.0, Color(1.0, 0.84, 0.30), 1.6)
				draw_line(fwd * 7.0 - side * 3.5, fwd * 14.5 - side * 6.0, Color(1.0, 0.84, 0.30), 1.6)

			"rust_belcher":
				# Bulbous oxide-bloated termite with pressurized rust-orange dorsal blister
				var rb_hull := [Vector2(12.5, -4.5), Vector2(12.5, 4.5), Vector2(2.0, 12.5), Vector2(-12.0, 10.0), Vector2(-14.0, 0.0), Vector2(-12.0, -10.0), Vector2(2.0, -12.5)]
				_draw_poly_oriented(rb_hull, ang, Color(0.38, 0.22, 0.14))
				var blister_r: float = 8.2 + 1.2 * sin(anim_time * 7.5)
				draw_circle(-fwd * 2.5, blister_r, fill_color)
				draw_circle(-fwd * 2.5, blister_r * 0.55, Color(1.0, 0.64, 0.26))
				draw_line(fwd * 9.0 + side * 4.5, fwd * 15.0 + side * 2.0, Color(0.75, 0.72, 0.68), 2.2)
				draw_line(fwd * 9.0 - side * 4.5, fwd * 15.0 - side * 2.0, Color(0.75, 0.72, 0.68), 2.2)

			"thermos_hauler":
				# Carrier #2 lugging Earl's dented blue-and-steel Stasis Thermos (or ghostly Time Echo!)
				var ea: float = 0.56 if is_time_echo else 1.0
				var th_hull := [Vector2(16.0, -6.5), Vector2(16.0, 6.5), Vector2(4.0, 15.5), Vector2(-13.5, 13.5), Vector2(-16.5, 0.0), Vector2(-13.5, -13.5), Vector2(4.0, -15.5)]
				_draw_poly_oriented(th_hull, ang, Color(fill_color.r, fill_color.g, fill_color.b, ea).darkened(0.28))
				var thermos := [Vector2(9.0, -6.0), Vector2(9.0, 6.0), Vector2(-10.0, 6.0), Vector2(-10.0, -6.0)]
				_draw_poly_oriented(thermos, ang, Color(0.24, 0.66, 0.88, ea))
				var cap := [Vector2(11.5, -5.0), Vector2(11.5, 5.0), Vector2(8.0, 5.0), Vector2(8.0, -5.0)]
				_draw_poly_oriented(cap, ang, Color(0.88, 0.90, 0.95, ea))
				draw_circle(Vector2.ZERO, 4.5 + 0.8 * sin(anim_time * 8.0), Color(0.42, 0.98, 1.0, ea))

			"freezer_moth":
				# Rare frosty pest with jagged ice wings & cryo-valve thorax
				var flap: float = 1.0 + 0.16 * sin(anim_time * 18.0)
				var wing_l := [Vector2(5.0, -2.0), Vector2(-2.0, -14.5 * flap), Vector2(-10.5, -9.0 * flap), Vector2(-6.0, -2.0)]
				var wing_r := [Vector2(5.0, 2.0), Vector2(-2.0, 14.5 * flap), Vector2(-10.5, 9.0 * flap), Vector2(-6.0, 2.0)]
				_draw_poly_oriented(wing_l, ang, Color(0.55, 0.92, 1.0, 0.86))
				_draw_poly_oriented(wing_r, ang, Color(0.55, 0.92, 1.0, 0.86))
				draw_circle(Vector2.ZERO, 5.2, Color(0.86, 0.98, 1.0))
				if not _frost_pulse_used:
					draw_arc(Vector2.ZERO, 13.5, 0.0, TAU, 16, Color(0.60, 0.96, 1.0, 0.65), 1.5)

			"rewind_beetle":
				# Heavy armored beetle carrying a backwards breakroom wall clock on its back!
				var rw_hull := [Vector2(17.5, -8.0), Vector2(17.5, 8.0), Vector2(5.0, 18.5), Vector2(-13.5, 16.0), Vector2(-18.5, 0.0), Vector2(-13.5, -16.0), Vector2(5.0, -18.5)]
				_draw_poly_oriented(rw_hull, ang, Color(0.32, 0.26, 0.20))
				draw_circle(Vector2.ZERO, 12.2, Color(0.94, 0.92, 0.82))
				draw_arc(Vector2.ZERO, 12.2, 0.0, TAU, 24, Color(0.96, 0.74, 0.24), 2.4)
				var h1: float = -anim_time * 4.2
				var h2: float = -anim_time * 1.1
				draw_line(Vector2.ZERO, Vector2(cos(h1), sin(h1)) * 9.5, Color(0.14, 0.16, 0.22), 2.2)
				draw_line(Vector2.ZERO, Vector2(cos(h2), sin(h2)) * 6.5, Color(0.85, 0.24, 0.18), 2.6)
				draw_circle(Vector2.ZERO, 2.2, Color(0.96, 0.74, 0.24))

			"scrap_barge_queen":
				# Colossal rusty dumpster-barge queen carrying 3 detachable drop-pod crates
				var sb_hull := [Vector2(22.0, -10.5), Vector2(22.0, 10.5), Vector2(8.0, 21.0), Vector2(-17.0, 19.5), Vector2(-23.0, 0.0), Vector2(-17.0, -19.5), Vector2(8.0, -21.0)]
				_draw_poly_oriented(sb_hull, ang, Color(0.42, 0.25, 0.15))
				var deck := [Vector2(15.0, -7.5), Vector2(15.0, 7.5), Vector2(-14.0, 13.5), Vector2(-14.0, -13.5)]
				_draw_poly_oriented(deck, ang, Color(0.56, 0.50, 0.44))
				var pods_left: int = maxi(0, 3 - _drop_pods_triggered)
				for pi in range(pods_left):
					var py: float = (float(pi) - 1.0) * 8.5
					var pod_c: Vector2 = fwd * (-4.0) + side * py
					draw_circle(pod_c, 4.4, Color(1.0, 0.72, 0.24))
					draw_arc(pod_c, 4.4, 0.0, TAU, 10, Color(0.18, 0.14, 0.10), 1.4)
				draw_line(fwd * 15.0 + side * 8.0, fwd * 26.0 + side * 4.0, Color(0.88, 0.84, 0.74), 3.4)
				draw_line(fwd * 15.0 - side * 8.0, fwd * 26.0 - side * 4.0, Color(0.88, 0.84, 0.74), 3.4)

			"megala_moth_wing":
				# Sweeping iridescent industrial moth wing anchored visually to the Megala-Moth central thorax!
				var is_front: bool = (wing_slot < 2)
				var is_left: bool = (wing_slot == 0 or wing_slot == 2)
				var sgn: float = -1.0 if is_left else 1.0
				var flap_w: float = 1.0 + 0.14 * sin(anim_time * (9.5 if is_front else 8.2) + float(wing_slot) * 0.4)
				var anchor_local := Vector2(-wing_path_offset * 0.72, -wing_lateral_offset * 0.72)
				var tip_a := Vector2(18.0 if is_front else 10.0, sgn * 16.0 * flap_w)
				var tip_b := Vector2(-14.0 if is_front else -18.0, sgn * 13.0 * flap_w)
				var tip_c := Vector2(-18.0 if is_front else -20.0, sgn * 2.0)
				_draw_poly_oriented([anchor_local, tip_a, tip_b, tip_c], ang, Color(fill_color.r, fill_color.g, fill_color.b, 0.36))
				var inner_pts := [anchor_local * 0.65, tip_a * 0.78, tip_b * 0.78, Vector2(0.0, 0.0)]
				_draw_poly_oriented(inner_pts, ang, Color(fill_color.r, fill_color.g, fill_color.b, 0.72))
				# Riveted wing strut & glowing chronal eyespot
				draw_line(anchor_local.rotated(ang), tip_a.rotated(ang), Color(0.88, 0.94, 0.98, 0.92), 2.4)
				draw_circle(Vector2.ZERO, 5.5, Color(1.0, 0.92, 0.42, 0.92))
				draw_circle(Vector2.ZERO, 2.6, Color.WHITE)

			"megala_moth":
				# Wave 40 Campaign Final Boss — Armored Industrial Megala-Moth Thorax + Wing Shield Pips!
				var intact_w: int = get_intact_wing_count()
				var m_hull := [
					Vector2(30.0, -9.0), Vector2(30.0, 9.0), Vector2(12.0, 20.0),
					Vector2(-18.0, 17.0), Vector2(-34.0, 0.0), Vector2(-18.0, -17.0), Vector2(12.0, -20.0)
				]
				_draw_poly_oriented(m_hull, ang, Color(0.26, 0.16, 0.22))
				var m_plate := [
					Vector2(22.0, -6.5), Vector2(22.0, 6.5), Vector2(7.0, 14.5),
					Vector2(-16.0, 12.5), Vector2(-24.0, 0.0), Vector2(-16.0, -12.5), Vector2(7.0, -14.5)
				]
				_draw_poly_oriented(m_plate, ang, Color(0.76, 0.64, 0.36))
				draw_circle(fwd * 4.0, 11.5, fill_color)
				draw_circle(fwd * 4.0, 5.8 + 1.4 * sin(anim_time * 8.0), Color(0.45, 0.98, 1.0))
				draw_circle(fwd * 4.0, 2.8, Color.WHITE)
				# Heavy curved mandibles & glowing antennae
				for h_s in [-1.0, 1.0]:
					draw_line(fwd * 24.0 + side * (8.0 * h_s), fwd * 36.0 + side * (4.0 * h_s), Color(0.98, 0.86, 0.42), 3.8)
					draw_line(fwd * 26.0 + side * (4.0 * h_s), fwd * 39.0 + side * (14.0 * h_s), Color(0.42, 0.96, 1.0), 2.0)
				# Wing-boosted armor shield ring (4 glowing arcs -> fades as each wing is destroyed!)
				for wi in range(intact_w):
					var wa: float = anim_time * 2.2 + float(wi) * (TAU / 4.0)
					draw_arc(Vector2.ZERO, 33.0, wa, wa + 1.15, 14, Color(0.45, 0.98, 1.0, 0.88), 3.0)

	# Visual indicators for Conduit protection & Concussive Stun
	if is_shielded_by_conduit():
		draw_arc(Vector2.ZERO, radius + 3.2, 0.0, TAU, 14, Color(1.0, 0.88, 0.38, 0.78), 1.6)
	if stun_remaining > 0.0:
		for st_i in range(3):
			var sta: float = anim_time * 8.0 + float(st_i) * TAU / 3.0
			draw_circle(Vector2(cos(sta), sin(sta)) * (radius + 5.5), 2.2, Color(1.0, 0.94, 0.32))

	if is_inspected:
		var ip: float = 0.65 + 0.35 * sin(anim_time * 8.0)
		draw_arc(Vector2.ZERO, radius + 7.5, 0.0, TAU, 18, Color(0.45, 0.96, 1.0, ip), 2.2)

	# Armor Shred heat glow ring when debuffed
	if armor_shred_stacks > 0:
		draw_arc(Vector2.ZERO, radius + 2.5, 0.0, TAU, 14, Color(1.0, 0.45, 0.22, 0.75), 1.8)

	# Relay Target-Lock / Flare Mark holographic crosshair ring
	if damage_mark_timer > 0.0 or splash_mark_timer > 0.0:
		var m_col := Color(1.0, 0.34, 0.86, 0.92) if damage_mark_timer > 0.0 else Color(1.0, 0.72, 0.24, 0.90)
		var mr: float = radius + 6.0
		draw_arc(Vector2.ZERO, mr, anim_time * 2.5, anim_time * 2.5 + PI * 0.75, 12, m_col, 2.0)
		draw_arc(Vector2.ZERO, mr, anim_time * 2.5 + PI, anim_time * 2.5 + PI * 1.75, 12, m_col, 2.0)
		draw_line(Vector2(-mr - 4.0, 0.0), Vector2(-mr + 2.0, 0.0), m_col, 1.8)
		draw_line(Vector2(mr - 2.0, 0.0), Vector2(mr + 4.0, 0.0), m_col, 1.8)
		draw_line(Vector2(0.0, -mr - 4.0), Vector2(0.0, -mr + 2.0), m_col, 1.8)
		draw_line(Vector2(0.0, mr - 2.0), Vector2(0.0, mr + 4.0), m_col, 1.8)

	# Frost crystal overlay when frozen by Pause
	if GameState.is_enemies_frozen:
		for f_i in range(3):
			var fa: float = float(f_i) * PI / 3.0
			var fv := Vector2(cos(fa), sin(fa)) * (radius + 3.0)
			draw_line(-fv, fv, Color(0.75, 0.96, 1.0, 0.78), 1.5)

	# Chrono Slow / Time Decay DoT orbital ring
	if slow_remaining > 0.0 or decay_ticks_remaining > 0:
		var time_col := Color(0.82, 0.45, 1.0, 0.92) if decay_ticks_remaining > 0 else Color(0.35, 0.92, 1.0, 0.88)
		draw_arc(Vector2.ZERO, radius + 4.2, anim_time * 3.0, anim_time * 3.0 + PI * 1.5, 14, time_col, 2.2)
		if decay_ticks_remaining > 0:
			for d_i in range(decay_ticks_remaining):
				var da: float = -anim_time * 4.0 + float(d_i) * TAU / 3.0
				draw_circle(Vector2(cos(da), sin(da)) * (radius + 4.2), 2.2, Color(0.95, 0.65, 1.0))
