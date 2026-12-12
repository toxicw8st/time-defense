extends PanelContainer
class_name Btd6UpgradeCodex

## Full-screen BTD6-style 3x5 Tower Upgrade Tree Codex (all 35 towers: 7 Base + 28 Fusions).
## Left: Large Tower Portrait + Lore + Outright Cost. Center: 3 horizontal rows x 5 painted
## icon nodes (gold-framed Tier 5). Right: Glowing purple/cyan vertical APEX OVERDRIVE pillar
## (for fusions) or clickable Hybrid Fusion shortcuts (for base towers).

signal closed

var _all_keys: Array[String] = []
var _filtered_keys: Array[String] = []
var _filter_mode: String = "all" # "all" | "base" | "fusion"
var _cur_idx: int = 0
var _cur_tower_type: String = "blaster"
var _is_portrait: bool = false

var back_btn: Button = null
var prev_btn: Button = null
var next_btn: Button = null
var header_title: Label = null
var header_sub: Label = null
var filter_btns: Dictionary = {}

var hero_card: PanelContainer = null
var hero_portrait: TextureRect = null
var hero_name_lbl: Label = null
var hero_cost_lbl: Label = null
var hero_stats_lbl: Label = null
var hero_lore_lbl: Label = null

var tree_rows_vb: VBoxContainer = null
var right_pillar: PanelContainer = null
var right_pillar_vb: VBoxContainer = null
var detail_title_lbl: Label = null
var detail_body_lbl: Label = null


