extends Control
class_name TitleScreen

## Standalone Start Menu page (Home, Choose Level, Saved Games, Detailed Combinations Book, Research Lab, Settings).
## Completely replaces the old translucent start overlay with a dedicated full-screen page.

const HudScript = preload("res://scripts/hud.gd")
const Btd6UpgradeCodexScript = preload("res://scripts/btd6_upgrade_codex.gd")
const RESEARCH_ORDER: Array[String] = [
	"rapid_cycling",
	"reinforced_shots",
	"extended_optics",
	"efficient_manipulator",
	"hive_breaker",
]
const MATCHUP_KEYS: Array[String] = [
	"dmg_normal", "dmg_piercing", "dmg_laser", "dmg_time", "dmg_shock", "dmg_support",
	"def_standard", "def_armored", "def_reflective", "def_mutated", "def_cloaked",
]

var save_base_dir: String = SaveManager.DEFAULT_SAVES_DIR
var current_page: String = "home"
var selected_level: int = 1
var selected_recipe_filter: String = "all"
var selected_matchup_key: String = "dmg_piercing"
var _anim_time: float = 0.0
var _stars_cache: Array[Dictionary] = []
var _is_portrait: bool = false
var _font_scale: float = 1.0

# Shell & top bar
var root_margin: MarginContainer
var shell_vbox: VBoxContainer
var sub_header: PanelContainer
var back_button: Button
var sub_title_label: Label
var sub_stars_label: Label
var sub_research_label: Label
var page_stack: Control
var pages: Dictionary = {}

# Home widgets
var home_stars_label: Label
var home_research_label: Label
var home_vex_quote_label: Label
var home_continue_btn: Button
var home_cards_grid: GridContainer
var home_nav_buttons: Dictionary = {}
var home_saves_sub_label: Label
var home_lab_sub_label: Label

# Levels widgets
var levels_diff_buttons: Dictionary = {}
var levels_diff_desc: Label
var levels_split_box: BoxContainer
var levels_list_vbox: VBoxContainer
var levels_planet_buttons: Dictionary = {}
var levels_preview_tex: TextureRect
var levels_brief_title: Label
var levels_brief_meta: Label
var levels_brief_mod: Label
var levels_brief_body: Label
var levels_brief_record: Label
var levels_launch_btn: Button
var levels_sandbox_btn: Button

# Saves widgets
var saves_auto_box: VBoxContainer
var saves_grid: GridContainer

# Recipes widgets
var recipes_search_edit: LineEdit
var recipes_filter_buttons: Dictionary = {}
var recipes_count_label: Label
var recipes_matchup_buttons: Dictionary = {}
var recipes_matchup_panel: PanelContainer
var recipes_matchup_title: Label
var recipes_matchup_desc: Label
var recipes_matchup_strong_box: HBoxContainer
var recipes_matchup_weak_box: HBoxContainer
var recipes_cards_grid: GridContainer

# Lab widgets
var lab_balance_label: Label
var lab_cards_vbox: VBoxContainer

# Settings widgets
var settings_columns: GridContainer
var settings_sfx_slider: HSlider
var settings_sfx_val_label: Label
var settings_music_slider: HSlider
var settings_music_val_label: Label
var settings_voice_slider: HSlider
var settings_voice_val_label: Label
var settings_mute_cb: CheckBox
var settings_voice_mute_cb: CheckBox
var settings_autowave_cb: CheckBox
var settings_crits_cb: CheckBox
var settings_guide_cb: CheckBox
var settings_shake_cb: CheckBox
var settings_flashes_cb: CheckBox
var title_codex: PanelContainer = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	selected_level = clampi(GameState.selected_map_level, 1, Balance.MAX_MISSION_LEVELS)
	_init_starfield()
	_build_shell()
	_build_home_page()
	_build_levels_page()
	_build_saves_page()
	_build_recipes_page()
	_build_lab_page()
	_build_settings_page()
	title_codex = Btd6UpgradeCodexScript.new()
	add_child(title_codex)
	title_codex.build_codex_ui()
	title_codex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_codex.offset_left = 18.0
	title_codex.offset_top = 16.0
	title_codex.offset_right = -18.0
	title_codex.offset_bottom = -16.0

	if SfxManager != null and SfxManager.has_method("set_music_intensity"):
		SfxManager.set_music_intensity(0)
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_on_viewport_resized):
		get_viewport().size_changed.connect(_on_viewport_resized)

	var start_page: String = GameState.pending_title_page if pages.has(GameState.pending_title_page) else "home"
	GameState.pending_title_page = "home"
	apply_responsive_layout(_get_vp_size())
	open_page(start_page)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var speed: float = 0.25 if GameState.reduce_flashes else 1.0
	_anim_time += delta * speed
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if title_codex != null and title_codex.visible:
			_play_ui_sfx()
			title_codex.visible = false
			get_viewport().set_input_as_handled()
			return
		if current_page != "home":
			_play_ui_sfx()
			open_page("home")
			get_viewport().set_input_as_handled()


func _init_starfield() -> void:
	_stars_cache.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42077
	for i in range(72):
		_stars_cache.append({
			"nx": rng.randf(),
			"ny": rng.randf(),
			"r": rng.randf_range(1.0, 2.4),
			"phase": rng.randf_range(0.0, TAU),
			"tint": Color(0.55, 0.88, 1.0) if (i % 3 == 0) else (Color(1.0, 0.86, 0.54) if (i % 7 == 0) else Color(0.84, 0.92, 1.0)),
		})


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 2.0 or h <= 2.0:
		return
	# Opaque deep-space backdrop (zero battlefield peeking through)
	draw_rect(Rect2(0.0, 0.0, w, h), Color(0.035, 0.055, 0.098, 1.0), true)
	draw_rect(Rect2(0.0, 0.0, w, h * 0.45), Color(0.06, 0.11, 0.20, 0.36), true)
	# Subtle tactical grid
	var step: float = 64.0
	var gx: float = 0.0
	while gx < w:
		draw_line(Vector2(gx, 0.0), Vector2(gx, h), Color(0.18, 0.34, 0.54, 0.06), 1.0)
		gx += step
	var gy: float = 0.0
	while gy < h:
		draw_line(Vector2(0.0, gy), Vector2(w, gy), Color(0.18, 0.34, 0.54, 0.06), 1.0)
		gy += step
	# Subtle rotating Chrono-Dial rings behind the page
	var dial_c := Vector2(w * 0.82, h * 0.24)
	var dial_r: float = minf(w, h) * 0.34
	draw_arc(dial_c, dial_r, 0.0, TAU, 64, Color(0.24, 0.72, 0.96, 0.10), 2.0)
	draw_arc(dial_c, dial_r * 0.76, _anim_time * 0.18, _anim_time * 0.18 + PI * 1.2, 48, Color(1.0, 0.80, 0.32, 0.10), 2.5)
	draw_arc(dial_c, dial_r * 0.52, -_anim_time * 0.26, -_anim_time * 0.26 + PI * 0.95, 36, Color(0.38, 0.94, 0.88, 0.09), 2.0)
	# Starfield
	for s in _stars_cache:
		var tw: float = 0.45 + 0.40 * sin(_anim_time * 1.6 + float(s["phase"]))
		var col: Color = s["tint"]
		draw_circle(Vector2(float(s["nx"]) * w, float(s["ny"]) * h), float(s["r"]), Color(col.r, col.g, col.b, tw * 0.55))


func _build_shell() -> void:
	root_margin = MarginContainer.new()
	root_margin.name = "RootMargin"
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root_margin)

	shell_vbox = VBoxContainer.new()
	shell_vbox.name = "ShellVBox"
	shell_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell_vbox.add_theme_constant_override("separation", 10)
	root_margin.add_child(shell_vbox)

	sub_header = PanelContainer.new()
	sub_header.name = "SubPageHeader"
	sub_header.visible = false
	sub_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_header.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.07, 0.11, 0.18, 0.96), Color(0.36, 0.72, 0.96), 8, 12.0, 8.0))
	shell_vbox.add_child(sub_header)

	var hb := HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_theme_constant_override("separation", 12)
	sub_header.add_child(hb)

	back_button = Button.new()
	back_button.name = "BackButton"
	back_button.text = "< Back"
	back_button.custom_minimum_size = Vector2(104.0, 40.0)
	UIIcons.apply_right_button_theme(back_button, Color(0.45, 0.84, 1.0))
	back_button.pressed.connect(func() -> void:
		_play_ui_sfx()
		open_page("home")
	)
	hb.add_child(back_button)

	sub_title_label = Label.new()
	sub_title_label.name = "SubTitleLabel"
	sub_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_title_label.add_theme_font_size_override("font_size", 20)
	sub_title_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	hb.add_child(sub_title_label)

	sub_stars_label = Label.new()
	sub_stars_label.add_theme_font_size_override("font_size", 14)
	sub_stars_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
	hb.add_child(sub_stars_label)

	sub_research_label = Label.new()
	sub_research_label.add_theme_font_size_override("font_size", 14)
	sub_research_label.add_theme_color_override("font_color", Color(0.48, 0.96, 0.88))
	hb.add_child(sub_research_label)

	page_stack = Control.new()
	page_stack.name = "PageStack"
	page_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_stack.clip_contents = true
	shell_vbox.add_child(page_stack)


