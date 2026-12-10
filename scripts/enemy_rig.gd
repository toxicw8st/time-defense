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
var _part_textures: Dictionary = {}
var _part_meta: Dictionary = {}
var severed_parts: Dictionary = {}
var _flying_debris: Array[Dictionary] = []

const DISMEMBER_THRESHOLDS: Array[Dictionary] = [
	{"hp": 0.65, "part": "leg_fl", "dir": Vector2(0.90, -1.0)},
	{"hp": 0.50, "part": "mandible_l", "dir": Vector2(1.15, -0.85)},
	{"hp": 0.30, "part": "leg_mr", "dir": Vector2(-0.10, 1.0)},
]

const LEG_BIOMECH: Dictionary = {
	"leg_fl": {"amp": 0.36, "bias": 0.08, "ripple": 0.06},
	"leg_fr": {"amp": 0.36, "bias": 0.08, "ripple": 0.06},
	"leg_ml": {"amp": 0.30, "bias": 0.00, "ripple": 0.00},
	"leg_mr": {"amp": 0.30, "bias": 0.00, "ripple": 0.00},
	"leg_bl": {"amp": 0.34, "bias": -0.09, "ripple": -0.06},
	"leg_br": {"amp": 0.34, "bias": -0.09, "ripple": -0.06},
}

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
		_part_textures[pk] = textures[pk]
		_part_meta[pk] = pinfo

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


func _sever_part(part_key: String, launch_dir: Vector2) -> void:
	if severed_parts.has(part_key) or not _joints.has(part_key):
		return
	severed_parts[part_key] = true
	var jnt: Node2D = _joints[part_key]
	var cur_pos: Vector2 = jnt.position
	var cur_rot: float = jnt.rotation
	jnt.visible = false
	var tex: Texture2D = _part_textures.get(part_key, null)
	var pinfo: Dictionary = _part_meta.get(part_key, {})
	if tex != null:
		var dir_n: Vector2 = launch_dir.normalized()
		var spd: float = randf_range(135.0, 180.0)
		_flying_debris.append({
			"tex": tex,
			"piv": Vector2(float(pinfo.get("pivot_x", 0.0)), float(pinfo.get("pivot_y", 0.0))),
			"pos": cur_pos,
			"vel": dir_n * spd + Vector2(randf_range(-22.0, 22.0), randf_range(-22.0, 22.0)),
			"rot": cur_rot,
			"spin": (randf_range(5.5, 9.5)) * (-1.0 if dir_n.y < 0.0 else 1.0),
			"t": 0.0,
			"max_t": 0.85,
		})
	# Burst of sparks + dark oil/ichor spray from the snapped socket!
	for i in range(9):
		if _sparks.size() >= 24:
			break
		var a: float = launch_dir.angle() + randf_range(-0.95, 0.95)
		var sp_spd: float = randf_range(55.0, 155.0)
		_sparks.append({
			"pos": cur_pos,
			"vel": Vector2(cos(a) * sp_spd, sin(a) * sp_spd),
			"t": 0.0,
			"max_t": randf_range(0.22, 0.44),
			"size": randf_range(2.4, 4.4),
			"col": Color(1.0, 0.86, 0.34) if (i % 2 == 0) else Color(1.0, 0.36, 0.08),
		})
	_spawn_smoke_puff(cur_pos, 1.15)


func _restore_all_parts() -> void:
	severed_parts.clear()
	_flying_debris.clear()
	_half_hp_burst_done = false
	for pk in _joints.keys():
		(_joints[pk] as Node2D).visible = true


