extends RefCounted
class_name UIIcons

## Generates crisp 24x24 procedural icons and reusable button styles for the HUD.


static func make_button_style(bg: Color, border: Color, bottom_border: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = bottom_border
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_left = 6
	sb.corner_radius_bottom_right = 6
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	sb.shadow_size = 2
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


static func make_panel_style(bg: Color = Color(0.08, 0.11, 0.17, 0.96), border: Color = Color(0.26, 0.38, 0.56), radius: int = 6, pad_x: float = 8.0, pad_y: float = 6.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_top = 2
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 4
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func style_progress_bar(bar: ProgressBar, fill_col: Color, border_col: Color = Color(0.32, 0.46, 0.68)) -> void:
	if bar == null:
		return
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.07, 0.11, 0.95)
	bg.border_color = border_col
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.border_color = fill_col.lightened(0.35)
	fg.set_border_width_all(1)
	fg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)


static func apply_right_button_theme(btn: Button, accent: Color = Color(0.36, 0.56, 0.82), armed: bool = false) -> void:
	var normal_bg := Color(0.16, 0.27, 0.40) if armed else Color(0.12, 0.17, 0.25)
	var normal_border := Color(0.40, 0.95, 1.0) if armed else accent
	btn.add_theme_stylebox_override("normal", make_button_style(normal_bg, normal_border, 3))
	btn.add_theme_stylebox_override("hover", make_button_style(Color(0.19, 0.28, 0.42), normal_border.lightened(0.30), 3))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color(0.09, 0.13, 0.19), normal_border, 1))
	btn.add_theme_stylebox_override("focus", make_button_style(normal_bg, normal_border.lightened(0.22), 3))
	btn.add_theme_stylebox_override("disabled", make_button_style(Color(0.09, 0.11, 0.15), Color(0.25, 0.22, 0.27), 2))
	btn.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.68, 0.56, 0.58))
	btn.add_theme_color_override("icon_normal_color", Color.WHITE)
	btn.add_theme_color_override("icon_hover_color", Color.WHITE)
	btn.add_theme_color_override("icon_pressed_color", Color.WHITE)
	btn.add_theme_color_override("icon_focus_color", Color.WHITE)


static func set_button_state_accent(btn: Button, accent: Color, text_col: Color = Color(0.95, 0.98, 1.0)) -> void:
	if btn == null:
		return
	btn.modulate = Color.WHITE
	var sig: String = "%s|%s" % [accent.to_html(false), text_col.to_html(false)]
	if str(btn.get_meta("_state_accent_sig", "")) == sig:
		return
	btn.set_meta("_state_accent_sig", sig)
	apply_right_button_theme(btn, accent)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col.lightened(0.22))


static var _checkbox_icon_cache: Dictionary = {}


static func _make_checkbox_icon(checked: bool, accent: Color) -> ImageTexture:
	var key: String = "%s_%s" % ["on" if checked else "off", accent.to_html(false)]
	if _checkbox_icon_cache.has(key):
		return _checkbox_icon_cache[key]
	var sz: int = 18
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var bg_col: Color = accent.darkened(0.28) if checked else Color(0.08, 0.12, 0.19, 0.98)
	var border_col: Color = accent.lightened(0.25) if checked else accent
	for y in range(1, sz - 1):
		for x in range(1, sz - 1):
			var is_border: bool = (x <= 2 or x >= sz - 3 or y <= 2 or y >= sz - 3)
			img.set_pixel(x, y, border_col if is_border else bg_col)
	if checked:
		# Crisp 2px white checkmark inside the 18x18 box
		var pts: Array[Vector2i] = [
			Vector2i(4, 9), Vector2i(5, 10), Vector2i(6, 11), Vector2i(7, 12),
			Vector2i(8, 11), Vector2i(9, 10), Vector2i(10, 9), Vector2i(11, 8),
			Vector2i(12, 7), Vector2i(13, 6),
		]
		for p in pts:
			for dy in range(2):
				for dx in range(2):
					var px: int = p.x + dx
					var py: int = p.y + dy
					if px >= 3 and px < sz - 3 and py >= 3 and py < sz - 3:
						img.set_pixel(px, py, Color.WHITE)
	var tex := ImageTexture.create_from_image(img)
	_checkbox_icon_cache[key] = tex
	return tex


