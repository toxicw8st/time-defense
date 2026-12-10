extends SceneTree

## Method-3 Slicer for Bloated Carrier: Grub-Sack (carrier).
## Real-world archetype: Physogastric Termite Queen dragging a pulsing translucent egg-sac abdomen.

const SRC_PATH := "res://assets/sprites/enemies/carrier.png"
const OUT_DIR := "res://assets/sprites/enemies/carrier_rig"
const QA_OUT := "C:/Users/toxic/.gemini/antigravity/brain/7bd88dae-8e80-43a6-9995-dc80d9a10211/qa_carrier_rig_pieces.png"

const TORSO_POLY: PackedVector2Array = [
	Vector2(133, 42), Vector2(146, 39), Vector2(160, 40), Vector2(170, 36),
	Vector2(182, 42), Vector2(191, 50), Vector2(182, 60), Vector2(170, 65),
	Vector2(160, 61), Vector2(146, 62), Vector2(133, 59),
]

func _init() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(SRC_PATH))
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width(); var h := src.get_height()
	var cx := w * 0.5; var cy := h * 0.5
	var abs_out := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_out)
	var meta: Dictionary = {"source": "carrier.png", "source_w": w, "source_h": h, "center_x": cx, "center_y": cy, "archetype": "bloated_carrier", "parts": {}}
	var specs: Array[Dictionary] = [
		{"key": "torso", "pivot": Vector2(cx, cy)},
		{"key": "abdomen", "pivot": Vector2(136, 51)},
		{"key": "leg_bl", "pivot": Vector2(140, 41)},
		{"key": "leg_ml", "pivot": Vector2(151, 41)},
		{"key": "leg_fl", "pivot": Vector2(161, 42)},
		{"key": "leg_br", "pivot": Vector2(140, 60)},
		{"key": "leg_mr", "pivot": Vector2(151, 60)},
		{"key": "leg_fr", "pivot": Vector2(161, 59)},
		{"key": "antenna_l", "pivot": Vector2(178, 43)},
		{"key": "antenna_r", "pivot": Vector2(178, 58)},
	]
	var qa_imgs: Dictionary = {}
	for ps in specs:
		var pk: String = str(ps["key"])
		var full := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			for x in range(w):
				var c := src.get_pixel(x, y)
				if c.a >= 0.05 and _in_part(pk, float(x), float(y)): full.set_pixel(x, y, c)
		_keep_lcc(full)
		meta["parts"][pk] = _crop_save(full, abs_out + "/" + pk + ".png", ps["pivot"], cx, cy)
		qa_imgs[pk] = Image.load_from_file(abs_out + "/" + pk + ".png")
	# Damaged torso + cracked glowing egg-sac abdomen_damaged!
	var tdmg: Image = _tint_dmg(Image.load_from_file(abs_out + "/torso.png"))
	tdmg.save_png(abs_out + "/torso_damaged.png")
	var admg: Image = _make_damaged_abdomen(Image.load_from_file(abs_out + "/abdomen.png"))
	admg.save_png(abs_out + "/abdomen_damaged.png")
	qa_imgs["abdomen_damaged"] = admg
	var jf := FileAccess.open(abs_out + "/rig_meta.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ")); jf.close()
	_save_qa_sheet(qa_imgs)
	print("SLICE_CARRIER_OK parts=%d" % meta["parts"].size())
	quit(0)

func _in_part(pk: String, x: float, y: float) -> bool:
	var in_t := Geometry2D.is_point_in_polygon(Vector2(x, y), TORSO_POLY)
	# Bloated egg sac occupies x < 137 (excluding rear legs sticking out near top-right/bot-right!)
	var in_abd := x <= 137.0 and not (x >= 120.0 and (y < 24.0 or y > 77.0))
	match pk:
		"torso": return in_t
		"abdomen": return in_abd
		"leg_bl": return (not in_t) and (not in_abd) and y < 44.0 and x >= 118.0 and x < 146.0
		"leg_ml": return (not in_t) and (not in_abd) and y < 44.0 and x >= 145.0 and x < 159.0
		"leg_fl": return (not in_t) and (not in_abd) and y < 44.0 and x >= 158.0 and x < 186.0 and not (x > 175.0 and y > 32.0)
		"leg_br": return (not in_t) and (not in_abd) and y > 57.0 and x >= 118.0 and x < 146.0
		"leg_mr": return (not in_t) and (not in_abd) and y > 57.0 and x >= 145.0 and x < 159.0
		"leg_fr": return (not in_t) and (not in_abd) and y > 57.0 and x >= 158.0 and x < 186.0 and not (x > 175.0 and y < 69.0)
		"antenna_l": return (not in_t) and x >= 174.0 and y >= 26.0 and y <= 46.0
		"antenna_r": return (not in_t) and x >= 174.0 and y >= 55.0 and y <= 76.0
	return false

