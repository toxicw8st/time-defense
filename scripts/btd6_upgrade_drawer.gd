extends PanelContainer
class_name Btd6UpgradeDrawer

## BTD6-style Slide-Out Tower Upgrade Drawer docked beside the far-right Build Rail.
## Houses: Header + Crosspath badge + X close, Hero Portrait Card with (i) Codex jump
## & < TARGETING > arrows, 3 horizontal 5-pip BTD6 Upgrade Rows (hosting HUD's existing
## upg_dmg_button / upg_spd_button / upg_rng_button), Apex/Fuse bar, and Sell footer.

signal close_requested
signal info_codex_requested(tower_type: String)
signal target_step_requested(dir: int)
signal aim_pick_requested

var title_label: Label = null
var crosspath_badge: Label = null
var close_btn: Button = null
var stats_label: Label = null
var status_label: Label = null

var portrait_card: PanelContainer = null
var portrait_tex: TextureRect = null
var info_btn: Button = null
var dmg_type_slot: HBoxContainer = null
var target_prev_btn: Button = null
var target_next_btn: Button = null
var target_center_slot: HBoxContainer = null
var set_aim_btn: Button = null

var tower_content_vb: VBoxContainer = null
var citadel_slot: VBoxContainer = null
var rows_vb: VBoxContainer = null
var track_rows: Dictionary = {} # stat_key -> {pips: Array[ColorRect], track_lbl, owned_lbl, btn_slot, card}
var combine_slot: VBoxContainer = null
var partner_slot: VBoxContainer = null
var sell_val_label: Label = null
var sell_btn_slot: HBoxContainer = null

var _current_tower_type: String = ""