func _create_page_scroll(page_key: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "Page_" + page_key
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.visible = false
	page_stack.add_child(scroll)
	pages[page_key] = scroll

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)
	return content


# ==============================================================================
# PAGE 1: HOME (MAIN START MENU)
# ==============================================================================

func _build_home_page() -> void:
	var vb := _create_page_scroll("home")
	vb.add_theme_constant_override("separation", 14)

	# Hero header card (Title + Stars/Research + Vex greeting)
	var hero := PanelContainer.new()
	hero.name = "HeroCard"
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.18, 0.96), Color(0.40, 0.84, 1.0), 12, 18.0, 14.0))
	vb.add_child(hero)

	var hero_hb := HBoxContainer.new()
	hero_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_hb.add_theme_constant_override("separation", 16)
	hero.add_child(hero_hb)

	var brand_vb := VBoxContainer.new()
	brand_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_vb.add_theme_constant_override("separation", 6)
	hero_hb.add_child(brand_vb)

	var title_lbl := Label.new()
	title_lbl.name = "HeroTitle"
	title_lbl.text = "TIME DEFENSE"
	title_lbl.add_theme_font_size_override("font_size", 34)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	brand_vb.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "Rock 42 Automated Mining  ·  Fuse Towers, Bend Time, Stop the Space Termites"
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", Color(0.62, 0.90, 1.0))
	brand_vb.add_child(sub_lbl)

	var stats_hb := HBoxContainer.new()
	stats_hb.add_theme_constant_override("separation", 18)
	brand_vb.add_child(stats_hb)

	home_stars_label = Label.new()
	home_stars_label.add_theme_font_size_override("font_size", 15)
	home_stars_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	stats_hb.add_child(home_stars_label)

	home_research_label = Label.new()
	home_research_label.add_theme_font_size_override("font_size", 15)
	home_research_label.add_theme_color_override("font_color", Color(0.44, 0.98, 0.86))
	stats_hb.add_child(home_research_label)

	# Earl & H.E.L.P.E.R. intercom strip (Rock 42 Automated Mining)
	var vex_box := PanelContainer.new()
	vex_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vex_box.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.14, 0.24, 0.92), Color(0.32, 0.72, 0.92), 8, 10.0, 8.0))
	brand_vb.add_child(vex_box)

	var vex_hb := HBoxContainer.new()
	vex_hb.add_theme_constant_override("separation", 10)
	vex_box.add_child(vex_hb)

	var earl_tex: Texture2D = SpriteLibrary.get_character_texture("earl")
	if earl_tex != null:
		var earl_pic := TextureRect.new()
		earl_pic.texture = earl_tex
		earl_pic.custom_minimum_size = Vector2(56.0, 56.0)
		earl_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		earl_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vex_hb.add_child(earl_pic)

	home_vex_quote_label = Label.new()
	home_vex_quote_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_vex_quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	home_vex_quote_label.add_theme_font_size_override("font_size", 13)
	home_vex_quote_label.add_theme_color_override("font_color", Color(0.90, 0.96, 1.0))
	vex_hb.add_child(home_vex_quote_label)

	var open_trees_btn := Button.new()
	open_trees_btn.name = "HomeUpgradeTreesButton"
	open_trees_btn.text = "3x5 UPGRADES"
	open_trees_btn.custom_minimum_size = Vector2(126.0, 44.0)
	open_trees_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	open_trees_btn.add_theme_font_size_override("font_size", 13)
	UIIcons.apply_right_button_theme(open_trees_btn, Color(0.28, 0.92, 0.44), true)
	open_trees_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		if title_codex != null:
			title_codex.apply_responsive_scale(_is_portrait)
			title_codex.open_for_tower("blaster")
	)
	vex_hb.add_child(open_trees_btn)

	# Prominent Continue Auto-Save button (visible only when an Auto-Save exists)
	home_continue_btn = Button.new()
	home_continue_btn.name = "ContinueAutosaveButton"
	home_continue_btn.visible = false
	home_continue_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_continue_btn.custom_minimum_size = Vector2(0.0, 56.0)
	home_continue_btn.icon = UIIcons.create_icon("save")
	home_continue_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	home_continue_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	home_continue_btn.add_theme_constant_override("h_separation", 10)
	home_continue_btn.add_theme_font_size_override("font_size", 16)
	UIIcons.apply_right_button_theme(home_continue_btn, Color(0.34, 0.98, 0.70), true)
	home_continue_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		_launch_saved_slot(SaveManager.AUTOSAVE_SLOT_ID)
	)
	vb.add_child(home_continue_btn)

	# 6 Main Navigation Cards (2 columns on Desktop/Wide, 1 column on Portrait)
	home_cards_grid = GridContainer.new()
	home_cards_grid.name = "HomeCardsGrid"
	home_cards_grid.columns = 2
	home_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_cards_grid.add_theme_constant_override("h_separation", 12)
	home_cards_grid.add_theme_constant_override("v_separation", 12)
	vb.add_child(home_cards_grid)

	_add_home_nav_card("levels", "Choose Level", "Pick a Rock 42 sector, set difficulty, and launch your shift.", "target", Color(1.0, 0.82, 0.32), true)
	home_saves_sub_label = _add_home_nav_card("saves", "Load Saved Game", "Resume from Auto-Save or your 8 local save slots.", "save", Color(0.42, 0.88, 1.0), false)
	_add_home_nav_card("recipes", "Upgrades & Fusions", "Inspect all 35 towers, 5-2-0 upgrade trees, matchups, and Apex perks.", "book", Color(0.95, 0.72, 0.28), false)
	home_lab_sub_label = _add_home_nav_card("lab", "Research Lab", "Spend Research on permanent tower and Citadel upgrades.", "hive_breaker", Color(0.36, 0.96, 0.78), false)
	_add_home_nav_card("sandbox", "Sandbox Mode", "Unlimited cash, instant builds, and wave jump controls.", "manipulator", Color(0.76, 0.56, 1.0), false)
	_add_home_nav_card("settings", "Settings", "Sound effects, music volume, auto-wave, and accessibility.", "menu", Color(0.62, 0.78, 0.96), false)


func _add_home_nav_card(action_key: String, title_txt: String, desc_txt: String, icon_kind: String, accent: Color, highlight: bool) -> Label:
	var btn := Button.new()
	btn.name = "NavCard_" + action_key
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0.0, 92.0)
	UIIcons.apply_right_button_theme(btn, accent, highlight)
	home_cards_grid.add_child(btn)
	home_nav_buttons[action_key] = btn

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	btn.add_child(margin)

	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 12)
	margin.add_child(hb)

	var ic := TextureRect.new()
	ic.texture = UIIcons.create_icon(icon_kind)
	ic.custom_minimum_size = Vector2(36.0, 36.0)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(ic)

	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_theme_constant_override("separation", 3)
	hb.add_child(tv)

	var t_lbl := Label.new()
	t_lbl.text = title_txt
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_lbl.add_theme_font_size_override("font_size", 17)
	t_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84) if highlight else Color(0.95, 0.98, 1.0))
	tv.add_child(t_lbl)

	var d_lbl := Label.new()
	d_lbl.text = desc_txt
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d_lbl.add_theme_font_size_override("font_size", 12)
	d_lbl.add_theme_color_override("font_color", Color(0.76, 0.86, 0.96))
	tv.add_child(d_lbl)

	var key_copy: String = action_key
	btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		if key_copy == "sandbox":
			_launch_level(selected_level, true)
		else:
			open_page(key_copy)
	)
	return d_lbl


