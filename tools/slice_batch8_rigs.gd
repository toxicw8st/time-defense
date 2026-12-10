extends SceneTree

## Headless Godot Method-3 Batch Slicer for the Final 8 Aliens (completing 17/17):
##   crawler (Gnawer), rusher (Zip-Wing), blitzer (Silver-Dash), stutter_hopper (Trap-Skipper),
##   stalker (Ghost-Nymph), rust_belcher (Rust-Popper), mender (Mold-Nurse), conduit (Dish-Drummer).

const QA_DIR := "C:/Users/toxic/.gemini/antigravity/brain/7bd88dae-8e80-43a6-9995-dc80d9a10211/scratch"

func _init() -> void:
	for id in ["crawler", "rusher", "blitzer", "stutter_hopper", "stalker", "rust_belcher", "mender", "conduit"]:
		_slice_enemy(id)
	print("SLICE_BATCH8_ALL_OK")
	quit(0)

func _slice_enemy(id: String) -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/enemies/%s.png" % id))
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width(); var h := src.get_height()
	var cx := w * 0.5; var cy := h * 0.5
	var abs_out := ProjectSettings.globalize_path("res://assets/sprites/enemies/%s_rig" % id)
	DirAccess.make_dir_recursive_absolute(abs_out)
	var cfg: Dictionary = _get_cfg(id, cx, cy)
	var meta: Dictionary = {
		"source": "%s.png" % id, "source_w": w, "source_h": h,
		"center_x": cx, "center_y": cy, "archetype": str(cfg["archetype"]), "parts": {},
	}
	var qa_imgs: Dictionary = {}
	for ps in cfg["specs"]:
		var pk: String = str(ps["key"])
		var full := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			for x in range(w):
				var c := src.get_pixel(x, y)
				if c.a >= 0.05 and _in_part(id, pk, float(x), float(y), cfg["torso"]):
					full.set_pixel(x, y, c)
		_keep_lcc(full)
		meta["parts"][pk] = _crop_save(full, abs_out + "/" + pk + ".png", ps["pivot"], cx, cy)
		qa_imgs[pk] = Image.load_from_file(abs_out + "/" + pk + ".png")
	var dmg_t: Image = _make_damaged(Image.load_from_file(abs_out + "/torso.png"), meta["parts"]["torso"], cfg["cracks"], cfg["palette"], bool(cfg.get("tint_only_torso", false)))
	dmg_t.save_png(abs_out + "/torso_damaged.png")
	qa_imgs["torso_damaged"] = dmg_t
	if meta["parts"].has("abdomen"):
		var dmg_a: Image = _make_damaged(Image.load_from_file(abs_out + "/abdomen.png"), {"pivot_x": 0.0, "pivot_y": 0.0}, cfg["abd_cracks"], cfg["palette"], false)
		dmg_a.save_png(abs_out + "/abdomen_damaged.png")
		qa_imgs["abdomen_damaged"] = dmg_a
	var jf := FileAccess.open(abs_out + "/rig_meta.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ")); jf.close()
	print("SLICE_OK %s parts=%d" % [id, meta["parts"].size()])