static func _eval_beetle_stride(phase_01: float, duty: float = 0.58) -> Vector2:
	# Returns Vector2(forward_pos [-1..+1], lift [0..1]):
	# - Stance (0..duty): foot planted on ground, linear push backward (+1 -> -1) so claw does not slip!
	# - Swing (duty..1): foot lifted off rock, smooth outward-bowed arc forward (-1 -> +1).
	var p: float = fposmod(phase_01, 1.0)
	if p < duty:
		var u_s: float = p / duty
		return Vector2(1.0 - 2.0 * u_s, 0.0)
	var u_w: float = (p - duty) / (1.0 - duty)
	var ease_w: float = u_w * u_w * (3.0 - 2.0 * u_w)
	return Vector2(-1.0 + 2.0 * ease_w, sin(u_w * PI))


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
	if hp_ratio > 0.90 and not severed_parts.is_empty():
		_restore_all_parts()
	for d_rule in DISMEMBER_THRESHOLDS:
		if hp_ratio <= float(d_rule["hp"]):
			_sever_part(str(d_rule["part"]), d_rule["dir"])

	var now_half: bool = (hp_ratio <= 0.50)
	if now_half != _is_half_hp:
		_is_half_hp = now_half
		_torso_sprite.texture = _tex_torso_damaged if _is_half_hp else _tex_torso_clean
		if _is_half_hp and not _half_hp_burst_done:
			_trigger_half_hp_crack()

	var missing_legs: int = (1 if severed_parts.has("leg_fl") else 0) + (1 if severed_parts.has("leg_mr") else 0)

	if not is_frozen:
		_fx_time += delta
		var dir_sign: float = -1.0 if is_rewinding else 1.0
		# Walk phase in cycles/sec (~1.05 Hz heavy beetle stride, slightly ragged when missing legs)
		var cycles_per_sec: float = (1.18 if _is_half_hp else 1.02) * clampf(move_speed_ratio, 0.12, 2.6)
		walk_phase += delta * cycles_per_sec * dir_sign

	if _hit_timer > 0.0:
		_hit_timer = maxf(0.0, _hit_timer - delta)

	# Normalized hit recoil curve (sharp snap out -> smooth ease-out spring return)
	var hit_k: float = 0.0
	if _hit_timer > 0.0 and _hit_max_timer > 0.0:
		var u: float = _hit_timer / _hit_max_timer
		hit_k = u * u * _hit_strength

	# 1) Biologically accurate alternating tripod gait (β=0.58 stance/swing, correct top/bottom signs!)
	# Top legs (LEFT, y<0): +rotation swings tip FORWARD (+X). Bottom legs (RIGHT, y>0): -rotation swings tip FORWARD (+X).
	var ml_push: float = 0.0
	var mr_push: float = 0.0
	for lk in LEG_KEYS:
		if not _joints.has(lk) or severed_parts.has(lk):
			continue
		var jnt: Node2D = _joints[lk]
		var in_group_a: bool = TRIPOD_A.has(lk)
		var is_left: bool = LEFT_LEGS.has(lk)
		var bm: Dictionary = LEG_BIOMECH.get(lk, {"amp": 0.32, "bias": 0.0, "ripple": 0.0})
		var cycle_p: float = walk_phase + (0.0 if in_group_a else 0.5) + float(bm["ripple"])
		var st: Vector2 = _eval_beetle_stride(cycle_p, 0.58)
		var fwd_pos: float = st.x # +1 = anterior reach, -1 = posterior push end
		var lift: float = st.y    # 0 = planted on ground, 1 = peak swing lift
		if lk == "leg_ml":
			ml_push = -fwd_pos if lift <= 0.01 else 0.0
		elif lk == "leg_mr":
			mr_push = -fwd_pos if lift <= 0.01 else 0.0

		var fwd_rot_sign: float = 1.0 if is_left else -1.0
		var outward_sign: float = -1.0 if is_left else 1.0
		var amp: float = float(bm["amp"]) * (1.10 if missing_legs > 0 else 1.0)
		var angle_val: float = (fwd_pos * amp + float(bm["bias"])) * fwd_rot_sign
		# Slight defensive brace backward on hit
		var brace_rot: float = -fwd_rot_sign * hit_k * 0.16
		jnt.rotation = angle_val + brace_rot
		# Leg extends slightly outward as it arcs up over the rock during swing, compresses when pushing
		var len_sc: float = 1.0 + lift * 0.095 - hit_k * 0.04
		jnt.scale = Vector2(len_sc, 1.0 + lift * 0.04)
		var base_p: Vector2 = _joint_base_pos[lk]
		jnt.position = base_p + Vector2(fwd_pos * 3.4 - hit_k * 5.0, outward_sign * lift * 4.2)

	# 2) Mandibles: rhythmic chomp on walk, frantic single-jaw snap when top mandible is blown off!
	var jaw_rad: float = walk_phase * TAU
	var jaw_freq: float = 1.6 if _is_half_hp else 0.85
	var jaw_wave: float = 0.5 + 0.5 * sin(jaw_rad * jaw_freq)
	var jaw_open: float = (0.10 + 0.24 * jaw_wave if _is_half_hp else 0.04 + 0.14 * jaw_wave) + hit_k * 0.32
	if _joints.has("mandible_l") and not severed_parts.has("mandible_l"):
		_joints["mandible_l"].rotation = -jaw_open
		_joints["mandible_l"].position = _joint_base_pos["mandible_l"] + Vector2(-hit_k * 7.5, 0.0)
	if _joints.has("mandible_r") and not severed_parts.has("mandible_r"):
		_joints["mandible_r"].rotation = jaw_open
		_joints["mandible_r"].position = _joint_base_pos["mandible_r"] + Vector2(-hit_k * 7.5, 0.0)

	# 3) Realistic beetle body yaw (sways slightly toward pushing mid-leg; stronger asymmetric limp when missing legs!)
	var yaw_wave: float = (ml_push - mr_push) * 0.032
	var limp_bias: float = (-0.055 if missing_legs == 1 else (0.045 * sin(walk_phase * TAU) if missing_legs >= 2 else 0.0))
	var limp_lurch: float = yaw_wave + limp_bias + (sin(walk_phase * TAU) * (0.055 if missing_legs >= 2 else 0.025))
	var heave_x: float = cos(walk_phase * TAU * 2.0) * (2.4 if missing_legs > 0 else 1.2) - hit_k * 10.5
	var heave_y: float = sin(walk_phase * TAU) * (3.6 if missing_legs >= 2 else (2.0 if missing_legs == 1 else 0.9))
	var breath: float = sin(_fx_time * (7.5 if _is_half_hp else 3.8)) * (0.032 if _is_half_hp else 0.014)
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

	# 5) Advance sparks, smoke & tumbling severed limb debris
	if (_is_half_hp or not severed_parts.is_empty()) and not is_frozen:
		_smoke_accum += delta
		var emit_interval: float = 0.14 if _is_half_hp else 0.28
		if _smoke_accum >= emit_interval:
			_smoke_accum = 0.0
			if _is_half_hp:
				_spawn_smoke_puff(Vector2(randf_range(-28.0, 24.0), randf_range(-16.0, 14.0)), 1.0)
			# Spark directly out of every severed empty limb socket!
			for sk_part in severed_parts.keys():
				if _sparks.size() < 18 and _joint_base_pos.has(sk_part) and randf() < 0.72:
					var sp_orig: Vector2 = _joint_base_pos[sk_part]
					var out_y: float = -1.0 if sp_orig.y < 0.0 else 1.0
					_sparks.append({
						"pos": sp_orig,
						"vel": Vector2(randf_range(-42.0, 32.0), out_y * randf_range(28.0, 72.0)),
						"t": 0.0,
						"max_t": randf_range(0.18, 0.34),
						"size": randf_range(2.0, 3.4),
						"col": Color(1.0, 0.78, 0.24),
					})
	for d_i in range(_flying_debris.size() - 1, -1, -1):
		var db: Dictionary = _flying_debris[d_i]
		db["t"] = float(db["t"]) + delta
		if float(db["t"]) >= float(db["max_t"]):
			_flying_debris.remove_at(d_i)
		else:
			db["pos"] = (db["pos"] as Vector2) + (db["vel"] as Vector2) * delta
			db["vel"] = (db["vel"] as Vector2) * (1.0 - minf(0.85, delta * 2.4))
			db["rot"] = float(db["rot"]) + float(db["spin"]) * delta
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

	if _fx_layer != null and (_is_half_hp or not severed_parts.is_empty() or not _sparks.is_empty() or not _smoke_puffs.is_empty() or not _flying_debris.is_empty() or hit_k > 0.01):
		_fx_layer.queue_redraw()