func _refresh_home_page() -> void:
	var stars_txt: String = "Stars: %d / %d" % [GameState.get_total_campaign_stars(), GameState.get_max_campaign_stars()]
	if bool(GameState.achievements.get("cold_lunch", false)):
		stars_txt += "  •  Cold Lunch Unlocked"
	var res_txt: String = "Research: %d R" % GameState.meta_research
	home_stars_label.text = stars_txt
	home_research_label.text = res_txt

	var auto_sum: Dictionary = SaveManager.get_slot_summary(SaveManager.AUTOSAVE_SLOT_ID, save_base_dir)
	var has_auto: bool = bool(auto_sum.get("exists", false))
	home_continue_btn.visible = has_auto
	if has_auto:
		var d_name: String = str(Balance.DIFFICULTY_PRESETS.get(str(auto_sum.get("difficulty", "standard")), {}).get("name", "Standard"))
		home_continue_btn.text = "  Continue Auto-Save  —  %s  ·  Wave %d (%s)  ·  $%d  ·  %d Lives" % [
			str(auto_sum.get("map_name", "Sector 1")),
			int(auto_sum.get("wave_number", 1)),
			d_name,
			int(auto_sum.get("money", 0)),
			int(auto_sum.get("lives", 20)),
		]

	var manual_used: int = 0
	for i in range(1, SaveManager.MANUAL_SLOT_COUNT + 1):
		if bool(SaveManager.get_slot_summary("slot_%d" % i, save_base_dir).get("exists", false)):
			manual_used += 1
	if home_saves_sub_label != null:
		home_saves_sub_label.text = "%d of %d manual slots used%s." % [
			manual_used,
			SaveManager.MANUAL_SLOT_COUNT,
			" + Auto-Save ready" if has_auto else "",
		]
	if home_lab_sub_label != null:
		home_lab_sub_label.text = "%d R ready to spend on permanent tower, ability, and Citadel upgrades." % GameState.meta_research

	if has_auto:
		home_vex_quote_label.text = "Earl: \"Your last shift is parked right at Wave %d in %s. Jump back in, or check the Workshop Lab first.\"" % [
			int(auto_sum.get("wave_number", 1)), str(auto_sum.get("map_name", "Rock 42: Outer Surface"))
		]
	elif GameState.meta_research >= 100:
		home_vex_quote_label.text = "Earl: \"You've got %d Research sitting on the bench. Spend it in the Lab before those termites chew through another bulkhead.\"" % GameState.meta_research
	else:
		home_vex_quote_label.text = "Earl: \"Hey Helper, the space termites took my lunchbox and you locked me in the workshop. Pick a sector or check my napkin combos!\""


# ==============================================================================
# PAGE 2: CHOOSE LEVEL
# ==============================================================================

func _build_levels_page() -> void:
	var vb := _create_page_scroll("levels")
	vb.add_theme_constant_override("separation", 12)

	# Difficulty selection bar
	var diff_panel := PanelContainer.new()
	diff_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), Color(0.36, 0.64, 0.90), 8, 12.0, 10.0))
	vb.add_child(diff_panel)

	var diff_vb := VBoxContainer.new()
	diff_vb.add_theme_constant_override("separation", 6)
	diff_panel.add_child(diff_vb)

	var diff_hb := HBoxContainer.new()
	diff_hb.add_theme_constant_override("separation", 8)
	diff_vb.add_child(diff_hb)

	var diff_lbl := Label.new()
	diff_lbl.text = "Difficulty:"
	diff_lbl.add_theme_font_size_override("font_size", 14)
	diff_lbl.add_theme_color_override("font_color", Color(0.76, 0.90, 1.0))
	diff_hb.add_child(diff_lbl)

	for dk in Balance.DIFFICULTY_ORDER:
		var dcfg: Dictionary = Balance.DIFFICULTY_PRESETS[dk]
		var dbtn := Button.new()
		dbtn.name = "DiffBtn_" + dk
		dbtn.text = str(dcfg["name"])
		dbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dbtn.custom_minimum_size = Vector2(0.0, 38.0)
		var dk_copy: String = dk
		dbtn.pressed.connect(func() -> void:
			_play_ui_sfx()
			GameState.set_difficulty(dk_copy)
			_refresh_levels_page()
		)
		diff_hb.add_child(dbtn)
		levels_diff_buttons[dk] = dbtn

	levels_diff_desc = Label.new()
	levels_diff_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	levels_diff_desc.add_theme_font_size_override("font_size", 12)
	levels_diff_desc.add_theme_color_override("font_color", Color(0.84, 0.92, 1.0))
	diff_vb.add_child(levels_diff_desc)

	# Planet list + Selected Planet briefing split
	levels_split_box = BoxContainer.new()
	levels_split_box.name = "LevelsSplitBox"
	levels_split_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_split_box.add_theme_constant_override("separation", 12)
	vb.add_child(levels_split_box)

	levels_list_vbox = VBoxContainer.new()
	levels_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_list_vbox.size_flags_stretch_ratio = 0.9
	levels_list_vbox.add_theme_constant_override("separation", 8)
	levels_split_box.add_child(levels_list_vbox)

	for lid in range(1, Balance.MAX_MISSION_LEVELS + 1):
		var pbtn := Button.new()
		pbtn.name = "PlanetBtn_%d" % lid
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(0.0, 62.0)
		pbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		pbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var lid_copy: int = lid
		pbtn.pressed.connect(func() -> void:
			_play_ui_sfx()
			selected_level = lid_copy
			GameState.select_level(lid_copy)
			_refresh_levels_page()
		)
		levels_list_vbox.add_child(pbtn)
		levels_planet_buttons[lid] = pbtn

	# Selected planet detail card
	var brief_card := PanelContainer.new()
	brief_card.name = "PlanetBriefCard"
	brief_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brief_card.size_flags_stretch_ratio = 1.3
	brief_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.18, 0.96), Color(0.42, 0.84, 1.0), 10, 14.0, 12.0))
	levels_split_box.add_child(brief_card)

	var bvb := VBoxContainer.new()
	bvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bvb.add_theme_constant_override("separation", 8)
	brief_card.add_child(bvb)

	levels_preview_tex = TextureRect.new()
	levels_preview_tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_preview_tex.custom_minimum_size = Vector2(0.0, 145.0)
	levels_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	levels_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bvb.add_child(levels_preview_tex)

	levels_brief_title = Label.new()
	levels_brief_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	levels_brief_title.add_theme_font_size_override("font_size", 20)
	levels_brief_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.40))
	bvb.add_child(levels_brief_title)

	levels_brief_meta = Label.new()
	levels_brief_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	levels_brief_meta.add_theme_font_size_override("font_size", 12)
	levels_brief_meta.add_theme_color_override("font_color", Color(0.60, 0.88, 1.0))
	bvb.add_child(levels_brief_meta)

	levels_brief_mod = Label.new()
	levels_brief_mod.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	levels_brief_mod.add_theme_font_size_override("font_size", 13)
	levels_brief_mod.add_theme_color_override("font_color", Color(0.45, 0.98, 0.78))
	bvb.add_child(levels_brief_mod)

	levels_brief_body = Label.new()
	levels_brief_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	levels_brief_body.add_theme_font_size_override("font_size", 13)
	levels_brief_body.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	bvb.add_child(levels_brief_body)

	levels_brief_record = Label.new()
	levels_brief_record.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	levels_brief_record.add_theme_font_size_override("font_size", 12)
	levels_brief_record.add_theme_color_override("font_color", Color(1.0, 0.86, 0.42))
	bvb.add_child(levels_brief_record)

	var act_hb := HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	bvb.add_child(act_hb)

	levels_launch_btn = Button.new()
	levels_launch_btn.name = "LaunchMissionButton"
	levels_launch_btn.text = "Launch Mission"
	levels_launch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_launch_btn.custom_minimum_size = Vector2(0.0, 48.0)
	levels_launch_btn.add_theme_font_size_override("font_size", 16)
	UIIcons.apply_right_button_theme(levels_launch_btn, Color(0.32, 0.98, 0.68), true)
	levels_launch_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		_launch_level(selected_level, false)
	)
	act_hb.add_child(levels_launch_btn)

	levels_sandbox_btn = Button.new()
	levels_sandbox_btn.name = "LaunchSandboxButton"
	levels_sandbox_btn.text = "Sandbox Mode"
	levels_sandbox_btn.custom_minimum_size = Vector2(150.0, 48.0)
	levels_sandbox_btn.add_theme_font_size_override("font_size", 14)
	UIIcons.apply_right_button_theme(levels_sandbox_btn, Color(0.76, 0.56, 1.0), false)
	levels_sandbox_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		_launch_level(selected_level, true)
	)
	act_hb.add_child(levels_sandbox_btn)