func build_drawer_ui(
	upg_dmg_btn: Button,
	upg_spd_btn: Button,
	upg_rng_btn: Button,
	target_btn: Button,
	combine_btn: Button,
	sell_btn: Button,
	dmg_type_btn: Button,
	cloak_eye_btn: Button,
	partner_box: VBoxContainer,
	citadel_box: Control
) -> void:
	name = "Btd6UpgradeDrawer"
	visible = false
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.97), Color(0.42, 0.78, 1.0), 10, 8.0, 6.0))

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 4)
	add_child(root_vb)

	# Scrollable body so Citadel modules or long Combine Partner lists NEVER blow the drawer off-screen!
	var body_scroll := ScrollContainer.new()
	body_scroll.name = "DrawerBodyScroll"
	body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vb.add_child(body_scroll)

	var scroll_vb := VBoxContainer.new()
	scroll_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_vb.add_theme_constant_override("separation", 5)
	body_scroll.add_child(scroll_vb)

	# Citadel host slot (visible only when Citadel is selected)
	citadel_slot = VBoxContainer.new()
	citadel_slot.name = "DrawerCitadelSlot"
	citadel_slot.visible = false
	citadel_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	citadel_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_vb.add_child(citadel_slot)
	if citadel_box != null and citadel_box.get_parent() != null:
		citadel_box.reparent(citadel_slot)
		citadel_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_box.size_flags_vertical = Control.SIZE_EXPAND_FILL

	# Tower Inspector Content
	tower_content_vb = VBoxContainer.new()
	tower_content_vb.name = "DrawerTowerContent"
	tower_content_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tower_content_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tower_content_vb.add_theme_constant_override("separation", 5)
	scroll_vb.add_child(tower_content_vb)

	# 1) Header Row: Tower Name + 5-2-0 Badge + X Close Button
	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 4)
	tower_content_vb.add_child(hdr)

	title_label = Label.new()
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.clip_text = true
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0))
	hdr.add_child(title_label)

	crosspath_badge = Label.new()
	crosspath_badge.text = "0-0-0"
	crosspath_badge.add_theme_font_size_override("font_size", 11)
	crosspath_badge.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	hdr.add_child(crosspath_badge)

	close_btn = Button.new()
	close_btn.name = "DrawerCloseButton"
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(26.0, 24.0)
	close_btn.add_theme_font_size_override("font_size", 12)
	UIIcons.apply_right_button_theme(close_btn, Color(0.95, 0.40, 0.38), true)
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	hdr.add_child(close_btn)

	# 2) Kills / Damage / DPS Subline
	stats_label = Label.new()
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_label.clip_text = true
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.add_theme_font_size_override("font_size", 11)
	stats_label.add_theme_color_override("font_color", Color(0.76, 0.90, 1.0))
	tower_content_vb.add_child(stats_label)

	# 3) BTD6 Hero Portrait Card + (i) Tree Jump + < FIRST > Targeting Bar
	_build_hero_card(target_btn, dmg_type_btn, cloak_eye_btn)

	# 4) 3 Horizontal BTD6 Upgrade Path Rows (5 pips + Owned Name + Icon Card Button)
	rows_vb = VBoxContainer.new()
	rows_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_vb.add_theme_constant_override("separation", 5)
	tower_content_vb.add_child(rows_vb)
	_build_track_row("damage", Color(1.0, 0.56, 0.34), upg_dmg_btn)
	_build_track_row("fire_rate", Color(1.0, 0.86, 0.34), upg_spd_btn)
	_build_track_row("range", Color(0.42, 0.88, 1.0), upg_rng_btn)

	# 5) Status / Relay Buff Line + Apex/Fuse Slot + Combine Partner Picker
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.clip_text = true
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", Color(0.55, 0.95, 0.72))
	tower_content_vb.add_child(status_label)

	combine_slot = VBoxContainer.new()
	combine_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	combine_slot.add_theme_constant_override("separation", 4)
	tower_content_vb.add_child(combine_slot)
	if combine_btn != null and combine_btn.get_parent() != null:
		combine_btn.reparent(combine_slot)
		combine_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	partner_slot = VBoxContainer.new()
	partner_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tower_content_vb.add_child(partner_slot)
	if partner_box != null and partner_box.get_parent() != null:
		partner_box.reparent(partner_slot)
		partner_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# 6) BTD6 Sell Footer Row: "$225" + Bold Red SELL Button
	var sell_row := HBoxContainer.new()
	sell_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell_row.add_theme_constant_override("separation", 8)
	tower_content_vb.add_child(sell_row)

	sell_val_label = Label.new()
	sell_val_label.text = "$0"
	sell_val_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell_val_label.add_theme_font_size_override("font_size", 14)
	sell_val_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	sell_row.add_child(sell_val_label)

	sell_btn_slot = HBoxContainer.new()
	sell_btn_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell_row.add_child(sell_btn_slot)
	if sell_btn != null and sell_btn.get_parent() != null:
		sell_btn.reparent(sell_btn_slot)
		sell_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _build_hero_card(target_btn: Button, dmg_type_btn: Button, cloak_eye_btn: Button) -> void:
	portrait_card = PanelContainer.new()
	portrait_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.11, 0.22, 0.36, 0.96), Color(0.45, 0.80, 1.0), 8, 6.0, 4.0))
	tower_content_vb.add_child(portrait_card)

	var p_vb := VBoxContainer.new()
	p_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_vb.add_theme_constant_override("separation", 3)
	portrait_card.add_child(p_vb)

	# Top bar inside portrait: (i) Info button on left, Portrait centered, Damage/Cloak icons on right
	var mid := HBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_theme_constant_override("separation", 4)
	p_vb.add_child(mid)

	var left_col := VBoxContainer.new()
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_child(left_col)
	info_btn = Button.new()
	info_btn.name = "DrawerInfoCodexButton"
	info_btn.text = "i"
	info_btn.tooltip_text = "Open Full BTD6 3x5 Upgrade Tree"
	info_btn.custom_minimum_size = Vector2(26.0, 26.0)
	info_btn.add_theme_font_size_override("font_size", 13)
	UIIcons.apply_right_button_theme(info_btn, Color(0.32, 0.80, 1.0), true)
	info_btn.pressed.connect(func() -> void: info_codex_requested.emit(_current_tower_type))
	left_col.add_child(info_btn)

	portrait_tex = TextureRect.new()
	portrait_tex.custom_minimum_size = Vector2(64.0, 64.0)
	portrait_tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mid.add_child(portrait_tex)

	dmg_type_slot = HBoxContainer.new()
	dmg_type_slot.add_theme_constant_override("separation", 3)
	dmg_type_slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mid.add_child(dmg_type_slot)
	if dmg_type_btn != null and dmg_type_btn.get_parent() != null:
		dmg_type_btn.reparent(dmg_type_slot)
	if cloak_eye_btn != null and cloak_eye_btn.get_parent() != null:
		cloak_eye_btn.reparent(dmg_type_slot)

	# Bottom bar inside portrait: < FIRST > Targeting Stepper
	var t_row := HBoxContainer.new()
	t_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_row.add_theme_constant_override("separation", 4)
	p_vb.add_child(t_row)

	target_prev_btn = Button.new()
	target_prev_btn.text = "<"
	target_prev_btn.custom_minimum_size = Vector2(28.0, 24.0)
	target_prev_btn.add_theme_font_size_override("font_size", 13)
	UIIcons.apply_right_button_theme(target_prev_btn, Color(0.45, 0.78, 1.0), true)
	target_prev_btn.pressed.connect(func() -> void: target_step_requested.emit(-1))
	t_row.add_child(target_prev_btn)

	target_center_slot = HBoxContainer.new()
	target_center_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_row.add_child(target_center_slot)
	if target_btn != null and target_btn.get_parent() != null:
		target_btn.reparent(target_center_slot)
		target_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		target_btn.custom_minimum_size = Vector2(0.0, 24.0)

	target_next_btn = Button.new()
	target_next_btn.text = ">"
	target_next_btn.custom_minimum_size = Vector2(28.0, 24.0)
	target_next_btn.add_theme_font_size_override("font_size", 13)
	UIIcons.apply_right_button_theme(target_next_btn, Color(0.45, 0.78, 1.0), true)
	target_next_btn.pressed.connect(func() -> void: target_step_requested.emit(1))
	t_row.add_child(target_next_btn)

	set_aim_btn = Button.new()
	set_aim_btn.name = "DrawerSetAimButton"
	set_aim_btn.text = "SET AIM"
	set_aim_btn.visible = false
	set_aim_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_aim_btn.custom_minimum_size = Vector2(0.0, 24.0)
	set_aim_btn.add_theme_font_size_override("font_size", 12)
	UIIcons.apply_right_button_theme(set_aim_btn, Color(1.0, 0.64, 0.22), true)
	set_aim_btn.pressed.connect(func() -> void: aim_pick_requested.emit())
	t_row.add_child(set_aim_btn)


