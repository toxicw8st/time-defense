extends SceneTree

## Slices assets/sprites/enemies/juggernaut.png into clean Method-3 articulated cutout pieces:
## torso, torso_damaged (<50% HP), 6 legs (fl/ml/bl/fr/mr/br), and 2 mandibles (l/r),
## plus rig_meta.json with exact socket/pivot coordinates and a visual QA contact sheet.

const SRC_PATH: String = "res://assets/sprites/enemies/juggernaut.png"
const OUT_DIR: String = "res://assets/sprites/enemies/juggernaut_rig"
const QA_PATH: String = "C:/Users/toxic/.gemini/antigravity/brain/7bd88dae-8e80-43a6-9995-dc80d9a10211/qa_jugg_rig_pieces.png"

func _init() -> void:
	call_deferred("_run")

func _poly_contains(pt: Vector2, poly: PackedVector2Array) -> bool:
	return Geometry2D.is_point_in_polygon(pt, poly)

func _keep_largest_component(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var visited := PackedByteArray()
	visited.resize(w * h)
	var best_pixels: Array[int] = []
	for y in range(h):
		for x in range(w):
			var idx: int = y * w + x
			if visited[idx] != 0 or img.get_pixel(x, y).a <= 0.04:
				continue
			var comp: Array[int] = []
			var q: Array[int] = [idx]
			visited[idx] = 1
			var head: int = 0
			while head < q.size():
				var cur: int = q[head]
				head += 1
				comp.append(cur)
				var cx: int = cur % w
				var cy: int = int(cur / w)
				for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = cx + dir.x
					var ny: int = cy + dir.y
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					var nidx: int = ny * w + nx
					if visited[nidx] == 0 and img.get_pixel(nx, ny).a > 0.04:
						visited[nidx] = 1
						q.append(nidx)
			if comp.size() > best_pixels.size():
				best_pixels = comp
	var keep := PackedByteArray()
	keep.resize(w * h)
	for p in best_pixels:
		keep[p] = 1
	for y in range(h):
		for x in range(w):
			if keep[y * w + x] == 0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))


func _extract_poly(src: Image, poly: PackedVector2Array, pivot_in_src: Vector2, out_path: String) -> Dictionary:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var tmp := Image.create(w, h, false, Image.FORMAT_RGBA8)
	tmp.fill(Color(0, 0, 0, 0))
	for y in range(h):
		for x in range(w):
			var c: Color = src.get_pixel(x, y)
			if c.a <= 0.04:
				continue
			if _poly_contains(Vector2(float(x) + 0.5, float(y) + 0.5), poly):
				tmp.set_pixel(x, y, c)
	_keep_largest_component(tmp)
	var min_x: int = w
	var min_y: int = h
	var max_x: int = -1
	var max_y: int = -1
	for y in range(h):
		for x in range(w):
			if tmp.get_pixel(x, y).a > 0.04:
				if x < min_x: min_x = x
				if y < min_y: min_y = y
				if x > max_x: max_x = x
				if y > max_y: max_y = y
	var pad: int = 2
	min_x = maxi(0, min_x - pad)
	min_y = maxi(0, min_y - pad)
	max_x = mini(w - 1, max_x + pad)
	max_y = mini(h - 1, max_y + pad)
	var cw: int = maxi(1, max_x - min_x + 1)
	var ch: int = maxi(1, max_y - min_y + 1)
	var cropped := Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	cropped.fill(Color(0, 0, 0, 0))
	cropped.blit_rect(tmp, Rect2i(min_x, min_y, cw, ch), Vector2i.ZERO)
	cropped.save_png(ProjectSettings.globalize_path(out_path))
	return {
		"w": cw,
		"h": ch,
		"pivot_x": pivot_in_src.x - float(min_x),
		"pivot_y": pivot_in_src.y - float(min_y),
		"offset_x": pivot_in_src.x - float(w) * 0.5,
		"offset_y": pivot_in_src.y - float(h) * 0.5,
		"img": cropped,
	}