func build_codex_ui() -> void:
	name = "Btd6UpgradeCodex"
	visible = false
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.05, 0.14, 0.98), Color(0.45, 0.78, 1.0), 12, 12.0, 10.0))

	_all_keys.clear()
	for bk in Balance.BASE_TOWER_KEYS:
		if Balance.TOWERS.has(bk):
			_all_keys.append(bk)
	for tk in Balance.TOWERS.keys():
		if Balance.is_combo_tower(tk):
			_all_keys.append(tk)
	_filtered_keys = _all_keys.duplicate()

	var main_vb := VBoxContainer.new()
	main_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vb.add_theme_constant_override("separation", 8)
	add_child(main_vb)

	# 1) Top Banner: Back + < Tower Title > + Filter Pills
	var top_hb := HBoxContainer.new()
	top_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_theme_constant_override("separation", 8)
	main_vb.add_child(top_hb)

	back_btn = Button.new()
	back_btn.name = "CodexBackButton"
	back_btn.text = "← Back"
	back_btn.custom_minimum_size = Vector2(82.0, 38.0)
	back_btn.add_theme_font_size_override("font_size", 14)
	UIIcons.apply_right_button_theme(back_btn, Color(0.32, 0.80, 1.0), true)
	back_btn.pressed.connect(func() -> void:
		visible = false
		closed.emit()
	)
	top_hb.add_child(back_btn)

	prev_btn = Button.new()
	prev_btn.text = "<"
	prev_btn.custom_minimum_size = Vector2(36.0, 38.0)
	prev_btn.add_theme_font_size_override("font_size", 18)
	UIIcons.apply_right_button_theme(prev_btn, Color(1.0, 0.84, 0.28), true)
	prev_btn.pressed.connect(func() -> void: _step_tower(-1))
	top_hb.add_child(prev_btn)

	var hdr_card := PanelContainer.new()
	hdr_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.10, 0.18, 0.38, 0.96), Color(0.55, 0.82, 1.0), 10, 10.0, 4.0))
	top_hb.add_child(hdr_card)
	var hdr_vb := VBoxContainer.new()
	hdr_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_vb.add_theme_constant_override("separation", 1)
	hdr_card.add_child(hdr_vb)

	header_title = Label.new()
	header_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_title.clip_text = true
	header_title.add_theme_font_size_override("font_size", 17)
	header_title.add_theme_color_override("font_color", Color(1.0, 0.98, 0.92))
	hdr_vb.add_child(header_title)

	header_sub = Label.new()
	header_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_sub.clip_text = true
	header_sub.add_theme_font_size_override("font_size", 11)
	header_sub.add_theme_color_override("font_color", Color(0.76, 0.92, 1.0))
	hdr_vb.add_child(header_sub)

	next_btn = Button.new()
	next_btn.text = ">"
	next_btn.custom_minimum_size = Vector2(36.0, 38.0)
	next_btn.add_theme_font_size_override("font_size", 18)
	UIIcons.apply_right_button_theme(next_btn, Color(1.0, 0.84, 0.28), true)
	next_btn.pressed.connect(func() -> void: _step_tower(1))
	top_hb.add_child(next_btn)

	var filt_hb := HBoxContainer.new()
	filt_hb.add_theme_constant_override("separation", 4)
	top_hb.add_child(filt_hb)
	for fspec in [["all", "All (35)"], ["base", "Base (7)"], ["fusion", "Fusions (28)"]]:
		var fb := Button.new()
		fb.text = fspec[1]
		fb.custom_minimum_size = Vector2(68.0, 34.0)
		fb.add_theme_font_size_override("font_size", 11)
		var fkey: String = fspec[0]
		fb.pressed.connect(func() -> void: _set_filter(fkey))
		filt_hb.add_child(fb)
		filter_btns[fkey] = fb

	# 2) Middle 3-Column Body: Hero Portrait | 3x5 Tree | Glowing Purple Apex Pillar
	var body_hb := HBoxContainer.new()
	body_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 10)
	main_vb.add_child(body_hb)

	# Left Hero Card
	hero_card = PanelContainer.new()
	hero_card.custom_minimum_size = Vector2(188.0, 0.0)
	hero_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.11, 0.22, 0.96), Color(0.42, 0.72, 1.0), 10, 8.0, 8.0))
	body_hb.add_child(hero_card)
	var h_vb := VBoxContainer.new()
	h_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h_vb.add_theme_constant_override("separation", 6)
	hero_card.add_child(h_vb)

	hero_name_lbl = Label.new()
	hero_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_name_lbl.add_theme_font_size_override("font_size", 14)
	hero_name_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.56))
	h_vb.add_child(hero_name_lbl)

	var p_frame := PanelContainer.new()
	p_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_frame.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.04, 0.07, 0.14, 0.96), Color(0.32, 0.60, 0.92), 8, 6.0, 6.0))
	h_vb.add_child(p_frame)
	hero_portrait = TextureRect.new()
	hero_portrait.custom_minimum_size = Vector2(118.0, 118.0)
	hero_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_frame.add_child(hero_portrait)

	hero_cost_lbl = Label.new()
	hero_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_cost_lbl.add_theme_font_size_override("font_size", 13)
	hero_cost_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.34))
	h_vb.add_child(hero_cost_lbl)

	hero_stats_lbl = Label.new()
	hero_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_stats_lbl.add_theme_font_size_override("font_size", 11)
	hero_stats_lbl.add_theme_color_override("font_color", Color(0.74, 0.92, 1.0))
	h_vb.add_child(hero_stats_lbl)

	hero_lore_lbl = Label.new()
	hero_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_lore_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_lore_lbl.add_theme_font_size_override("font_size", 11)
	hero_lore_lbl.add_theme_color_override("font_color", Color(0.84, 0.88, 0.96))
	h_vb.add_child(hero_lore_lbl)

	# Center 3x5 Upgrade Tree Scrollable Container
	var tree_sc := ScrollContainer.new()
	tree_sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tree_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_hb.add_child(tree_sc)
	tree_rows_vb = VBoxContainer.new()
	tree_rows_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tree_rows_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree_rows_vb.add_theme_constant_override("separation", 6)
	tree_sc.add_child(tree_rows_vb)

	# Far-Right Glowing Purple/Cyan APEX Pillar
	right_pillar = PanelContainer.new()
	right_pillar.custom_minimum_size = Vector2(158.0, 0.0)
	right_pillar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_pillar.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.24, 0.06, 0.42, 0.96), Color(0.45, 0.96, 1.0), 12, 8.0, 8.0))
	body_hb.add_child(right_pillar)
	var rp_sc := ScrollContainer.new()
	rp_sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rp_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rp_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_pillar.add_child(rp_sc)
	right_pillar_vb = VBoxContainer.new()
	right_pillar_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_pillar_vb.add_theme_constant_override("separation", 6)
	rp_sc.add_child(right_pillar_vb)

	# 3) Bottom Inspection Detail Footer
	var det_card := PanelContainer.new()
	det_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_card.custom_minimum_size = Vector2(0.0, 56.0)
	det_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.07, 0.12, 0.22, 0.96), Color(0.40, 0.78, 1.0), 8, 10.0, 6.0))
	main_vb.add_child(det_card)
	var det_vb := VBoxContainer.new()
	det_vb.add_theme_constant_override("separation", 2)
	det_card.add_child(det_vb)

	detail_title_lbl = Label.new()
	detail_title_lbl.add_theme_font_size_override("font_size", 13)
	detail_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
	det_vb.add_child(detail_title_lbl)

	detail_body_lbl = Label.new()
	detail_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_body_lbl.max_lines_visible = 2
	detail_body_lbl.add_theme_font_size_override("font_size", 12)
	detail_body_lbl.add_theme_color_override("font_color", Color(0.90, 0.96, 1.0))
	det_vb.add_child(detail_body_lbl)