func _build_track_row(stat_key: String, accent: Color, upg_btn: Button) -> void:
	var card := PanelContainer.new()
	card.name = "Btd6Row_" + stat_key
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.09, 0.14, 0.23, 0.96), accent.darkened(0.32), 7, 5.0, 4.0))
	rows_vb.add_child(card)

	var hb := HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_theme_constant_override("separation", 5)
	card.add_child(hb)

	# 5 vertical BTD6 tier pips (top = Tier 5, bottom = Tier 1)
	var pip_vb := VBoxContainer.new()
	pip_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pip_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pip_vb.add_theme_constant_override("separation", 3)
	hb.add_child(pip_vb)
	var pips: Array[ColorRect] = []
	for _i in range(5):
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(9.0, 11.0)
		pip.color = Color(0.18, 0.24, 0.34, 0.90)
		pip_vb.add_child(pip)
		pips.append(pip)

	# Left-middle: Path Title + Current Owned Tier Name
	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.size_flags_stretch_ratio = 0.82
	info_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_vb.add_theme_constant_override("separation", 2)
	hb.add_child(info_vb)

	var track_lbl := Label.new()
	track_lbl.clip_text = true
	track_lbl.add_theme_font_size_override("font_size", 10)
	track_lbl.add_theme_color_override("font_color", accent.lightened(0.20))
	info_vb.add_child(track_lbl)

	var owned_lbl := Label.new()
	owned_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	owned_lbl.max_lines_visible = 2
	owned_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	owned_lbl.add_theme_font_size_override("font_size", 11)
	owned_lbl.add_theme_color_override("font_color", Color(0.84, 0.91, 0.98))
	info_vb.add_child(owned_lbl)

	# Right half: Big BTD6 Next-Upgrade Card Button (existing upg_*_button)
	var btn_slot := HBoxContainer.new()
	btn_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_slot.size_flags_stretch_ratio = 1.28
	btn_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_child(btn_slot)
	if upg_btn != null and upg_btn.get_parent() != null:
		upg_btn.reparent(btn_slot)
		upg_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		upg_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL

	track_rows[stat_key] = {
		"pips": pips,
		"track_lbl": track_lbl,
		"owned_lbl": owned_lbl,
		"card": card,
		"accent": accent,
	}