func _get_cfg(id: String, cx: float, cy: float) -> Dictionary:
	match id:
		"crawler":
			return {
				"archetype": "worker_termite",
				"torso": PackedVector2Array([Vector2(2,51),Vector2(14,32),Vector2(38,25),Vector2(60,29),Vector2(74,38),Vector2(84,33),Vector2(94,38),Vector2(108,29),Vector2(124,35),Vector2(132,51),Vector2(124,67),Vector2(108,73),Vector2(94,64),Vector2(84,69),Vector2(74,64),Vector2(60,74),Vector2(38,78),Vector2(14,71)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"leg_bl","pivot":Vector2(54,29)}, {"key":"leg_ml","pivot":Vector2(74,38)}, {"key":"leg_fl","pivot":Vector2(89,35)},
					{"key":"leg_br","pivot":Vector2(54,74)}, {"key":"leg_mr","pivot":Vector2(74,65)}, {"key":"leg_fr","pivot":Vector2(89,68)},
					{"key":"antenna_l","pivot":Vector2(124,37)}, {"key":"antenna_r","pivot":Vector2(124,65)}, {"key":"mandible_l","pivot":Vector2(128,45)}, {"key":"mandible_r","pivot":Vector2(128,57)},
				],
				"cracks": [[Vector2(-38,-6),Vector2(-20,4),Vector2(-4,-6)],[Vector2(-20,4),Vector2(-10,14)],[Vector2(24,-4),Vector2(40,4)]],
				"palette": [Color(0.16,0.06,0.02,0.92), Color(0.95,0.48,0.12,0.95), Color(1.0,0.90,0.52,1.0)],
			}
		"rusher":
			return {
				"archetype": "alate_flier",
				"torso": PackedVector2Array([Vector2(14,59),Vector2(30,50),Vector2(98,50),Vector2(114,48),Vector2(132,50),Vector2(142,59),Vector2(132,68),Vector2(114,70),Vector2(98,68),Vector2(30,68)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"wing_fl","pivot":Vector2(102,51)}, {"key":"wing_fr","pivot":Vector2(102,67)},
					{"key":"leg_fl","pivot":Vector2(114,49)}, {"key":"leg_fr","pivot":Vector2(114,69)}, {"key":"antenna_l","pivot":Vector2(138,54)}, {"key":"antenna_r","pivot":Vector2(138,64)},
				],
				"cracks": [[Vector2(-28,-2),Vector2(-8,4),Vector2(16,-3)],[Vector2(22,2),Vector2(42,-2)]],
				"palette": [Color(0.14,0.06,0.02,0.92), Color(1.0,0.68,0.18,0.95), Color(1.0,0.95,0.65,1.0)],
			}
		"blitzer":
			return {
				"archetype": "silver_sprinter",
				"torso": PackedVector2Array([Vector2(4,73),Vector2(20,57),Vector2(46,56),Vector2(62,67),Vector2(72,63),Vector2(104,63),Vector2(114,57),Vector2(132,59),Vector2(140,73),Vector2(132,87),Vector2(114,89),Vector2(104,83),Vector2(72,83),Vector2(62,79),Vector2(46,90),Vector2(20,89)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"leg_bl","pivot":Vector2(68,65)}, {"key":"leg_ml","pivot":Vector2(82,63)}, {"key":"leg_fl","pivot":Vector2(97,63)},
					{"key":"leg_br","pivot":Vector2(68,81)}, {"key":"leg_mr","pivot":Vector2(82,83)}, {"key":"leg_fr","pivot":Vector2(97,83)},
					{"key":"antenna_l","pivot":Vector2(134,62)}, {"key":"antenna_r","pivot":Vector2(134,84)}, {"key":"mandible_l","pivot":Vector2(138,67)}, {"key":"mandible_r","pivot":Vector2(138,79)},
				],
				"cracks": [[Vector2(-48,-4),Vector2(-30,6),Vector2(-14,-4)],[Vector2(2,0),Vector2(18,5),Vector2(42,-4)]],
				"palette": [Color(0.06,0.14,0.20,0.92), Color(0.28,0.92,1.0,0.96), Color(0.95,1.0,1.0,1.0)],
			}
		"stutter_hopper":
			return {
				"archetype": "trap_jaw_ant",
				"torso": PackedVector2Array([Vector2(2,78),Vector2(20,64),Vector2(48,66),Vector2(62,72),Vector2(76,68),Vector2(98,69),Vector2(104,63),Vector2(126,64),Vector2(134,78),Vector2(126,93),Vector2(104,94),Vector2(98,88),Vector2(76,89),Vector2(62,85),Vector2(48,91),Vector2(20,93)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"leg_bl","pivot":Vector2(62,70)}, {"key":"leg_ml","pivot":Vector2(74,68)}, {"key":"leg_fl","pivot":Vector2(86,69)},
					{"key":"leg_br","pivot":Vector2(62,87)}, {"key":"leg_mr","pivot":Vector2(74,89)}, {"key":"leg_fr","pivot":Vector2(86,88)},
					{"key":"mandible_l","pivot":Vector2(124,64)}, {"key":"mandible_r","pivot":Vector2(124,93)}, {"key":"antenna_l","pivot":Vector2(132,71)}, {"key":"antenna_r","pivot":Vector2(132,86)},
				],
				"cracks": [[Vector2(-52,-4),Vector2(-32,6),Vector2(-16,-4)],[Vector2(0,0),Vector2(20,-6),Vector2(38,6)]],
				"palette": [Color(0.05,0.12,0.18,0.92), Color(0.22,0.94,1.0,0.96), Color(0.94,1.0,1.0,1.0)],
			}
	return _get_cfg_part2(id, cx, cy)