func open_for_tower(tower_type: String = "") -> void:
	if tower_type != "" and Balance.TOWERS.has(tower_type):
		if not _filtered_keys.has(tower_type):
			_filter_mode = "all"
			_filtered_keys = _all_keys.duplicate()
		_cur_idx = maxi(0, _filtered_keys.find(tower_type))
		_cur_tower_type = tower_type
	elif _filtered_keys.is_empty():
		_filtered_keys = _all_keys.duplicate()
		_cur_idx = 0
		_cur_tower_type = _filtered_keys[0]
	else:
		_cur_tower_type = _filtered_keys[clampi(_cur_idx, 0, _filtered_keys.size() - 1)]
	visible = true
	_render_current_tower()


func _set_filter(mode: String) -> void:
	_filter_mode = mode
	_filtered_keys.clear()
	for k in _all_keys:
		if mode == "all":
			_filtered_keys.append(k)
		elif mode == "base" and not Balance.is_combo_tower(k):
			_filtered_keys.append(k)
		elif mode == "fusion" and Balance.is_combo_tower(k):
			_filtered_keys.append(k)
	if _filtered_keys.is_empty():
		_filtered_keys = _all_keys.duplicate()
	_cur_idx = 0
	_cur_tower_type = _filtered_keys[0]
	_render_current_tower()


func _step_tower(delta: int) -> void:
	if _filtered_keys.is_empty():
		return
	_cur_idx = (_cur_idx + delta + _filtered_keys.size()) % _filtered_keys.size()
	_cur_tower_type = _filtered_keys[_cur_idx]
	_render_current_tower()