func _refresh_levels_page() -> void:
	for dk in levels_diff_buttons.keys():
		var dbtn: Button = levels_diff_buttons[dk]
		var active: bool = (dk == GameState.difficulty_key)
		var col: Color = Color(1.0, 0.48, 0.36) if dk == "nightmare" else (Color(1.0, 0.82, 0.32) if dk == "hard" else Color(0.38, 0.92, 1.0))
		UIIcons.apply_right_button_theme(dbtn, col, active)
	var cur_dcfg: Dictionary = GameState.get_difficulty_cfg()
	levels_diff_desc.text = "%s: %s" % [str(cur_dcfg.get("name", "Standard")), str(cur_dcfg.get("desc", ""))]

	for lid in range(1, Balance.MAX_MISSION_LEVELS + 1):
		var lcfg: Dictionary = Balance.LEVELS[lid]
		var pbtn: Button = levels_planet_buttons[lid]
		var unlocked: bool = GameState.is_planet_unlocked(lid)
		var stars: int = GameState.get_level_stars(lid)
		var star_str: String = Balance.format_star_badge(stars)
		var best_w: int = GameState.get_level_best_wave(lid)
		var best_str: String = ("Best W%d" % best_w) if best_w > 0 else "Unexplored"
		pbtn.disabled = not unlocked
		pbtn.text = "  %d. %s   %s\n  %s  ·  %s" % [lid, str(lcfg["planet_name"]), star_str, str(lcfg["biome"]), best_str]
		UIIcons.apply_right_button_theme(pbtn, Color(1.0, 0.84, 0.34) if lid == selected_level else Color(0.38, 0.68, 0.94), lid == selected_level)

	var scfg: Dictionary = Balance.LEVELS.get(selected_level, Balance.LEVELS[1])
	var bg_tex: Texture2D = SpriteLibrary.get_planet_background(str(scfg.get("planet_id", "")))
	levels_preview_tex.texture = bg_tex
	levels_preview_tex.visible = (bg_tex != null)
	levels_brief_title.text = "%d. %s" % [selected_level, str(scfg.get("name", "Planet"))]
	levels_brief_meta.text = "%s  ·  %s" % [str(scfg.get("biome", "")), str(scfg.get("zone_type", ""))]
	levels_brief_mod.text = str(scfg.get("modifier_label", "Standard Rules"))
	levels_brief_body.text = str(scfg.get("description", ""))
	var st: int = GameState.get_level_stars(selected_level)
	var bw: int = GameState.get_level_best_wave(selected_level)
	levels_brief_record.text = "Record: %s (%d/3 Stars)  ·  Best Wave: %s" % [
		Balance.format_star_badge(st), st, str(bw) if bw > 0 else "-"
	]
	levels_launch_btn.disabled = not GameState.is_planet_unlocked(selected_level)


# ==============================================================================
# PAGE 3: SAVED GAMES (AUTO-SAVE + 8 MANUAL SLOTS)
# ==============================================================================

func _build_saves_page() -> void:
	var vb := _create_page_scroll("saves")
	vb.add_theme_constant_override("separation", 12)

	var note_lbl := Label.new()
	note_lbl.text = "Every save restores cleanly to the start of the saved wave. Auto-Save updates automatically after each wave."
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_lbl.add_theme_font_size_override("font_size", 13)
	note_lbl.add_theme_color_override("font_color", Color(0.76, 0.90, 1.0))
	vb.add_child(note_lbl)

	saves_auto_box = VBoxContainer.new()
	saves_auto_box.name = "AutoSaveBox"
	saves_auto_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(saves_auto_box)

	var manual_hdr := Label.new()
	manual_hdr.text = "Manual Save Slots (1–8)"
	manual_hdr.add_theme_font_size_override("font_size", 16)
	manual_hdr.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	vb.add_child(manual_hdr)

	saves_grid = GridContainer.new()
	saves_grid.name = "ManualSavesGrid"
	saves_grid.columns = 2
	saves_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	saves_grid.add_theme_constant_override("h_separation", 10)
	saves_grid.add_theme_constant_override("v_separation", 10)
	vb.add_child(saves_grid)


func _refresh_saves_page() -> void:
	for ch in saves_auto_box.get_children():
		saves_auto_box.remove_child(ch)
		ch.queue_free()
	for ch in saves_grid.get_children():
		saves_grid.remove_child(ch)
		ch.queue_free()

	var auto_sum: Dictionary = SaveManager.get_slot_summary(SaveManager.AUTOSAVE_SLOT_ID, save_base_dir)
	saves_auto_box.add_child(_make_save_slot_card(SaveManager.AUTOSAVE_SLOT_ID, "Auto-Save Slot", auto_sum, true))

	for i in range(1, SaveManager.MANUAL_SLOT_COUNT + 1):
		var sid: String = "slot_%d" % i
		var summary: Dictionary = SaveManager.get_slot_summary(sid, save_base_dir)
		saves_grid.add_child(_make_save_slot_card(sid, "Save Slot %d" % i, summary, false))


func _make_save_slot_card(slot_id: String, title_txt: String, summary: Dictionary, is_auto: bool) -> PanelContainer:
	var exists: bool = bool(summary.get("exists", false))
	var accent: Color = Color(0.34, 0.96, 0.76) if is_auto else (Color(0.42, 0.84, 1.0) if exists else Color(0.28, 0.36, 0.48))
	var card := PanelContainer.new()
	card.name = "SaveCard_" + slot_id
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), accent, 8, 12.0, 10.0))

	var hb := HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_theme_constant_override("separation", 10)
	card.add_child(hb)

	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 3)
	hb.add_child(tv)

	var hdr_lbl := Label.new()
	hdr_lbl.text = title_txt
	hdr_lbl.add_theme_font_size_override("font_size", 15)
	hdr_lbl.add_theme_color_override("font_color", Color(0.48, 1.0, 0.82) if is_auto else Color(0.95, 0.98, 1.0))
	tv.add_child(hdr_lbl)

	var info_lbl := Label.new()
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_lbl.add_theme_font_size_override("font_size", 12)
	if exists:
		var d_name: String = str(Balance.DIFFICULTY_PRESETS.get(str(summary.get("difficulty", "standard")), {}).get("name", "Standard"))
		var mode_tag: String = "  ·  Endless" if bool(summary.get("is_endless", false)) else ("  ·  Sandbox" if bool(summary.get("is_sandbox", false)) else "")
		info_lbl.text = "%s  ·  Wave %d (%s%s)\n$%d  ·  %d Lives  ·  %d Towers  ·  %s" % [
			str(summary.get("map_name", "Sector 1")),
			int(summary.get("wave_number", 1)),
			d_name,
			mode_tag,
			int(summary.get("money", 0)),
			int(summary.get("lives", 20)),
			int(summary.get("tower_count", 0)),
			str(summary.get("saved_at_text", "")),
		]
		info_lbl.add_theme_color_override("font_color", Color(0.86, 0.94, 1.0))
	else:
		info_lbl.text = "No Auto-Save yet. Finish a wave in any level to create one." if is_auto else "Empty slot. Open the Menu during a run to save here."
		info_lbl.add_theme_color_override("font_color", Color(0.56, 0.66, 0.78))
	tv.add_child(info_lbl)

	var btn_vb := VBoxContainer.new()
	btn_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_vb.add_theme_constant_override("separation", 6)
	hb.add_child(btn_vb)

	var load_btn := Button.new()
	load_btn.name = "LoadBtn_" + slot_id
	load_btn.text = "Load"
	load_btn.custom_minimum_size = Vector2(88.0, 36.0)
	load_btn.disabled = not exists
	UIIcons.apply_right_button_theme(load_btn, Color(0.34, 0.96, 0.70), exists and is_auto)
	var sid_copy: String = slot_id
	load_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		_launch_saved_slot(sid_copy)
	)
	btn_vb.add_child(load_btn)

	if exists:
		var del_btn := Button.new()
		del_btn.name = "DelBtn_" + slot_id
		del_btn.text = "Delete"
		del_btn.custom_minimum_size = Vector2(88.0, 32.0)
		UIIcons.apply_right_button_theme(del_btn, Color(0.95, 0.42, 0.42), false)
		del_btn.pressed.connect(func() -> void:
			_play_ui_sfx()
			SaveManager.delete_slot(sid_copy, save_base_dir)
			_refresh_saves_page()
			_refresh_home_page()
		)
		btn_vb.add_child(del_btn)

	return card


# ==============================================================================
# PAGE 4: DETAILED COMBINATIONS BOOK
# ==============================================================================