func _get_cfg_part2(id: String, cx: float, cy: float) -> Dictionary:
	match id:
		"stalker":
			return {
				"archetype": "ghost_ambusher",
				"torso": PackedVector2Array([Vector2(2,57),Vector2(22,38),Vector2(58,34),Vector2(78,42),Vector2(96,42),Vector2(112,44),Vector2(124,42),Vector2(138,57),Vector2(124,72),Vector2(112,70),Vector2(96,72),Vector2(78,72),Vector2(58,80),Vector2(22,76)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"leg_bl","pivot":Vector2(72,40)}, {"key":"leg_ml","pivot":Vector2(90,42)}, {"key":"leg_fl","pivot":Vector2(106,44)},
					{"key":"leg_br","pivot":Vector2(72,74)}, {"key":"leg_mr","pivot":Vector2(90,72)}, {"key":"leg_fr","pivot":Vector2(106,70)},
					{"key":"antenna_l","pivot":Vector2(134,44)}, {"key":"antenna_r","pivot":Vector2(134,70)},
				],
				"cracks": [[Vector2(-44,-6),Vector2(-26,6),Vector2(-8,-4)],[Vector2(8,-4),Vector2(26,6),Vector2(44,-4)]],
				"palette": [Color(0.06,0.12,0.22,0.92), Color(0.28,0.94,1.0,0.96), Color(0.96,1.0,1.0,1.0)],
			}
		"rust_belcher":
			return {
				"archetype": "rust_bomber", "tint_only_torso": true,
				"torso": PackedVector2Array([Vector2(90,56),Vector2(104,52),Vector2(124,52),Vector2(134,49),Vector2(150,53),Vector2(158,63),Vector2(150,74),Vector2(134,78),Vector2(124,75),Vector2(104,75),Vector2(90,71)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"abdomen","pivot":Vector2(91,63)},
					{"key":"leg_bl","pivot":Vector2(94,54)}, {"key":"leg_ml","pivot":Vector2(104,52)}, {"key":"leg_fl","pivot":Vector2(116,52)},
					{"key":"leg_br","pivot":Vector2(94,73)}, {"key":"leg_mr","pivot":Vector2(104,75)}, {"key":"leg_fr","pivot":Vector2(116,75)},
					{"key":"antenna_l","pivot":Vector2(148,53)}, {"key":"antenna_r","pivot":Vector2(148,74)},
				],
				"cracks": [],
				"abd_cracks": [[Vector2(24,36),Vector2(46,48),Vector2(68,38)],[Vector2(46,48),Vector2(54,68),Vector2(72,72)],[Vector2(20,58),Vector2(40,56)]],
				"palette": [Color(0.18,0.06,0.02,0.94), Color(1.0,0.52,0.10,0.96), Color(1.0,0.96,0.45,1.0)],
			}
		"mender":
			return {
				"archetype": "mold_nurse",
				"torso": PackedVector2Array([Vector2(2,71),Vector2(20,42),Vector2(56,31),Vector2(96,33),Vector2(118,46),Vector2(134,48),Vector2(152,71),Vector2(134,94),Vector2(118,96),Vector2(96,109),Vector2(56,111),Vector2(20,100)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"leg_bl","pivot":Vector2(60,32)}, {"key":"leg_ml","pivot":Vector2(94,34)}, {"key":"leg_fl","pivot":Vector2(116,44)},
					{"key":"leg_br","pivot":Vector2(60,110)}, {"key":"leg_mr","pivot":Vector2(94,108)}, {"key":"leg_fr","pivot":Vector2(116,98)},
					{"key":"antenna_l","pivot":Vector2(144,58)}, {"key":"antenna_r","pivot":Vector2(144,84)},
				],
				"cracks": [[Vector2(-24,-10),Vector2(-6,4),Vector2(14,-12),Vector2(28,4)],[Vector2(-6,4),Vector2(4,20),Vector2(22,16)]],
				"palette": [Color(0.04,0.16,0.06,0.94), Color(0.24,0.98,0.42,0.96), Color(0.90,1.0,0.75,1.0)],
			}
		"conduit":
			return {
				"archetype": "dish_drummer",
				"torso": PackedVector2Array([Vector2(2,75),Vector2(24,54),Vector2(66,52),Vector2(82,48),Vector2(118,50),Vector2(134,53),Vector2(156,56),Vector2(168,75),Vector2(156,94),Vector2(134,97),Vector2(118,100),Vector2(82,102),Vector2(66,98),Vector2(24,96)]),
				"specs": [
					{"key":"torso","pivot":Vector2(cx,cy)}, {"key":"leg_bl","pivot":Vector2(72,52)}, {"key":"leg_ml","pivot":Vector2(98,49)}, {"key":"leg_fl","pivot":Vector2(122,52)},
					{"key":"leg_br","pivot":Vector2(72,98)}, {"key":"leg_mr","pivot":Vector2(98,101)}, {"key":"leg_fr","pivot":Vector2(122,98)},
					{"key":"antenna_l","pivot":Vector2(158,58)}, {"key":"antenna_r","pivot":Vector2(158,92)}, {"key":"mandible_l","pivot":Vector2(166,68)}, {"key":"mandible_r","pivot":Vector2(166,82)},
				],
				"cracks": [[Vector2(-48,-4),Vector2(-28,6),Vector2(-10,-4)],[Vector2(2,-14),Vector2(16,2),Vector2(30,-10)],[Vector2(16,2),Vector2(26,16)]],
				"palette": [Color(0.05,0.12,0.18,0.94), Color(0.24,0.94,1.0,0.96), Color(0.96,1.0,1.0,1.0)],
			}
	return {}