func _render_current_tower() -> void:
	var tk: String = _cur_tower_type
	var cfg: Dictionary = Balance.TOWERS.get(tk, {})
	var is_combo: bool = Balance.is_combo_tower(tk)
	var ab = load("res://data/tower_abilities.gd")

	for fk in filter_btns.keys():
		var fb: Button = filter_btns[fk]
		UIIcons.apply_right_button_theme(fb, Color(0.36, 0.94, 0.62) if fk == _filter_mode else Color(0.45, 0.66, 0.90), fk == _filter_mode)

	var tname: String = str(cfg.get("name", tk)).to_upper()
	var buy_cost: int = Balance.get_tower_buy_cost(tk)
	header_title.text = "%s  (%d / %d)" % [tname, _cur_idx + 1, _filtered_keys.size()]
	header_sub.text = str(cfg.get("role", ""))

	hero_name_lbl.text = str(cfg.get("name", tk))
	hero_portrait.texture = SpriteLibrary.get_tower_portrait(tk, 118)
	if is_combo:
		var rec: Array = cfg.get("recipe", [])
		var r0: String = str(Balance.TOWERS.get(str(rec[0]), {}).get("name", str(rec[0]))) if rec.size() >= 1 else ""
		var r1: String = str(Balance.TOWERS.get(str(rec[1]), {}).get("name", str(rec[1]))) if rec.size() >= 2 else ""
		hero_cost_lbl.text = "Outright Buy: $%d\nFuse: %s + %s" % [buy_cost, r0.split(" ")[0], r1.split(" ")[0]]
	else:
		hero_cost_lbl.text = "Build Cost: $%d" % buy_cost
	hero_stats_lbl.text = "Type: %s\nDmg %.0f • %.2f/s • Rng %.0f" % [
		str(cfg.get("damage_type", "Normal")),
		float(cfg.get("damage", 0.0)),
		float(cfg.get("fire_rate", 0.0)),
		float(cfg.get("range", 0.0)),
	]
	hero_lore_lbl.text = ab.get_tower_lore(tk) if ab != null else ""

	# Rebuild 3x5 Upgrade Tree Rows
	for ch in tree_rows_vb.get_children():
		ch.queue_free()

	var path_specs := [
		["damage", Color(1.0, 0.56, 0.34)],
		["fire_rate", Color(1.0, 0.86, 0.34)],
		["range", Color(0.42, 0.88, 1.0)],
	]
	for pspec in path_specs:
		var sk: String = pspec[0]
		var acc: Color = pspec[1]
		var row_card := PanelContainer.new()
		row_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if _is_portrait else Control.SIZE_EXPAND_FILL
		row_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.11, 0.22, 0.94), acc.darkened(0.35), 8, 6.0, 5.0))
		tree_rows_vb.add_child(row_card)

		var row_vb := VBoxContainer.new()
		row_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_vb.add_theme_constant_override("separation", 6 if _is_portrait else 4)
		row_card.add_child(row_vb)

		var tr_lbl := Label.new()
		tr_lbl.text = "PATH: %s  (5-2-0 Crosspath)" % (ab.get_track_name(tk, sk).to_upper() if ab != null else sk.to_upper())
		tr_lbl.add_theme_font_size_override("font_size", 16 if _is_portrait else 11)
		tr_lbl.add_theme_color_override("font_color", acc.lightened(0.20))
		row_vb.add_child(tr_lbl)

		var nodes_hb := HBoxContainer.new()
		nodes_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nodes_hb.add_theme_constant_override("separation", 6)
		row_vb.add_child(nodes_hb)

		for tier in range(1, 6):
			var tinfo: Dictionary = ab.get_tier_info(tk, sk, tier) if ab != null else {}
			var uname: String = str(tinfo.get("name", "Tier %d" % tier))
			var udesc: String = str(tinfo.get("desc", ""))
			var ucost: int = Balance.get_tower_upgrade_cost(sk, tier - 1, tk)
			var is_t5: bool = (tier == 5)

			var nbtn := Button.new()
			nbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nbtn.custom_minimum_size = Vector2(0.0, 126.0 if _is_portrait else 74.0)
			nbtn.icon = SpriteLibrary.get_upgrade_icon(tk, sk, tier, 48 if _is_portrait else 36)
			nbtn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nbtn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			nbtn.text = "%s\n$%d" % [uname, ucost]
			nbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nbtn.add_theme_font_size_override("font_size", 13 if _is_portrait else 10)
			var frame_col: Color = Color(1.0, 0.84, 0.24) if is_t5 else Color(0.32, 0.64, 1.0)
			UIIcons.apply_right_button_theme(nbtn, frame_col, true)
			if is_t5:
				nbtn.add_theme_stylebox_override("normal", UIIcons.make_button_style(Color(0.30, 0.22, 0.05, 0.96), Color(1.0, 0.88, 0.30), 2))
			var cap_title := "%s • Tier %d: %s ($%d)" % [ab.get_track_name(tk, sk), tier, uname, ucost]
			nbtn.pressed.connect(func() -> void: _show_detail(cap_title, udesc))
			nodes_hb.add_child(nbtn)

	# Rebuild Right Glowing Purple APEX Pillar (Fusions) or Hybrid Shortcuts (Base)
	for ch in right_pillar_vb.get_children():
		ch.queue_free()

	if is_combo:
		var apex_hdr := Label.new()
		apex_hdr.text = "APEX OVERDRIVE"
		apex_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		apex_hdr.add_theme_font_size_override("font_size", 12)
		apex_hdr.add_theme_color_override("font_color", Color(0.55, 0.98, 1.0))
		right_pillar_vb.add_child(apex_hdr)

		for a_tier in [1, 2]:
			var ecfg: Dictionary = Balance.get_combo_evolution_cfg(tk, a_tier)
			if ecfg.is_empty():
				continue
			var abtn := Button.new()
			abtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			abtn.custom_minimum_size = Vector2(0.0, 128.0 if a_tier == 2 else 108.0)
			abtn.icon = SpriteLibrary.get_tower_portrait(tk, 54 if a_tier == 2 else 44)
			abtn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			abtn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			var tag: String = "APEX T5" if a_tier == 2 else "TIER 4 EVO"
			abtn.text = "%s\n%s\n$%d" % [tag, str(ecfg.get("name", tag)), int(ecfg.get("cost", 0))]
			abtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			abtn.add_theme_font_size_override("font_size", 11)
			abtn.add_theme_stylebox_override("normal", UIIcons.make_button_style(
				Color(0.36, 0.10, 0.56, 0.96) if a_tier == 2 else Color(0.18, 0.12, 0.36, 0.96),
				Color(0.45, 0.98, 1.0) if a_tier == 2 else Color(0.82, 0.56, 1.0),
				2
			))
			var atitle := "%s: %s ($%d)" % [tag, str(ecfg.get("name", tag)), int(ecfg.get("cost", 0))]
			var adesc := str(ecfg.get("desc", "")) + (" (Limit: 1 Apex of this fusion on map.)" if a_tier == 2 else "")
			abtn.pressed.connect(func() -> void: _show_detail(atitle, adesc))
			right_pillar_vb.add_child(abtn)
	else:
		var f_hdr := Label.new()
		f_hdr.text = "FUSES INTO"
		f_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		f_hdr.add_theme_font_size_override("font_size", 12)
		f_hdr.add_theme_color_override("font_color", Color(0.55, 0.98, 1.0))
		right_pillar_vb.add_child(f_hdr)
		for bk in Balance.BASE_TOWER_KEYS:
			var ck: String = Balance.get_combo_key(tk, bk)
			if ck == "" or not Balance.TOWERS.has(ck):
				continue
			var fbtn := Button.new()
			fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fbtn.custom_minimum_size = Vector2(0.0, 38.0)
			fbtn.icon = SpriteLibrary.get_tower_portrait(ck, 26)
			fbtn.text = "%s ($%d)" % [str(Balance.TOWERS[ck]["name"]).split(" ")[0], Balance.get_tower_buy_cost(ck)]
			fbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			fbtn.clip_text = true
			fbtn.add_theme_font_size_override("font_size", 10)
			UIIcons.apply_right_button_theme(fbtn, Color(0.68, 0.50, 1.0), true)
			fbtn.pressed.connect(func() -> void: open_for_tower(ck))
			right_pillar_vb.add_child(fbtn)

	# Default footer detail = Tier 1 of Path 1
	var first_t: Dictionary = ab.get_tier_info(tk, "damage", 1) if ab != null else {}
	_show_detail(
		"%s • Click any node to inspect" % str(cfg.get("name", tk)),
		str(first_t.get("name", "")) + ": " + str(first_t.get("desc", "Uses BTD6 5-2-0 crosspathing."))
	)