func _build_recipes_page() -> void:
	var vb := _create_page_scroll("recipes")
	vb.add_theme_constant_override("separation", 10)

	# Search + Count + Base-Tower Filter Bar
	var ctrl_panel := PanelContainer.new()
	ctrl_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctrl_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), Color(0.92, 0.72, 0.28), 8, 12.0, 10.0))
	vb.add_child(ctrl_panel)

	var cvb := VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 8)
	ctrl_panel.add_child(cvb)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	cvb.add_child(top_hb)

	recipes_search_edit = LineEdit.new()
	recipes_search_edit.name = "RecipesSearchEdit"
	recipes_search_edit.placeholder_text = "Search combos, damage types, roles, or Apex perks..."
	recipes_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recipes_search_edit.custom_minimum_size = Vector2(0.0, 36.0)
	recipes_search_edit.text_changed.connect(func(_t: String) -> void: _refresh_recipes_cards())
	top_hb.add_child(recipes_search_edit)

	recipes_count_label = Label.new()
	recipes_count_label.name = "RecipesCountLabel"
	recipes_count_label.add_theme_font_size_override("font_size", 13)
	recipes_count_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	top_hb.add_child(recipes_count_label)

	var filter_flow := HFlowContainer.new()
	filter_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_flow.add_theme_constant_override("h_separation", 6)
	filter_flow.add_theme_constant_override("v_separation", 6)
	cvb.add_child(filter_flow)

	var all_btn := Button.new()
	all_btn.name = "FilterBtn_all"
	all_btn.text = "All (28)"
	all_btn.custom_minimum_size = Vector2(78.0, 34.0)
	all_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		selected_recipe_filter = "all"
		_refresh_recipes_page()
	)
	filter_flow.add_child(all_btn)
	recipes_filter_buttons["all"] = all_btn

	var filter_names := {
		"blaster": "Blaster",
		"mortar": "Mortar",
		"laser": "Laser",
		"slow": "Slow",
		"railgun": "Railgun",
		"annihilator": "Annihilator",
		"relay": "Relay",
	}
	for bk in Balance.BASE_TOWER_KEYS:
		var bbtn := Button.new()
		bbtn.name = "FilterBtn_" + bk
		var short_n: String = str(filter_names.get(bk, bk.capitalize()))
		bbtn.text = " " + short_n
		bbtn.icon = UIIcons.create_icon(bk)
		bbtn.custom_minimum_size = Vector2(0.0, 34.0)
		var bk_copy: String = bk
		bbtn.pressed.connect(func() -> void:
			_play_ui_sfx()
			selected_recipe_filter = bk_copy
			_refresh_recipes_page()
		)
		filter_flow.add_child(bbtn)
		recipes_filter_buttons[bk] = bbtn

	# Interactive Damage & Defense Matchup Strip
	recipes_matchup_panel = PanelContainer.new()
	recipes_matchup_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recipes_matchup_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.11, 0.19, 0.96), Color(0.38, 0.82, 1.0), 8, 12.0, 8.0))
	vb.add_child(recipes_matchup_panel)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 6)
	recipes_matchup_panel.add_child(mvb)

	var m_flow := HFlowContainer.new()
	m_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_flow.add_theme_constant_override("h_separation", 6)
	m_flow.add_theme_constant_override("v_separation", 6)
	mvb.add_child(m_flow)

	for mk in MATCHUP_KEYS:
		var mbtn := Button.new()
		mbtn.name = "MatchupBtn_" + mk
		mbtn.icon = UIIcons.create_icon(mk)
		mbtn.text = " " + str(HudScript.TYPE_SHORT_NAMES.get(mk, mk))
		mbtn.custom_minimum_size = Vector2(0.0, 30.0)
		mbtn.add_theme_font_size_override("font_size", 11)
		var mk_copy: String = mk
		mbtn.pressed.connect(func() -> void:
			_play_ui_sfx()
			selected_matchup_key = mk_copy
			_refresh_matchup_strip()
		)
		m_flow.add_child(mbtn)
		recipes_matchup_buttons[mk] = mbtn

	recipes_matchup_title = Label.new()
	recipes_matchup_title.add_theme_font_size_override("font_size", 14)
	recipes_matchup_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
	mvb.add_child(recipes_matchup_title)

	recipes_matchup_desc = Label.new()
	recipes_matchup_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recipes_matchup_desc.add_theme_font_size_override("font_size", 12)
	recipes_matchup_desc.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	mvb.add_child(recipes_matchup_desc)

	var sw_hb := HFlowContainer.new()
	sw_hb.add_theme_constant_override("h_separation", 14)
	sw_hb.add_theme_constant_override("v_separation", 4)
	mvb.add_child(sw_hb)

	recipes_matchup_strong_box = HBoxContainer.new()
	recipes_matchup_strong_box.add_theme_constant_override("separation", 6)
	sw_hb.add_child(recipes_matchup_strong_box)

	recipes_matchup_weak_box = HBoxContainer.new()
	recipes_matchup_weak_box.add_theme_constant_override("separation", 6)
	sw_hb.add_child(recipes_matchup_weak_box)

	recipes_cards_grid = GridContainer.new()
	recipes_cards_grid.name = "RecipesCardsGrid"
	recipes_cards_grid.columns = 2
	recipes_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recipes_cards_grid.add_theme_constant_override("h_separation", 10)
	recipes_cards_grid.add_theme_constant_override("v_separation", 10)
	vb.add_child(recipes_cards_grid)


func _refresh_recipes_page() -> void:
	for fk in recipes_filter_buttons.keys():
		var fbtn: Button = recipes_filter_buttons[fk]
		var active: bool = (fk == selected_recipe_filter)
		UIIcons.apply_right_button_theme(fbtn, Color(1.0, 0.84, 0.34) if active else Color(0.38, 0.68, 0.94), active)
	_refresh_matchup_strip()
	_refresh_recipes_cards()


func _refresh_matchup_strip() -> void:
	for mk in recipes_matchup_buttons.keys():
		var mbtn: Button = recipes_matchup_buttons[mk]
		var info: Dictionary = HudScript.TYPE_GUIDE_DATA.get(mk, {})
		var accent: Color = info.get("accent", Color(0.45, 0.84, 1.0))
		UIIcons.apply_right_button_theme(mbtn, accent, mk == selected_matchup_key)

	var cur: Dictionary = HudScript.TYPE_GUIDE_DATA.get(selected_matchup_key, {})
	recipes_matchup_title.text = str(cur.get("title", "Matchup Guide"))
	recipes_matchup_title.add_theme_color_override("font_color", cur.get("accent", Color(1.0, 0.88, 0.40)))
	recipes_matchup_desc.text = str(cur.get("desc", ""))

	_fill_matchup_badge_row(recipes_matchup_strong_box, str(cur.get("strong_label", "Strong:")), cur.get("strong", []), Color(0.42, 0.98, 0.72))
	_fill_matchup_badge_row(recipes_matchup_weak_box, str(cur.get("weak_label", "Weak:")), cur.get("weak", []), Color(1.0, 0.56, 0.48))


func _fill_matchup_badge_row(box: HBoxContainer, prefix: String, keys: Array, col: Color) -> void:
	for ch in box.get_children():
		box.remove_child(ch)
		ch.queue_free()
	var pl := Label.new()
	pl.text = prefix
	pl.add_theme_font_size_override("font_size", 11)
	pl.add_theme_color_override("font_color", col)
	box.add_child(pl)
	if keys.is_empty():
		var none_l := Label.new()
		none_l.text = "None"
		none_l.add_theme_font_size_override("font_size", 11)
		none_l.add_theme_color_override("font_color", Color(0.68, 0.76, 0.86))
		box.add_child(none_l)
		return
	for k in keys:
		var ks: String = str(k)
		var b := Button.new()
		b.icon = UIIcons.create_icon(ks)
		b.text = " " + str(HudScript.TYPE_SHORT_NAMES.get(ks, ks))
		b.custom_minimum_size = Vector2(0.0, 26.0)
		b.add_theme_font_size_override("font_size", 10)
		UIIcons.apply_right_button_theme(b, col.darkened(0.15), false)
		b.pressed.connect(func() -> void:
			_play_ui_sfx()
			selected_matchup_key = ks
			_refresh_matchup_strip()
		)
		box.add_child(b)


func _combo_detects_cloaked(cfg: Dictionary) -> bool:
	if bool(cfg.get("reveals_cloaked_on_hit", false)) or bool(cfg.get("aura_camo_grant", false)) or bool(cfg.get("spawns_bubble", false)) or bool(cfg.get("radial_time_wave", false)):
		return true
	var dt: String = str(cfg.get("damage_type", ""))
	return dt == "Time" or dt == "Laser" or dt == "Shock"


func _dtype_icon_key(dtype: String) -> String:
	match dtype.to_lower():
		"piercing": return "dmg_piercing"
		"laser": return "dmg_laser"
		"time": return "dmg_time"
		"shock": return "dmg_shock"
		"support": return "dmg_support"
		_: return "dmg_normal"


func _refresh_recipes_cards() -> void:
	for ch in recipes_cards_grid.get_children():
		recipes_cards_grid.remove_child(ch)
		ch.queue_free()

	var q: String = recipes_search_edit.text.strip_edges().to_lower() if recipes_search_edit != null else ""
	var bkeys: Array[String] = Balance.BASE_TOWER_KEYS
	var shown: int = 0
	for i in range(bkeys.size()):
		for j in range(i, bkeys.size()):
			var ba: String = bkeys[i]
			var bb: String = bkeys[j]
			if selected_recipe_filter != "all" and ba != selected_recipe_filter and bb != selected_recipe_filter:
				continue
			var ck: String = Balance.get_combo_key(ba, bb)
			if not Balance.TOWERS.has(ck):
				continue
			var cfg: Dictionary = Balance.TOWERS[ck]
			var t4: Dictionary = Balance.get_combo_evolution_cfg(ck, 1)
			var t5: Dictionary = Balance.get_combo_evolution_cfg(ck, 2)
			var blurb: String = str(HudScript.COMBO_CARD_BLURBS.get(ck, ComedyLines.get_tower_flavor(ck)))
			var hay: String = ("%s %s %s %s %s %s %s %s %s" % [
				str(Balance.TOWERS[ba]["name"]), str(Balance.TOWERS[bb]["name"]),
				str(cfg["name"]), str(cfg.get("damage_type", "")), blurb,
				str(t4.get("name", "")), str(t4.get("desc", "")),
				str(t5.get("name", "")), str(t5.get("desc", "")),
			]).to_lower()
			if q != "" and not hay.contains(q):
				continue
			recipes_cards_grid.add_child(_make_recipe_detail_card(ba, bb, ck, cfg, blurb, t4, t5))
			shown += 1
	recipes_count_label.text = "Showing %d of 28" % shown