func show_citadel() -> void:
	visible = true
	if citadel_slot != null:
		citadel_slot.visible = true
	if tower_content_vb != null:
		tower_content_vb.visible = false


func hide_drawer() -> void:
	visible = false
	if citadel_slot != null:
		citadel_slot.visible = false
	if tower_content_vb != null:
		tower_content_vb.visible = false


func refresh_for_tower(tower: TowerUnit, rating_line: String, status_line: String, status_col: Color) -> void:
	if tower == null or not is_instance_valid(tower):
		hide_drawer()
		return
	visible = true
	if citadel_slot != null:
		citadel_slot.visible = false
	if tower_content_vb != null:
		tower_content_vb.visible = true

	_current_tower_type = tower.tower_type
	var cfg: Dictionary = Balance.TOWERS.get(tower.tower_type, {})
	var apex_tag: String = " [APEX]" if tower.apex_tier >= 2 else (" [T4]" if tower.apex_tier == 1 else "")
	title_label.text = str(cfg.get("name", tower.tower_type)) + apex_tag
	crosspath_badge.text = tower.get_crosspath_code()
	var dmg_txt: String = ("%d Kills" % tower.total_kills) if tower.total_damage_dealt < 1000.0 else ("%d Kills | %.1fk Dmg" % [tower.total_kills, tower.total_damage_dealt / 1000.0])
	if tower.total_damage_dealt >= 1000000.0:
		dmg_txt = "%d Kills | %.2fM Dmg" % [tower.total_kills, tower.total_damage_dealt / 1000000.0]
	var dps_val: float = tower.get_effective_damage() * tower.get_effective_fire_rate()
	if dps_val > 0.0:
		stats_label.text = "%s | %.0f DPS" % [dmg_txt, dps_val]
	else:
		stats_label.text = "%s | Rng %.0f" % [dmg_txt, tower.get_effective_range()]
	status_label.text = status_line.replace("\n", " | ")
	status_label.modulate = status_col

	portrait_tex.texture = SpriteLibrary.get_tower_portrait(tower.tower_type, 72)
	var is_drone: bool = tower.has_method("is_drone_bay") and tower.is_drone_bay()
	var needs_aim: bool = tower.has_method("needs_aim_pick_button") and tower.needs_aim_pick_button()
	var is_picking_aim: bool = (tower.map_ref != null and tower.map_ref.aim_picking_tower == tower)
	if set_aim_btn != null:
		set_aim_btn.visible = needs_aim
		set_aim_btn.disabled = GameState.mission.is_over or not tower.is_built
		set_aim_btn.size_flags_horizontal = Control.SIZE_SHRINK_END if is_drone else Control.SIZE_EXPAND_FILL
		if needs_aim:
			if is_picking_aim:
				set_aim_btn.text = "CANCEL" if is_drone else "TAP MAP (CANCEL)"
				UIIcons.apply_right_button_theme(set_aim_btn, Color(1.0, 0.34, 0.36), true)
			elif is_drone:
				set_aim_btn.text = "SET"
				UIIcons.apply_right_button_theme(set_aim_btn, Color(1.0, 0.72, 0.24), true)
			elif tower.uses_aimed_artillery():
				set_aim_btn.text = "SET TARGET"
				UIIcons.apply_right_button_theme(set_aim_btn, Color(1.0, 0.62, 0.22), true)
			else:
				set_aim_btn.text = "SET AIM LINE"
				UIIcons.apply_right_button_theme(set_aim_btn, Color(0.92, 0.42, 1.0), true)
	var hide_stepper: bool = needs_aim and not is_drone
	target_prev_btn.visible = not hide_stepper
	target_center_slot.visible = not hide_stepper
	target_next_btn.visible = not hide_stepper
	var can_step_target: bool = (not hide_stepper) and (not tower.is_pure_support_tower()) and (not tower.is_radial_time_wave()) and (not GameState.mission.is_over)
	target_prev_btn.disabled = not can_step_target
	target_next_btn.disabled = not can_step_target

	var ab_script = load("res://data/tower_abilities.gd")
	for sk in ["damage", "fire_rate", "range"]:
		var row: Dictionary = track_rows.get(sk, {})
		if row.is_empty():
			continue
		var cur_lv: int = int(tower.levels.get(sk, 0))
		var max_lv: int = tower.get_crosspath_max_level(sk)
		var pips: Array = row["pips"]
		var accent: Color = row["accent"]
		# Pips are ordered top=5 down to bottom=1
		for idx in range(5):
			var tier_num: int = 5 - idx
			var pip: ColorRect = pips[idx]
			if tier_num <= cur_lv:
				pip.color = Color(1.0, 0.88, 0.30) if tier_num == 5 else Color(0.32, 0.96, 0.62)
			elif tier_num > max_lv:
				pip.color = Color(0.32, 0.14, 0.18, 0.85)
			else:
				pip.color = Color(0.18, 0.24, 0.34, 0.92)
		(row["track_lbl"] as Label).text = ab_script.get_track_name(tower.tower_type, sk) if ab_script != null else sk.capitalize()
		var owned_l: Label = row["owned_lbl"]
		if cur_lv <= 0:
			owned_l.text = "PATH CLOSED" if max_lv == 0 else "NOT UPGRADED"
			owned_l.add_theme_color_override("font_color", Color(0.86, 0.42, 0.42) if max_lv == 0 else Color(0.56, 0.66, 0.78))
		else:
			var tinfo: Dictionary = ab_script.get_tier_info(tower.tower_type, sk, cur_lv) if ab_script != null else {}
			owned_l.text = str(tinfo.get("name", "Tier %d" % cur_lv))
			owned_l.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56) if cur_lv == 5 else Color(0.92, 0.97, 1.0))

	var refund_val: int = tower.get_sell_refund()
	sell_val_label.text = "Undo: $%d" % refund_val if tower.can_undo_placement() else "Sell: $%d" % refund_val


