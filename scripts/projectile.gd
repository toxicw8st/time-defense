extends Node2D
class_name ProjectileEffect

## Handles hitscan tracer beams (Blaster Piercing, Laser Spire) and lobbed splash shells (Mortar Normal).
## Mortar shells evaluate enemy positions AT LANDING, not at firing.

var is_tracer: bool = false
var is_bubble: bool = false
var is_time_wave: bool = false
var wave_max_radius: float = 115.0
var _wave_hit_ids: Dictionary = {}
var tracer_color: Color = Color(0.45, 0.9, 1.0)
var tracer_width: float = 2.5
var tracer_style: String = "bolt"
var _vfx_seed: float = 0.0
var damage_type: String = "Normal"
var start_pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO
var flight_time: float = 0.55
var elapsed: float = 0.0
var damage: float = 22.0
var splash_radius: float = 70.0
var splash_edge_ratio: float = 0.5
var map_ref: GameMap = null
var _exploded: bool = false
static var _mortar_sfx_last_ms: int = -999999
var _explosion_flash_timer: float = 0.0

# Mortar combo extras
var blast_color: Color = Color(1.0, 0.52, 0.16)
var secondary_damage: float = 0.0
var secondary_damage_type: String = "Normal"
var direct_primary_only: bool = false
var mirv_subshells: int = 0
var mirv_damage_ratio: float = 0.36
var shell_slow_pct: float = 0.0
var shell_slow_dur: float = 0.0
var shell_decay_flat: float = 0.0
var shell_spawn_bubble: Dictionary = {}
var shell_stun_duration: float = 0.0
var shell_slag_nova_dmg: float = 0.0
var shell_shred_max: int = 0
var shell_reveals_cloaked: bool = false
var shell_anti_regen: bool = false
var shell_flare_mark_pct: float = 0.0
var shell_flare_mark_dur: float = 4.5
var shell_target_mark_pct: float = 0.0
var shell_target_mark_dur: float = 5.5
var shell_slag_pool_cfg: Dictionary = {}
var wave_jam_duration: float = 0.0
var source_tower_ref: WeakRef = null

# Chrono status bubble fields
var bubble_radius: float = 42.0
var bubble_slow_pct: float = 0.30
var bubble_slow_linger: float = 0.45
var bubble_decay_flat: float = 0.0
var bubble_decay_ticks: int = 2
var bubble_burn_dps: float = 0.0
var bubble_burn_type: String = "Laser"
var bubble_color: Color = Color(0.64, 0.48, 1.0)
var bubble_pull_px_per_sec: float = 0.0
var bubble_anti_regen: bool = false
var _bubble_pulse_accum: float = 0.0
var _bubble_draw_accum: float = 0.0
var _pooled: bool = false


func reset_for_pool(p_map: GameMap = null) -> void:
	_pooled = false
	is_tracer = false
	is_bubble = false
	is_time_wave = false
	wave_max_radius = 115.0
	_wave_hit_ids.clear()
	tracer_color = Color(0.45, 0.9, 1.0)
	tracer_width = 2.5
	tracer_style = "bolt"
	_vfx_seed = randf() * 62.8318
	damage_type = "Normal"
	start_pos = Vector2.ZERO
	target_pos = Vector2.ZERO
	flight_time = 0.55
	elapsed = 0.0
	damage = 22.0
	splash_radius = 70.0
	splash_edge_ratio = 0.5
	map_ref = p_map
	_exploded = false
	_explosion_flash_timer = 0.0
	blast_color = Color(1.0, 0.52, 0.16)
	secondary_damage = 0.0
	secondary_damage_type = "Normal"
	direct_primary_only = false
	mirv_subshells = 0
	mirv_damage_ratio = 0.36
	shell_slow_pct = 0.0
	shell_slow_dur = 0.0
	shell_decay_flat = 0.0
	shell_spawn_bubble = {}
	shell_stun_duration = 0.0
	shell_slag_nova_dmg = 0.0
	shell_shred_max = 0
	shell_reveals_cloaked = false
	shell_anti_regen = false
	shell_flare_mark_pct = 0.0
	shell_flare_mark_dur = 4.5
	shell_target_mark_pct = 0.0
	shell_target_mark_dur = 5.5
	shell_slag_pool_cfg = {}
	wave_jam_duration = 0.0
	source_tower_ref = null
	bubble_radius = 42.0
	bubble_slow_pct = 0.30
	bubble_slow_linger = 0.45
	bubble_decay_flat = 0.0
	bubble_decay_ticks = 2
	bubble_burn_dps = 0.0
	bubble_burn_type = "Laser"
	bubble_color = Color(0.64, 0.48, 1.0)
	bubble_pull_px_per_sec = 0.0
	bubble_anti_regen = false
	_bubble_pulse_accum = 0.0
	_bubble_draw_accum = 0.0
	position = Vector2.ZERO
	visible = true
	set_process(true)


func _recycle() -> void:
	if _pooled:
		return
	if map_ref != null and is_instance_valid(map_ref) and map_ref.has_method("release_projectile"):
		_pooled = true
		source_tower_ref = null
		visible = false
		set_process(false)
		map_ref.release_projectile(self)
	else:
		queue_free()


func setup_tracer(p_start: Vector2, p_end: Vector2, p_color: Color = Color(0.45, 0.9, 1.0), p_width: float = 2.5, p_duration: float = 0.08, p_style: String = "bolt") -> void:
	is_tracer = true
	is_bubble = false
	tracer_color = p_color
	tracer_width = p_width
	tracer_style = p_style
	_vfx_seed = fmod(absf(p_start.x * 0.13 + p_end.y * 0.19) + float(Time.get_ticks_msec()) * 0.017, TAU)
	start_pos = p_start
	target_pos = p_end
	elapsed = 0.0
	flight_time = maxf(0.04, p_duration)
	position = Vector2.ZERO
	if map_ref != null and map_ref.has_method("register_active_tracer"):
		map_ref.register_active_tracer(self)
	queue_redraw()


