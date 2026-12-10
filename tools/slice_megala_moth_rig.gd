extends SceneTree

## Headless Godot Method-3 Slicer for Wave 40 Boss: Megala-Moth.
## Slices the clean single-source painting (256x256 RGBA8) into 10 pivot-anchored pieces:
##   torso, torso_damaged (shattered lunchbox glass + chrono arcs),
##   wing_fl, wing_fr, wing_bl, wing_br, mandible_l, mandible_r, antenna_l, antenna_r
## Also overwrites assets/sprites/enemies/megala_moth.png with the clean full portrait (for Codex/Inspector).

const SRC_PATH := "C:/Users/toxic/.gemini/antigravity/brain/7bd88dae-8e80-43a6-9995-dc80d9a10211/scratch/moth_clean_256.png"
const OUT_DIR := "res://assets/sprites/enemies/megala_moth_rig"
const PORTRAIT_OUT := "res://assets/sprites/enemies/megala_moth.png"
const QA_OUT := "C:/Users/toxic/.gemini/antigravity/brain/7bd88dae-8e80-43a6-9995-dc80d9a10211/qa_moth_rig_pieces.png"

const TORSO_POLY: PackedVector2Array = [
	Vector2(50, 128), Vector2(68, 108), Vector2(96, 98), Vector2(118, 93),
	Vector2(158, 93), Vector2(178, 99), Vector2(198, 106), Vector2(211, 118),
	Vector2(213, 128), Vector2(211, 138), Vector2(198, 150), Vector2(178, 157),
	Vector2(158, 163), Vector2(118, 163), Vector2(96, 158), Vector2(68, 148),
]