func _show_detail(title_txt: String, body_txt: String) -> void:
	detail_title_lbl.text = title_txt
	detail_body_lbl.text = body_txt


func apply_responsive_scale(is_port: bool) -> void:
	var changed: bool = (_is_portrait != is_port)
	_is_portrait = is_port
	if back_btn != null:
		back_btn.custom_minimum_size = Vector2(110.0, 52.0) if is_port else Vector2(82.0, 38.0)
		back_btn.add_theme_font_size_override("font_size", 19 if is_port else 14)
	for ab in [prev_btn, next_btn]:
		if ab != null:
			ab.custom_minimum_size = Vector2(52.0, 52.0) if is_port else Vector2(36.0, 38.0)
			ab.add_theme_font_size_override("font_size", 24 if is_port else 18)
	if header_title != null:
		header_title.add_theme_font_size_override("font_size", 23 if is_port else 17)
	if header_sub != null:
		header_sub.add_theme_font_size_override("font_size", 15 if is_port else 11)
	for fk in filter_btns.keys():
		var fb: Button = filter_btns[fk]
		fb.custom_minimum_size = Vector2(96.0, 48.0) if is_port else Vector2(68.0, 34.0)
		fb.add_theme_font_size_override("font_size", 15 if is_port else 11)
	if hero_card != null:
		hero_card.custom_minimum_size = Vector2(228.0, 0.0) if is_port else Vector2(188.0, 0.0)
	if right_pillar != null:
		right_pillar.custom_minimum_size = Vector2(196.0, 0.0) if is_port else Vector2(158.0, 0.0)
	if hero_name_lbl != null:
		hero_name_lbl.add_theme_font_size_override("font_size", 19 if is_port else 14)
	if hero_cost_lbl != null:
		hero_cost_lbl.add_theme_font_size_override("font_size", 17 if is_port else 13)
	if hero_stats_lbl != null:
		hero_stats_lbl.add_theme_font_size_override("font_size", 15 if is_port else 11)
	if hero_lore_lbl != null:
		hero_lore_lbl.add_theme_font_size_override("font_size", 15 if is_port else 11)
	if detail_title_lbl != null:
		detail_title_lbl.add_theme_font_size_override("font_size", 18 if is_port else 13)
	if detail_body_lbl != null:
		detail_body_lbl.add_theme_font_size_override("font_size", 16 if is_port else 12)
	if changed and visible:
		_render_current_tower()