func setup_mortar_shell(
	p_start: Vector2,
	p_target: Vector2,
	p_flight_time: float,
	p_damage: float,
	p_splash_radius: float,
	p_edge_ratio: float,
	p_map: GameMap,
	p_damage_type: String = "Normal"
) -> void:
	is_tracer = false
	is_bubble = false
	damage_type = p_damage_type
	start_pos = p_start
	target_pos = p_target
	flight_time = maxf(0.05, p_flight_time)
	elapsed = 0.0
	damage = p_damage
	splash_radius = p_splash_radius
	splash_edge_ratio = p_edge_ratio
	map_ref = p_map
	position = p_start
	queue_redraw()


func configure_mortar_extras(
	p_blast_color: Color,
	p_secondary_damage: float = 0.0,
	p_secondary_type: String = "Normal",
	p_mirv_subshells: int = 0,
	p_slow_pct: float = 0.0,
	p_slow_dur: float = 0.0,
	p_decay_flat: float = 0.0,
	p_spawn_bubble: Dictionary = {},
	p_direct_primary_only: bool = false,
	p_mirv_damage_ratio: float = 0.36,
	p_source_tower: Node = null
) -> void:
	blast_color = p_blast_color
	secondary_damage = p_secondary_damage
	secondary_damage_type = p_secondary_type
	mirv_subshells = p_mirv_subshells
	mirv_damage_ratio = p_mirv_damage_ratio
	direct_primary_only = p_direct_primary_only
	shell_slow_pct = p_slow_pct
	shell_slow_dur = p_slow_dur
	shell_decay_flat = p_decay_flat
	shell_spawn_bubble = p_spawn_bubble.duplicate()
	source_tower_ref = weakref(p_source_tower) if p_source_tower != null else null


func configure_apex_mortar_extras(
	p_stun_dur: float = 0.0,
	p_slag_nova: float = 0.0,
	p_shred_max: int = 0,
	p_reveals_cloaked: bool = false,
	p_anti_regen: bool = false,
	p_flare_mark_pct: float = 0.0,
	p_flare_mark_dur: float = 4.5,
	p_target_mark_pct: float = 0.0,
	p_target_mark_dur: float = 5.5,
	p_slag_pool_cfg: Dictionary = {}
) -> void:
	shell_stun_duration = p_stun_dur
	shell_slag_nova_dmg = p_slag_nova
	shell_shred_max = p_shred_max
	shell_reveals_cloaked = p_reveals_cloaked
	shell_anti_regen = p_anti_regen
	shell_flare_mark_pct = p_flare_mark_pct
	shell_flare_mark_dur = p_flare_mark_dur
	shell_target_mark_pct = p_target_mark_pct
	shell_target_mark_dur = p_target_mark_dur
	shell_slag_pool_cfg = p_slag_pool_cfg.duplicate() if not p_slag_pool_cfg.is_empty() else {}


func configure_apex_bubble_extras(_p_pull_px_per_sec: float = 0.0, p_anti_regen: bool = false) -> void:
	if _pooled and map_ref != null and map_ref.has_method("find_overlapping_bubble"):
		var existing_b: ProjectileEffect = map_ref.find_overlapping_bubble(target_pos, 32.0)
		if existing_b != null and existing_b != self:
			existing_b.bubble_pull_px_per_sec = 0.0
			existing_b.bubble_anti_regen = existing_b.bubble_anti_regen or p_anti_regen
		return
	bubble_pull_px_per_sec = 0.0
	bubble_anti_regen = p_anti_regen


func setup_chrono_bubble(
	p_center: Vector2,
	p_duration: float,
	p_radius: float,
	p_slow_pct: float,
	p_decay_flat: float,
	p_decay_ticks: int,
	p_map: GameMap,
	p_burn_dps: float = 0.0,
	p_burn_type: String = "Laser",
	p_color: Color = Color(0.64, 0.48, 1.0),
	p_slow_linger: float = 0.45,
	p_source_tower: Node = null
) -> void:
	# Deduplicate stacked bubbles on the exact same pixel: refresh existing bubble instead of piling alpha overdraw!
	if p_map != null and p_map.has_method("find_overlapping_bubble"):
		var existing_b: ProjectileEffect = p_map.find_overlapping_bubble(p_center, 28.0)
		if existing_b != null and existing_b != self:
			existing_b.elapsed = 0.0
			existing_b.flight_time = maxf(existing_b.flight_time, maxf(0.25, p_duration))
			existing_b.bubble_radius = maxf(existing_b.bubble_radius, p_radius)
			existing_b.bubble_slow_pct = maxf(existing_b.bubble_slow_pct, p_slow_pct)
			existing_b.bubble_slow_linger = maxf(existing_b.bubble_slow_linger, p_slow_linger)
			existing_b.bubble_decay_flat = maxf(existing_b.bubble_decay_flat, p_decay_flat)
			existing_b.bubble_decay_ticks = maxi(existing_b.bubble_decay_ticks, p_decay_ticks)
			existing_b.bubble_burn_dps = maxf(existing_b.bubble_burn_dps, p_burn_dps)
			if p_burn_dps > 0.0:
				existing_b.bubble_burn_type = p_burn_type
			if p_source_tower != null:
				existing_b.source_tower_ref = weakref(p_source_tower)
			existing_b._apply_bubble_pulse(0.0)
			existing_b.queue_redraw()
			_recycle()
			return
	is_tracer = false
	is_bubble = true
	start_pos = p_center
	target_pos = p_center
	flight_time = maxf(0.25, p_duration)
	elapsed = 0.0
	bubble_radius = p_radius
	bubble_slow_pct = p_slow_pct
	bubble_slow_linger = p_slow_linger
	bubble_decay_flat = p_decay_flat
	bubble_decay_ticks = p_decay_ticks
	bubble_burn_dps = p_burn_dps
	bubble_burn_type = p_burn_type
	bubble_color = p_color
	map_ref = p_map
	source_tower_ref = weakref(p_source_tower) if p_source_tower != null else null
	_bubble_pulse_accum = 0.0
	_bubble_draw_accum = 0.0
	position = p_center
	if map_ref != null and map_ref.has_method("register_active_bubble"):
		map_ref.register_active_bubble(self)
	_apply_bubble_pulse(0.0)
	queue_redraw()


