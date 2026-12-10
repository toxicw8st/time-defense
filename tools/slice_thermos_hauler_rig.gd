extends SceneTree

## Method-3 Slicer for Replete Carrier: Thermos-Pot (thermos_hauler).
## Real-world archetype: Honeypot Ant Replete (Myrmecocystus) hauling a sloshing stasis-coffee glass thermos.

const SRC_PATH := "res://assets/sprites/enemies/thermos_hauler.png"
const OUT_DIR := "res://assets/sprites/enemies/thermos_hauler_rig"
const QA_OUT := "C:/Users/toxic/.gemini/antigravity/brain/7bd88dae-8e80-43a6-9995-dc80d9a10211/qa_thermos_hauler_rig_pieces.png"

const TORSO_POLY: PackedVector2Array = [
	Vector2(128, 52), Vector2(140, 48), Vector2(158, 48), Vector2(166, 44),
	Vector2(180, 46), Vector2(190, 56), Vector2(180, 67), Vector2(166, 69),
	Vector2(158, 65), Vector2(140, 65), Vector2(128, 61),
]

func _init() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(SRC_PATH))
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width(); var h := src.get_height()
	var cx := w * 0.5; var cy := h * 0.5
	var abs_out := ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_out)
	var meta: Dictionary = {"source": "thermos_hauler.png", "source_w": w, "source_h": h, "center_x": cx, "center_y": cy, "archetype": "honeypot_replete", "parts": {}}
	var specs: Array[Dictionary] = [
		{"key": "torso", "pivot": Vector2(cx, cy)},
		{"key": "abdomen", "pivot": Vector2(130, 56)},
		{"key": "leg_bl", "pivot": Vector2(136, 49)},
		{"key": "leg_ml", "pivot": Vector2(147, 49)},
		{"key": "leg_fl", "pivot": Vector2(157, 50)},
		{"key": "leg_br", "pivot": Vector2(136, 64)},
		{"key": "leg_mr", "pivot": Vector2(147, 64)},
		{"key": "leg_fr", "pivot": Vector2(157, 63)},
		{"key": "antenna_l", "pivot": Vector2(180, 49)},
		{"key": "antenna_r", "pivot": Vector2(180, 64)},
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
	var tdmg: Image = _tint_dmg(Image.load_from_file(abs_out + "/torso.png"))
	tdmg.save_png(abs_out + "/torso_damaged.png")
	var admg: Image = _make_damaged_flask(Image.load_from_file(abs_out + "/abdomen.png"))
	admg.save_png(abs_out + "/abdomen_damaged.png")
	qa_imgs["abdomen_damaged"] = admg
	var jf := FileAccess.open(abs_out + "/rig_meta.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ")); jf.close()
	_save_qa_sheet(qa_imgs)
	print("SLICE_THERMOS_OK parts=%d" % meta["parts"].size())
	quit(0)

func _in_part(pk: String, x: float, y: float) -> bool:
	var in_t := Geometry2D.is_point_in_polygon(Vector2(x, y), TORSO_POLY)
	# Glass thermos flask is a clean sphere centered around (74, 56.5) radius 57 + metal cap x <= 38!
	var in_abd := (Vector2(x - 74.0, y - 56.5).length() <= 56.5) or (x <= 38.0 and y >= 28.0 and y <= 84.0)
	match pk:
		"torso": return in_t
		"abdomen": return in_abd and not in_t
		"leg_bl": return (not in_t) and (not in_abd) and y < 52.0 and x >= 104.0 and x < 143.0
		"leg_ml": return (not in_t) and (not in_abd) and y < 52.0 and x >= 142.0 and x < 155.0
		"leg_fl": return (not in_t) and (not in_abd) and y < 52.0 and x >= 154.0 and x < 188.0 and not (x > 176.0 and y > 34.0)
		"leg_br": return (not in_t) and (not in_abd) and y > 61.0 and x >= 104.0 and x < 143.0
		"leg_mr": return (not in_t) and (not in_abd) and y > 61.0 and x >= 142.0 and x < 155.0
		"leg_fr": return (not in_t) and (not in_abd) and y > 61.0 and x >= 154.0 and x < 188.0 and not (x > 176.0 and y < 79.0)
		"antenna_l": return (not in_t) and x >= 176.0 and y >= 24.0 and y <= 50.0
		"antenna_r": return (not in_t) and x >= 176.0 and y >= 63.0 and y <= 90.0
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
			if c.a >= 0.05: d.set_pixel(x, y, Color(c.r * 0.85, c.g * 0.78, c.b * 0.76, c.a))
	return d

func _make_damaged_flask(clean: Image) -> Image:
	var dmg: Image = clean.duplicate(); var w := dmg.get_width(); var h := dmg.get_height()
	var cracks: Array = [
		[Vector2(44, 42), Vector2(62, 36), Vector2(84, 24), Vector2(106, 30)],
		[Vector2(62, 36), Vector2(78, 54), Vector2(102, 56), Vector2(114, 68)],
		[Vector2(78, 54), Vector2(66, 76), Vector2(46, 86)],
		[Vector2(62, 36), Vector2(48, 56), Vector2(36, 62)],
		[Vector2(84, 24), Vector2(96, 40)],
	]
	for ps in [{"r": 2.0, "c": Color(0.05, 0.14, 0.20, 0.92)}, {"r": 0.95, "c": Color(0.28, 0.96, 1.0, 0.96)}, {"r": 0.45, "c": Color(1.0, 0.98, 0.86, 1.0)}]:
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
