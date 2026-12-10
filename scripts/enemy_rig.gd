extends Node2D

## Modular Method-3 (2D Articulated Cutout) Enemy Rig Controller.
## Loads pre-sliced painted parts + rig_meta.json from res://assets/sprites/enemies/<type>_rig/
## and drives smooth 60 FPS animations:
##  1) Walking (authentic insect tripod gait, body heave, jaw snaps, speed-synced to Slow/Freeze/Rewind)
##  2) Taking Damage (layered recoil jolt, squash-and-stretch, mandible flinch, white-hot flash, sparks)
##  3) Half-Health (<50% HP: cracked molten carapace swap, asymmetric damaged limp, frantic jaws, smoke & embers)

const LEG_KEYS: Array[String] = ["leg_bl", "leg_ml", "leg_fl", "leg_br", "leg_mr", "leg_fr"]
const TRIPOD_A: Array[String] = ["leg_fl", "leg_mr", "leg_bl"]
const LEFT_LEGS: Array[String] = ["leg_bl", "leg_ml", "leg_fl"]

static var _rig_cache: Dictionary = {}

var rig_type: String = ""
var source_size: Vector2 = Vector2(208.0, 174.0)
var base_scale: float = 1.0

var _limbs_root: Node2D = null
var _torso_pivot: Node2D = null
var _torso_sprite: Sprite2D = null
var _fx_layer: Node2D = null
var _tex_torso_clean: Texture2D = null
var _tex_torso_damaged: Texture2D = null
var _joints: Dictionary = {}
var _joint_base_pos: Dictionary = {}

var walk_phase: float = 0.0
var _fx_time: float = 0.0
var _hit_timer: float = 0.0
var _hit_max_timer: float = 0.20
var _hit_strength: float = 0.0
var _is_half_hp: bool = false
var _half_hp_burst_done: bool = false
var _smoke_accum: float = 0.0
var _sparks: Array[Dictionary] = []
var _smoke_puffs: Array[Dictionary] = []


static func has_rig_for(enemy_type: String) -> bool:
	return enemy_type == "juggernaut"