func setup_time_wave_sphere(
	p_center: Vector2,
	p_duration: float,
	p_max_radius: float,
	p_slow_pct: float,
	p_slow_duration: float,
	p_decay_flat: float,
	p_decay_ticks: int,
	p_map: GameMap,
	p_color: Color = Color(0.28, 0.92, 1.0),
	p_anti_regen: bool = false,
	p_pull_px: float = 0.0,
	p_source_tower: Node = null
) -> void:
	is_tracer = false
	is_bubble = false
	is_time_wave = true
	start_pos = p_center
	target_pos = p_center
	flight_time = maxf(0.25, p_duration)
	elapsed = 0.0
	wave_max_radius = maxf(24.0, p_max_radius)
	bubble_radius = wave_max_radius
	bubble_slow_pct = p_slow_pct
	bubble_slow_linger = maxf(0.8, p_slow_duration)
	bubble_decay_flat = p_decay_flat
	bubble_decay_ticks = p_decay_ticks
	bubble_color = p_color
	bubble_anti_regen = p_anti_regen
	bubble_pull_px_per_sec = p_pull_px
	map_ref = p_map
	source_tower_ref = weakref(p_source_tower) if p_source_tower != null else null
	_wave_hit_ids.clear()
	shell_stun_duration = 0.0
	shell_shred_max = 0
	shell_flare_mark_pct = 0.0
	position = p_center
	_sweep_time_wave(14.0)
	queue_redraw()


func configure_time_wave_extras(p_stun_dur: float, p_shred_stacks: int, p_paint_mark_pct: float, p_jam_dur: float = 0.0) -> void:
	shell_stun_duration = maxf(0.0, p_stun_dur)
	shell_shred_max = maxi(0, p_shred_stacks)
	shell_flare_mark_pct = maxf(0.0, p_paint_mark_pct)
	wave_jam_duration = maxf(0.0, p_jam_dur)


func _process(delta: float) -> void:
	advance_projectile(GameState.get_sim_delta(delta))


func advance_projectile(delta: float) -> void:
	if _pooled or GameState.mission.is_over or delta <= 0.0:
		return
	if is_time_wave:
		elapsed += delta
		var prog: float = clampf(elapsed / maxf(0.05, flight_time), 0.0, 1.0)
		var eased: float = 1.0 - pow(1.0 - prog, 2.2)
		var eff_max: float = wave_max_radius * (1.20 if GameState.is_enemies_frozen else 1.0)
		var cur_r: float = lerpf(14.0, eff_max, eased)
		_sweep_time_wave(cur_r)
		if elapsed >= flight_time:
			_recycle()
		else:
			queue_redraw()
		return
	if is_bubble:
		elapsed += delta
		_bubble_pulse_accum += delta
		if _bubble_pulse_accum >= 0.15:
			_apply_bubble_pulse(_bubble_pulse_accum)
			_bubble_pulse_accum = 0.0
		if elapsed >= flight_time:
			_recycle()
		else:
			_bubble_draw_accum += delta
			if _bubble_draw_accum >= 0.05:
				_bubble_draw_accum = 0.0
				queue_redraw()
		return
	if is_tracer:
		elapsed += delta
		if elapsed >= flight_time:
			_recycle()
		else:
			queue_redraw()
		return

	if _exploded:
		_explosion_flash_timer -= delta
		if _explosion_flash_timer <= 0.0:
			_recycle()
		else:
			queue_redraw()
		return

	elapsed += delta
	var t: float = clampf(elapsed / flight_time, 0.0, 1.0)
	var linear_pos: Vector2 = start_pos.lerp(target_pos, t)
	var arc_height: float = 42.0 * 4.0 * t * (1.0 - t)
	position = linear_pos + Vector2(0.0, -arc_height)
	queue_redraw()

	if t >= 1.0:
		_detonate()


func _get_source_tower() -> Node:
	if source_tower_ref == null:
		return null
	var obj = source_tower_ref.get_ref()
	return obj if (obj != null and is_instance_valid(obj)) else null


func _sweep_time_wave(cur_r: float) -> void:
	if map_ref == null:
		return
	var src_t: Node = _get_source_tower()
	var r2: float = cur_r * cur_r
	for enemy in map_ref.get_active_enemies():
		if not is_instance_valid(enemy) or not enemy.is_alive():
			continue
		var eid: int = enemy.get_instance_id()
		if _wave_hit_ids.has(eid):
			continue
		if enemy.position.distance_squared_to(position) <= r2:
			_wave_hit_ids[eid] = true
			enemy.apply_bubble_aura(bubble_slow_pct, bubble_slow_linger, bubble_decay_flat, bubble_decay_ticks, src_t)
			if enemy.has_method("reveal_cloak"):
				enemy.reveal_cloak(maxf(3.0, bubble_slow_linger + 1.0))
			if bubble_anti_regen:
				enemy.suppress_regen(maxf(2.0, bubble_slow_linger))
			if shell_stun_duration > 0.0 and enemy.is_alive():
				enemy.apply_stun(shell_stun_duration)
			if shell_shred_max > 0 and enemy.is_alive():
				enemy.apply_armor_shred(shell_shred_max, 3.8)
			if shell_flare_mark_pct > 0.0 and enemy.is_alive():
				enemy.apply_damage_mark(shell_flare_mark_pct, maxf(3.0, bubble_slow_linger))
			if wave_jam_duration > 0.0 and enemy.is_alive() and enemy.has_method("apply_ability_jam"):
				enemy.apply_ability_jam(wave_jam_duration)


func _apply_bubble_pulse(pulse_dt: float) -> void:
	if map_ref == null:
		return
	var src_t: Node = _get_source_tower()
	# Time-Power Synergy: Pause overcharges active Chrono Bubbles (+25% radius)
	var eff_radius: float = bubble_radius * (1.25 if GameState.is_enemies_frozen else 1.0)
	var eff_r2: float = eff_radius * eff_radius
	for enemy in map_ref.get_active_enemies():
		if not is_instance_valid(enemy) or not enemy.is_alive():
			continue
		if enemy.position.distance_squared_to(position) <= eff_r2:
			enemy.apply_bubble_aura(bubble_slow_pct, bubble_slow_linger, bubble_decay_flat, bubble_decay_ticks, src_t)
			if bubble_anti_regen:
				enemy.suppress_regen(1.6)
			if bubble_burn_dps > 0.0 and pulse_dt > 0.0:
				enemy.suppress_regen(1.6)
				enemy.take_damage(bubble_burn_dps * pulse_dt, bubble_burn_type, src_t)