func apply_responsive_scale(is_port: bool, is_wide: bool) -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 22 if is_port else (15 if is_wide else 14))
	if crosspath_badge != null:
		crosspath_badge.add_theme_font_size_override("font_size", 18 if is_port else 11)
	if close_btn != null:
		close_btn.custom_minimum_size = Vector2(44.0, 40.0) if is_port else Vector2(26.0, 24.0)
		close_btn.add_theme_font_size_override("font_size", 18 if is_port else 12)
	if stats_label != null:
		stats_label.add_theme_font_size_override("font_size", 16 if is_port else 11)
	if status_label != null:
		status_label.add_theme_font_size_override("font_size", 14 if is_port else 10)
	if info_btn != null:
		info_btn.custom_minimum_size = Vector2(42.0, 42.0) if is_port else Vector2(26.0, 26.0)
		info_btn.add_theme_font_size_override("font_size", 19 if is_port else 13)
	if portrait_tex != null:
		var psz: float = 92.0 if is_port else (62.0 if is_wide else 56.0)
		portrait_tex.custom_minimum_size = Vector2(psz, psz)
	for ab in [target_prev_btn, target_next_btn]:
		if ab != null:
			ab.custom_minimum_size = Vector2(46.0, 40.0) if is_port else Vector2(28.0, 24.0)
			ab.add_theme_font_size_override("font_size", 20 if is_port else 13)
	if set_aim_btn != null:
		set_aim_btn.custom_minimum_size = Vector2(0.0, 40.0) if is_port else Vector2(0.0, 24.0)
		set_aim_btn.add_theme_font_size_override("font_size", 18 if is_port else 12)
	if sell_val_label != null:
		sell_val_label.add_theme_font_size_override("font_size", 20 if is_port else 14)
	for sk in track_rows.keys():
		var row: Dictionary = track_rows[sk]
		(row["track_lbl"] as Label).add_theme_font_size_override("font_size", 15 if is_port else 10)
		(row["owned_lbl"] as Label).add_theme_font_size_override("font_size", 16 if is_port else 11)
		for pip in row["pips"]:
			(pip as ColorRect).custom_minimum_size = Vector2(14.0, 16.0) if is_port else Vector2(9.0, 10.0)