static func _load_rig_bundle(enemy_type: String) -> Dictionary:
	if _rig_cache.has(enemy_type):
		return _rig_cache[enemy_type]
	var dir_path: String = "res://assets/sprites/enemies/%s_rig" % enemy_type
	var meta_path: String = "%s/rig_meta.json" % dir_path
	if not FileAccess.file_exists(meta_path):
		return {}
	var f := FileAccess.open(meta_path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return {}
	var meta: Dictionary = parsed as Dictionary
	var textures: Dictionary = {}
	var parts: Dictionary = meta.get("parts", {})
	for k in parts.keys():
		var p_res: String = "%s/%s.png" % [dir_path, str(k)]
		var tex: Texture2D = load(p_res) as Texture2D
		if tex == null and FileAccess.file_exists(p_res):
			var img := Image.load_from_file(ProjectSettings.globalize_path(p_res))
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
		if tex != null:
			textures[k] = tex
	var dmg_path: String = "%s/torso_damaged.png" % dir_path
	var dmg_tex: Texture2D = load(dmg_path) as Texture2D
	if dmg_tex == null and FileAccess.file_exists(dmg_path):
		var dimg := Image.load_from_file(ProjectSettings.globalize_path(dmg_path))
		if dimg != null and not dimg.is_empty():
			dmg_tex = ImageTexture.create_from_image(dimg)
	textures["torso_damaged"] = dmg_tex if dmg_tex != null else textures.get("torso", null)
	var bundle: Dictionary = {"meta": meta, "textures": textures}
	_rig_cache[enemy_type] = bundle
	return bundle


func setup(enemy_type: String, target_draw_w: float) -> bool:
	rig_type = enemy_type
	var bundle: Dictionary = _load_rig_bundle(enemy_type)
	if bundle.is_empty():
		return false
	var meta: Dictionary = bundle["meta"]
	var textures: Dictionary = bundle["textures"]
	var parts: Dictionary = meta.get("parts", {})
	source_size = Vector2(float(meta.get("source_w", 208.0)), float(meta.get("source_h", 174.0)))
	base_scale = target_draw_w / maxf(1.0, source_size.x)
	scale = Vector2(base_scale, base_scale)

	_limbs_root = Node2D.new()
	_limbs_root.name = "LimbsRoot"
	add_child(_limbs_root)

	_torso_pivot = Node2D.new()
	_torso_pivot.name = "TorsoPivot"
	add_child(_torso_pivot)

	_fx_layer = Node2D.new()
	_fx_layer.name = "RigFXLayer"
	_fx_layer.draw.connect(_draw_fx_layer)
	add_child(_fx_layer)

	_tex_torso_clean = textures.get("torso", null)
	_tex_torso_damaged = textures.get("torso_damaged", _tex_torso_clean)

	for pk in LEG_KEYS + ["mandible_l", "mandible_r"]:
		if not parts.has(pk) or not textures.has(pk):
			continue
		var pinfo: Dictionary = parts[pk]
		var jnt := Node2D.new()
		jnt.name = "Joint_%s" % pk
		var jpos := Vector2(float(pinfo["offset_x"]), float(pinfo["offset_y"]))
		jnt.position = jpos
		var spr := Sprite2D.new()
		spr.texture = textures[pk]
		spr.centered = true
		spr.position = Vector2(
			float(pinfo["w"]) * 0.5 - float(pinfo["pivot_x"]),
			float(pinfo["h"]) * 0.5 - float(pinfo["pivot_y"])
		)
		jnt.add_child(spr)
		_limbs_root.add_child(jnt)
		_joints[pk] = jnt
		_joint_base_pos[pk] = jpos

	if parts.has("torso") and _tex_torso_clean != null:
		var tinfo: Dictionary = parts["torso"]
		_torso_sprite = Sprite2D.new()
		_torso_sprite.name = "TorsoSprite"
		_torso_sprite.texture = _tex_torso_clean
		_torso_sprite.centered = true
		_torso_sprite.position = Vector2(
			float(tinfo["w"]) * 0.5 - float(tinfo["pivot_x"]),
			float(tinfo["h"]) * 0.5 - float(tinfo["pivot_y"])
		)
		_torso_pivot.add_child(_torso_sprite)
	return _torso_sprite != null


func trigger_hit(heavy: bool = false) -> void:
	_hit_max_timer = 0.26 if heavy else 0.18
	_hit_timer = _hit_max_timer
	_hit_strength = 1.0 if heavy else 0.72
	var cnt: int = 8 if heavy else 5
	for i in range(cnt):
		if _sparks.size() >= 18:
			break
		var a: float = float(i) * (TAU / float(cnt)) + randf_range(-0.35, 0.35)
		var spd: float = randf_range(70.0, 165.0) * (1.25 if heavy else 1.0)
		_sparks.append({
			"pos": Vector2(randf_range(-24.0, 34.0), randf_range(-22.0, 22.0)),
			"vel": Vector2(cos(a) * spd, sin(a) * spd),
			"t": 0.0,
			"max_t": randf_range(0.16, 0.32),
			"size": randf_range(2.2, 4.2),
			"col": Color(1.0, 0.94, 0.65) if (i % 2 == 0) else Color(1.0, 0.48, 0.12),
		})


func _trigger_half_hp_crack() -> void:
	_half_hp_burst_done = true
	for i in range(12):
		var a: float = float(i) * (TAU / 12.0) + randf_range(-0.2, 0.2)
		var spd: float = randf_range(60.0, 150.0)
		_sparks.append({
			"pos": Vector2(randf_range(-20.0, 26.0), randf_range(-16.0, 16.0)),
			"vel": Vector2(cos(a) * spd, sin(a) * spd),
			"t": 0.0,
			"max_t": randf_range(0.28, 0.48),
			"size": randf_range(2.8, 4.8),
			"col": Color(1.0, 0.72, 0.20) if (i % 2 == 0) else Color(1.0, 0.34, 0.08),
		})
	for _p in range(4):
		_spawn_smoke_puff(Vector2(randf_range(-26.0, 20.0), randf_range(-14.0, 14.0)), 1.35)


func _spawn_smoke_puff(origin: Vector2, scale_m: float = 1.0) -> void:
	if _smoke_puffs.size() >= 14:
		return
	_smoke_puffs.append({
		"pos": origin,
		"vel": Vector2(randf_range(-42.0, -18.0), randf_range(-16.0, 16.0)),
		"t": 0.0,
		"max_t": randf_range(0.55, 0.95),
		"r": randf_range(8.0, 13.0) * scale_m,
	})


func update_rig(
	delta: float,
	move_speed_ratio: float,
	hp_ratio: float,
	status_tint: Color,
	is_frozen: bool = false,
	is_rewinding: bool = false
) -> void:
	if _torso_sprite == null:
		return
	var now_half: bool = (hp_ratio <= 0.50)
	if now_half != _is_half_hp:
		_is_half_hp = now_half
		_torso_sprite.texture = _tex_torso_damaged if _is_half_hp else _tex_torso_clean
		if _is_half_hp and not _half_hp_burst_done:
			_trigger_half_hp_crack()

	if not is_frozen:
		_fx_time += delta
		var dir_sign: float = -1.0 if is_rewinding else 1.0
		var freq: float = (7.4 if _is_half_hp else 6.0) * clampf(move_speed_ratio, 0.12, 2.6)
		walk_phase += delta * freq * dir_sign

	if _hit_timer > 0.0:
		_hit_timer = maxf(0.0, _hit_timer - delta)

	# Normalized hit recoil curve (sharp snap out -> smooth ease-out spring return)
	var hit_k: float = 0.0
	if _hit_timer > 0.0 and _hit_max_timer > 0.0:
		var u: float = _hit_timer / _hit_max_timer
		hit_k = u * u * _hit_strength

	# 1) Authentic insect tripod gait + asymmetric damaged limp below 50% HP
	var limp_lurch: float = sin(walk_phase) * 0.085 if _is_half_hp else sin(walk_phase) * 0.036
	for lk in LEG_KEYS:
		if not _joints.has(lk):
			continue
		var jnt: Node2D = _joints[lk]
		var in_group_a: bool = TRIPOD_A.has(lk)
		var is_left: bool = LEFT_LEGS.has(lk)
		var ph: float = walk_phase + (0.0 if in_group_a else PI)
		var swing: float = sin(ph)
		var lift: float = maxf(0.0, cos(ph))
		var amp: float = 0.34 if not _is_half_hp else 0.39
		var droop: float = 0.0
		if _is_half_hp and lk == "leg_fl":
			# Damaged front-left leg drags stiffly and twitches!
			amp = 0.14
			droop = -0.24 + sin(_fx_time * 24.0) * 0.04
		var side_sign: float = -1.0 if is_left else 1.0
		var brace_rot: float = side_sign * hit_k * 0.18
		jnt.rotation = swing * amp * side_sign + droop + brace_rot
		var ext: float = 1.0 + lift * 0.085 - hit_k * 0.05
		jnt.scale = Vector2(ext, 1.0 - lift * 0.04)
		var base_p: Vector2 = _joint_base_pos[lk]
		jnt.position = base_p + Vector2(swing * 3.8 - hit_k * 5.0, side_sign * lift * 2.4)

	# 2) Mandibles: rhythmic chomp on walk, frantic gnash at <50% HP, wide flinch on hit!
	var jaw_freq: float = 2.0 if _is_half_hp else 1.0
	var jaw_wave: float = 0.5 + 0.5 * sin(walk_phase * jaw_freq)
	var jaw_open: float = (0.10 + 0.24 * jaw_wave if _is_half_hp else 0.04 + 0.15 * jaw_wave) + hit_k * 0.32
	if _joints.has("mandible_l"):
		_joints["mandible_l"].rotation = -jaw_open
		_joints["mandible_l"].position = _joint_base_pos["mandible_l"] + Vector2(-hit_k * 7.5, 0.0)
	if _joints.has("mandible_r"):
		_joints["mandible_r"].rotation = jaw_open
		_joints["mandible_r"].position = _joint_base_pos["mandible_r"] + Vector2(-hit_k * 7.5, 0.0)

	# 3) Torso heave, damaged limp tilt, and crisp hit squash-and-stretch recoil
	var heave_x: float = cos(walk_phase * 2.0) * (2.6 if _is_half_hp else 1.5) - hit_k * 10.5
	var heave_y: float = sin(walk_phase) * (2.8 if _is_half_hp else 1.0)
	var breath: float = sin(_fx_time * (7.5 if _is_half_hp else 3.8)) * (0.032 if _is_half_hp else 0.015)
	_torso_pivot.position = Vector2(heave_x, heave_y)
	_torso_pivot.rotation = limp_lurch + hit_k * 0.07 * sin(_fx_time * 45.0)
	_torso_pivot.scale = Vector2(1.0 + breath - hit_k * 0.11, 1.0 - breath * 0.6 + hit_k * 0.11)

	# 4) Status tint + crisp white-hot hit flash + warm enraged molten shimmer below 50% HP
	var final_mod: Color = status_tint
	if _is_half_hp and not is_frozen:
		var pulse_hot: float = 0.5 + 0.5 * sin(_fx_time * 8.0)
		final_mod = final_mod.lerp(Color(1.16, 0.88, 0.78, final_mod.a), 0.22 * pulse_hot)
	if hit_k > 0.01:
		final_mod = Color(
			lerpf(final_mod.r, 2.2, hit_k),
			lerpf(final_mod.g, 1.75, hit_k),
			lerpf(final_mod.b, 1.25, hit_k),
			final_mod.a
		)
	modulate = final_mod

	# 5) Advance sparks & half-HP smoke/ember emitters
	if _is_half_hp and not is_frozen:
		_smoke_accum += delta
		if _smoke_accum >= 0.16:
			_smoke_accum = 0.0
			_spawn_smoke_puff(Vector2(randf_range(-28.0, 24.0), randf_range(-16.0, 14.0)), 1.0)
			if _sparks.size() < 14 and randf() < 0.65:
				_sparks.append({
					"pos": Vector2(randf_range(-10.0, 22.0), randf_range(-34.0, -14.0)),
					"vel": Vector2(randf_range(-45.0, 25.0), randf_range(-55.0, -10.0)),
					"t": 0.0,
					"max_t": randf_range(0.20, 0.36),
					"size": randf_range(2.0, 3.4),
					"col": Color(1.0, 0.78, 0.25),
				})
	for i in range(_sparks.size() - 1, -1, -1):
		var sp: Dictionary = _sparks[i]
		sp["t"] = float(sp["t"]) + delta
		if float(sp["t"]) >= float(sp["max_t"]):
			_sparks.remove_at(i)
		else:
			sp["pos"] = (sp["pos"] as Vector2) + (sp["vel"] as Vector2) * delta
			sp["vel"] = (sp["vel"] as Vector2) * (1.0 - minf(0.9, delta * 3.8))
	for j in range(_smoke_puffs.size() - 1, -1, -1):
		var sm: Dictionary = _smoke_puffs[j]
		sm["t"] = float(sm["t"]) + delta
		if float(sm["t"]) >= float(sm["max_t"]):
			_smoke_puffs.remove_at(j)
		else:
			sm["pos"] = (sm["pos"] as Vector2) + (sm["vel"] as Vector2) * delta

	if _fx_layer != null and (_is_half_hp or not _sparks.is_empty() or not _smoke_puffs.is_empty() or hit_k > 0.01):
		_fx_layer.queue_redraw()


func _draw_fx_layer() -> void:
	# Soft pulsing molten crack aura when <50% HP
	if _is_half_hp:
		var glow_a: float = 0.16 + 0.12 * (0.5 + 0.5 * sin(_fx_time * 8.5))
		_fx_layer.draw_circle(Vector2(-12.0, -4.0), 22.0, Color(1.0, 0.42, 0.08, glow_a))
		_fx_layer.draw_circle(Vector2(20.0, -10.0), 18.0, Color(1.0, 0.52, 0.12, glow_a * 0.9))
	# Rising dark soot smoke puffs
	for sm in _smoke_puffs:
		var u: float = clampf(float(sm["t"]) / maxf(0.05, float(sm["max_t"])), 0.0, 1.0)
		var rad: float = float(sm["r"]) * (0.65 + u * 1.35)
		var alpha: float = (1.0 - u) * 0.48
		_fx_layer.draw_circle(sm["pos"], rad, Color(0.12, 0.11, 0.13, alpha))
		_fx_layer.draw_circle((sm["pos"] as Vector2) + Vector2(-2.0, -2.0), rad * 0.55, Color(0.32, 0.24, 0.20, alpha * 0.65))
	# Hot impact & damaged-joint sparks
	for sp in _sparks:
		var u2: float = clampf(float(sp["t"]) / maxf(0.05, float(sp["max_t"])), 0.0, 1.0)
		var p: Vector2 = sp["pos"]
		var v: Vector2 = sp["vel"]
		var col: Color = sp["col"]
		col.a = 1.0 - u2
		var tail: Vector2 = p - v.normalized() * (5.0 + float(sp["size"]) * 2.2) * (1.0 - u2 * 0.5)
		_fx_layer.draw_line(tail, p, col, float(sp["size"]) * (1.0 - u2 * 0.4))
		_fx_layer.draw_circle(p, float(sp["size"]) * 0.55, Color(1.0, 0.98, 0.85, col.a))