func _detonate() -> void:
	_exploded = true
	_explosion_flash_timer = 0.36
	position = target_pos
	if SfxManager != null:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _mortar_sfx_last_ms >= 95:
			_mortar_sfx_last_ms = now_ms
			SfxManager.play("mortar", 0.08, 0.0)
	var src_t: Node = _get_source_tower()
	if map_ref != null:
		var active: Array[EnemyUnit] = map_ref.get_active_enemies()
		var center_target: EnemyUnit = null
		if direct_primary_only:
			var best_r: float = maxf(28.0, splash_radius * 0.45)
			var best_d2: float = best_r * best_r
			for enemy in active:
				var cd2: float = enemy.position.distance_squared_to(target_pos)
				if cd2 <= best_d2:
					best_d2 = cd2
					center_target = enemy
		var splash_r2: float = splash_radius * splash_radius
		var inv_splash_r: float = 1.0 / maxf(1.0, splash_radius)
		for enemy in active:
			var d2: float = enemy.position.distance_squared_to(target_pos)
			if d2 <= splash_r2:
				var falloff: float = lerpf(1.0, splash_edge_ratio, sqrt(d2) * inv_splash_r)
				if shell_slag_nova_dmg > 0.0:
					enemy.mark_slag_nova(shell_slag_nova_dmg, src_t)
				if damage > 0.0:
					if direct_primary_only:
						if enemy == center_target:
							enemy.take_damage(damage, damage_type, src_t, false)
					else:
						enemy.take_damage(damage * falloff, damage_type, src_t, true)
				if secondary_damage > 0.0 and enemy.is_alive():
					enemy.take_damage(secondary_damage * falloff, secondary_damage_type, src_t, true)
				if enemy.is_alive():
					if shell_slow_pct > 0.0:
						enemy.apply_time_hit(shell_slow_pct, shell_slow_dur, shell_decay_flat, 2, src_t)
					if shell_stun_duration > 0.0:
						enemy.apply_stun(shell_stun_duration)
					if shell_shred_max > 0:
						enemy.apply_armor_shred(shell_shred_max, 3.8)
					if shell_reveals_cloaked:
						enemy.reveal_cloak(4.5)
					if shell_anti_regen:
						enemy.suppress_regen(2.8)
					if shell_flare_mark_pct > 0.0:
						enemy.apply_splash_mark(shell_flare_mark_pct, shell_flare_mark_dur)
					if shell_target_mark_pct > 0.0:
						enemy.apply_damage_mark(shell_target_mark_pct, shell_target_mark_dur)
		if mirv_subshells > 0:
			for i in range(mirv_subshells):
				var angle: float = (TAU / float(mirv_subshells)) * float(i) + 0.35
				var sub_target: Vector2 = target_pos + Vector2.from_angle(angle) * maxf(24.0, splash_radius * 0.55)
				var sub_proj: ProjectileEffect = map_ref.spawn_projectile()
				sub_proj.setup_mortar_shell(
					target_pos,
					sub_target,
					0.24,
					damage * mirv_damage_ratio,
					maxf(34.0, splash_radius * 0.58),
					0.58,
					map_ref,
					damage_type
				)
				sub_proj.configure_mortar_extras(blast_color, 0.0, "Normal", 0, 0.0, 0.0, 0.0, {}, false, 0.36, src_t)
		if not shell_slag_pool_cfg.is_empty() and map_ref.has_method("spawn_slag_pool"):
			map_ref.spawn_slag_pool(
				target_pos,
				float(shell_slag_pool_cfg.get("radius", 58.0)),
				float(shell_slag_pool_cfg.get("dps", 18.0)),
				float(shell_slag_pool_cfg.get("duration", 4.5)),
				src_t
			)
		if not shell_spawn_bubble.is_empty():
			var bubble_proj: ProjectileEffect = map_ref.spawn_projectile()
			bubble_proj.setup_chrono_bubble(
				target_pos,
				float(shell_spawn_bubble.get("duration", 3.5)),
				float(shell_spawn_bubble.get("radius", splash_radius)),
				float(shell_spawn_bubble.get("slow_pct", 0.30)),
				float(shell_spawn_bubble.get("decay_flat", 0.0)),
				int(shell_spawn_bubble.get("decay_ticks", 2)),
				map_ref,
				float(shell_spawn_bubble.get("burn_dps", 0.0)),
				String(shell_spawn_bubble.get("burn_type", "Laser")),
				shell_spawn_bubble.get("color", Color(0.64, 0.48, 1.0)),
				float(shell_spawn_bubble.get("slow_linger", 0.45)),
				src_t
			)
			bubble_proj.configure_apex_bubble_extras(
				float(shell_spawn_bubble.get("pull_px_per_sec", 0.0)),
				bool(shell_spawn_bubble.get("anti_regen", false))
			)
	queue_redraw()