func _init() -> void:
	var src := Image.load_from_file(SRC_PATH)
	if src == null or src.is_empty():
		push_error("Failed to load " + SRC_PATH)
		quit(1)
		return
	src.convert(Image.FORMAT_RGBA8)
	var w: int = src.get_width()
	var h: int = src.get_height()
	var cx: float = w * 0.5
	var cy: float = h * 0.5
	var abs_out: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_out)
	# Update clean full-wing Codex/Inspector portrait too!
	src.save_png(ProjectSettings.globalize_path(PORTRAIT_OUT))

	var meta: Dictionary = {
		"source": "megala_moth.png",
		"source_w": w,
		"source_h": h,
		"center_x": cx,
		"center_y": cy,
		"archetype": "winged_moth",
		"parts": {},
	}

	var part_specs: Array[Dictionary] = [
		{"key": "torso", "pivot": Vector2(cx, cy), "keep_lcc": true},
		{"key": "wing_fl", "pivot": Vector2(168, 100), "keep_lcc": true},
		{"key": "wing_fr", "pivot": Vector2(168, 156), "keep_lcc": true},
		{"key": "wing_bl", "pivot": Vector2(118, 104), "keep_lcc": true},
		{"key": "wing_br", "pivot": Vector2(118, 152), "keep_lcc": true},
		{"key": "antenna_l", "pivot": Vector2(206, 114), "keep_lcc": true},
		{"key": "antenna_r", "pivot": Vector2(206, 142), "keep_lcc": true},
		{"key": "mandible_l", "pivot": Vector2(211, 120), "keep_lcc": true},
		{"key": "mandible_r", "pivot": Vector2(211, 136), "keep_lcc": true},
	]

	var qa_imgs: Dictionary = {}
	for ps in part_specs:
		var pk: String = str(ps["key"])
		if pk == "wing_fr":
			# Mirror the clean top front-left wing vertically for crisp front-wing symmetry!
			var fl_info: Dictionary = meta["parts"]["wing_fl"]
			var fr_img: Image = (qa_imgs["wing_fl"] as Image).duplicate()
			fr_img.flip_y()
			# Subtle lower-side directional shading so top-left lighting stays natural
			for fy in range(fr_img.get_height()):
				for fx in range(fr_img.get_width()):
					var fc: Color = fr_img.get_pixel(fx, fy)
					if fc.a < 0.05: continue
					if fc.b < 0.65: # keep cyan energy veins equally bright
						fc = Color(fc.r * 0.94, fc.g * 0.94, fc.b * 0.95, fc.a)
						fr_img.set_pixel(fx, fy, fc)
			fr_img.save_png(abs_out + "/wing_fr.png")
			meta["parts"]["wing_fr"] = {
				"w": int(fl_info["w"]),
				"h": int(fl_info["h"]),
				"pivot_x": float(fl_info["pivot_x"]),
				"pivot_y": float(fl_info["h"]) - 1.0 - float(fl_info["pivot_y"]),
				"offset_x": float(fl_info["offset_x"]),
				"offset_y": -float(fl_info["offset_y"]),
			}
			qa_imgs["wing_fr"] = fr_img
			continue
		var full_part := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			for x in range(w):
				var c: Color = src.get_pixel(x, y)
				if c.a < 0.05:
					continue
				if _pixel_in_part(pk, float(x), float(y)):
					full_part.set_pixel(x, y, c)
		if bool(ps["keep_lcc"]):
			_keep_largest_component(full_part)
		var info: Dictionary = _crop_and_save(full_part, abs_out + "/" + pk + ".png", ps["pivot"], cx, cy)
		meta["parts"][pk] = info
		qa_imgs[pk] = Image.load_from_file(abs_out + "/" + pk + ".png")

	# Composite symmetrical full-wing Codex/Inspector portrait onto megala_moth.png!
	var portrait := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for pk_p in ["wing_bl", "wing_br", "wing_fl", "wing_fr", "antenna_l", "antenna_r", "mandible_l", "mandible_r", "torso"]:
		var pi: Dictionary = meta["parts"][pk_p]
		var pim: Image = qa_imgs[pk_p]
		var dx_p: int = int(round(cx + float(pi["offset_x"]) - float(pi["pivot_x"])))
		var dy_p: int = int(round(cy + float(pi["offset_y"]) - float(pi["pivot_y"])))
		portrait.blend_rect(pim, Rect2i(0, 0, pim.get_width(), pim.get_height()), Vector2i(dx_p, dy_p))
	portrait.save_png(ProjectSettings.globalize_path(PORTRAIT_OUT))

	# Procedural <50% HP cracked Chrono-Lunchbox torso (3-pass: char -> cyan/amber glow -> white-hot core!)
	var torso_img := Image.load_from_file(abs_out + "/torso.png")
	var dmg_img: Image = _make_damaged_torso(torso_img, meta["parts"]["torso"])
	dmg_img.save_png(abs_out + "/torso_damaged.png")
	qa_imgs["torso_damaged"] = dmg_img

	var jf := FileAccess.open(abs_out + "/rig_meta.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  "))
	jf.close()
	_save_qa_sheet(qa_imgs)
	print("SLICE_MEGALA_MOTH_OK parts=%d" % meta["parts"].size())
	quit(0)