func _make_recipe_detail_card(ba: String, bb: String, ck: String, cfg: Dictionary, blurb: String, t4: Dictionary, t5: Dictionary) -> PanelContainer:
	var is_same: bool = (ba == bb)
	var border_col: Color = Color(0.95, 0.78, 0.30) if is_same else Color(0.36, 0.68, 0.94)
	var card := PanelContainer.new()
	card.name = "RecipeCard_" + ck.replace("+", "_")
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), border_col, 8, 12.0, 10.0))

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	card.add_child(vb)

	# Top row: [Pic A] + [Pic B] = [Result]  +  Title / Merge Cost / Badges
	var top_hb := HBoxContainer.new()
	top_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_theme_constant_override("separation", 10)
	vb.add_child(top_hb)

	var eq_hb := HBoxContainer.new()
	eq_hb.add_theme_constant_override("separation", 4)
	eq_hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_hb.add_child(eq_hb)

	var tex_a: Texture2D = SpriteLibrary.get_ui_badge_icon(ba, 32)
	if tex_a == null:
		tex_a = UIIcons.create_icon(ba)
	var tex_b: Texture2D = SpriteLibrary.get_ui_badge_icon(bb, 32)
	if tex_b == null:
		tex_b = UIIcons.create_icon(bb)
	var tex_r: Texture2D = SpriteLibrary.get_ui_badge_icon(ck, 40)
	if tex_r == null:
		tex_r = tex_a

	for item in [[tex_a, 32, str(Balance.TOWERS[ba]["name"])], ["+", 0, ""], [tex_b, 32, str(Balance.TOWERS[bb]["name"])], ["=", 0, ""], [tex_r, 40, str(cfg["name"])]]:
		if item[0] is String:
			var sym := Label.new()
			sym.text = str(item[0])
			sym.add_theme_font_size_override("font_size", 14)
			sym.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36) if item[0] == "=" else Color(0.65, 0.88, 1.0))
			eq_hb.add_child(sym)
		else:
			var tr := TextureRect.new()
			tr.texture = item[0]
			tr.custom_minimum_size = Vector2(float(item[1]), float(item[1]))
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.tooltip_text = str(item[2])
			eq_hb.add_child(tr)

	var head_vb := VBoxContainer.new()
	head_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_vb.add_theme_constant_override("separation", 3)
	top_hb.add_child(head_vb)

	var name_lbl := Label.new()
	name_lbl.text = "%s  (Merge +$%d)" % [str(cfg["name"]), Balance.get_merge_surcharge(ba, bb)]
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42) if is_same else Color(0.55, 0.95, 1.0))
	head_vb.add_child(name_lbl)

	var badges_hb := HFlowContainer.new()
	badges_hb.add_theme_constant_override("h_separation", 8)
	badges_hb.add_theme_constant_override("v_separation", 2)
	head_vb.add_child(badges_hb)

	var dtype: String = str(cfg.get("damage_type", "Normal"))
	var dk_ic := _dtype_icon_key(dtype)
	var dmg_btn := Button.new()
	dmg_btn.icon = UIIcons.create_icon(dk_ic)
	dmg_btn.text = " " + dtype
	dmg_btn.custom_minimum_size = Vector2(0.0, 24.0)
	dmg_btn.add_theme_font_size_override("font_size", 11)
	UIIcons.apply_right_button_theme(dmg_btn, Color(0.38, 0.72, 0.96), false)
	dmg_btn.pressed.connect(func() -> void:
		_play_ui_sfx()
		selected_matchup_key = dk_ic
		_refresh_matchup_strip()
	)
	badges_hb.add_child(dmg_btn)

	if _combo_detects_cloaked(cfg):
		var cloak_hb := HBoxContainer.new()
		cloak_hb.add_theme_constant_override("separation", 4)
		var eye_tr := TextureRect.new()
		eye_tr.texture = UIIcons.create_icon("eye")
		eye_tr.custom_minimum_size = Vector2(18.0, 18.0)
		eye_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cloak_hb.add_child(eye_tr)
		var eye_lbl := Label.new()
		eye_lbl.text = "Detects Cloaked"
		eye_lbl.add_theme_font_size_override("font_size", 11)
		eye_lbl.add_theme_color_override("font_color", Color(0.94, 0.62, 1.0))
		cloak_hb.add_child(eye_lbl)
		badges_hb.add_child(cloak_hb)

	var blurb_lbl := Label.new()
	blurb_lbl.text = blurb
	blurb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb_lbl.add_theme_font_size_override("font_size", 12)
	blurb_lbl.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	vb.add_child(blurb_lbl)

	if not t4.is_empty():
		var t4_lbl := Label.new()
		t4_lbl.text = "Tier 4 · %s ($%d): %s" % [str(t4.get("name", "")), int(t4.get("cost", 0)), str(t4.get("desc", ""))]
		t4_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t4_lbl.add_theme_font_size_override("font_size", 11)
		t4_lbl.add_theme_color_override("font_color", Color(0.56, 0.94, 1.0))
		vb.add_child(t4_lbl)

	if not t5.is_empty():
		var t5_desc: String = str(t5.get("desc", ""))
		if t5_desc.begins_with("Apex: "):
			t5_desc = t5_desc.substr(6)
		var t5_lbl := Label.new()
		t5_lbl.text = "[APEX] %s ($%d): %s" % [str(t5.get("name", "")), int(t5.get("cost", 0)), t5_desc]
		t5_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t5_lbl.add_theme_font_size_override("font_size", 11)
		t5_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
		vb.add_child(t5_lbl)

	return card


# ==============================================================================
# PAGE 5: RESEARCH LAB (PERMANENT UPGRADES OUTSIDE LEVELS)
# ==============================================================================

func _build_lab_page() -> void:
	var vb := _create_page_scroll("lab")
	vb.add_theme_constant_override("separation", 12)

	var banner := PanelContainer.new()
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.11, 0.18, 0.96), Color(0.36, 0.96, 0.78), 10, 14.0, 12.0))
	vb.add_child(banner)

	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 4)
	banner.add_child(bvb)

	lab_balance_label = Label.new()
	lab_balance_label.name = "LabBalanceLabel"
	lab_balance_label.add_theme_font_size_override("font_size", 20)
	lab_balance_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86))
	bvb.add_child(lab_balance_label)

	var info_lbl := Label.new()
	info_lbl.text = "Research (R) drops from cleared waves and big pests. Every upgrade you buy here permanently strengthens all future shifts across Rock 42."
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_lbl.add_theme_font_size_override("font_size", 13)
	info_lbl.add_theme_color_override("font_color", Color(0.84, 0.93, 1.0))
	bvb.add_child(info_lbl)

	lab_cards_vbox = VBoxContainer.new()
	lab_cards_vbox.name = "LabCardsVBox"
	lab_cards_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lab_cards_vbox.add_theme_constant_override("separation", 10)
	vb.add_child(lab_cards_vbox)


func _refresh_lab_page() -> void:
	lab_balance_label.text = "Available Research: %d R" % GameState.meta_research
	for ch in lab_cards_vbox.get_children():
		lab_cards_vbox.remove_child(ch)
		ch.queue_free()

	for rk in RESEARCH_ORDER:
		var rcfg: Dictionary = Balance.RESEARCH_NODES.get(rk, {})
		if rcfg.is_empty():
			continue
		var rank: int = GameState.get_research_rank(rk)
		var costs: Array = rcfg.get("rank_costs", [])
		var max_rank: int = costs.size()
		var next_cost: int = GameState.get_next_research_cost(rk)
		var is_max: bool = (next_cost < 0 or rank >= max_rank)
		var can_buy: bool = (not is_max) and (GameState.meta_research >= next_cost)

		var card := PanelContainer.new()
		card.name = "LabCard_" + rk
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var accent: Color = Color(1.0, 0.86, 0.34) if is_max else (Color(0.36, 0.96, 0.78) if can_buy else Color(0.32, 0.44, 0.62))
		card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), accent, 8, 14.0, 10.0))

		var hb := HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var ic := TextureRect.new()
		ic.texture = UIIcons.create_icon(rk)
		ic.custom_minimum_size = Vector2(36.0, 36.0)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(ic)

		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 3)
		hb.add_child(tv)

		var pips: String = "[%s%s]" % ["#".repeat(rank), ".".repeat(maxi(0, max_rank - rank))]
		var title_l := Label.new()
		title_l.text = "%s   %s  (Rank %d / %d)" % [str(rcfg["name"]), pips, rank, max_rank]
		title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_l.add_theme_font_size_override("font_size", 16)
		title_l.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42) if is_max else Color(0.95, 0.98, 1.0))
		tv.add_child(title_l)

		var bonus_txt: String = _describe_research_bonus(rk, rank)
		var desc_l := Label.new()
		desc_l.text = "%s  ·  Current: %s" % [str(rcfg["description"]), bonus_txt]
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.add_theme_font_size_override("font_size", 12)
		desc_l.add_theme_color_override("font_color", Color(0.80, 0.92, 1.0))
		tv.add_child(desc_l)

		var buy_btn := Button.new()
		buy_btn.name = "LabBuyBtn_" + rk
		buy_btn.custom_minimum_size = Vector2(144.0, 44.0)
		buy_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if is_max:
			buy_btn.text = "Maxed Out"
			buy_btn.disabled = true
			UIIcons.apply_right_button_theme(buy_btn, Color(1.0, 0.84, 0.34), false)
		else:
			buy_btn.text = "Upgrade (%d R)" % next_cost
			buy_btn.disabled = not can_buy
			UIIcons.apply_right_button_theme(buy_btn, Color(0.36, 0.96, 0.78), can_buy)
			var rk_copy: String = rk
			buy_btn.pressed.connect(func() -> void:
				if GameState.buy_meta_research(rk_copy):
					if SfxManager != null:
						SfxManager.play("build")
					_refresh_header_stats()
					_refresh_lab_page()
			)
		hb.add_child(buy_btn)
		lab_cards_vbox.add_child(card)