func _draw() -> void:
	if is_time_wave:
		var prog: float = clampf(elapsed / maxf(0.05, flight_time), 0.0, 1.0)
		var eased: float = 1.0 - pow(1.0 - prog, 2.2)
		var fade: float = clampf(1.0 - pow(prog, 1.7), 0.0, 1.0)
		var eff_max: float = wave_max_radius * (1.20 if GameState.is_enemies_frozen else 1.0)
		var r: float = lerpf(16.0, eff_max, eased)
		# Crisp low-opacity temporal wave crest (never obscures bugs when multiple towers stack!)
		draw_circle(Vector2.ZERO, r, Color(bubble_color.r, bubble_color.g, bubble_color.b, 0.035 * fade))
		# 4 broken segmented pulse arcs + rotating clockwork tick notches + forward wave chevrons
		var rot_w: float = prog * 0.9 + _vfx_seed
		for s_i in range(4):
			var a0: float = rot_w + float(s_i) * (TAU * 0.25)
			draw_arc(Vector2.ZERO, r, a0, a0 + TAU * 0.19, 14, Color(bubble_color.r, bubble_color.g, bubble_color.b, 0.28 * fade), 4.5)
			draw_arc(Vector2.ZERO, r, a0, a0 + TAU * 0.19, 14, Color(0.84, 0.99, 1.0, 0.80 * fade), 1.8)
		for ti in range(8):
			var ang: float = float(ti) * (TAU / 8.0) + prog * 0.55
			var dv := Vector2(cos(ang), sin(ang))
			var pv := Vector2(-dv.y, dv.x)
			var tip: Vector2 = dv * (r + 5.0)
			var wing_l: Vector2 = dv * maxf(6.0, r - 4.0) + pv * 4.0
			var wing_r: Vector2 = dv * maxf(6.0, r - 4.0) - pv * 4.0
			draw_line(wing_l, tip, Color(0.86, 0.99, 1.0, 0.68 * fade), 1.5)
			draw_line(wing_r, tip, Color(0.86, 0.99, 1.0, 0.68 * fade), 1.5)
		return
	if is_bubble:
		var fade_in: float = clampf(elapsed / 0.14, 0.0, 1.0)
		var fade_out: float = clampf((flight_time - elapsed) / 0.45, 0.0, 1.0)
		var alpha: float = minf(fade_in, fade_out)
		var eff_b_rad: float = bubble_radius * (1.25 if GameState.is_enemies_frozen else 1.0)
		var r: float = eff_b_rad * (0.45 + 0.55 * fade_in)
		var rot: float = elapsed * 1.4
		var is_napalm_zone: bool = (bubble_burn_dps > 0.0 and (bubble_slow_pct <= 0.08 or (bubble_color.r > 0.85 and bubble_color.b < 0.45)))
		if is_napalm_zone:
			# Distinct Napalm / Incendiary Burn Zone: charred scorch ground + flickering flame tongues + rising embers!
			var scorch := PackedVector2Array()
			for si in range(10):
				var sa: float = float(si) * (TAU / 10.0) + _vfx_seed
				var sr: float = r * (0.76 + 0.22 * sin(float(si) * 2.7 + _vfx_seed))
				scorch.append(Vector2(cos(sa), sin(sa)) * sr)
			draw_colored_polygon(scorch, Color(0.08, 0.05, 0.04, 0.38 * alpha))
			draw_colored_polygon(scorch, Color(0.95, 0.30, 0.06, 0.16 * alpha))
			# Warm glowing ember bed + 7 multi-lick organic flickering flame plumes + smoke wisps
			for fi in range(7):
				var fa: float = float(fi) * (TAU / 7.0) + _vfx_seed
				var fdist: float = r * (0.14 + 0.48 * fmod(float(fi) * 0.37 + 0.22, 0.82))
				var fbase := Vector2(cos(fa), sin(fa)) * fdist
				var flick: float = sin(elapsed * 14.0 + float(fi) * 2.1 + _vfx_seed)
				var fh: float = (13.0 + 8.0 * (0.5 + 0.5 * flick)) * clampf(r / 55.0, 0.65, 1.35)
				var fw: float = 7.5 + 2.5 * cos(elapsed * 11.0 + float(fi))
				var sway: float = flick * 4.0
				draw_circle(fbase + Vector2(0.0, 1.5), fw * 0.85, Color(1.0, 0.36, 0.06, 0.26 * alpha))
				# 5-vertex organic flame tongue with side lick
				draw_colored_polygon(PackedVector2Array([
					fbase + Vector2(-fw, 2.5), fbase + Vector2(-fw * 0.6, -fh * 0.45),
					fbase + Vector2(sway, -fh), fbase + Vector2(fw * 0.65, -fh * 0.38), fbase + Vector2(fw, 2.5)
				]), Color(1.0, 0.38, 0.06, 0.78 * alpha))
				draw_colored_polygon(PackedVector2Array([
					fbase + Vector2(-fw * 0.55, 1.5), fbase + Vector2(-fw * 0.25, -fh * 0.32),
					fbase + Vector2(sway * 0.65, -fh * 0.68), fbase + Vector2(fw * 0.3, -fh * 0.28), fbase + Vector2(fw * 0.55, 1.5)
				]), Color(1.0, 0.86, 0.28, 0.88 * alpha))
				if fi % 2 == 0:
					draw_circle(fbase + Vector2(sway * 1.2, -fh - 4.0), 4.5, Color(0.14, 0.12, 0.14, 0.30 * alpha))
			for ei in range(6):
				var e_prog: float = fmod(elapsed * 1.3 + float(ei) * 0.19, 1.0)
				var ea: float = float(ei) * 1.15 + _vfx_seed
				var ep := Vector2(cos(ea) * r * 0.65, sin(ea) * r * 0.55 - e_prog * 18.0)
				draw_line(ep, ep + Vector2(sin(elapsed * 8.0 + float(ei)) * 2.5, -5.0), Color(1.0, 0.78, 0.24, (1.0 - e_prog) * 0.82 * alpha), 1.6)
			return
		# Standard Chrono Slow / Temporal Vortex: crisp low-opacity hex-clockwork field (readable even when stacked!)
		var rim_col := Color(lerpf(bubble_color.r, 1.0, 0.35), lerpf(bubble_color.g, 1.0, 0.35), lerpf(bubble_color.b, 1.0, 0.35), 0.76 * alpha)
		var sub_col := Color(bubble_color.r, bubble_color.g, bubble_color.b, 0.36 * alpha)
		draw_circle(Vector2.ZERO, r, Color(bubble_color.r, bubble_color.g, bubble_color.b, 0.065 * alpha))
		# Rotating hexagonal stasis lattice
		var hex_pts := PackedVector2Array()
		for hi in range(6):
			var ha: float = rot * 0.45 + float(hi) * (TAU / 6.0)
			hex_pts.append(Vector2(cos(ha), sin(ha)) * (r * 0.92))
		for hi in range(6):
			draw_line(hex_pts[hi], hex_pts[(hi + 1) % 6], sub_col, 1.3)
		# Rotating dual segmented gear-rim arcs + 12 clockwork ticks
		draw_arc(Vector2.ZERO, r, rot, rot + PI * 0.68, 16, rim_col, 2.0)
		draw_arc(Vector2.ZERO, r, rot + PI, rot + PI * 1.68, 16, rim_col, 2.0)
		for ti in range(12):
			var ta: float = -rot * 0.35 + float(ti) * (TAU / 12.0)
			var td := Vector2(cos(ta), sin(ta))
			var t_len: float = 6.5 if (ti % 3 == 0) else 3.5
			draw_line(td * (r - t_len), td * r, rim_col, 1.5 if (ti % 3 == 0) else 1.1)
		# Subtle clock hand sweep
		var hand_ang: float = rot * 1.1
		draw_line(Vector2.ZERO, Vector2(cos(hand_ang), sin(hand_ang)) * (r * 0.58), Color(rim_col.r, rim_col.g, rim_col.b, 0.35 * alpha), 1.4)
		# Hybrid thermal-chrono flame ticks if burning
		if bubble_burn_dps > 0.0:
			var burn_col := Color(1.0, 0.52, 0.16, 0.72 * alpha) if bubble_burn_type == "Laser" else Color(0.95, 0.38, 1.0, 0.72 * alpha)
			for bi in range(4):
				var ba: float = -rot * 1.3 + float(bi) * (TAU * 0.25)
				var bp := Vector2(cos(ba), sin(ba)) * (r * 0.52)
				draw_colored_polygon(PackedVector2Array([bp + Vector2(-4, 2), bp + Vector2(4, 2), bp + Vector2(0, -8)]), burn_col)
		# Apex Singularity Vortex inward-spiraling accretion streaks
		if bubble_pull_px_per_sec > 0.0:
			draw_circle(Vector2.ZERO, r * 0.16, Color(0.06, 0.03, 0.14, 0.55 * alpha))
			for vi in range(6):
				var vp: float = fmod(elapsed * 1.35 + float(vi) / 6.0, 1.0)
				var va0: float = float(vi) * (TAU / 6.0) - rot * 2.2 - vp * 1.4
				var va1: float = va0 - 0.55
				var vr0: float = lerpf(r * 0.92, r * 0.18, vp)
				var vr1: float = maxf(6.0, vr0 - r * 0.18)
				draw_line(Vector2(cos(va0), sin(va0)) * vr0, Vector2(cos(va1), sin(va1)) * vr1, Color(0.62, 0.96, 1.0, sin(vp * PI) * 0.85 * alpha), 2.0)
		return

	if is_tracer:
		var prog: float = clampf(elapsed / maxf(0.02, flight_time), 0.0, 1.0)
		var alpha: float = clampf(1.0 - prog, 0.0, 1.0)
		var outer_col := Color(tracer_color.r, tracer_color.g, tracer_color.b, alpha * 0.28)
		var mid_col := Color(tracer_color.r, tracer_color.g, tracer_color.b, alpha * 0.92)
		var core_col := Color(0.98, 0.99, 1.0, alpha * 0.96)
		var dir: Vector2 = target_pos - start_pos
		var dist: float = dir.length()
		var fwd: Vector2 = (dir / dist) if dist > 1.0 else Vector2.RIGHT
		var perp := Vector2(-fwd.y, fwd.x)

		if tracer_style == "gauss":
			# Forked jagged electric lightning bolt!
			var segs: int = clampi(int(dist / 24.0), 4, 9)
			var pts := PackedVector2Array([start_pos])
			var jitter: float = clampf(dist * 0.09, 4.0, 11.0)
			for si in range(1, segs):
				var frac: float = float(si) / float(segs)
				var off_v: float = sin(float(si) * 3.7 + _vfx_seed + elapsed * 42.0) * jitter
				pts.append(start_pos.lerp(target_pos, frac) + perp * off_v)
			pts.append(target_pos)
			for pi in range(pts.size() - 1):
				draw_line(pts[pi], pts[pi + 1], outer_col, tracer_width * 2.4)
				draw_line(pts[pi], pts[pi + 1], mid_col, tracer_width * 1.1)
				draw_line(pts[pi], pts[pi + 1], core_col, maxf(1.2, tracer_width * 0.42))
			# Secondary lightning fork mid-bolt
			if pts.size() >= 4:
				var f_base: Vector2 = pts[pts.size() / 2]
				var f_sign: float = 1.0 if fmod(_vfx_seed, 2.0) > 1.0 else -1.0
				var f_mid: Vector2 = f_base + (fwd * 0.65 + perp * (0.75 * f_sign)).normalized() * minf(26.0, dist * 0.22)
				var f_tip: Vector2 = f_mid + (fwd * 0.85 + perp * (0.45 * f_sign)).normalized() * minf(18.0, dist * 0.16)
				draw_line(f_base, f_mid, mid_col, maxf(1.4, tracer_width * 0.55))
				draw_line(f_mid, f_tip, core_col, 1.1)
			# Jagged impact sparks
			for k in range(4):
				var sa: float = _vfx_seed + float(k) * (TAU * 0.25) + 0.35
				var sv := Vector2(cos(sa), sin(sa))
				draw_line(target_pos, target_pos + sv * (9.0 + 6.0 * prog), core_col, 1.4)
		elif tracer_style == "railgun":
			# Hypersonic rail lance + forward-angled Mach shock-cones (chevrons!) + exit spark cone
			draw_line(start_pos, target_pos, outer_col, tracer_width * 2.8)
			draw_line(start_pos, target_pos, mid_col, tracer_width * 1.25)
			draw_line(start_pos, target_pos, core_col, maxf(1.4, tracer_width * 0.5))
			var cone_cnt: int = clampi(int(dist / 52.0), 2, 6)
			for ci in range(1, cone_cnt + 1):
				var cp: Vector2 = start_pos.lerp(target_pos, float(ci) / float(cone_cnt + 1))
				var cw: float = (6.5 + float(ci % 2) * 2.5) * (0.75 + prog * 0.55)
				var c_tip: Vector2 = cp + fwd * (cw * 0.9)
				var c_col := Color(1.0, 0.90, 0.52, alpha * 0.82)
				draw_line(cp - fwd * (cw * 0.6) + perp * cw, c_tip, c_col, 1.7)
				draw_line(cp - fwd * (cw * 0.6) - perp * cw, c_tip, c_col, 1.7)
			# Forward exit-cone sparks
			for ex in [-0.48, -0.18, 0.18, 0.48]:
				var ev: Vector2 = fwd.rotated(ex)
				draw_line(target_pos, target_pos + ev * (14.0 + 10.0 * prog), core_col, 1.5)
		elif tracer_style == "laser":
			# Focused beam with oscillating plasma filament + crisp 6-point thermal impact starburst
			draw_line(start_pos, target_pos, outer_col, tracer_width * 2.6)
			draw_line(start_pos, target_pos, mid_col, tracer_width * 1.2)
			draw_line(start_pos, target_pos, core_col, maxf(1.2, tracer_width * 0.48))
			if dist > 20.0:
				var w_segs: int = clampi(int(dist / 22.0), 3, 8)
				var prev_w: Vector2 = start_pos
				for wi in range(1, w_segs + 1):
					var wf: float = float(wi) / float(w_segs)
					var w_amp: float = sin(wf * PI) * minf(5.5, tracer_width * 1.4)
					var cur_w: Vector2 = start_pos.lerp(target_pos, wf) + perp * (sin(wf * 14.0 + elapsed * 38.0 + _vfx_seed) * w_amp)
					draw_line(prev_w, cur_w, Color(1.0, 0.85, 0.96, alpha * 0.68), 1.3)
					prev_w = cur_w
			for si in range(6):
				var sa: float = float(si) * (TAU / 6.0) + _vfx_seed
				var slen: float = (8.0 if si % 2 == 0 else 5.0) * (1.15 - prog * 0.35)
				draw_line(target_pos, target_pos + Vector2(cos(sa), sin(sa)) * slen, core_col if si % 2 == 0 else mid_col, 1.6)
		elif tracer_style == "chrono":
			# Segmented chrono pulse + diamond shards + hexagonal lock burst at impact
			draw_line(start_pos, target_pos, outer_col, tracer_width * 2.2)
			draw_line(start_pos, target_pos, mid_col, tracer_width * 1.0)
			var d_cnt: int = clampi(int(dist / 42.0), 2, 5)
			for di in range(1, d_cnt + 1):
				var dp: Vector2 = start_pos.lerp(target_pos, clampf((float(di) / float(d_cnt + 1)) + prog * 0.14, 0.08, 0.94))
				draw_colored_polygon(PackedVector2Array([dp + fwd * 5.0, dp + perp * 3.0, dp - fwd * 4.0, dp - perp * 3.0]), core_col)
			var hr: float = lerpf(5.0, 14.0, prog)
			for hi in range(6):
				var a0: float = float(hi) * (TAU / 6.0) + prog * 0.8
				var a1: float = float((hi + 1) % 6) * (TAU / 6.0) + prog * 0.8
				draw_line(target_pos + Vector2(cos(a0), sin(a0)) * hr, target_pos + Vector2(cos(a1), sin(a1)) * hr, mid_col, 1.6)
		else:
			# "bolt": Tapered high-velocity kinetic plasma bolt + thin hot trail + muzzle star + angled impact sparks
			var bolt_t: float = clampf(prog * 2.0, 0.15, 1.0)
			var head_p: Vector2 = start_pos.lerp(target_pos, bolt_t)
			var tail_p: Vector2 = start_pos.lerp(target_pos, maxf(0.0, bolt_t - 0.55))
			draw_line(start_pos, head_p, outer_col, tracer_width * 1.4)
			draw_line(tail_p, head_p, mid_col, tracer_width * 1.25)
			var b_len: float = minf(16.0, maxf(7.0, dist * 0.18))
			var b_w: float = maxf(2.2, tracer_width * 0.95)
			draw_colored_polygon(PackedVector2Array([
				head_p + fwd * 3.0, head_p - fwd * (b_len * 0.35) + perp * b_w,
				head_p - fwd * b_len, head_p - fwd * (b_len * 0.35) - perp * b_w
			]), core_col)
			# Directional impact sparks once bolt arrives
			for sp_a in [-2.4, -1.7, 1.7, 2.4]:
				var sv: Vector2 = fwd.rotated(sp_a + sin(_vfx_seed) * 0.2)
				draw_line(target_pos, target_pos + sv * (7.5 * (0.4 + prog * 0.9)), core_col, 1.3)
		# Crisp 4-point muzzle flash diamond at barrel tip
		if prog < 0.55:
			var mf: float = (1.0 - prog / 0.55) * (5.5 + tracer_width * 1.1)
			draw_colored_polygon(PackedVector2Array([
				start_pos + fwd * mf, start_pos + perp * (mf * 0.45),
				start_pos - fwd * (mf * 0.35), start_pos - perp * (mf * 0.45)
			]), core_col)
		return

	if _exploded:
		var ratio: float = clampf(_explosion_flash_timer / 0.36, 0.0, 1.0)
		var expand: float = 1.0 - ratio
		# 1) Ground blast scorch crater polygon (fades gently underneath the fireball)
		var crater := PackedVector2Array()
		for ci in range(10):
			var ca: float = float(ci) * (TAU / 10.0) + _vfx_seed
			var cr: float = splash_radius * (0.48 + 0.16 * sin(float(ci) * 3.1 + _vfx_seed))
			crater.append(Vector2(cos(ca), sin(ca)) * cr)
		draw_colored_polygon(crater, Color(0.06, 0.05, 0.05, 0.48 * ratio))
		# 2) Jagged 14-point fiery starburst explosion (outer tinted fire + inner golden flame + hot core!)
		var fire_r: float = splash_radius * (0.34 + 0.62 * sin(minf(1.0, expand * 1.45) * PI * 0.5))
		var outer_star := PackedVector2Array()
		var inner_star := PackedVector2Array()
		for bi in range(14):
			var ba: float = float(bi) * (TAU / 14.0) + _vfx_seed
			var spike: float = (1.08 + 0.18 * sin(float(bi) * 2.3 + _vfx_seed)) if (bi % 2 == 0) else (0.58 + 0.10 * cos(float(bi) * 1.9))
			outer_star.append(Vector2(cos(ba), sin(ba)) * (fire_r * spike))
			inner_star.append(Vector2(cos(ba + 0.12), sin(ba + 0.12)) * (fire_r * spike * 0.62))
		var fire_a: float = clampf(ratio * 1.25, 0.0, 1.0)
		draw_colored_polygon(outer_star, Color(blast_color.r, blast_color.g, blast_color.b, 0.62 * fire_a))
		draw_colored_polygon(inner_star, Color(lerpf(blast_color.r, 1.0, 0.55), lerpf(blast_color.g, 0.92, 0.55), lerpf(blast_color.b, 0.32, 0.35), 0.78 * fire_a))
		if ratio > 0.42:
			var core_star := PackedVector2Array()
			var core_k: float = (ratio - 0.42) / 0.58
			for ki in range(8):
				var ka: float = float(ki) * (TAU / 8.0) - _vfx_seed
				core_star.append(Vector2(cos(ka), sin(ka)) * (splash_radius * (0.34 if ki % 2 == 0 else 0.16) * core_k))
			draw_colored_polygon(core_star, Color(1.0, 0.98, 0.86, 0.95 * core_k))
		# 3) 5 billowing dark soot smoke plumes expanding outward & rising
		for sm_i in range(5):
			var sa: float = float(sm_i) * (TAU / 5.0) + _vfx_seed * 1.3
			var sp_dist: float = splash_radius * (0.20 + expand * 0.56)
			var sm_pos := Vector2(cos(sa) * sp_dist, sin(sa) * sp_dist - expand * 10.0)
			var sm_r: float = splash_radius * (0.16 + expand * 0.14)
			draw_circle(sm_pos, sm_r, Color(0.11, 0.10, 0.12, 0.44 * ratio))
		# 4) 8 streaking fiery shrapnel sparks flying radially outward
		for sh_i in range(8):
			var sha: float = float(sh_i) * (TAU / 8.0) + _vfx_seed * 0.7 + (0.22 if sh_i % 2 == 0 else -0.15)
			var sh_v := Vector2(cos(sha), sin(sha))
			var head_d: float = splash_radius * (0.28 + expand * (0.78 + float(sh_i % 3) * 0.10))
			var tail_d: float = maxf(4.0, head_d - (11.0 + 7.0 * ratio))
			draw_line(sh_v * tail_d, sh_v * head_d, Color(1.0, 0.88, 0.36, 0.92 * ratio), 2.0 * ratio + 0.7)
		# 5) 4 broken shockwave fracture arcs (crisp, never a flat solid circle)
		var ring_r: float = splash_radius * (0.58 + expand * 0.42)
		for ar_i in range(4):
			var a0: float = float(ar_i) * (TAU * 0.25) + _vfx_seed
			draw_arc(Vector2.ZERO, ring_r, a0, a0 + TAU * 0.16, 10, Color(lerpf(blast_color.r, 1.0, 0.4), lerpf(blast_color.g, 1.0, 0.4), lerpf(blast_color.b, 0.4, 0.3), 0.78 * ratio), 2.2 * ratio + 0.6)
	else:
		var t: float = clampf(elapsed / maxf(0.05, flight_time), 0.0, 1.0)
		var linear_pos: Vector2 = start_pos.lerp(target_pos, t)
		var ground_offset: Vector2 = linear_pos - position
		var target_offset: Vector2 = target_pos - position
		# 4-corner tactical impact bracket on ground (no plain circle!) + elliptical shadow
		var bk: float = 11.0 * (1.15 - t * 0.35)
		var bk_col := Color(blast_color.r, blast_color.g, blast_color.b, 0.55)
		for cx in [-1.0, 1.0]:
			for cy in [-1.0, 1.0]:
				var corner: Vector2 = target_offset + Vector2(cx * bk, cy * bk)
				draw_line(corner, corner + Vector2(-cx * 4.5, 0.0), bk_col, 1.4)
				draw_line(corner, corner + Vector2(0.0, -cy * 4.5), bk_col, 1.4)
		draw_circle(ground_offset, lerpf(5.0, 2.8, sin(t * PI)), Color(0.0, 0.0, 0.0, 0.34))
		# Smoke & ember contrail along the parabolic arc
		for i in range(1, 6):
			var prev_t: float = maxf(0.0, t - float(i) * 0.048)
			var prev_lin: Vector2 = start_pos.lerp(target_pos, prev_t)
			var prev_arc: float = 42.0 * 4.0 * prev_t * (1.0 - prev_t)
			var trail_pos: Vector2 = (prev_lin + Vector2(0.0, -prev_arc)) - position
			var trail_a: float = (1.0 - float(i) * 0.17) * 0.48
			draw_circle(trail_pos, 4.4 - float(i) * 0.45, Color(0.16, 0.15, 0.18, trail_a))
			if i <= 2:
				draw_circle(trail_pos, 2.2 - float(i) * 0.4, Color(blast_color.r, blast_color.g, blast_color.b, trail_a * 1.4))
		# Aerodynamic rotated mortar shell silhouette (steel fins + glowing warhead nose!)
		var next_t: float = minf(1.0, t + 0.03)
		var next_p: Vector2 = start_pos.lerp(target_pos, next_t) + Vector2(0.0, -42.0 * 4.0 * next_t * (1.0 - next_t))
		var s_dir: Vector2 = (next_p - position).normalized()
		if s_dir.length_squared() < 0.01:
			s_dir = (target_pos - start_pos).normalized()
		var s_perp := Vector2(-s_dir.y, s_dir.x)
		# Tail stabilizer fins
		draw_colored_polygon(PackedVector2Array([
			-s_dir * 3.0 + s_perp * 2.4, -s_dir * 8.5 + s_perp * 5.2, -s_dir * 7.5 + s_perp * 1.5
		]), Color(0.32, 0.38, 0.46))
		draw_colored_polygon(PackedVector2Array([
			-s_dir * 3.0 - s_perp * 2.4, -s_dir * 8.5 - s_perp * 5.2, -s_dir * 7.5 - s_perp * 1.5
		]), Color(0.32, 0.38, 0.46))
		# Armored casing + warhead nosecone
		draw_colored_polygon(PackedVector2Array([
			s_dir * 8.5, s_dir * 2.5 + s_perp * 3.8, -s_dir * 6.5 + s_perp * 3.2,
			-s_dir * 7.2, -s_dir * 6.5 - s_perp * 3.2, s_dir * 2.5 - s_perp * 3.8
		]), Color(0.24, 0.29, 0.36))
		draw_colored_polygon(PackedVector2Array([
			s_dir * 8.8, s_dir * 2.2 + s_perp * 3.2, s_dir * 0.5, s_dir * 2.2 - s_perp * 3.2
		]), blast_color)
		draw_line(-s_dir * 7.0, -s_dir * 12.5, Color(1.0, 0.90, 0.45, 0.90), 2.2)