func _paint_crack_pass(img: Image, segs: Array, rad: float, col: Color, blend_w: float) -> void:
	var r_i: int = int(ceil(rad))
	for seg in segs:
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var steps: int = int(ceil(a.distance_to(b) * 2.5))
		for i in range(steps + 1):
			var p: Vector2 = a.lerp(b, float(i) / float(maxi(1, steps)))
			var cx: int = int(round(p.x))
			var cy: int = int(round(p.y))
			for dy in range(-r_i, r_i + 1):
				for dx in range(-r_i, r_i + 1):
					var px: int = cx + dx
					var py: int = cy + dy
					if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
						continue
					var orig: Color = img.get_pixel(px, py)
					if orig.a < 0.35:
						continue
					var d: float = Vector2(float(dx), float(dy)).length()
					if d <= rad:
						var fall: float = clampf(1.0 - (d / maxf(0.1, rad)) * 0.45, 0.25, 1.0)
						img.set_pixel(px, py, orig.lerp(col, blend_w * fall))


func _make_damaged_torso(torso_img: Image, out_path: String) -> Image:
	var dmg: Image = torso_img.duplicate()
	var w: int = dmg.get_width()
	var h: int = dmg.get_height()
	# 1) Intensify glowing orange furnace slits + subtle battle-scorch darkening on carapace
	for y in range(h):
		for x in range(w):
			var c: Color = dmg.get_pixel(x, y)
			if c.a < 0.15:
				continue
			if c.r > 0.72 and c.g > 0.50 and c.b < 0.22:
				dmg.set_pixel(x, y, Color(minf(1.0, c.r * 1.25), minf(1.0, c.g * 1.22), minf(1.0, c.b + 0.20), c.a))
			else:
				var scorch: float = 0.14 if x < int(w * 0.72) else 0.06
				dmg.set_pixel(x, y, Color(c.r * (1.0 - scorch), c.g * (1.0 - scorch * 1.25), c.b * (1.0 - scorch * 1.4), c.a))
	# 2) Layered 3-pass jagged molten fissures (organic crooked fracture lines -> scorch halo -> molten glow -> fine core)
	var cracks: Array = [
		[Vector2(w * 0.34, h * 0.27), Vector2(w * 0.37, h * 0.34)],
		[Vector2(w * 0.37, h * 0.34), Vector2(w * 0.41, h * 0.39)],
		[Vector2(w * 0.41, h * 0.39), Vector2(w * 0.39, h * 0.48)],
		[Vector2(w * 0.39, h * 0.48), Vector2(w * 0.36, h * 0.54)],
		[Vector2(w * 0.41, h * 0.39), Vector2(w * 0.46, h * 0.41)],
		[Vector2(w * 0.46, h * 0.41), Vector2(w * 0.50, h * 0.45)],
		[Vector2(w * 0.60, h * 0.22), Vector2(w * 0.65, h * 0.27)],
		[Vector2(w * 0.65, h * 0.27), Vector2(w * 0.67, h * 0.35)],
		[Vector2(w * 0.67, h * 0.35), Vector2(w * 0.73, h * 0.31)],
		[Vector2(w * 0.67, h * 0.35), Vector2(w * 0.64, h * 0.47)],
		[Vector2(w * 0.54, h * 0.68), Vector2(w * 0.61, h * 0.73)],
		[Vector2(w * 0.61, h * 0.73), Vector2(w * 0.67, h * 0.71)],
		[Vector2(w * 0.67, h * 0.71), Vector2(w * 0.73, h * 0.66)],
	]
	_paint_crack_pass(dmg, cracks, 2.8, Color(0.08, 0.05, 0.04, 1.0), 0.82)
	_paint_crack_pass(dmg, cracks, 1.35, Color(1.0, 0.38, 0.04, 1.0), 0.92)
	_paint_crack_pass(dmg, cracks, 0.65, Color(1.0, 0.96, 0.58, 1.0), 1.0)
	dmg.save_png(ProjectSettings.globalize_path(out_path))
	return dmg

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var src: Image = Image.load_from_file(ProjectSettings.globalize_path(SRC_PATH))
	src.convert(Image.FORMAT_RGBA8)
	var w: int = src.get_width()
	var h: int = src.get_height()

	# Exact polygon masks measured from 208x174 jugg_grid.png (limbs overlap torso by 5px inside socket so joints never detach!)
	var poly_torso := PackedVector2Array([
		Vector2(0, 74), Vector2(18, 60), Vector2(46, 53), Vector2(78, 53), Vector2(91, 49),
		Vector2(107, 51), Vector2(126, 53), Vector2(146, 56), Vector2(150, 72),
		Vector2(166, 75), Vector2(166, 99), Vector2(150, 102),
		Vector2(146, 118), Vector2(126, 121), Vector2(107, 123), Vector2(91, 125),
		Vector2(78, 121), Vector2(46, 121), Vector2(18, 114), Vector2(0, 100),
	])
	var poly_leg_bl := PackedVector2Array([Vector2(10, 14), Vector2(72, 14), Vector2(82, 55), Vector2(68, 55), Vector2(56, 46), Vector2(10, 42)])
	var poly_leg_ml := PackedVector2Array([Vector2(56, 0), Vector2(106, 0), Vector2(104, 52), Vector2(88, 52), Vector2(72, 26)])
	var poly_leg_fl := PackedVector2Array([Vector2(106, 12), Vector2(166, 12), Vector2(166, 44), Vector2(124, 54), Vector2(108, 54)])
	var poly_leg_br := PackedVector2Array([Vector2(10, 132), Vector2(56, 128), Vector2(68, 119), Vector2(82, 119), Vector2(72, 162), Vector2(10, 162)])
	var poly_leg_mr := PackedVector2Array([Vector2(72, 148), Vector2(88, 122), Vector2(104, 122), Vector2(106, 174), Vector2(56, 174)])
	var poly_leg_fr := PackedVector2Array([Vector2(108, 120), Vector2(124, 120), Vector2(166, 130), Vector2(166, 164), Vector2(106, 164)])
	var poly_mand_l := PackedVector2Array([Vector2(142, 46), Vector2(208, 46), Vector2(208, 86), Vector2(167, 86), Vector2(164, 74), Vector2(144, 74)])
	var poly_mand_r := PackedVector2Array([Vector2(144, 100), Vector2(164, 100), Vector2(167, 88), Vector2(208, 88), Vector2(208, 128), Vector2(142, 128)])

	var specs: Dictionary = {
		"torso": {"poly": poly_torso, "piv": Vector2(float(w) * 0.5, float(h) * 0.5)},
		"leg_bl": {"poly": poly_leg_bl, "piv": Vector2(74.0, 55.0)},
		"leg_ml": {"poly": poly_leg_ml, "piv": Vector2(96.0, 52.0)},
		"leg_fl": {"poly": poly_leg_fl, "piv": Vector2(114.0, 54.0)},
		"leg_br": {"poly": poly_leg_br, "piv": Vector2(74.0, 119.0)},
		"leg_mr": {"poly": poly_leg_mr, "piv": Vector2(96.0, 122.0)},
		"leg_fr": {"poly": poly_leg_fr, "piv": Vector2(114.0, 120.0)},
		"mandible_l": {"poly": poly_mand_l, "piv": Vector2(151.0, 65.0)},
		"mandible_r": {"poly": poly_mand_r, "piv": Vector2(151.0, 109.0)},
	}
	var meta: Dictionary = {"source_w": w, "source_h": h, "parts": {}}
	var imgs: Dictionary = {}
	for k in specs.keys():
		var res: Dictionary = _extract_poly(src, specs[k]["poly"], specs[k]["piv"], "%s/%s.png" % [OUT_DIR, k])
		imgs[k] = res["img"]
		res.erase("img")
		meta["parts"][k] = res

	var dmg_img: Image = _make_damaged_torso(imgs["torso"], "%s/torso_damaged.png" % OUT_DIR)
	var jf := FileAccess.open(ProjectSettings.globalize_path("%s/rig_meta.json" % OUT_DIR), FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "\t"))
	jf.close()

	# Build visual QA sheet: [Original] [Torso Clean] [Torso <50% Damaged] + row of all 8 limbs!
	var qa := Image.create(720, 340, false, Image.FORMAT_RGBA8)
	qa.fill(Color(0.07, 0.10, 0.15, 1.0))
	qa.blend_rect(src, Rect2i(0, 0, w, h), Vector2i(14, 14))
	var ti: Image = imgs["torso"]
	qa.blend_rect(ti, Rect2i(0, 0, ti.get_width(), ti.get_height()), Vector2i(250, 44))
	qa.blend_rect(dmg_img, Rect2i(0, 0, dmg_img.get_width(), dmg_img.get_height()), Vector2i(465, 44))
	var lx: int = 16
	for lk in ["leg_bl", "leg_ml", "leg_fl", "leg_br", "leg_mr", "leg_fr", "mandible_l", "mandible_r"]:
		var li: Image = imgs[lk]
		qa.blend_rect(li, Rect2i(0, 0, li.get_width(), li.get_height()), Vector2i(lx, 215))
		lx += li.get_width() + 14
	qa.save_png(QA_PATH)
	print("JUGG_RIG_SLICED parts=%d qa=%s" % [specs.size(), QA_PATH])
	quit(0)