func _in_part(id: String, pk: String, x: float, y: float, tpoly: PackedVector2Array) -> bool:
	var in_t := Geometry2D.is_point_in_polygon(Vector2(x, y), tpoly)
	if pk == "torso": return in_t
	match id:
		"crawler":
			match pk:
				"leg_bl": return (not in_t) and y < 44.0 and x < 62.0
				"leg_ml": return (not in_t) and y < 44.0 and x >= 62.0 and x < 84.0
				"leg_fl": return (not in_t) and y < 42.0 and x >= 84.0 and x < 120.0
				"leg_br": return (not in_t) and y > 60.0 and x < 62.0
				"leg_mr": return (not in_t) and y > 60.0 and x >= 62.0 and x < 84.0
				"leg_fr": return (not in_t) and y > 62.0 and x >= 84.0 and x < 120.0
				"antenna_l": return (not in_t) and x >= 120.0 and y < 42.0
				"antenna_r": return (not in_t) and x >= 120.0 and y > 61.0
				"mandible_l": return (not in_t) and x >= 126.0 and y >= 40.0 and y <= 51.0
				"mandible_r": return (not in_t) and x >= 126.0 and y > 51.0 and y <= 63.0
		"rusher":
			match pk:
				"wing_fl": return (not in_t) and y < 52.0 and x < 109.0 and not (x > 90.0 and y < 38.0)
				"wing_fr": return (not in_t) and y > 66.0 and x < 109.0 and not (x > 90.0 and y > 80.0)
				"leg_fl": return (not in_t) and y < 51.0 and x >= 108.0 and x < 140.0
				"leg_fr": return (not in_t) and y > 67.0 and x >= 108.0 and x < 140.0
				"antenna_l": return (not in_t) and x >= 136.0 and y < 59.0
				"antenna_r": return (not in_t) and x >= 136.0 and y >= 59.0
		"blitzer":
			match pk:
				"leg_bl": return (not in_t) and y < 68.0 and x < 75.0
				"leg_ml": return (not in_t) and y < 66.0 and x >= 75.0 and x < 92.0
				"leg_fl": return (not in_t) and y < 66.0 and x >= 92.0 and x < 146.0 and not (x > 130.0 and y > 48.0)
				"leg_br": return (not in_t) and y > 78.0 and x < 75.0
				"leg_mr": return (not in_t) and y > 80.0 and x >= 75.0 and x < 92.0
				"leg_fr": return (not in_t) and y > 80.0 and x >= 92.0 and x < 146.0 and not (x > 130.0 and y < 98.0)
				"antenna_l": return (not in_t) and x >= 130.0 and y < 64.0
				"antenna_r": return (not in_t) and x >= 130.0 and y > 82.0
				"mandible_l": return (not in_t) and x >= 135.0 and y >= 63.0 and y <= 73.0
				"mandible_r": return (not in_t) and x >= 135.0 and y > 73.0 and y <= 83.0
		"stutter_hopper":
			var div_top := 68.0 - (x - 130.0) * 0.65
			var div_bot := 89.0 + (x - 130.0) * 0.65
			match pk:
				"leg_bl": return (not in_t) and y < 74.0 and x < 68.0
				"leg_ml": return (not in_t) and y < 72.0 and x >= 68.0 and x < 84.0
				"leg_fl": return (not in_t) and y < 72.0 and x >= 84.0 and x < 120.0
				"leg_br": return (not in_t) and y > 83.0 and x < 68.0
				"leg_mr": return (not in_t) and y > 85.0 and x >= 68.0 and x < 84.0
				"leg_fr": return (not in_t) and y > 85.0 and x >= 84.0 and x < 120.0
				"mandible_l": return (not in_t) and x >= 112.0 and y < 67.0 and y < div_top
				"mandible_r": return (not in_t) and x >= 112.0 and y > 90.0 and y > div_bot
				"antenna_l": return (not in_t) and x >= 128.0 and y >= div_top and y < 78.0
				"antenna_r": return (not in_t) and x >= 128.0 and y <= div_bot and y >= 78.0
	return _in_part2(id, pk, x, y, in_t)