func _describe_research_bonus(rk: String, rank: int) -> String:
	if rank <= 0:
		return "None yet"
	var rcfg: Dictionary = Balance.RESEARCH_NODES.get(rk, {})
	match rk:
		"rapid_cycling":
			return "+%d%% fire rate" % int(round(float(rank) * float(rcfg.get("fire_rate_bonus", 0.05)) * 100.0))
		"reinforced_shots":
			return "+%d%% tower damage" % int(round(float(rank) * float(rcfg.get("damage_bonus", 0.05)) * 100.0))
		"extended_optics":
			return "+%d%% tower range" % int(round(float(rank) * float(rcfg.get("range_bonus", 0.05)) * 100.0))
		"efficient_manipulator":
			return "-%d%% ability cooldowns" % int(round(float(rank) * float(rcfg.get("cooldown_reduction", 0.10)) * 100.0))
		"hive_breaker":
			return "+%d%% Citadel weapon power" % int(round(float(rank) * float(rcfg.get("base_attack_bonus", 0.10)) * 100.0))
		_:
			return "Rank %d" % rank


# ==============================================================================
# PAGE 6: SETTINGS & ACCESSIBILITY
# ==============================================================================

func _build_settings_page() -> void:
	var vb := _create_page_scroll("settings")
	vb.add_theme_constant_override("separation", 12)

	settings_columns = GridContainer.new()
	settings_columns.name = "SettingsColumns"
	settings_columns.columns = 2
	settings_columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_columns.add_theme_constant_override("h_separation", 12)
	settings_columns.add_theme_constant_override("v_separation", 12)
	vb.add_child(settings_columns)

	# Panel A: Audio
	var audio_panel := PanelContainer.new()
	audio_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), Color(0.42, 0.84, 1.0), 10, 14.0, 12.0))
	settings_columns.add_child(audio_panel)

	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 10)
	audio_panel.add_child(avb)

	var ahdr := Label.new()
	ahdr.text = "Audio & Volume"
	ahdr.add_theme_font_size_override("font_size", 17)
	ahdr.add_theme_color_override("font_color", Color(1.0, 0.88, 0.40))
	avb.add_child(ahdr)

	var sfx_row := HBoxContainer.new()
	sfx_row.add_theme_constant_override("separation", 8)
	avb.add_child(sfx_row)
	var sfx_lbl := Label.new()
	sfx_lbl.text = "SFX Volume"
	sfx_lbl.custom_minimum_size = Vector2(106.0, 0.0)
	sfx_row.add_child(sfx_lbl)
	settings_sfx_slider = HSlider.new()
	settings_sfx_slider.min_value = 0.0
	settings_sfx_slider.max_value = 1.0
	settings_sfx_slider.step = 0.05
	settings_sfx_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_sfx_slider.value_changed.connect(func(v: float) -> void:
		GameState.sfx_volume = clampf(v, 0.0, 1.0)
		if SfxManager != null:
			SfxManager.set_volume_linear(GameState.sfx_volume)
		settings_sfx_val_label.text = "%d%%" % int(round(GameState.sfx_volume * 100.0))
		GameState.save_meta_progress()
	)
	sfx_row.add_child(settings_sfx_slider)
	settings_sfx_val_label = Label.new()
	settings_sfx_val_label.custom_minimum_size = Vector2(44.0, 0.0)
	sfx_row.add_child(settings_sfx_val_label)

	var mus_row := HBoxContainer.new()
	mus_row.add_theme_constant_override("separation", 8)
	avb.add_child(mus_row)
	var mus_lbl := Label.new()
	mus_lbl.text = "Music Volume"
	mus_lbl.custom_minimum_size = Vector2(106.0, 0.0)
	mus_row.add_child(mus_lbl)
	settings_music_slider = HSlider.new()
	settings_music_slider.min_value = 0.0
	settings_music_slider.max_value = 1.0
	settings_music_slider.step = 0.05
	settings_music_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_music_slider.value_changed.connect(func(v: float) -> void:
		GameState.music_volume = clampf(v, 0.0, 1.0)
		if SfxManager != null and SfxManager.has_method("set_music_volume_linear"):
			SfxManager.set_music_volume_linear(GameState.music_volume)
		settings_music_val_label.text = "%d%%" % int(round(GameState.music_volume * 100.0))
		GameState.save_meta_progress()
	)
	mus_row.add_child(settings_music_slider)
	settings_music_val_label = Label.new()
	settings_music_val_label.custom_minimum_size = Vector2(44.0, 0.0)
	mus_row.add_child(settings_music_val_label)

	var vo_row := HBoxContainer.new()
	vo_row.add_theme_constant_override("separation", 8)
	avb.add_child(vo_row)
	var vo_lbl := Label.new()
	vo_lbl.text = "Voice Volume"
	vo_lbl.custom_minimum_size = Vector2(106.0, 0.0)
	vo_row.add_child(vo_lbl)
	settings_voice_slider = HSlider.new()
	settings_voice_slider.min_value = 0.0
	settings_voice_slider.max_value = 1.0
	settings_voice_slider.step = 0.05
	settings_voice_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_voice_slider.value_changed.connect(func(v: float) -> void:
		GameState.voice_volume = clampf(v, 0.0, 1.0)
		settings_voice_val_label.text = "%d%%" % int(round(GameState.voice_volume * 100.0))
		GameState.save_meta_progress()
	)
	vo_row.add_child(settings_voice_slider)
	settings_voice_val_label = Label.new()
	settings_voice_val_label.custom_minimum_size = Vector2(44.0, 0.0)
	vo_row.add_child(settings_voice_val_label)

	settings_mute_cb = _make_setting_checkbox(avb, "Mute All Sound Effects", func(on: bool) -> void:
		if SfxManager != null:
			SfxManager.set_muted(on)
		GameState.saved_sfx_muted = on
		GameState.save_meta_progress()
	)
	settings_voice_mute_cb = _make_setting_checkbox(avb, "Mute Earl & Helper Voices", func(on: bool) -> void:
		GameState.voice_muted = on
		GameState.save_meta_progress()
	)

	# Panel B: Gameplay & Accessibility
	var gp_panel := PanelContainer.new()
	gp_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gp_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.96), Color(0.36, 0.96, 0.78), 10, 14.0, 12.0))
	settings_columns.add_child(gp_panel)

	var gvb := VBoxContainer.new()
	gvb.add_theme_constant_override("separation", 10)
	gp_panel.add_child(gvb)

	var ghdr := Label.new()
	ghdr.text = "Gameplay & Accessibility"
	ghdr.add_theme_font_size_override("font_size", 17)
	ghdr.add_theme_color_override("font_color", Color(0.46, 0.98, 0.84))
	gvb.add_child(ghdr)

	settings_autowave_cb = _make_setting_checkbox(gvb, "Auto-Start Next Wave", func(on: bool) -> void:
		GameState.auto_wave_enabled = on
		GameState.save_meta_progress()
	)
	settings_crits_cb = _make_setting_checkbox(gvb, "Show Critical Hit Popups", func(on: bool) -> void:
		GameState.show_damage_numbers = on
		GameState.save_meta_progress()
	)
	settings_guide_cb = _make_setting_checkbox(gvb, "Dismiss Earl Guide Tips", func(on: bool) -> void:
		GameState.prompts_muted = on
		if not on:
			GameState.guide_completed = false
		GameState.save_meta_progress()
	)
	settings_shake_cb = _make_setting_checkbox(gvb, "Reduce Screen Shake", func(on: bool) -> void:
		GameState.reduce_screen_shake = on
		GameState.save_meta_progress()
	)
	settings_flashes_cb = _make_setting_checkbox(gvb, "Reduce Bright Flashes", func(on: bool) -> void:
		GameState.reduce_flashes = on
		GameState.save_meta_progress()
	)

	var foot := Label.new()
	foot.text = "Settings, Research Lab upgrades, campaign stars, and mid-run saves are stored locally on this device."
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color(0.64, 0.76, 0.90))
	vb.add_child(foot)