static func style_checkbox(cb: CheckBox, accent: Color = Color(0.42, 0.86, 1.0)) -> void:
	if cb == null:
		return
	var off_tex: ImageTexture = _make_checkbox_icon(false, accent)
	var on_tex: ImageTexture = _make_checkbox_icon(true, accent)
	cb.add_theme_icon_override("unchecked", off_tex)
	cb.add_theme_icon_override("checked", on_tex)
	cb.add_theme_icon_override("unchecked_disabled", off_tex)
	cb.add_theme_icon_override("checked_disabled", on_tex)
	cb.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	cb.add_theme_color_override("font_hover_color", Color.WHITE)
	cb.add_theme_color_override("font_pressed_color", accent.lightened(0.35))
	cb.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
	cb.add_theme_constant_override("h_separation", 6)


static func create_icon(kind: String, icon_size: int = 24) -> ImageTexture:
	var sprite_badge: ImageTexture = SpriteLibrary.get_ui_badge_icon(kind, icon_size)
	if sprite_badge != null:
		return sprite_badge
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Dark badge plate behind every icon for high contrast
	_fill_circle(img, 12, 12, 11, Color(0.07, 0.10, 0.15, 0.85))
	_draw_ring(img, 12, 12, 11, Color(0.24, 0.34, 0.48, 0.75))

	match kind:
		"blaster":
			_fill_circle(img, 10, 12, 7, Color(0.18, 0.45, 0.82))
			_draw_ring(img, 10, 12, 7, Color(0.55, 0.85, 1.0))
			_fill_rect(img, 11, 7, 22, 10, Color(0.75, 0.95, 1.0))
			_fill_rect(img, 11, 14, 22, 17, Color(0.75, 0.95, 1.0))
			_fill_circle(img, 10, 12, 3, Color(0.45, 0.92, 1.0))
		"mortar":
			_fill_rect(img, 4, 13, 18, 20, Color(0.20, 0.58, 0.38))
			_stroke_rect(img, 4, 13, 18, 20, Color(0.58, 0.95, 0.72))
			_fill_circle(img, 11, 13, 5, Color(0.14, 0.36, 0.24))
			_fill_rect(img, 10, 5, 16, 13, Color(0.32, 0.78, 0.52))
			_fill_circle(img, 18, 5, 3, Color(1.0, 0.78, 0.28))
			_fill_circle(img, 18, 5, 1, Color(1.0, 0.98, 0.85))
		"laser":
			_fill_rect(img, 5, 15, 17, 20, Color(0.55, 0.18, 0.52))
			_fill_triangle_up(img, 11, 4, 11, Color(0.92, 0.32, 0.85))
			_fill_triangle_up(img, 11, 7, 7, Color(1.0, 0.72, 0.96))
			_fill_rect(img, 13, 6, 22, 8, Color(0.55, 0.96, 1.0))
			_fill_circle(img, 11, 7, 2, Color.WHITE)
		"slow":
			_fill_circle(img, 12, 12, 8, Color(0.12, 0.48, 0.62))
			_draw_ring(img, 12, 12, 8, Color(0.48, 0.95, 1.0))
			_draw_ring(img, 12, 12, 5, Color(0.75, 0.55, 1.0))
			_fill_rect(img, 11, 6, 13, 13, Color(0.95, 0.98, 1.0))
			_fill_rect(img, 12, 11, 17, 13, Color(0.95, 0.98, 1.0))
		"railgun":
			_fill_rect(img, 3, 8, 11, 16, Color(0.45, 0.22, 0.78))
			_stroke_rect(img, 3, 8, 11, 16, Color(0.85, 0.68, 1.0))
			_fill_rect(img, 10, 9, 22, 11, Color(0.88, 0.52, 1.0))
			_fill_rect(img, 10, 13, 22, 15, Color(0.88, 0.52, 1.0))
			_fill_rect(img, 11, 11, 23, 13, Color(1.0, 0.92, 0.55))
		"annihilator":
			_fill_rect(img, 3, 6, 13, 18, Color(0.78, 0.32, 0.16))
			_stroke_rect(img, 3, 6, 13, 18, Color(1.0, 0.82, 0.35))
			_fill_rect(img, 11, 8, 22, 16, Color(0.32, 0.24, 0.18))
			_fill_rect(img, 11, 8, 23, 10, Color(1.0, 0.84, 0.28))
			_fill_rect(img, 11, 14, 23, 16, Color(1.0, 0.84, 0.28))
			_fill_circle(img, 8, 12, 3, Color(1.0, 0.92, 0.45))
		"target":
			_draw_ring(img, 12, 12, 8, Color(0.98, 0.86, 0.38))
			_draw_ring(img, 12, 12, 4, Color(0.98, 0.86, 0.38))
			_fill_rect(img, 11, 2, 13, 7, Color(0.98, 0.86, 0.38))
			_fill_rect(img, 11, 17, 13, 22, Color(0.98, 0.86, 0.38))
			_fill_rect(img, 2, 11, 7, 13, Color(0.98, 0.86, 0.38))
			_fill_rect(img, 17, 11, 22, 13, Color(0.98, 0.86, 0.38))
		"damage", "reinforced_shots":
			_fill_rect(img, 10, 8, 14, 19, Color(0.95, 0.38, 0.28))
			_fill_triangle_up(img, 12, 3, 8, Color(1.0, 0.72, 0.32))
			_fill_circle(img, 12, 11, 2, Color(1.0, 0.95, 0.75))
		"range", "extended_optics":
			_draw_ring(img, 12, 12, 8, Color(0.38, 0.88, 1.0))
			_draw_ring(img, 12, 12, 5, Color(0.55, 0.94, 1.0))
			_fill_circle(img, 12, 12, 2, Color(0.92, 0.99, 1.0))
		"fire_rate", "rapid_cycling":
			_fill_rect(img, 5, 6, 15, 9, Color(1.0, 0.86, 0.28))
			_fill_rect(img, 8, 11, 19, 14, Color(1.0, 0.92, 0.48))
			_fill_rect(img, 5, 16, 15, 19, Color(1.0, 0.86, 0.28))
		"sell":
			_fill_circle(img, 12, 12, 8, Color(0.92, 0.74, 0.20))
			_draw_ring(img, 12, 12, 8, Color(1.0, 0.95, 0.65))
			_fill_rect(img, 11, 6, 13, 18, Color(0.32, 0.20, 0.04))
			_fill_rect(img, 9, 8, 15, 10, Color(0.32, 0.20, 0.04))
			_fill_rect(img, 9, 14, 15, 16, Color(0.32, 0.20, 0.04))
		"manipulator", "efficient_manipulator":
			_draw_ring(img, 12, 12, 8, Color(0.75, 0.55, 1.0))
			_fill_circle(img, 12, 12, 4, Color(0.42, 0.88, 1.0))
			_fill_rect(img, 11, 5, 13, 12, Color(0.95, 0.90, 1.0))
			_fill_rect(img, 12, 11, 18, 13, Color(0.95, 0.90, 1.0))
		"hive_breaker":
			_fill_rect(img, 3, 10, 19, 14, Color(0.38, 0.92, 1.0))
			_fill_circle(img, 17, 12, 5, Color(1.0, 0.72, 0.25))
			_fill_circle(img, 17, 12, 2, Color.WHITE)
		"book":
			# Open golden Combinations guide book
			_fill_rect(img, 3, 5, 12, 19, Color(0.86, 0.64, 0.18))
			_fill_rect(img, 12, 5, 21, 19, Color(0.95, 0.76, 0.28))
			_fill_rect(img, 5, 7, 11, 17, Color(0.98, 0.95, 0.84))
			_fill_rect(img, 13, 7, 19, 17, Color(0.94, 0.90, 0.76))
			_fill_rect(img, 11, 5, 13, 20, Color(0.42, 0.26, 0.06))
			_fill_rect(img, 6, 9, 10, 10, Color(0.30, 0.45, 0.72))
			_fill_rect(img, 6, 12, 10, 13, Color(0.30, 0.45, 0.72))
			_fill_rect(img, 14, 9, 18, 10, Color(0.30, 0.45, 0.72))
			_fill_rect(img, 14, 12, 18, 13, Color(0.30, 0.45, 0.72))
		"eye":
			# Crisp glowing Eye for Detects Cloaked / Reveals Cloaked
			_fill_circle(img, 12, 12, 7, Color(0.24, 0.72, 0.92))
			_fill_rect(img, 3, 10, 21, 14, Color(0.76, 0.96, 1.0))
			_fill_circle(img, 12, 12, 5, Color(0.88, 0.98, 1.0))
			_fill_circle(img, 12, 12, 3, Color(0.58, 0.28, 0.96))
			_fill_circle(img, 12, 12, 1, Color.WHITE)
		"dmg_normal":
			# Warm orange explosive blast burst (Normal damage)
			_fill_circle(img, 12, 12, 6, Color(0.96, 0.48, 0.16))
			_fill_rect(img, 11, 3, 13, 21, Color(1.0, 0.74, 0.24))
			_fill_rect(img, 3, 11, 21, 13, Color(1.0, 0.74, 0.24))
			_fill_circle(img, 12, 12, 3, Color(1.0, 0.95, 0.68))
		"dmg_piercing":
			# Steel-blue armor-piercing sabot dart (Piercing damage)
			_fill_triangle_up(img, 12, 3, 9, Color(0.58, 0.92, 1.0))
			_fill_rect(img, 10, 11, 14, 20, Color(0.32, 0.68, 0.98))
			_fill_rect(img, 7, 16, 17, 19, Color(0.82, 0.96, 1.0))
			_fill_rect(img, 11, 6, 13, 15, Color.WHITE)
		"dmg_laser":
			# Neon magenta-cyan prism beam (Laser damage)
			_fill_triangle_up(img, 10, 5, 11, Color(0.94, 0.32, 0.88))
			_fill_rect(img, 11, 9, 21, 12, Color(0.45, 0.98, 1.0))
			_fill_rect(img, 11, 10, 21, 11, Color.WHITE)
			_fill_circle(img, 10, 10, 2, Color.WHITE)
		"dmg_time":
			# Aqua-violet temporal hourglass (Time damage)
			_fill_rect(img, 6, 4, 18, 6, Color(0.48, 0.95, 1.0))
			_fill_rect(img, 6, 18, 18, 20, Color(0.48, 0.95, 1.0))
			_fill_rect(img, 7, 6, 17, 9, Color(0.72, 0.52, 1.0))
			_fill_rect(img, 9, 9, 15, 12, Color(0.45, 0.92, 1.0))
			_fill_rect(img, 9, 12, 15, 15, Color(0.72, 0.52, 1.0))
			_fill_rect(img, 7, 15, 17, 18, Color(0.45, 0.92, 1.0))
		"dmg_shock":
			# Electric yellow-cyan EMP bolt (Shock damage)
			_fill_rect(img, 11, 4, 16, 11, Color(1.0, 0.94, 0.34))
			_fill_rect(img, 8, 10, 17, 13, Color(0.42, 0.96, 1.0))
			_fill_rect(img, 9, 13, 14, 20, Color(1.0, 0.94, 0.34))
		"dmg_support":
			# Emerald-teal command signal waves (Support aura)
			_draw_ring(img, 12, 12, 8, Color(0.30, 0.96, 0.78))
			_draw_ring(img, 12, 12, 5, Color(0.55, 1.0, 0.88))
			_fill_circle(img, 12, 12, 2, Color.WHITE)
		"def_standard":
			# Cool slate hull badge (Standard alien defense)
			_fill_circle(img, 12, 12, 7, Color(0.46, 0.62, 0.78))
			_draw_ring(img, 12, 12, 7, Color(0.82, 0.92, 1.0))
			_fill_circle(img, 12, 12, 3, Color(0.76, 0.88, 0.98))
		"def_armored":
			# Heavy gold/amber plated shield (Armored defense)
			_fill_rect(img, 5, 5, 19, 14, Color(0.82, 0.54, 0.16))
			_fill_rect(img, 7, 14, 17, 18, Color(0.72, 0.44, 0.12))
			_fill_rect(img, 9, 18, 15, 20, Color(0.62, 0.36, 0.10))
			_stroke_rect(img, 5, 5, 19, 14, Color(1.0, 0.86, 0.42))
			_fill_rect(img, 11, 7, 13, 16, Color(1.0, 0.90, 0.52))
		"def_reflective":
			# Crystalline sky-blue mirror prism diamond (Reflective defense)
			_fill_triangle_up(img, 12, 3, 9, Color(0.48, 0.84, 1.0))
			for dy in range(9):
				var half_w: int = 8 - dy
				_fill_rect(img, 12 - half_w, 12 + dy, 12 + half_w + 1, 13 + dy, Color(0.28, 0.64, 0.96))
			_fill_rect(img, 9, 8, 12, 14, Color(0.92, 0.99, 1.0))
		"def_mutated":
			# Toxic lime bio-organic cluster (Mutated defense)
			_fill_circle(img, 9, 10, 4, Color(0.36, 0.92, 0.42))
			_fill_circle(img, 15, 10, 4, Color(0.36, 0.92, 0.42))
			_fill_circle(img, 12, 15, 4, Color(0.28, 0.82, 0.36))
			_fill_circle(img, 12, 12, 2, Color(0.86, 1.0, 0.58))
		"def_cloaked":
			# Stealth violet shrouded eye (Cloaked defense)
			_fill_circle(img, 12, 12, 8, Color(0.34, 0.14, 0.52))
			_draw_ring(img, 12, 12, 8, Color(0.94, 0.48, 1.0))
			_fill_rect(img, 5, 10, 19, 14, Color(0.88, 0.56, 1.0))
			_fill_circle(img, 12, 12, 3, Color(0.18, 0.06, 0.30))
			_fill_circle(img, 12, 12, 1, Color(1.0, 0.86, 1.0))
		"menu":
			# Crisp 3-bar hamburger menu icon
			_fill_rect(img, 5, 6, 19, 8, Color(0.92, 0.97, 1.0))
			_fill_rect(img, 5, 11, 19, 13, Color(0.55, 0.90, 1.0))
			_fill_rect(img, 5, 16, 19, 18, Color(0.92, 0.97, 1.0))
		"time_freeze":
			# Crisp icy cyan stasis snowflake crystal
			_fill_rect(img, 11, 3, 13, 21, Color(0.55, 0.96, 1.0))
			_fill_rect(img, 3, 11, 21, 13, Color(0.55, 0.96, 1.0))
			for d in range(-6, 7):
				_fill_rect(img, 12 + d, 12 + d, 13 + d, 13 + d, Color(0.80, 0.98, 1.0))
				_fill_rect(img, 12 + d, 12 - d, 13 + d, 13 - d, Color(0.80, 0.98, 1.0))
			_fill_circle(img, 12, 12, 3, Color.WHITE)
		"time_overclock":
			# Crisp emerald-gold fast-forward overdrive arrows
			for dy in range(-5, 6):
				var w: int = 6 - absi(dy)
				_fill_rect(img, 5, 12 + dy, 5 + w, 13 + dy, Color(0.35, 0.98, 0.72))
				_fill_rect(img, 12, 12 + dy, 12 + w, 13 + dy, Color(1.0, 0.92, 0.38))
		"time_rewind":
			# Crisp violet-cyan double rewind arrows
			for dy in range(-5, 6):
				var w: int = 6 - absi(dy)
				_fill_rect(img, 11 - w, 12 + dy, 11, 13 + dy, Color(0.86, 0.56, 1.0))
				_fill_rect(img, 18 - w, 12 + dy, 18, 13 + dy, Color(0.52, 0.92, 1.0))
		"refinery":
			# Crisp emerald-gold chrono refinery crystal tower
			_fill_rect(img, 5, 15, 19, 20, Color(0.18, 0.52, 0.38))
			_stroke_rect(img, 5, 15, 19, 20, Color(0.45, 0.96, 0.72))
			_fill_rect(img, 7, 9, 11, 15, Color(0.32, 0.88, 0.62))
			_fill_rect(img, 13, 6, 17, 15, Color(1.0, 0.84, 0.30))
			_fill_rect(img, 14, 7, 16, 10, Color(1.0, 0.98, 0.76))
		"save":
			# Crisp cyan data-disk save icon
			_fill_rect(img, 4, 4, 20, 20, Color(0.24, 0.58, 0.88))
			_stroke_rect(img, 4, 4, 20, 20, Color(0.70, 0.94, 1.0))
			_fill_rect(img, 7, 4, 17, 10, Color(0.90, 0.97, 1.0))
			_fill_rect(img, 13, 5, 15, 9, Color(0.22, 0.44, 0.68))
			_fill_rect(img, 7, 13, 17, 19, Color(0.12, 0.20, 0.32))
			_fill_rect(img, 8, 15, 16, 17, Color(0.45, 0.95, 0.78))
		_:
			_fill_rect(img, 6, 6, 18, 18, Color(0.55, 0.75, 0.95))

	return ImageTexture.create_from_image(img)