func _keep_lcc(img: Image) -> void:
	var w := img.get_width(); var h := img.get_height()
	var vis := PackedByteArray(); vis.resize(w * h); var best := PackedInt32Array()
	for y in range(h):
		for x in range(w):
			var idx := y * w + x
			if vis[idx] != 0 or img.get_pixel(x, y).a < 0.08: continue
			var comp: Array[int] = [idx]; vis[idx] = 1; var hd := 0
			while hd < comp.size():
				var cur := comp[hd]; hd += 1; var px := cur % w; var py := int(cur / w)
				for n: Vector2i in [Vector2i(px-1,py), Vector2i(px+1,py), Vector2i(px,py-1), Vector2i(px,py+1)]:
					if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h: continue
					var ni: int = n.y * w + n.x
					if vis[ni] == 0 and img.get_pixel(n.x, n.y).a >= 0.08: vis[ni] = 1; comp.append(ni)
			if comp.size() > best.size(): best = PackedInt32Array(comp)
	var keep := PackedByteArray(); keep.resize(w * h)
	for i in best: keep[i] = 1
	for y in range(h):
		for x in range(w):
			if keep[y * w + x] == 0: img.set_pixel(x, y, Color(0, 0, 0, 0))

func _crop_save(img: Image, out_p: String, piv: Vector2, cx: float, cy: float) -> Dictionary:
	var w := img.get_width(); var h := img.get_height()
	var mx0 := w; var my0 := h; var mx1 := -1; var my1 := -1
	for y in range(h):
		for x in range(w):
			if img.get_pixel(x, y).a > 0.05:
				mx0 = mini(mx0, x); my0 = mini(my0, y); mx1 = maxi(mx1, x); my1 = maxi(my1, y)
	mx0 = maxi(0, mx0 - 2); my0 = maxi(0, my0 - 2); mx1 = mini(w - 1, mx1 + 2); my1 = mini(h - 1, my1 + 2)
	var cw := mx1 - mx0 + 1; var ch := my1 - my0 + 1
	img.get_region(Rect2i(mx0, my0, cw, ch)).save_png(out_p)
	return {"w": cw, "h": ch, "pivot_x": piv.x - float(mx0), "pivot_y": piv.y - float(my0), "offset_x": piv.x - cx, "offset_y": piv.y - cy}

func _tint_dmg(clean: Image) -> Image:
	var d: Image = clean.duplicate()
	for y in range(d.get_height()):
		for x in range(d.get_width()):
			var c := d.get_pixel(x, y)
			if c.a >= 0.05: d.set_pixel(x, y, Color(c.r * 0.85, c.g * 0.72, c.b * 0.68, c.a))
	return d

func _make_damaged_abdomen(clean: Image) -> Image:
	var dmg: Image = clean.duplicate(); var w := dmg.get_width(); var h := dmg.get_height()
	for y in range(h):
		for x in range(w):
			var c := dmg.get_pixel(x, y)
			if c.a >= 0.05: dmg.set_pixel(x, y, Color(minf(1.0, c.r * 1.05), c.g * 0.84, c.b * 0.66, c.a))
	var cracks: Array = [
		[Vector2(36, 34), Vector2(58, 48), Vector2(82, 38), Vector2(106, 52)],
		[Vector2(58, 48), Vector2(68, 72), Vector2(94, 78)],
		[Vector2(30, 62), Vector2(52, 56), Vector2(74, 62)],
	]
	for ps in [{"r": 2.2, "c": Color(0.18, 0.04, 0.02, 0.92)}, {"r": 1.15, "c": Color(1.0, 0.46, 0.10, 0.96)}, {"r": 0.50, "c": Color(1.0, 0.94, 0.56, 1.0)}]:
		var rad := float(ps["r"]); var pc: Color = ps["c"]
		for poly in cracks:
			for si in range(poly.size() - 1):
				var a: Vector2 = poly[si]; var b: Vector2 = poly[si + 1]
				var steps := maxi(4, int(ceil(a.distance_to(b) * 2.0)))
				for k in range(steps + 1):
					var pt := a.lerp(b, float(k) / float(steps))
					for oy in range(-3, 4):
						for ox in range(-3, 4):
							var ix := int(round(pt.x)) + ox; var iy := int(round(pt.y)) + oy
							if ix < 0 or iy < 0 or ix >= w or iy >= h: continue
							var bc := dmg.get_pixel(ix, iy)
							if bc.a < 0.25: continue
							var d := Vector2(float(ix) - pt.x, float(iy) - pt.y).length()
							if d <= rad: dmg.set_pixel(ix, iy, bc.lerp(pc, clampf(1.0 - d / maxf(0.2, rad), 0.0, 1.0) * pc.a))
	return dmg

func _save_qa_sheet(qa_imgs: Dictionary) -> void:
	var order := ["torso", "abdomen", "abdomen_damaged", "leg_fl", "leg_ml", "leg_bl", "leg_fr", "leg_mr", "leg_br", "antenna_l", "antenna_r"]
	var sh := Image.create(1080, 280, false, Image.FORMAT_RGBA8); sh.fill(Color(0.08, 0.11, 0.16, 1.0))
	for i in range(order.size()):
		if not qa_imgs.has(order[i]): continue
		var im: Image = qa_imgs[order[i]]
		sh.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i((i % 6) * 180 + int((180 - im.get_width()) * 0.5), int(i / 6) * 140 + int((140 - im.get_height()) * 0.5)))
	sh.save_png(QA_OUT)
