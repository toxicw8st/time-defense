extends RefCounted
class_name SpriteLibrary

## Central texture & pivot registry for all 51 custom TimeDefense sprites
## (7 base towers, 28 combined towers, 10 enemies, 5 structures, 1 guide portrait).
## Gracefully falls back to null if an asset is missing so procedural vectors can render instead.

const ROOT: String = "res://assets/sprites/"
const META_PATH: String = "res://assets/sprites/sprite_pivots.json"

static var _textures: Dictionary = {}
static var _anim_sheets_cache: Dictionary = {}
static var _icon_cache: Dictionary = {}
static var _meta: Dictionary = {}
static var _meta_loaded: bool = false


static func _ensure_meta() -> void:
	if _meta_loaded:
		return
	_meta_loaded = true
	if not FileAccess.file_exists(META_PATH):
		return
	var f := FileAccess.open(META_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_meta = parsed


static func _load_tex(res_path: String) -> Texture2D:
	if _textures.has(res_path):
		return _textures[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		var loaded = ResourceLoader.load(res_path)
		if loaded is Texture2D:
			tex = loaded
	if tex == null and FileAccess.file_exists(res_path):
		var img := Image.new()
		if img.load(ProjectSettings.globalize_path(res_path)) == OK:
			tex = ImageTexture.create_from_image(img)
	_textures[res_path] = tex
	return tex


static func get_tower_texture(tower_type: String) -> Texture2D:
	var file_key: String = tower_type.replace("+", "_")
	return _load_tex(ROOT + "towers/" + file_key + ".png")


static func get_tower_meta(tower_type: String) -> Dictionary:
	_ensure_meta()
	var k: String = "tower:" + tower_type
	if _meta.has(k):
		return _meta[k]
	return {"pivot_x": 0.5, "pivot_y": 0.5, "base_h_ratio": 1.0, "radial": false}


## Returns two-layer animated sprite-sheet info (stationary base sheet + rotating turret sheet)
## when a tower has `<key>_base_sheet.png` and `<key>_turret_sheet.png` registered/present.
## Returns an empty Dictionary if the tower uses the standard single-sprite renderer.
static func get_tower_anim_sheets(tower_type: String) -> Dictionary:
	if _anim_sheets_cache.has(tower_type):
		return _anim_sheets_cache[tower_type]
	_ensure_meta()
	var file_key: String = tower_type.replace("+", "_")
	var meta_key: String = "tower_anim:" + tower_type
	var cfg: Dictionary = _meta.get(meta_key, {}) if _meta.has(meta_key) else {}
	var base_path: String = str(cfg.get("base_path", ROOT + "towers/" + file_key + "_base_sheet.png"))
	var turret_path: String = str(cfg.get("turret_path", ROOT + "towers/" + file_key + "_turret_sheet.png"))
	if not (ResourceLoader.exists(base_path) or FileAccess.file_exists(base_path)):
		_anim_sheets_cache[tower_type] = {}
		return {}
	if not (ResourceLoader.exists(turret_path) or FileAccess.file_exists(turret_path)):
		_anim_sheets_cache[tower_type] = {}
		return {}
	var base_tex: Texture2D = _load_tex(base_path)
	var turret_tex: Texture2D = _load_tex(turret_path)
	if base_tex == null or turret_tex == null:
		_anim_sheets_cache[tower_type] = {}
		return {}
	var info: Dictionary = {
		"base_tex": base_tex,
		"turret_tex": turret_tex,
		"base_hframes": int(cfg.get("base_hframes", 4)),
		"base_vframes": int(cfg.get("base_vframes", 1)),
		"turret_hframes": int(cfg.get("turret_hframes", 5)),
		"turret_vframes": int(cfg.get("turret_vframes", 4)),
		"cell_w": int(cfg.get("cell_w", 256)),
		"cell_h": int(cfg.get("cell_h", 256)),
		"pivot_x": float(cfg.get("pivot_x", 0.398)),
		"pivot_y": float(cfg.get("pivot_y", 0.5)),
		"pedestal_ratio": float(cfg.get("pedestal_ratio", 0.734)),
		"is_twin_barrel": bool(cfg.get("is_twin_barrel", true)),
		"is_radial": bool(cfg.get("is_radial", false)),
		"pre_fire_ignite": bool(cfg.get("pre_fire_ignite", false)),
		"fire_anim_max_dur": float(cfg.get("fire_anim_max_dur", 0.34)),
		"recoil_px": float(cfg.get("recoil_px", 2.8)),
		"rank_thresholds": cfg.get("rank_thresholds", [0, 3, 7, 12]),
	}
	_anim_sheets_cache[tower_type] = info
	return info


## Maps a tower's total upgrade ranks (+ apex tier bonus) to upgrade visual row 0..3 (Mk-I .. Mk-IV).
static func compute_tier_row(levels: Dictionary, apex_tier: int = 0, thresholds: Array = [0, 3, 7, 12]) -> int:
	var total_ranks: int = int(levels.get("damage", 0)) + int(levels.get("range", 0)) + int(levels.get("fire_rate", 0)) + apex_tier * 5
	var row: int = 0
	for i in range(thresholds.size()):
		if total_ranks >= int(thresholds[i]):
			row = i
	return clampi(row, 0, maxi(0, thresholds.size() - 1))


static func get_enemy_texture(enemy_type: String) -> Texture2D:
	return _load_tex(ROOT + "enemies/" + enemy_type + ".png")


static func get_structure_texture(struct_key: String) -> Texture2D:
	return _load_tex(ROOT + "structures/" + struct_key + ".png")


static func get_character_texture(char_key: String) -> Texture2D:
	return _load_tex(ROOT + "characters/" + char_key + ".png")


static func get_planet_background(planet_id: String) -> Texture2D:
	if planet_id == "":
		return null
	for ext in [".jpg", ".png"]:
		var p: String = "res://assets/maps/" + planet_id + ext
		if ResourceLoader.exists(p) or FileAccess.file_exists(p):
			return _load_tex(p)
	return null


## Draws a texture centered around `pivot_norm` at `center`, rotated by `angle` radians.
## Preserves any parent `_draw()` translation passed via `restore_offset` (e.g. map screen shake).
static func draw_sprite_oriented(
	canvas: CanvasItem,
	tex: Texture2D,
	center: Vector2,
	angle: float,
	draw_size: Vector2,
	pivot_norm: Vector2 = Vector2(0.5, 0.5),
	modulate: Color = Color.WHITE,
	restore_offset: Vector2 = Vector2.ZERO,
	scale_mult: Vector2 = Vector2.ONE
) -> void:
	if tex == null or draw_size.x <= 0.0 or draw_size.y <= 0.0:
		return
	canvas.draw_set_transform(center + restore_offset, angle, scale_mult)
	var rect := Rect2(-draw_size * pivot_norm, draw_size)
	canvas.draw_texture_rect(tex, rect, false, modulate)
	canvas.draw_set_transform(restore_offset, 0.0, Vector2.ONE)


## Computes aspect-preserving draw size for a tower so its circular/octagonal pedestal
## consistently fills `pedestal_px` while long barrels extend naturally beyond the pad.
static func compute_tower_draw_size(tex: Texture2D, meta: Dictionary, pedestal_px: float = 36.0, max_width_px: float = 64.0) -> Vector2:
	if tex == null:
		return Vector2(pedestal_px, pedestal_px)
	var tw: float = maxf(1.0, float(tex.get_width()))
	var th: float = maxf(1.0, float(tex.get_height()))
	var base_h_ratio: float = clampf(float(meta.get("base_h_ratio", 1.0)), 0.72, 1.0)
	var target_h: float = pedestal_px / base_h_ratio
	var scale_f: float = target_h / th
	var draw_w: float = tw * scale_f
	var draw_h: float = th * scale_f
	if draw_w > max_width_px:
		var clamp_s: float = max_width_px / draw_w
		draw_w *= clamp_s
		draw_h *= clamp_s
	return Vector2(draw_w, draw_h)


const HUD_ICON_ALIASES: Dictionary = {
	"reinforced_shots": "damage",
	"extended_optics": "range",
	"rapid_cycling": "fire_rate",
	"combine": "fuse",
	"fuse_towers": "fuse",
}


## Loads a custom painted die-cut HUD icon from res://assets/sprites/icons/<key>.png
## without wrapping it in a dark circular badge plate.
static func get_hud_icon(kind: String, icon_size: int = 24) -> ImageTexture:
	var resolved: String = str(HUD_ICON_ALIASES.get(kind, kind))
	if resolved.is_empty() or resolved.contains("+"):
		return null
	var cache_key: String = "hud:%s:%d" % [resolved, icon_size]
	if _icon_cache.has(cache_key):
		return _icon_cache[cache_key]
	var tex: Texture2D = _load_tex(ROOT + "icons/" + resolved + ".png")
	if tex == null:
		_icon_cache[cache_key] = null
		return null
	var src_img: Image = tex.get_image()
	if src_img == null or src_img.is_empty():
		_icon_cache[cache_key] = null
		return null
	var copy_img: Image = src_img.duplicate()
	copy_img.convert(Image.FORMAT_RGBA8)
	if copy_img.get_width() != icon_size or copy_img.get_height() != icon_size:
		copy_img.resize(icon_size, icon_size, Image.INTERPOLATE_LANCZOS)
	var out_tex := ImageTexture.create_from_image(copy_img)
	_icon_cache[cache_key] = out_tex
	return out_tex


## Loads a custom painted die-cut tower upgrade icon from
## res://assets/sprites/icons/upgrades/<icon_key>.png (base towers + bespoke fusion icons).
static func get_upgrade_icon(tower_type: String, track_key: String, tier: int, icon_size: int = 24) -> ImageTexture:
	var clamped_tier: int = clampi(tier, 1, 5)
	var ab_script = load("res://data/tower_abilities.gd")
	var icon_key: String = ab_script.get_tier_icon_key(tower_type, track_key, clamped_tier) if ab_script != null else ("%s_%s_%d" % [tower_type.split("+")[0], track_key, clamped_tier])
	var cache_key: String = "upg:%s:%d" % [icon_key, icon_size]
	if _icon_cache.has(cache_key):
		return _icon_cache[cache_key]
	var tex: Texture2D = _load_tex("%sicons/upgrades/%s.png" % [ROOT, icon_key])
	if tex == null:
		_icon_cache[cache_key] = null
		return null
	var src_img: Image = tex.get_image()
	if src_img == null or src_img.is_empty():
		_icon_cache[cache_key] = null
		return null
	var copy_img: Image = src_img.duplicate()
	copy_img.convert(Image.FORMAT_RGBA8)
	if copy_img.get_width() != icon_size or copy_img.get_height() != icon_size:
		copy_img.resize(icon_size, icon_size, Image.INTERPOLATE_LANCZOS)
	var out_tex := ImageTexture.create_from_image(copy_img)
	_icon_cache[cache_key] = out_tex
	return out_tex


## Crisp transparent square portrait for BTD6 shop tiles, Upgrade Drawer, and Upgrade Tree Codex.
static func get_tower_portrait(kind: String, icon_size: int = 64) -> ImageTexture:
	var cache_key: String = "portrait:%s:%d" % [kind, icon_size]
	if _icon_cache.has(cache_key):
		return _icon_cache[cache_key]
	var tex: Texture2D = null
	if kind == "refinery":
		tex = get_structure_texture("refinery")
	elif Balance.TOWERS.has(kind):
		tex = get_tower_texture(kind)
	if tex == null:
		_icon_cache[cache_key] = null
		return null
	var src_img: Image = tex.get_image()
	if src_img == null or src_img.is_empty():
		_icon_cache[cache_key] = null
		return null
	var copy_img: Image = src_img.duplicate()
	copy_img.convert(Image.FORMAT_RGBA8)
	var sw: int = copy_img.get_width()
	var sh: int = copy_img.get_height()
	var pad: int = maxi(2, int(round(float(icon_size) * 0.06)))
	var inner: float = float(icon_size - pad * 2)
	var sc: float = inner / float(maxi(1, maxi(sw, sh)))
	var nw: int = maxi(1, int(round(float(sw) * sc)))
	var nh: int = maxi(1, int(round(float(sh) * sc)))
	copy_img.resize(nw, nh, Image.INTERPOLATE_LANCZOS)
	var out_img := Image.create(icon_size, icon_size, false, Image.FORMAT_RGBA8)
	out_img.fill(Color(0, 0, 0, 0))
	out_img.blend_rect(copy_img, Rect2i(0, 0, nw, nh), Vector2i((icon_size - nw) / 2, (icon_size - nh) / 2))
	var out_tex := ImageTexture.create_from_image(out_img)
	_icon_cache[cache_key] = out_tex
	return out_tex


## Builds a crisp cached UI badge thumbnail from any custom sprite texture.
static func get_ui_badge_icon(kind: String, icon_size: int = 28) -> ImageTexture:
	var hud_icon: ImageTexture = get_hud_icon(kind, icon_size)
	if hud_icon != null:
		return hud_icon
	var cache_key: String = "%s:%d" % [kind, icon_size]
	if _icon_cache.has(cache_key):
		return _icon_cache[cache_key]

	var tex: Texture2D = null
	if kind in ["blaster", "mortar", "laser", "slow", "railgun", "annihilator", "relay"] or kind.contains("+"):
		tex = get_tower_texture(kind)
	elif Balance.ENEMIES.has(kind):
		tex = get_enemy_texture(kind)
	elif kind in ["manipulator", "efficient_manipulator"]:
		tex = get_structure_texture("chrono_manipulator")
	elif kind in ["hive_breaker", "hive_destroyer"]:
		tex = get_structure_texture("hive_destroyer")
	elif kind == "refinery":
		tex = get_structure_texture("refinery")

	if tex == null:
		return null
	var src_img: Image = tex.get_image()
	if src_img == null or src_img.is_empty():
		return null

	var img := Image.create(icon_size, icon_size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var half: float = float(icon_size) * 0.5
	var r_outer: float = half - 0.5
	for y in range(icon_size):
		for x in range(icon_size):
			var dx: float = (float(x) + 0.5) - half
			var dy: float = (float(y) + 0.5) - half
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= r_outer:
				if d >= r_outer - 1.3:
					img.set_pixel(x, y, Color(0.28, 0.42, 0.60, 0.85))
				else:
					img.set_pixel(x, y, Color(0.06, 0.09, 0.14, 0.90))

	var copy_img: Image = src_img.duplicate()
	copy_img.convert(Image.FORMAT_RGBA8)
	var sw: int = copy_img.get_width()
	var sh: int = copy_img.get_height()
	var inner_max: float = float(icon_size - 4)
	var sc: float = inner_max / float(maxi(1, maxi(sw, sh)))
	var nw: int = maxi(1, int(round(float(sw) * sc)))
	var nh: int = maxi(1, int(round(float(sh) * sc)))
	copy_img.resize(nw, nh, Image.INTERPOLATE_LANCZOS)
	var ox: int = (icon_size - nw) / 2
	var oy: int = (icon_size - nh) / 2
	img.blend_rect(copy_img, Rect2i(0, 0, nw, nh), Vector2i(ox, oy))

	var out_tex := ImageTexture.create_from_image(img)
	_icon_cache[cache_key] = out_tex
	return out_tex


static var _drone_sprite_cache: Dictionary = {}

static func get_drone_sprite(tower_type: String) -> Texture2D:
	if _drone_sprite_cache.has(tower_type):
		return _drone_sprite_cache[tower_type]
	var safe_k: String = tower_type.replace("+", "_")
	var p: String = "res://assets/sprites/drones/drone_%s.png" % safe_k
	var tex: Texture2D = null
	if ResourceLoader.exists(p):
		var res = load(p)
		if res is Texture2D:
			tex = res
	elif ResourceLoader.exists("res://assets/sprites/drones/drone_annihilator.png"):
		var fb = load("res://assets/sprites/drones/drone_annihilator.png")
		if fb is Texture2D:
			tex = fb
	_drone_sprite_cache[tower_type] = tex
	return tex