static func _fill_rect(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	for y in range(maxi(0, y0), mini(24, y1)):
		for x in range(maxi(0, x0), mini(24, x1)):
			img.set_pixel(x, y, col)


static func _stroke_rect(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	for x in range(maxi(0, x0), mini(24, x1)):
		if y0 >= 0 and y0 < 24:
			img.set_pixel(x, y0, col)
		if y1 - 1 >= 0 and y1 - 1 < 24:
			img.set_pixel(x, y1 - 1, col)
	for y in range(maxi(0, y0), mini(24, y1)):
		if x0 >= 0 and x0 < 24:
			img.set_pixel(x0, y, col)
		if x1 - 1 >= 0 and x1 - 1 < 24:
			img.set_pixel(x1 - 1, y, col)


static func _fill_circle(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	for y in range(maxi(0, cy - r), mini(24, cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(24, cx + r + 1)):
			var dx: int = x - cx
			var dy: int = y - cy
			if dx * dx + dy * dy <= r * r:
				img.set_pixel(x, y, col)


static func _draw_ring(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	for y in range(maxi(0, cy - r - 1), mini(24, cy + r + 2)):
		for x in range(maxi(0, cx - r - 1), mini(24, cx + r + 2)):
			var d: float = sqrt(float((x - cx) * (x - cx) + (y - cy) * (y - cy)))
			if absf(d - float(r)) <= 1.1:
				img.set_pixel(x, y, col)


static func _fill_triangle_up(img: Image, tip_x: int, tip_y: int, height: int, col: Color) -> void:
	for dy in range(height):
		var y: int = tip_y + dy
		for x in range(tip_x - dy, tip_x + dy + 1):
			if x >= 0 and x < 24 and y >= 0 and y < 24:
				img.set_pixel(x, y, col)