func _draw_fx_layer() -> void:
	# Charred glowing stubs at every severed leg/mandible socket!
	for sk_part in severed_parts.keys():
		if not _joint_base_pos.has(sk_part):
			continue
		var sp: Vector2 = _joint_base_pos[sk_part]
		var ember: float = 0.55 + 0.45 * sin(_fx_time * 14.0 + sp.x)
		_fx_layer.draw_circle(sp, 6.5, Color(0.08, 0.05, 0.04, 0.92))
		_fx_layer.draw_circle(sp, 3.6, Color(1.0, 0.42, 0.08, 0.75 * ember))
		_fx_layer.draw_circle(sp, 1.8, Color(1.0, 0.92, 0.55, 0.90 * ember))
	# Tumbling severed painted limbs spinning off into the rock!
	for db in _flying_debris:
		var u_d: float = clampf(float(db["t"]) / maxf(0.05, float(db["max_t"])), 0.0, 1.0)
		var alpha_d: float = clampf(1.0 - maxf(0.0, (u_d - 0.55) / 0.45), 0.0, 1.0)
		var tex_d: Texture2D = db["tex"]
		var piv_d: Vector2 = db["piv"]
		var pos_d: Vector2 = db["pos"]
		var rot_d: float = float(db["rot"])
		_fx_layer.draw_set_transform(pos_d, rot_d, Vector2.ONE * (1.0 - u_d * 0.15))
		_fx_layer.draw_texture(tex_d, -piv_d, Color(0.85, 0.80, 0.78, alpha_d))
	_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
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