func _make_setting_checkbox(parent: Control, label_txt: String, on_toggle: Callable) -> CheckBox:
	var cb := CheckBox.new()
	cb.text = label_txt
	cb.custom_minimum_size = Vector2(0.0, 34.0)
	UIIcons.style_checkbox(cb)
	cb.toggled.connect(on_toggle)
	parent.add_child(cb)
	return cb


func _refresh_settings_page() -> void:
	settings_sfx_slider.set_value_no_signal(GameState.sfx_volume)
	settings_sfx_val_label.text = "%d%%" % int(round(GameState.sfx_volume * 100.0))
	settings_music_slider.set_value_no_signal(GameState.music_volume)
	settings_music_val_label.text = "%d%%" % int(round(GameState.music_volume * 100.0))
	if settings_voice_slider != null:
		settings_voice_slider.set_value_no_signal(GameState.voice_volume)
		settings_voice_val_label.text = "%d%%" % int(round(GameState.voice_volume * 100.0))
	settings_mute_cb.set_pressed_no_signal(SfxManager.muted if SfxManager != null else GameState.saved_sfx_muted)
	if settings_voice_mute_cb != null:
		settings_voice_mute_cb.set_pressed_no_signal(GameState.voice_muted)
	settings_autowave_cb.set_pressed_no_signal(GameState.auto_wave_enabled)
	settings_crits_cb.set_pressed_no_signal(GameState.show_damage_numbers)
	settings_guide_cb.set_pressed_no_signal(GameState.prompts_muted)
	settings_shake_cb.set_pressed_no_signal(GameState.reduce_screen_shake)
	settings_flashes_cb.set_pressed_no_signal(GameState.reduce_flashes)


# ==============================================================================
# NAVIGATION, RESPONSIVE LAYOUT & SCENE LAUNCH
# ==============================================================================

func open_page(page_key: String) -> void:
	if not pages.has(page_key):
		page_key = "home"
	current_page = page_key
	for k in pages.keys():
		var sc: ScrollContainer = pages[k]
		sc.visible = (k == page_key)
		if k == page_key:
			sc.scroll_vertical = 0

	var is_home: bool = (page_key == "home")
	sub_header.visible = not is_home
	var titles := {
		"levels": "Choose Level",
		"saves": "Saved Games",
		"recipes": "Combinations Book",
		"lab": "Research Lab",
		"settings": "Settings",
	}
	sub_title_label.text = str(titles.get(page_key, "Time Defense"))
	_refresh_header_stats()

	match page_key:
		"home":
			_refresh_home_page()
		"levels":
			_refresh_levels_page()
		"saves":
			_refresh_saves_page()
		"recipes":
			_refresh_recipes_page()
		"lab":
			_refresh_lab_page()
		"settings":
			_refresh_settings_page()
	if _font_scale > 1.01 and pages.has(page_key):
		_apply_ui_scale_tree(pages[page_key], _font_scale)
	_grab_page_focus(page_key)


func _refresh_header_stats() -> void:
	sub_stars_label.text = "Stars %d/%d" % [GameState.get_total_campaign_stars(), GameState.get_max_campaign_stars()]
	sub_research_label.text = "%d R" % GameState.meta_research


func _grab_page_focus(page_key: String) -> void:
	var target: Control = null
	if page_key == "home":
		if home_continue_btn != null and home_continue_btn.visible:
			target = home_continue_btn
		elif home_nav_buttons.has("levels"):
			target = home_nav_buttons["levels"]
	elif page_key == "levels" and levels_launch_btn != null and not levels_launch_btn.disabled:
		target = levels_launch_btn
	elif back_button != null and back_button.visible:
		target = back_button
	if target != null and target.is_inside_tree():
		target.grab_focus()


func _launch_level(level_id: int, sandbox: bool) -> void:
	GameState.select_level(level_id)
	GameState.set_sandbox_mode(sandbox)
	GameState.pending_load_slot = ""
	GameState.pending_load_base_dir = ""
	GameState.launched_from_title = true
	if get_tree() != null:
		get_tree().change_scene_to_file("res://scenes/main.tscn")


func _launch_saved_slot(slot_id: String) -> void:
	if SaveManager.load_slot(slot_id, save_base_dir).is_empty():
		_refresh_saves_page()
		_refresh_home_page()
		return
	GameState.pending_load_slot = slot_id
	GameState.pending_load_base_dir = save_base_dir
	GameState.launched_from_title = false
	if get_tree() != null:
		get_tree().change_scene_to_file("res://scenes/main.tscn")


func _play_ui_sfx() -> void:
	if SfxManager != null:
		SfxManager.play("ui")


func _get_vp_size() -> Vector2:
	if get_viewport() != null:
		var r: Vector2 = get_viewport().get_visible_rect().size
		if r.x > 0.0 and r.y > 0.0:
			return r
	return Vector2(1280.0, 720.0)


func _on_viewport_resized() -> void:
	apply_responsive_layout(_get_vp_size())


func apply_responsive_layout(vp_size: Vector2) -> void:
	if vp_size.x <= 0.0 or vp_size.y <= 0.0 or root_margin == null:
		return
	_is_portrait = (vp_size.y > vp_size.x)
	var is_wide: bool = (not _is_portrait) and (vp_size.x / maxf(1.0, vp_size.y) >= 1.95)
	_font_scale = 1.50 if (_is_portrait and vp_size.x >= 1000.0) else 1.0

	var max_content_w: float = 1280.0 if is_wide else (1140.0 if not _is_portrait else vp_size.x - 32.0)
	var side_pad: int = maxi(40 if is_wide else (18 if _is_portrait else 24), int(floorf((vp_size.x - max_content_w) * 0.5)))
	var top_pad: int = 24 if _is_portrait else 18
	var bot_pad: int = 24 if _is_portrait else 18

	if DisplayServer.get_name() != "headless" and (OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")):
		var win_sz := Vector2(DisplayServer.window_get_size())
		var sa: Rect2i = DisplayServer.get_display_safe_area()
		if win_sz.x > 0.0 and win_sz.y > 0.0 and sa.size.x > 0 and sa.size.y > 0:
			var sx: float = vp_size.x / win_sz.x
			var sy: float = vp_size.y / win_sz.y
			side_pad = maxi(side_pad, int(ceilf(maxf(float(sa.position.x), win_sz.x - float(sa.end.x)) * sx)) + 8)
			top_pad = maxi(top_pad, int(ceilf(float(sa.position.y) * sy)) + 8)
			bot_pad = maxi(bot_pad, int(ceilf(maxf(0.0, win_sz.y - float(sa.end.y)) * sy)) + 8)

	root_margin.add_theme_constant_override("margin_left", side_pad)
	root_margin.add_theme_constant_override("margin_right", side_pad)
	root_margin.add_theme_constant_override("margin_top", top_pad)
	root_margin.add_theme_constant_override("margin_bottom", bot_pad)

	if home_cards_grid != null:
		home_cards_grid.columns = 1 if _is_portrait else 2
	if saves_grid != null:
		saves_grid.columns = 1 if _is_portrait else 2
	if recipes_cards_grid != null:
		recipes_cards_grid.columns = 1 if _is_portrait else 2
	if settings_columns != null:
		settings_columns.columns = 1 if _is_portrait else 2
	if levels_split_box != null:
		levels_split_box.vertical = _is_portrait
	if levels_preview_tex != null:
		levels_preview_tex.custom_minimum_size = Vector2(0.0, 260.0 if _is_portrait else 145.0)
	_apply_ui_scale_tree(shell_vbox, _font_scale)
	queue_redraw()


func _apply_ui_scale_tree(node: Node, scale_f: float) -> void:
	if node == null:
		return
	if node is Control:
		var ctrl := node as Control
		if ctrl is Label or ctrl is Button or ctrl is LineEdit:
			if not ctrl.has_meta("_ts_base_fs"):
				var base_fs: int = ctrl.get_theme_font_size("font_size")
				if base_fs <= 0:
					base_fs = 14
				ctrl.set_meta("_ts_base_fs", base_fs)
			var b_fs: int = int(ctrl.get_meta("_ts_base_fs"))
			ctrl.add_theme_font_size_override("font_size", int(round(float(b_fs) * scale_f)))
		if ctrl is Button or ctrl is LineEdit:
			if not ctrl.has_meta("_ts_base_min_h"):
				ctrl.set_meta("_ts_base_min_h", ctrl.custom_minimum_size.y)
			var b_h: float = float(ctrl.get_meta("_ts_base_min_h"))
			if b_h > 0.0:
				ctrl.custom_minimum_size.y = roundf(b_h * (1.35 if scale_f > 1.01 else 1.0))
	for ch in node.get_children():
		_apply_ui_scale_tree(ch, scale_f)