func _in_part2(id: String, pk: String, x: float, y: float, in_t: bool) -> bool:
	match id:
		"stalker":
			match pk:
				"leg_bl": return (not in_t) and y < 48.0 and x < 79.0
				"leg_ml": return (not in_t) and y < 46.0 and x >= 79.0 and x < 100.0
				"leg_fl": return (not in_t) and y < 48.0 and x >= 100.0 and x < 142.0 and not (x > 130.0 and y > 36.0)
				"leg_br": return (not in_t) and y > 66.0 and x < 79.0
				"leg_mr": return (not in_t) and y > 68.0 and x >= 79.0 and x < 100.0
				"leg_fr": return (not in_t) and y > 66.0 and x >= 100.0 and x < 142.0 and not (x > 130.0 and y < 78.0)
				"antenna_l": return (not in_t) and x >= 128.0 and y < 52.0
				"antenna_r": return (not in_t) and x >= 128.0 and y > 62.0
		"rust_belcher":
			var in_abd := x <= 91.0 and not (x >= 46.0 and (y < 23.0 or y > 103.0)) and not (x >= 78.0 and (y < 36.0 or y > 90.0))
			match pk:
				"abdomen": return in_abd and not in_t
				"leg_bl": return (not in_t) and (not in_abd) and y < 58.0 and x < 98.0
				"leg_ml": return (not in_t) and (not in_abd) and y < 56.0 and x >= 98.0 and x < 113.0
				"leg_fl": return (not in_t) and (not in_abd) and y < 56.0 and x >= 113.0 and x < 154.0 and not (x > 144.0 and y > 44.0)
				"leg_br": return (not in_t) and (not in_abd) and y > 69.0 and x < 98.0
				"leg_mr": return (not in_t) and (not in_abd) and y > 71.0 and x >= 98.0 and x < 113.0
				"leg_fr": return (not in_t) and (not in_abd) and y > 71.0 and x >= 113.0 and x < 154.0 and not (x > 144.0 and y < 83.0)
				"antenna_l": return (not in_t) and x >= 144.0 and y < 58.0
				"antenna_r": return (not in_t) and x >= 144.0 and y > 69.0
		"mender":
			match pk:
				"leg_bl": return (not in_t) and y < 42.0 and x < 70.0
				"leg_ml": return (not in_t) and y < 44.0 and x >= 70.0 and x < 108.0
				"leg_fl": return (not in_t) and y < 50.0 and x >= 108.0 and x < 156.0
				"leg_br": return (not in_t) and y > 100.0 and x < 70.0
				"leg_mr": return (not in_t) and y > 98.0 and x >= 70.0 and x < 108.0
				"leg_fr": return (not in_t) and y > 92.0 and x >= 108.0 and x < 156.0
				"antenna_l": return (not in_t) and x >= 140.0 and y >= 46.0 and y < 64.0
				"antenna_r": return (not in_t) and x >= 140.0 and y > 78.0 and y <= 96.0
		"conduit":
			match pk:
				"leg_bl": return (not in_t) and y < 58.0 and x < 84.0
				"leg_ml": return (not in_t) and y < 54.0 and x >= 84.0 and x < 114.0
				"leg_fl": return (not in_t) and y < 56.0 and x >= 114.0 and x < 170.0 and not (x > 154.0 and y > 44.0)
				"leg_br": return (not in_t) and y > 92.0 and x < 84.0
				"leg_mr": return (not in_t) and y > 96.0 and x >= 84.0 and x < 114.0
				"leg_fr": return (not in_t) and y > 94.0 and x >= 114.0 and x < 170.0 and not (x > 154.0 and y < 106.0)
				"antenna_l": return (not in_t) and x >= 154.0 and y < 63.0
				"antenna_r": return (not in_t) and x >= 154.0 and y > 87.0
				"mandible_l": return (not in_t) and x >= 162.0 and y >= 62.0 and y <= 75.0
				"mandible_r": return (not in_t) and x >= 162.0 and y > 75.0 and y <= 88.0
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
	if mx1 < mx0: mx0 = 0; my0 = 0; mx1 = 1; my1 = 1
	mx0 = maxi(0, mx0 - 2); my0 = maxi(0, my0 - 2); mx1 = mini(w - 1, mx1 + 2); my1 = mini(h - 1, my1 + 2)
	var cw := mx1 - mx0 + 1; var ch := my1 - my0 + 1
	img.get_region(Rect2i(mx0, my0, cw, ch)).save_png(out_p)
	return {"w": cw, "h": ch, "pivot_x": piv.x - float(mx0), "pivot_y": piv.y - float(my0), "offset_x": piv.x - cx, "offset_y": piv.y - cy}

func _make_damaged(clean: Image, tinfo: Dictionary, cracks: Array, pal: Array, tint_only: bool) -> Image:
	var dmg: Image = clean.duplicate(); var w := dmg.get_width(); var h := dmg.get_height()
	var p0 := Vector2(float(tinfo.get("pivot_x", 0.0)), float(tinfo.get("pivot_y", 0.0)))
	for y in range(h):
		for x in range(w):
			var c := dmg.get_pixel(x, y)
			if c.a >= 0.05: dmg.set_pixel(x, y, Color(c.r * 0.84, c.g * 0.78, c.b * 0.78, c.a))
	if tint_only or cracks.is_empty(): return dmg
	var radii := [2.0, 1.0, 0.48]
	for pi in range(3):
		var rad: float = radii[pi]; var pc: Color = pal[pi]
		for poly in cracks:
			for si in range(poly.size() - 1):
				var a: Vector2 = poly[si] + p0; var b: Vector2 = poly[si + 1] + p0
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