func _pixel_in_part(pk: String, x: float, y: float) -> bool:
	var in_torso: bool = Geometry2D.is_point_in_polygon(Vector2(x, y), TORSO_POLY)
	# Smooth diagonal dividers between rear amber wings and front cyan wings
	var top_div_x: float = 124.0 - (96.0 - y) * 0.34
	var bot_div_x: float = 124.0 - (y - 160.0) * 0.45
	# Clean diagonal divider between antennae and front wing leading copper spars
	var top_ant_y: float = 104.0 - (x - 196.0) * 0.65
	var bot_ant_y: float = 152.0 + (x - 196.0) * 0.65
	match pk:
		"torso":
			return in_torso
		"wing_fl":
			if y > 102.0: return false
			if x < top_div_x: return false
			if x > 194.0 and y > top_ant_y: return false
			return (not in_torso) or (y < 99.0 and x >= 126.0 and x <= 174.0)
		"wing_fr":
			if y < 154.0: return false
			if x < bot_div_x: return false
			if x > 194.0 and y < bot_ant_y: return false
			return (not in_torso) or (y > 157.0 and x >= 126.0 and x <= 174.0)
		"wing_bl":
			if y > 104.0: return false
			if x >= top_div_x: return false
			return (not in_torso) or (y < 102.0 and x >= 94.0 and x <= 122.0)
		"wing_br":
			if y < 152.0: return false
			if x >= bot_div_x: return false
			return (not in_torso) or (y > 154.0 and x >= 94.0 and x <= 122.0)
		"antenna_l":
			return (not in_torso) and x >= 198.0 and x <= 242.0 and y >= 80.0 and y <= 112.0 and y >= top_ant_y and not (x >= 209.0 and y >= 110.0)
		"antenna_r":
			return (not in_torso) and x >= 198.0 and x <= 242.0 and y >= 144.0 and y <= 176.0 and y <= bot_ant_y
		"mandible_l":
			return (not in_torso) and x >= 208.0 and x <= 246.0 and y >= 112.0 and y <= 128.0
		"mandible_r":
			return (not in_torso) and x >= 208.0 and x <= 246.0 and y > 128.0 and y <= 145.0
	return false

func _keep_largest_component(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var vis := PackedByteArray()
	vis.resize(w * h)
	var best: PackedInt32Array = PackedInt32Array()
	for y in range(h):
		for x in range(w):
			var idx: int = y * w + x
			if vis[idx] != 0 or img.get_pixel(x, y).a < 0.08:
				continue
			var comp: Array[int] = [idx]
			vis[idx] = 1
			var head: int = 0
			while head < comp.size():
				var cur: int = comp[head]
				head += 1
				var px: int = cur % w
				var py: int = int(cur / w)
				for n in [Vector2i(px - 1, py), Vector2i(px + 1, py), Vector2i(px, py - 1), Vector2i(px, py + 1)]:
					if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h: continue
					var ni: int = n.y * w + n.x
					if vis[ni] == 0 and img.get_pixel(n.x, n.y).a >= 0.08:
						vis[ni] = 1
						comp.append(ni)
			if comp.size() > best.size():
				best = PackedInt32Array(comp)
	var keep := PackedByteArray()
	keep.resize(w * h)
	for idx in best:
		keep[idx] = 1
	for y in range(h):
		for x in range(w):
			if keep[y * w + x] == 0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))

func _crop_and_save(img: Image, out_path: String, pivot: Vector2, cx: float, cy: float) -> Dictionary:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var min_x: int = w
	var min_y: int = h
	var max_x: int = -1
	var max_y: int = -1
	for y in range(h):
		for x in range(w):
			if img.get_pixel(x, y).a > 0.05:
				if x < min_x: min_x = x
				if y < min_y: min_y = y
				if x > max_x: max_x = x
				if y > max_y: max_y = y
	if max_x < min_x:
		min_x = 0; min_y = 0; max_x = 1; max_y = 1
	min_x = maxi(0, min_x - 2)
	min_y = maxi(0, min_y - 2)
	max_x = mini(w - 1, max_x + 2)
	max_y = mini(h - 1, max_y + 2)
	var cw: int = max_x - min_x + 1
	var ch: int = max_y - min_y + 1
	var cropped := img.get_region(Rect2i(min_x, min_y, cw, ch))
	cropped.save_png(out_path)
	return {
		"w": cw,
		"h": ch,
		"pivot_x": pivot.x - float(min_x),
		"pivot_y": pivot.y - float(min_y),
		"offset_x": pivot.x - cx,
		"offset_y": pivot.y - cy,
	}

func _make_damaged_torso(clean: Image, tinfo: Dictionary) -> Image:
	var dmg: Image = clean.duplicate()
	var w: int = dmg.get_width()
	var h: int = dmg.get_height()
	var px0: float = float(tinfo["pivot_x"])
	var py0: float = float(tinfo["pivot_y"])
	# Darken/scorch armor slightly and shift lunchbox glass core to overheated critical glow
	for y in range(h):
		for x in range(w):
			var c: Color = dmg.get_pixel(x, y)
			if c.a < 0.05: continue
			var dx: float = float(x) - px0
			var dy: float = float(y) - py0
			var d_core: float = Vector2(dx - 8.0, dy).length()
			if d_core < 26.0 and c.b > 0.42:
				# Overloaded flickering turquoise/amber core window!
				c = c.lerp(Color(0.35, 1.0, 1.0, c.a), 0.35)
			else:
				c = Color(c.r * 0.82, c.g * 0.77, c.b * 0.76, c.a)
			dmg.set_pixel(x, y, c)
	# 3-pass layered jagged shatter cracks radiating from the glass lunchbox core & bronze plating!
	var cracks: Array = [
		[Vector2(8, -1), Vector2(14, -7), Vector2(19, -5), Vector2(26, -15), Vector2(34, -18)],
		[Vector2(14, -7), Vector2(10, -16), Vector2(15, -23)],
		[Vector2(8, 1), Vector2(15, 6), Vector2(18, 13), Vector2(27, 15), Vector2(36, 20)],
		[Vector2(7, 0), Vector2(-3, -6), Vector2(-9, -4), Vector2(-18, -12), Vector2(-28, -15)],
		[Vector2(7, 1), Vector2(-4, 7), Vector2(-12, 11), Vector2(-22, 9), Vector2(-33, 15)],
		[Vector2(-26, -4), Vector2(-36, 1), Vector2(-44, -3), Vector2(-55, 2)],
		[Vector2(33, -2), Vector2(41, 3), Vector2(49, -1), Vector2(56, -7)],
	]
	var passes: Array = [
		{"rad": 1.9, "col": Color(0.05, 0.09, 0.13, 0.92)},
		{"rad": 0.95, "col": Color(0.22, 0.94, 1.0, 0.95)},
		{"rad": 0.45, "col": Color(1.0, 0.96, 0.72, 1.0)},
	]
	for ps in passes:
		var rad: float = float(ps["rad"])
		var pcol: Color = ps["col"]
		for poly in cracks:
			for si in range(poly.size() - 1):
				var a: Vector2 = poly[si] + Vector2(px0, py0)
				var b: Vector2 = poly[si + 1] + Vector2(px0, py0)
				var steps: int = maxi(4, int(ceil(a.distance_to(b) * 2.0)))
				for k in range(steps + 1):
					var pt: Vector2 = a.lerp(b, float(k) / float(steps))
					for oy in range(-3, 4):
						for ox in range(-3, 4):
							var ix: int = int(round(pt.x)) + ox
							var iy: int = int(round(pt.y)) + oy
							if ix < 0 or iy < 0 or ix >= w or iy >= h: continue
							var base_c: Color = dmg.get_pixel(ix, iy)
							if base_c.a < 0.25: continue
							var dist: float = Vector2(float(ix) - pt.x, float(iy) - pt.y).length()
							if dist <= rad:
								var t_blend: float = clampf(1.0 - dist / maxf(0.2, rad), 0.0, 1.0)
								dmg.set_pixel(ix, iy, base_c.lerp(pcol, t_blend * pcol.a))
	return dmg

func _save_qa_sheet(qa_imgs: Dictionary) -> void:
	var order: Array[String] = ["torso", "torso_damaged", "wing_fl", "wing_fr", "wing_bl", "wing_br", "mandible_l", "mandible_r", "antenna_l", "antenna_r"]
	var sheet := Image.create(1000, 440, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.08, 0.11, 0.16, 1.0))
	for i in range(order.size()):
		var k: String = order[i]
		if not qa_imgs.has(k): continue
		var im: Image = qa_imgs[k]
		var col: int = i % 5
		var row: int = int(i / 5)
		var ox: int = col * 200 + int((200 - im.get_width()) * 0.5)
		var oy: int = row * 220 + int((220 - im.get_height()) * 0.5)
		sheet.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i(ox, oy))
	sheet.save_png(QA_OUT)
