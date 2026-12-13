extends CanvasLayer

const GuidePortraitScript = preload("res://scripts/guide_portrait.gd")
const TowerAbilitiesData = preload("res://data/tower_abilities.gd")
const Btd6UpgradeDrawerScript = preload("res://scripts/btd6_upgrade_drawer.gd")
const Btd6UpgradeCodexScript = preload("res://scripts/btd6_upgrade_codex.gd")

signal restart_requested
signal start_wave_requested

@onready var top_bar: PanelContainer = $TopBar
@onready var bottom_bar: PanelContainer = $BottomBar
@onready var top_status_label: Label = $TopBar/VBox/Row1/TopStatusLabel
@onready var enemy_base_bar: ProgressBar = $TopBar/VBox/Row1/EnemyBaseBox/EnemyBaseBar
@onready var enemy_base_label: Label = $TopBar/VBox/Row1/EnemyBaseBox/EnemyBaseLabel
@onready var wave_label: Label = $TopBar/VBox/Row1/WaveLabel
@onready var money_label: Label = $TopBar/VBox/Row2/MoneyLabel
@onready var research_label: Label = $TopBar/VBox/Row2/ResearchLabel
@onready var refineries_label: Label = $TopBar/VBox/Row2/RefineriesLabel
@onready var speed_pause_button: Button = $TopBar/VBox/Row2/SpeedBox/SpeedPauseButton
@onready var speed_1x_button: Button = $TopBar/VBox/Row2/SpeedBox/Speed1xButton
@onready var speed_2x_button: Button = $TopBar/VBox/Row2/SpeedBox/Speed2xButton
@onready var speed_3x_button: Button = $TopBar/VBox/Row2/SpeedBox/Speed3xButton
@onready var level_picker_button: Button = $TopBar/VBox/Row2/LevelPickerButton
@onready var menu_button: Button = $TopBar/VBox/Row2/MenuButton
@onready var debug_button: Button = $TopBar/VBox/Row2/DebugButton
@onready var fullscreen_button: Button = $TopBar/VBox/Row2/FullscreenButton
@onready var download_button: Button = $TopBar/VBox/Row2/DownloadButton
@onready var clock_label: Label = $TopBar/VBox/Row2/ClockLabel

@onready var right_panel: PanelContainer = $RightPanel
@onready var preview_title_label: Label = $RightPanel/Margin/VBox/PreviewTitleLabel
@onready var preview_body_label: Label = $RightPanel/Margin/VBox/PreviewBodyLabel
@onready var preview_mutations_label: Label = $RightPanel/Margin/VBox/PreviewMutationsLabel
@onready var wave_summary_label: Label = $RightPanel/Margin/VBox/WaveSummaryLabel
@onready var hover_info_panel: PanelContainer = $RightPanel/Margin/VBox/HoverInfoPanel
@onready var hover_info_label: Label = $RightPanel/Margin/VBox/HoverInfoPanel/HoverMargin/HoverClip/HoverInfoLabel

@onready var build_menu_box: VBoxContainer = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox
@onready var build_pad_label: Label = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildPadLabel
@onready var build_blaster_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildBlasterButton
@onready var build_mortar_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildMortarButton
@onready var build_laser_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildLaserButton
@onready var build_slow_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildSlowButton
@onready var build_railgun_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildRailgunButton
@onready var build_annihilator_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildAnnihilatorButton
@onready var build_relay_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/BuildMenuBox/BuildRelayButton

@onready var tower_panel_box: VBoxContainer = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox
@onready var tower_header_label: Label = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/TowerHeaderLabel
@onready var tower_ratings_label: Label = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/TowerRatingsLabel
@onready var tower_status_label: Label = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/TowerStatusLabel
@onready var target_mode_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/TargetModeButton
@onready var upg_dmg_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/UpgradeDmgButton
@onready var upg_rng_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/UpgradeRngButton
@onready var upg_spd_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/UpgradeSpdButton
@onready var sell_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/TowerPanelBox/SellButton

@onready var manip_status_label: Label = $RightPanel/Margin/VBox/Scroll/ContentVBox/ManipulatorBox/ManipStatusLabel
@onready var manip_upgrade_button: Button = $RightPanel/Margin/VBox/Scroll/ContentVBox/ManipulatorBox/ManipUpgradeButton

@onready var between_levels_overlay: PanelContainer = $BetweenLevelsOverlay
@onready var meta_research_status_label: Label = $BetweenLevelsOverlay/Margin/VBox/MetaResearchStatusLabel
@onready var level_1_button: Button = $BetweenLevelsOverlay/Margin/VBox/LevelRow/Level1Button
@onready var level_2_button: Button = $BetweenLevelsOverlay/Margin/VBox/LevelRow/Level2Button
@onready var level_3_button: Button = $BetweenLevelsOverlay/Margin/VBox/LevelRow/Level3Button
@onready var level_4_button: Button = $BetweenLevelsOverlay/Margin/VBox/LevelRow/Level4Button
@onready var level_5_button: Button = $BetweenLevelsOverlay/Margin/VBox/LevelRow/Level5Button
@onready var research_list_box: VBoxContainer = $BetweenLevelsOverlay/Margin/VBox/ResearchScroll/ResearchButtons
@onready var launch_level_button: Button = $BetweenLevelsOverlay/Margin/VBox/BottomButtons/LaunchLevelButton
@onready var close_lab_button: Button = $BetweenLevelsOverlay/Margin/VBox/BottomButtons/CloseLabButton

@onready var surge_bar: ProgressBar = $BottomBar/VBox/SurgeRow/SurgeBar
@onready var surge_label: Label = $BottomBar/VBox/SurgeRow/SurgeLabel
@onready var surge_penalty_label: Label = $BottomBar/VBox/SurgeRow/SurgePenaltyLabel
@onready var rewind_button: Button = $BottomBar/VBox/Row2/RewindButton
@onready var pause_button: Button = $BottomBar/VBox/Row2/PauseButton
@onready var haste_button: Button = $BottomBar/VBox/Row2/HasteButton
@onready var refinery_button: Button = $BottomBar/VBox/Row2/RefineryButton
@onready var charge_button: Button = $BottomBar/VBox/Row2/ChargeButton
@onready var start_wave_button: Button = $BottomBar/VBox/Row2/StartWaveButton
@onready var event_feed_label: Label = $BottomBar/VBox/EventFeedLabel

@onready var surge_banner: PanelContainer = $SurgeBanner
@onready var surge_banner_label: Label = $SurgeBanner/BannerLabel

@onready var prompt_banner: PanelContainer = $PromptBanner
@onready var prompt_label: Label = $PromptBanner/HBox/PromptLabel
@onready var prompt_dismiss_button: Button = $PromptBanner/HBox/PromptDismissButton
@onready var prompt_mute_button: Button = $PromptBanner/HBox/PromptMuteButton

@onready var pause_overlay: PanelContainer = $PauseOverlay
@onready var pause_resume_button: Button = $PauseOverlay/Margin/VBox/PauseButtons/PauseResumeButton
@onready var pause_restart_button: Button = $PauseOverlay/Margin/VBox/PauseButtons/PauseRestartButton
@onready var pause_mute_check: CheckBox = $PauseOverlay/Margin/VBox/PauseMuteCheck
@onready var how_time_works_label: Label = $PauseOverlay/Margin/VBox/HowScroll/HowTimeWorksLabel

@onready var debug_panel: PanelContainer = $DebugPanel
@onready var debug_label: Label = $DebugPanel/MarginContainer/DebugLabel

@onready var end_overlay: PanelContainer = $EndOverlay
@onready var end_title_label: Label = $EndOverlay/Margin/VBox/EndTitleLabel
@onready var end_stats_label: Label = $EndOverlay/Margin/VBox/StatsScroll/EndStatsLabel
@onready var end_lab_button: Button = $EndOverlay/Margin/VBox/EndLabButton
@onready var restart_button: Button = $EndOverlay/Margin/VBox/RestartButton

var main_ref: Node = null
var map_ref: GameMap = null
var wave_manager_ref: WaveManager = null
var economy_ref: EconomyManager = null
var surge_ref: SurgeManager = null
var time_powers_ref: TimePowersManager = null
var base_attack_ref: BaseAttackManager = null

var _last_summary_text: String = ""
var _selected_pad_idx: int = -1
var _selected_tower: TowerUnit = null
var _sell_confirm_armed: bool = false
var _research_buttons: Dictionary = {}
var _event_feed: Array[String] = []
var _banner_timer: float = 0.0
var _pulse_accum: float = 0.0
var _icons: Dictionary = {}
var _hover_descriptions: Dictionary = {}
var _hovered_button: Button = null
var _tapped_info_button: Button = null
var _armed_style_state: Dictionary = {"blaster": false, "mortar": false, "laser": false, "slow": false, "railgun": false, "annihilator": false, "relay": false}
var _drag_candidate_type: String = ""
var _drag_start_screen_pos: Vector2 = Vector2.ZERO
var _is_dragging_tower: bool = false
var _suppress_build_press_until_ms: int = 0
var _swallow_emulated_mouse_until_ms: int = 0
var btd6_drawer: PanelContainer = null
var btd6_codex: PanelContainer = null
var btd6_upgrades_btn: Button = null
var shop_filter_mode: String = "all" # "all" | "base" | "fusion"
var shop_filter_btns: Dictionary = {}
var fusion_divider_lbl: Label = null
var fusion_buttons_grid: GridContainer = null
var fusion_shop_buttons: Dictionary = {}

var start_menu_overlay: PanelContainer = null
var start_level_buttons: Array[Button] = []
var start_level_title_label: Label = null
var start_level_desc_label: Label = null
var start_meta_label: Label = null
var start_play_button: Button = null
var start_sandbox_button: Button = null
var start_lab_button: Button = null
var start_download_button: Button = null
var start_analytics_button: Button = null
var start_diff_buttons: Dictionary = {}
var lab_sandbox_button: Button = null
var pause_main_menu_button: Button = null
var pause_recipes_button: Button = null
var pause_analytics_button: Button = null
var pause_saves_button: Button = null
var pause_settings_button: Button = null
var pause_subtitle_label: Label = null
var pause_tab_buttons: Dictionary = {}
var pause_tab_pages: Dictionary = {}
var pause_current_tab: String = "menu"
var pause_saves_status_label: Label = null
var pause_saves_list_box: VBoxContainer = null
var pause_saves_grid: GridContainer = null
var pause_action_grid: GridContainer = null
var pause_auto_wave_check: CheckBox = null
var pause_sfx_mute_check: CheckBox = null
var pause_dmg_popups_check: CheckBox = null
var end_main_menu_button: Button = null
var end_endless_button: Button = null
var end_analytics_button: Button = null

var combine_button: Button = null
var combine_partner_box: VBoxContainer = null
var _last_combine_list_sig: String = ""
var zoom_bar: PanelContainer = null
var zoom_out_button: Button = null
var zoom_reset_button: Button = null
var zoom_in_button: Button = null
var _active_touches: Dictionary = {}
var _pinch_prev_dist: float = 0.0
var _pinch_prev_mid: Vector2 = Vector2.ZERO
var _pan_pointer_active: bool = false
var _pan_is_middle: bool = false
var _pan_start_pos: Vector2 = Vector2.ZERO
var _pan_last_pos: Vector2 = Vector2.ZERO
var _is_panning_map: bool = false
var _pinch_zoom_changed: bool = false
var _last_wheel_log_sec: float = -10.0
var wave_intel_button: Button = null
var wave_intel_card: PanelContainer = null
var wave_intel_title_label: Label = null
var wave_intel_bounty_label: Label = null
var wave_intel_hide_button: Button = null
var wave_intel_body_scroll: ScrollContainer = null
var wave_intel_roster_box: HFlowContainer = null
var wave_intel_tip_label: Label = null
var wave_intel_mut_label: Label = null
var wave_intel_vex_rect: TextureRect = null
var wave_intel_bubble: PanelContainer = null
var rp_cash_panel: PanelContainer = null
var rp_cash_label: Label = null
var rp_cash_income_label: Label = null
var _wave_intel_hidden_for_wave: int = -1
var _wave_intel_pinned_in_combat: bool = false
var _last_wave_intel_sig: String = ""
var pause_sfx_volume_slider: HSlider = null
var pause_sfx_volume_label: Label = null
var pause_music_volume_slider: HSlider = null
var pause_music_volume_label: Label = null
var pause_voice_volume_slider: HSlider = null
var pause_voice_volume_label: Label = null
var pause_voice_mute_check: CheckBox = null
var pause_reduce_shake_check: CheckBox = null
var pause_reduce_flashes_check: CheckBox = null
var comms_toast_panel: PanelContainer = null
var comms_portrait_rect: TextureRect = null
var comms_speaker_label: Label = null
var comms_text_label: Label = null
var _comms_timer: float = 0.0
var _comms_cooldown: float = 0.0
var _comms_last_wave_banter: int = -1
var _vo_player: AudioStreamPlayer = null
var _squelch_player: AudioStreamPlayer = null
var _vo_cache: Dictionary = {}
var _vo_queue: Array[Dictionary] = []
var _vo_gap_timer: float = 0.0
var _vo_allow_end_overlay: bool = false
var _mid_wave_banter_timer: float = 0.0
var _wave_had_leak: bool = false
var citadel_overlay: PanelContainer = null
var citadel_panel_box: VBoxContainer = null
var citadel_panel_header: Label = null
var citadel_panel_status: Label = null
var citadel_panel_modules_grid: GridContainer = null
var citadel_panel_module_btns: Dictionary = {}
var citadel_panel_abilities_grid: GridContainer = null
var citadel_panel_ability_btns: Dictionary = {}
var citadel_panel_ascend_btn: Button = null
var citadel_panel_close_btn: Button = null
var _citadel_selected: bool = false
var citadel_ability_cards: Dictionary = {}
var citadel_status_label: Label = null
var citadel_next_label: Label = null
var citadel_sac_box: VBoxContainer = null
var citadel_sac_preview_label: Label = null
var citadel_ascend_button: Button = null
var citadel_close_button: Button = null
var _selected_sacrifice_ids: Dictionary = {}
var _sacrifice_refinery_checked: bool = false
var refinery_tech_button: Button = null
var build_recipes_button: Button = null
var recipes_overlay: PanelContainer = null
var recipes_search_edit: LineEdit = null
var recipes_list_box: VBoxContainer = null
var codex_current_tab: String = "combos"
var codex_title_label: Label = null
var codex_tab_buttons: Dictionary = {}
var type_guide_popover: PanelContainer = null
var type_guide_icon: TextureRect = null
var type_guide_title: Label = null
var type_guide_desc: Label = null
var type_guide_strong_lbl: Label = null
var type_guide_strong_box: HFlowContainer = null
var type_guide_weak_lbl: Label = null
var type_guide_weak_box: HFlowContainer = null
var tower_header_row: HBoxContainer = null
var tower_dmg_type_btn: Button = null
var tower_cloak_eye_btn: Button = null
var _selected_tower_dmg_key: String = "dmg_piercing"
var build_type_legend_box: HBoxContainer = null
var analytics_overlay: PanelContainer = null
var analytics_include_sandbox_check: CheckBox = null
var analytics_kpi_label: Label = null
var analytics_recs_label: Label = null
var analytics_waves_label: Label = null
var analytics_towers_label: Label = null
var analytics_runs_label: Label = null
var analytics_status_label: Label = null
var analytics_reset_button: Button = null
var _analytics_reset_armed: bool = false
var enemy_inspector_panel: PanelContainer = null
var enemy_inspector_label: Label = null
var _inspected_enemy: EnemyUnit = null
var sandbox_toggle_button: Button = null
var sandbox_panel: PanelContainer = null
var sandbox_body_box: VBoxContainer = null
var sandbox_collapse_button: Button = null
var sandbox_fast_build_button: Button = null
var sandbox_wave_label: Label = null
var sandbox_qty_button: Button = null
var _sandbox_selected_wave: int = 1
var _sandbox_spawn_qty: int = 1
var _sandbox_collapsed: bool = false

# Witty Guide (Chrono-Commander Vex — Full-Screen Interposing Overlay) + Responsive Mobile Touch Grids
var guide_panel: Control = null
var guide_backdrop: ColorRect = null
var guide_speech_box: PanelContainer = null
var guide_tag_label: Label = null
var guide_portrait: Control = null
var guide_title_label: Label = null
var guide_body_label: Label = null
var guide_ack_button: Button = null
var guide_dismiss_button: Button = null
var _current_guide_beat: String = ""
var _guide_paused_game: bool = false

var auto_wave_button: Button = null
var speed_cycle_button: Button = null
var top_recipes_button: Button = null
var bottom_spacer: Control = null
var build_buttons_grid: GridContainer = null
var tower_buttons_grid: GridContainer = null
var bottom_actions_grid: GridContainer = null
var tower_abilities_bar: HBoxContainer = null
var _tower_ability_buttons: Dictionary = {} # tower_type -> Button
var top_controls_row: HBoxContainer = null
var top_left_pill: PanelContainer = null
var top_left_box: HBoxContainer = null
var top_right_pill: PanelContainer = null
var top_right_box: HBoxContainer = null
var top_spacer: Control = null
var top_controls_pill: PanelContainer = null
var placement_confirm_bar: PanelContainer = null
var placement_confirm_btn: Button = null
var placement_cancel_btn: Button = null
var _repositioning_staged: bool = false
var _staged_drag_start_pos: Vector2 = Vector2.ZERO
var _staged_ghost_origin_screen: Vector2 = Vector2.ZERO
var _staged_drag_moved: bool = false
var _bg_audio_muted: bool = false
var _pre_bg_master_muted: bool = false
var start_level_grid: GridContainer = null
var start_action_grid: GridContainer = null
var start_subtitle_label: Label = null
var pause_extra_grid: GridContainer = null
var analytics_btns_grid: GridContainer = null
var end_actions_grid: GridContainer = null
var end_stats_scroll: ScrollContainer = null
var _hud_tooltip_theme: Theme = null
var _right_scroll: ScrollContainer = null
var _last_scroll_log_sec: float = -10.0
var _current_layout_mode: String = "desktop"
var _drag_started_in_right_panel: bool = false
var _drag_is_touch: bool = false
var _seen_touch_input: bool = false
var force_touch_ui: bool = false
var _early_call_armed_timer: float = 0.0

const RESEARCH_ORDER: Array[String] = [
	"rapid_cycling",
	"reinforced_shots",
	"extended_optics",
	"efficient_manipulator",
	"hive_breaker",
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	debug_panel.visible = false
	end_overlay.visible = false
	surge_banner.visible = false
	prompt_banner.visible = false
	pause_overlay.visible = false
	if guide_panel != null and _current_guide_beat != "startup":
		guide_panel.visible = false
		_current_guide_beat = ""
	between_levels_overlay.visible = false
	build_menu_box.visible = true
	tower_panel_box.visible = false

	restart_button.pressed.connect(_on_restart_pressed)
	end_lab_button.pressed.connect(open_between_levels_screen)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	refinery_button.pressed.connect(_on_refinery_button_pressed)
	charge_button.pressed.connect(_on_charge_button_pressed)
	manip_upgrade_button.pressed.connect(_on_manip_upgrade_pressed)

	speed_pause_button.pressed.connect(func() -> void: GameState.toggle_speed_pause())
	speed_1x_button.text = "0.5x"
	speed_2x_button.text = "1x"
	speed_3x_button.text = "1.5x"
	speed_1x_button.pressed.connect(func() -> void: GameState.set_game_speed(Balance.SPEED_OPTION_SLOW))
	speed_2x_button.pressed.connect(func() -> void: GameState.set_game_speed(Balance.SPEED_OPTION_NORMAL))
	speed_3x_button.pressed.connect(func() -> void: GameState.set_game_speed(Balance.SPEED_OPTION_FAST))
	level_picker_button.pressed.connect(_toggle_between_levels_screen)
	menu_button.pressed.connect(_toggle_pause_menu)
	debug_button.pressed.connect(_toggle_debug_panel)
	fullscreen_button.pressed.connect(_toggle_fullscreen)
	download_button.pressed.connect(_on_download_button_pressed)

	level_1_button.pressed.connect(func() -> void: _select_level(1))
	level_2_button.pressed.connect(func() -> void: _select_level(2))
	level_3_button.pressed.connect(func() -> void: _select_level(3))
	level_4_button.pressed.connect(func() -> void: _select_level(4))
	level_5_button.pressed.connect(func() -> void: _select_level(5))
	launch_level_button.pressed.connect(_on_launch_level_pressed)
	close_lab_button.pressed.connect(func() -> void: between_levels_overlay.visible = false)

	prompt_dismiss_button.pressed.connect(_on_prompt_dismiss_pressed)
	prompt_mute_button.pressed.connect(_on_prompt_mute_pressed)
	pause_resume_button.pressed.connect(_toggle_pause_menu)
	pause_restart_button.pressed.connect(_on_pause_restart_pressed)
	pause_mute_check.text = "Dismiss Guide (Earl)"
	pause_mute_check.toggled.connect(_on_pause_mute_toggled)
	pause_mute_check.button_pressed = GameState.prompts_muted
	UIIcons.style_checkbox(pause_mute_check, Color(0.45, 0.88, 1.0))
	_populate_how_time_works()

	rewind_button.pressed.connect(func() -> void: _activate_power("rewind"))
	pause_button.pressed.connect(func() -> void: _activate_power("pause"))
	haste_button.pressed.connect(func() -> void: _activate_power("haste"))

	build_blaster_button.pressed.connect(func() -> void: _build_tower("blaster"))
	build_mortar_button.pressed.connect(func() -> void: _build_tower("mortar"))
	build_laser_button.pressed.connect(func() -> void: _build_tower("laser"))
	build_slow_button.pressed.connect(func() -> void: _build_tower("slow"))
	build_railgun_button.pressed.connect(func() -> void: _build_tower("railgun"))
	build_annihilator_button.pressed.connect(func() -> void: _build_tower("annihilator"))
	build_relay_button.pressed.connect(func() -> void: _build_tower("relay"))
	build_blaster_button.mouse_entered.connect(func() -> void: _set_preview_type("blaster"))
	build_mortar_button.mouse_entered.connect(func() -> void: _set_preview_type("mortar"))
	build_laser_button.mouse_entered.connect(func() -> void: _set_preview_type("laser"))
	build_slow_button.mouse_entered.connect(func() -> void: _set_preview_type("slow"))
	build_railgun_button.mouse_entered.connect(func() -> void: _set_preview_type("railgun"))
	build_annihilator_button.mouse_entered.connect(func() -> void: _set_preview_type("annihilator"))
	build_relay_button.mouse_entered.connect(func() -> void: _set_preview_type("relay"))
	build_blaster_button.mouse_exited.connect(func() -> void: _set_preview_type(""))
	build_mortar_button.mouse_exited.connect(func() -> void: _set_preview_type(""))
	build_laser_button.mouse_exited.connect(func() -> void: _set_preview_type(""))
	build_slow_button.mouse_exited.connect(func() -> void: _set_preview_type(""))
	build_railgun_button.mouse_exited.connect(func() -> void: _set_preview_type(""))
	build_annihilator_button.mouse_exited.connect(func() -> void: _set_preview_type(""))
	build_relay_button.mouse_exited.connect(func() -> void: _set_preview_type(""))

	_connect_tower_drag(build_blaster_button, "blaster")
	_connect_tower_drag(build_mortar_button, "mortar")
	_connect_tower_drag(build_laser_button, "laser")
	_connect_tower_drag(build_slow_button, "slow")
	_connect_tower_drag(build_railgun_button, "railgun")
	_connect_tower_drag(build_annihilator_button, "annihilator")
	_connect_tower_drag(build_relay_button, "relay")

	target_mode_button.pressed.connect(_on_cycle_target_mode_pressed)
	upg_dmg_button.pressed.connect(func() -> void: _upgrade_selected("damage"))
	upg_rng_button.pressed.connect(func() -> void: _upgrade_selected("range"))
	upg_spd_button.pressed.connect(func() -> void: _upgrade_selected("fire_rate"))
	sell_button.pressed.connect(_on_sell_pressed)

	_build_research_buttons()
	_build_start_menu()
	_build_combine_and_sandbox_ui()
	_build_zoom_controls_ui()
	_build_wave_intel_ui()
	_build_comms_toast_ui()
	_build_citadel_overlay_ui()
	_build_type_guide_popover()
	_build_placement_confirm_ui()
	var surge_row_node := get_node_or_null("BottomBar/VBox/SurgeRow") as Control
	if surge_row_node != null:
		surge_row_node.visible = false
	_setup_responsive_grids()
	_build_guide_ui()
	_setup_right_panel_buttons()
	_apply_release_ui_visibility()
	_hook_button_analytics(self)

	# Theme Godot's native TooltipPanel/TooltipLabel so mobile long-press / hover popups are always crisp & readable!
	_hud_tooltip_theme = Theme.new()
	_hud_tooltip_theme.set_stylebox("panel", "TooltipPanel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.97), Color(0.40, 0.86, 1.0), 8, 12.0, 8.0))
	_hud_tooltip_theme.set_color("font_color", "TooltipLabel", Color(0.95, 0.98, 1.0))
	_hud_tooltip_theme.set_color("font_shadow_color", "TooltipLabel", Color(0.0, 0.0, 0.0, 0.65))
	_hud_tooltip_theme.set_font_size("font_size", "TooltipLabel", 14)
	for root_ctrl in [top_bar, right_panel, bottom_bar, pause_overlay, between_levels_overlay, end_overlay, start_menu_overlay, recipes_overlay, analytics_overlay, citadel_overlay, zoom_bar, wave_intel_card]:
		if root_ctrl != null:
			root_ctrl.theme = _hud_tooltip_theme

	GameState.mission_ended.connect(_on_mission_ended)
	GameState.mission_reset.connect(_on_mission_reset)
	GameState.endless_started.connect(_mark_hud_dirty)
	GameState.event_logged.connect(_on_event_logged)
	GameState.enemy_leaked.connect(_on_lives_lost_comms)
	GameState.economy_changed.connect(_mark_hud_dirty)
	GameState.lives_changed.connect(_mark_hud_dirty_arg1)
	GameState.enemy_base_hp_changed.connect(_mark_hud_dirty_arg1)
	GameState.wave_started.connect(_mark_hud_dirty_arg1)
	GameState.wave_cleared.connect(_mark_hud_dirty_arg1)
	GameState.speed_changed.connect(_mark_hud_dirty_arg2)
	GameState.time_power_used.connect(_mark_hud_dirty_arg1)
	GameState.citadel_upgraded.connect(_mark_hud_dirty_arg1)
	GameState.ability_upgraded.connect(_mark_hud_dirty_arg2)
	if get_viewport() != null:
		get_viewport().size_changed.connect(_on_viewport_size_changed)
		apply_responsive_layout(_get_effective_viewport_size())
	_refresh_all()


func _exit_tree() -> void:
	if GameState.mission_ended.is_connected(_on_mission_ended):
		GameState.mission_ended.disconnect(_on_mission_ended)
	if GameState.mission_reset.is_connected(_on_mission_reset):
		GameState.mission_reset.disconnect(_on_mission_reset)
	if GameState.endless_started.is_connected(_mark_hud_dirty):
		GameState.endless_started.disconnect(_mark_hud_dirty)
	if GameState.event_logged.is_connected(_on_event_logged):
		GameState.event_logged.disconnect(_on_event_logged)
	if GameState.enemy_leaked.is_connected(_on_lives_lost_comms):
		GameState.enemy_leaked.disconnect(_on_lives_lost_comms)
	if GameState.economy_changed.is_connected(_mark_hud_dirty):
		GameState.economy_changed.disconnect(_mark_hud_dirty)
	if GameState.lives_changed.is_connected(_mark_hud_dirty_arg1):
		GameState.lives_changed.disconnect(_mark_hud_dirty_arg1)
	if GameState.enemy_base_hp_changed.is_connected(_mark_hud_dirty_arg1):
		GameState.enemy_base_hp_changed.disconnect(_mark_hud_dirty_arg1)
	if GameState.wave_started.is_connected(_mark_hud_dirty_arg1):
		GameState.wave_started.disconnect(_mark_hud_dirty_arg1)
	if GameState.wave_cleared.is_connected(_mark_hud_dirty_arg1):
		GameState.wave_cleared.disconnect(_mark_hud_dirty_arg1)
	if GameState.speed_changed.is_connected(_mark_hud_dirty_arg2):
		GameState.speed_changed.disconnect(_mark_hud_dirty_arg2)
	if GameState.time_power_used.is_connected(_mark_hud_dirty_arg1):
		GameState.time_power_used.disconnect(_mark_hud_dirty_arg1)
	if GameState.citadel_upgraded.is_connected(_mark_hud_dirty_arg1):
		GameState.citadel_upgraded.disconnect(_mark_hud_dirty_arg1)
	if GameState.ability_upgraded.is_connected(_mark_hud_dirty_arg2):
		GameState.ability_upgraded.disconnect(_mark_hud_dirty_arg2)


func _apply_release_ui_visibility() -> void:
	var dev_on: bool = Balance.DEV_TOOLS_ENABLED
	if debug_button != null:
		debug_button.visible = dev_on
	if debug_panel != null and not dev_on:
		debug_panel.visible = false
	if download_button != null:
		download_button.visible = false # Removed per streamlined floating HUD
	if start_download_button != null:
		start_download_button.visible = false # Removed per streamlined floating HUD
	if fullscreen_button != null:
		fullscreen_button.visible = false # Removed per v3.2 layout streamline
	if level_picker_button != null:
		level_picker_button.visible = false # Research Lab & Level Select moved outside of levels
	if research_label != null:
		research_label.visible = false # Research removed from in-wave view
	if enemy_base_bar != null:
		enemy_base_bar.visible = false # Top red progress bar removed
	var top_row1 := get_node_or_null("TopBar/VBox/Row1") as Control
	if top_row1 != null:
		top_row1.visible = false


func handle_back_request() -> bool:
	if _repositioning_staged and map_ref != null:
		_repositioning_staged = false
		_staged_drag_moved = false
		map_ref.cancel_drag_placement()
		_refresh_placement_confirm_ui()
		return true
	if map_ref != null and map_ref.has_staged_placement():
		map_ref.cancel_staged_placement()
		_refresh_all()
		return true
	if _is_dragging_tower and map_ref != null:
		map_ref.cancel_drag_placement()
		_drag_candidate_type = ""
		_is_dragging_tower = false
		return true
	if btd6_codex != null and btd6_codex.visible:
		btd6_codex.visible = false
		_hud_dirty = true
		return true
	if type_guide_popover != null and type_guide_popover.visible:
		type_guide_popover.visible = false
		return true
	if pause_overlay != null and pause_overlay.visible:
		_toggle_pause_menu()
		return true
	if citadel_overlay != null and citadel_overlay.visible:
		citadel_overlay.visible = false
		_selected_sacrifice_ids.clear()
		_sacrifice_refinery_checked = false
		_refresh_all()
		return true
	if recipes_overlay != null and recipes_overlay.visible:
		recipes_overlay.visible = false
		_hud_dirty = true
		return true
	if analytics_overlay != null and analytics_overlay.visible:
		analytics_overlay.visible = false
		_hud_dirty = true
		return true
	if between_levels_overlay != null and between_levels_overlay.visible:
		between_levels_overlay.visible = false
		_hud_dirty = true
		return true
	if guide_panel != null and guide_panel.visible:
		_on_guide_ack_pressed()
		return true
	if (start_menu_overlay == null or not start_menu_overlay.visible) and (end_overlay == null or not end_overlay.visible):
		_toggle_pause_menu()
		return true
	return false


func _set_background_audio_muted(muted: bool) -> void:
	var m_idx: int = AudioServer.get_bus_index("Master")
	if m_idx < 0:
		return
	if muted:
		if not _bg_audio_muted:
			_bg_audio_muted = true
			_pre_bg_master_muted = AudioServer.is_bus_mute(m_idx)
			AudioServer.set_bus_mute(m_idx, true)
	else:
		if _bg_audio_muted:
			_bg_audio_muted = false
			AudioServer.set_bus_mute(m_idx, _pre_bg_master_muted)


func _notification(what: int) -> void:
	var is_mobile_or_web: bool = (OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web") or _seen_touch_input or DisplayServer.is_touchscreen_available())
	if what == NOTIFICATION_APPLICATION_PAUSED or ((what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and is_mobile_or_web):
		_set_background_audio_muted(true)
		_active_touches.clear()
		_repositioning_staged = false
		if GameState.mission != null and not GameState.mission.is_over and GameState.is_wave_active and not GameState.is_speed_paused:
			GameState.is_speed_paused = true
			GameState.speed_changed.emit(GameState.game_speed, true)
			_hud_dirty = true
		if DisplayServer.get_name() != "headless":
			GameState.save_meta_progress()
			if AnalyticsManager != null:
				AnalyticsManager.save_analytics()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_set_background_audio_muted(false)
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if DisplayServer.get_name() != "headless":
			GameState.save_meta_progress()
			if AnalyticsManager != null:
				AnalyticsManager.save_analytics()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back_request()


func _reapply_overlay_bounds() -> void:
	if get_viewport() != null:
		apply_responsive_layout(_get_effective_viewport_size())


func open_start_menu() -> void:
	pause_overlay.visible = false
	end_overlay.visible = false
	between_levels_overlay.visible = false
	if recipes_overlay != null:
		recipes_overlay.visible = false
	if analytics_overlay != null:
		analytics_overlay.visible = false
	if citadel_overlay != null:
		citadel_overlay.visible = false
	if type_guide_popover != null:
		type_guide_popover.visible = false
	_selected_sacrifice_ids.clear()
	_sacrifice_refinery_checked = false
	if enemy_inspector_panel != null:
		enemy_inspector_panel.visible = false
	_guide_paused_game = false
	get_tree().paused = false
	if start_menu_overlay != null:
		start_menu_overlay.visible = true
	if not GameState.prompts_muted and not GameState.guide_completed:
		show_guide_startup()
	_refresh_all()
	_reapply_overlay_bounds()
	call_deferred("_reapply_overlay_bounds")


func close_start_menu() -> void:
	if start_menu_overlay != null:
		start_menu_overlay.visible = false
	if guide_panel != null and _current_guide_beat == "startup":
		guide_panel.visible = false
		_current_guide_beat = ""
		_release_guide_pause()
	_check_teaching_prompt()
	_refresh_all()
	_reapply_overlay_bounds()


func open_between_levels_screen() -> void:
	var is_real_root: bool = (get_parent() != null and get_parent().get_parent() == get_tree().root)
	if is_real_root and ResourceLoader.exists("res://scenes/title_screen.tscn"):
		return_to_title_screen("lab")
		return
	end_overlay.visible = false
	if start_menu_overlay != null:
		start_menu_overlay.visible = false
	between_levels_overlay.visible = true
	_refresh_all()
	_reapply_overlay_bounds()
	call_deferred("_reapply_overlay_bounds")


func _toggle_between_levels_screen() -> void:
	between_levels_overlay.visible = not between_levels_overlay.visible
	_refresh_all()
	if between_levels_overlay.visible:
		_reapply_overlay_bounds()
		call_deferred("_reapply_overlay_bounds")


func _select_level(level_n: int) -> void:
	GameState.select_level(level_n)
	if map_ref != null and not GameState.is_wave_active and GameState.mission.wave_number == 1:
		map_ref.load_level(GameState.selected_map_level)
	_refresh_all()


func _launch_selected_level(sandbox_mode: bool = false) -> void:
	GameState.set_sandbox_mode(sandbox_mode)
	_sandbox_selected_wave = 1
	between_levels_overlay.visible = false
	if start_menu_overlay != null:
		start_menu_overlay.visible = false
	if map_ref != null:
		map_ref.load_level(GameState.selected_map_level)
	GameState.reset_mission()
	restart_requested.emit()
	_sandbox_collapsed = false
	if sandbox_panel != null:
		sandbox_panel.visible = sandbox_mode
	_refresh_sandbox_ui()


func _on_launch_level_pressed() -> void:
	_launch_selected_level(false)


func _build_start_menu() -> void:
	start_menu_overlay = PanelContainer.new()
	start_menu_overlay.name = "StartMenuOverlay"
	start_menu_overlay.visible = false
	start_menu_overlay.clip_contents = true
	start_menu_overlay.position = Vector2(180.0, 68.0)
	start_menu_overlay.size = Vector2(920.0, 560.0)
	start_menu_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.98), Color(0.38, 0.78, 1.0), 10, 6.0, 6.0))
	add_child(start_menu_overlay)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 14)
	start_menu_overlay.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "TIME DEFENSE: CHRONO COMMAND"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.45, 0.92, 1.0))
	vbox.add_child(title)

	start_subtitle_label = Label.new()
	start_subtitle_label.text = "ROCK 42 CAMPAIGN  •  STARS: 0 / 15"
	start_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_subtitle_label.add_theme_font_size_override("font_size", 11)
	start_subtitle_label.add_theme_color_override("font_color", Color(0.75, 0.86, 0.98))
	vbox.add_child(start_subtitle_label)

	var sep1 := HSeparator.new()
	vbox.add_child(sep1)

	start_level_grid = GridContainer.new()
	start_level_grid.name = "StartLevelGrid"
	start_level_grid.columns = 5
	start_level_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_level_grid.add_theme_constant_override("h_separation", 8)
	start_level_grid.add_theme_constant_override("v_separation", 8)
	vbox.add_child(start_level_grid)

	var planet_accents: Dictionary = {
		1: Color(0.32, 0.74, 0.98),
		2: Color(0.32, 0.90, 0.62),
		3: Color(0.68, 0.54, 1.0),
		4: Color(0.98, 0.62, 0.26),
		5: Color(0.96, 0.34, 0.56),
	}
	start_level_buttons.clear()
	for lvl_id in range(1, 6):
		var lcfg: Dictionary = Balance.LEVELS[lvl_id]
		var lbtn := Button.new()
		lbtn.name = "StartLevel%dButton" % lvl_id
		lbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbtn.custom_minimum_size = Vector2(0, 50)
		lbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbtn.add_theme_font_size_override("font_size", 11)
		lbtn.text = "%s\n%s" % [lcfg["short_name"], Balance.format_star_badge(0)]
		var captured_id: int = lvl_id
		lbtn.pressed.connect(func() -> void: _select_level(captured_id))
		UIIcons.apply_right_button_theme(lbtn, planet_accents.get(lvl_id, Color(0.32, 0.68, 0.96)))
		start_level_grid.add_child(lbtn)
		start_level_buttons.append(lbtn)

	# Wrap briefing/description in a ScrollContainer so autowrap Labels can NEVER push the Play button below the screen!
	var body_scroll := ScrollContainer.new()
	body_scroll.name = "StartBodyScroll"
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(body_scroll)

	var info_panel := PanelContainer.new()
	info_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.95), Color(0.28, 0.52, 0.78), 6, 12.0, 10.0))
	body_scroll.add_child(info_panel)

	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 6)
	info_panel.add_child(info_vbox)

	start_level_title_label = Label.new()
	start_level_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_level_title_label.add_theme_font_size_override("font_size", 14)
	start_level_title_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
	info_vbox.add_child(start_level_title_label)

	start_level_desc_label = Label.new()
	start_level_desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_level_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_level_desc_label.add_theme_font_size_override("font_size", 12)
	start_level_desc_label.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	info_vbox.add_child(start_level_desc_label)

	var rules_lbl := Label.new()
	rules_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rules_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_lbl.add_theme_font_size_override("font_size", 11)
	rules_lbl.add_theme_color_override("font_color", Color(0.68, 0.84, 0.96))
	rules_lbl.text = "\n".join([
		"• 7 BASE TOWERS & 28 FUSIONS: Drag towers onto defense decks, link Command Relays for Aura buffs, and fuse any two towers up to Apex Tier-5 (upgrade cash carries over)!",
		"• PAID TIME ABILITIES: Cast Time Freeze ($75), Overclock ($60), and Temporal Rewind ($100) cleanly with zero penalties — upgrade them T1-T5 inside the Citadel!",
		"• CAMPAIGN STARS & ENDLESS: Clear Wave 40 for 1-3 Campaign Stars (20/20 Lives or Hard+ = 3 Stars), awaken the 3-Stage Chrono-Citadel, and push Endless Freeplay!",
	])
	info_vbox.add_child(rules_lbl)

	start_meta_label = Label.new()
	start_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_meta_label.add_theme_font_size_override("font_size", 12)
	start_meta_label.add_theme_color_override("font_color", Color(0.48, 0.92, 1.0))
	vbox.add_child(start_meta_label)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 8)
	vbox.add_child(diff_row)
	var diff_lbl := Label.new()
	diff_lbl.text = "DIFFICULTY:"
	diff_lbl.add_theme_font_size_override("font_size", 11)
	diff_lbl.add_theme_color_override("font_color", Color(0.75, 0.86, 0.96))
	diff_row.add_child(diff_lbl)
	start_diff_buttons.clear()
	for dk in Balance.DIFFICULTY_ORDER:
		var dcfg: Dictionary = Balance.DIFFICULTY_PRESETS[dk]
		var dbtn := Button.new()
		dbtn.name = "StartDiff_%s" % dk
		dbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dbtn.custom_minimum_size = Vector2(0, 30)
		dbtn.add_theme_font_size_override("font_size", 11)
		dbtn.text = str(dcfg["name"])
		var cap_dk: String = dk
		dbtn.pressed.connect(func() -> void:
			GameState.set_difficulty(cap_dk)
			if SfxManager != null:
				SfxManager.play("ui")
			_refresh_all()
		)
		var dcol := Color(0.32, 0.78, 0.62) if dk == "standard" else (Color(0.95, 0.68, 0.25) if dk == "hard" else Color(0.95, 0.35, 0.48))
		UIIcons.apply_right_button_theme(dbtn, dcol)
		diff_row.add_child(dbtn)
		start_diff_buttons[dk] = dbtn

	start_action_grid = GridContainer.new()
	start_action_grid.name = "StartActionGrid"
	start_action_grid.columns = 5
	start_action_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_action_grid.add_theme_constant_override("h_separation", 10)
	start_action_grid.add_theme_constant_override("v_separation", 10)
	vbox.add_child(start_action_grid)

	start_play_button = Button.new()
	start_play_button.name = "StartPlayButton"
	start_play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_play_button.custom_minimum_size = Vector2(0, 48)
	start_play_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_play_button.add_theme_font_size_override("font_size", 13)
	start_play_button.text = "LAUNCH LEVEL 1"
	start_play_button.pressed.connect(func() -> void:
		GameState.select_level(GameState.selected_map_level)
		_launch_selected_level(false)
	)
	UIIcons.apply_right_button_theme(start_play_button, Color(0.28, 0.88, 0.62))
	start_action_grid.add_child(start_play_button)

	start_sandbox_button = Button.new()
	start_sandbox_button.name = "StartSandboxButton"
	start_sandbox_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_sandbox_button.custom_minimum_size = Vector2(0, 48)
	start_sandbox_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_sandbox_button.add_theme_font_size_override("font_size", 12)
	start_sandbox_button.text = "SANDBOX (LV 1)"
	start_sandbox_button.pressed.connect(func() -> void:
		GameState.select_level(GameState.selected_map_level)
		_launch_selected_level(true)
	)
	UIIcons.apply_right_button_theme(start_sandbox_button, Color(0.95, 0.72, 0.25))
	start_action_grid.add_child(start_sandbox_button)

	start_lab_button = Button.new()
	start_lab_button.name = "StartLabButton"
	start_lab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_lab_button.custom_minimum_size = Vector2(0, 48)
	start_lab_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_lab_button.add_theme_font_size_override("font_size", 12)
	start_lab_button.text = "RESEARCH LAB (META-UPGRADES)"
	start_lab_button.pressed.connect(open_between_levels_screen)
	UIIcons.apply_right_button_theme(start_lab_button, Color(0.42, 0.72, 0.96))
	start_action_grid.add_child(start_lab_button)

	start_download_button = Button.new()
	start_download_button.name = "StartDownloadButton"
	start_download_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_download_button.custom_minimum_size = Vector2(128, 48)
	start_download_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_download_button.add_theme_font_size_override("font_size", 11)
	start_download_button.text = "INSTALL / APP"
	start_download_button.pressed.connect(_on_download_button_pressed)
	UIIcons.apply_right_button_theme(start_download_button, Color(0.68, 0.52, 0.95))
	start_action_grid.add_child(start_download_button)

	start_analytics_button = Button.new()
	start_analytics_button.name = "StartAnalyticsButton"
	start_analytics_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_analytics_button.custom_minimum_size = Vector2(124, 48)
	start_analytics_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_analytics_button.add_theme_font_size_override("font_size", 11)
	start_analytics_button.text = "ANALYTICS" if Balance.DEV_TOOLS_ENABLED else "CAREER & CODEX"
	start_analytics_button.pressed.connect(open_analytics_overlay)
	UIIcons.apply_right_button_theme(start_analytics_button, Color(0.28, 0.86, 0.96))
	start_action_grid.add_child(start_analytics_button)

	# Also add "Main Menu" button reference for EndOverlay; PauseOverlay gets a full modern tabbed menu below
	var pause_btns := get_node_or_null("PauseOverlay/Margin/VBox/PauseButtons") as HBoxContainer
	if pause_btns != null:
		pause_main_menu_button = Button.new()
		pause_main_menu_button.name = "PauseMainMenuButton"
		pause_main_menu_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_main_menu_button.text = "Title Screen"
		pause_main_menu_button.pressed.connect(func() -> void: return_to_title_screen("home"))
		UIIcons.apply_right_button_theme(pause_main_menu_button, Color(0.42, 0.72, 0.96))
		pause_btns.add_child(pause_main_menu_button)

	var end_vbox := get_node_or_null("EndOverlay/Margin/VBox") as VBoxContainer
	if end_vbox != null:
		end_stats_scroll = get_node_or_null("EndOverlay/Margin/VBox/StatsScroll") as ScrollContainer
		if end_stats_scroll != null:
			end_stats_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			end_stats_scroll.custom_minimum_size = Vector2(0.0, 200.0)
		end_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end_title_label.add_theme_font_size_override("font_size", 18)
		end_title_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
		end_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end_stats_label.add_theme_font_size_override("font_size", 13)
		end_stats_label.add_theme_color_override("font_color", Color(0.94, 0.98, 1.0))

		# Primary highlighted Continue Endless CTA at the TOP of the action area (above the 2x2 grid!)
		end_endless_button = Button.new()
		end_endless_button.name = "EndEndlessButton"
		end_endless_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		end_endless_button.custom_minimum_size = Vector2(0.0, 44.0)
		end_endless_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end_endless_button.add_theme_font_size_override("font_size", 14)
		end_endless_button.text = "* CONTINUE ENDLESS — WAVE 41+  (Bonus Research at W45 / W50 / W60 / W75!)"
		end_endless_button.visible = false
		end_endless_button.pressed.connect(func() -> void:
			end_overlay.visible = false
			GameState.continue_into_endless()
			if wave_manager_ref != null and wave_manager_ref.has_method("enter_endless_build_phase"):
				wave_manager_ref.enter_endless_build_phase()
			_wave_intel_hidden_for_wave = -1
			_last_wave_intel_sig = ""
			_refresh_all()
		)
		UIIcons.apply_right_button_theme(end_endless_button, Color(0.84, 0.52, 1.0), true)
		end_vbox.add_child(end_endless_button)

		# Compact 2x2 action grid so all 4 secondary buttons never crush StatsScroll!
		end_actions_grid = GridContainer.new()
		end_actions_grid.name = "EndActionsGrid"
		end_actions_grid.columns = 2
		end_actions_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		end_actions_grid.add_theme_constant_override("h_separation", 10)
		end_actions_grid.add_theme_constant_override("v_separation", 8)
		end_vbox.add_child(end_actions_grid)

		end_lab_button.reparent(end_actions_grid)
		end_lab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		end_lab_button.custom_minimum_size = Vector2(0.0, 40.0)
		end_lab_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end_lab_button.add_theme_font_size_override("font_size", 12)
		end_lab_button.text = "Planets & Research Lab"
		UIIcons.apply_right_button_theme(end_lab_button, Color(0.36, 0.86, 0.70))

		restart_button.reparent(end_actions_grid)
		restart_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		restart_button.custom_minimum_size = Vector2(0.0, 40.0)
		restart_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		restart_button.add_theme_font_size_override("font_size", 12)
		restart_button.text = "Restart Mission"
		UIIcons.apply_right_button_theme(restart_button, Color(0.95, 0.68, 0.30))

		end_analytics_button = Button.new()
		end_analytics_button.name = "EndAnalyticsButton"
		end_analytics_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		end_analytics_button.custom_minimum_size = Vector2(0.0, 40.0)
		end_analytics_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end_analytics_button.add_theme_font_size_override("font_size", 12)
		end_analytics_button.text = "Run Analytics & Export" if Balance.DEV_TOOLS_ENABLED else "Career Stats & Alien Codex"
		end_analytics_button.pressed.connect(open_analytics_overlay)
		UIIcons.apply_right_button_theme(end_analytics_button, Color(0.28, 0.86, 0.96))
		end_actions_grid.add_child(end_analytics_button)

		end_main_menu_button = Button.new()
		end_main_menu_button.name = "EndMainMenuButton"
		end_main_menu_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		end_main_menu_button.custom_minimum_size = Vector2(0.0, 40.0)
		end_main_menu_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end_main_menu_button.add_theme_font_size_override("font_size", 12)
		end_main_menu_button.text = "Title Screen"
		end_main_menu_button.pressed.connect(func() -> void: return_to_title_screen("home"))
		UIIcons.apply_right_button_theme(end_main_menu_button, Color(0.42, 0.72, 0.96))
		end_actions_grid.add_child(end_main_menu_button)

	# Revamped In-Wave Game Menu (Tabbed: Menu | Saves (8 Slots + Auto-Save) | Settings | Guide)
	var pause_vbox := get_node_or_null("PauseOverlay/Margin/VBox") as VBoxContainer
	if pause_vbox != null:
		pause_vbox.add_theme_constant_override("separation", 10)
		var p_title := pause_vbox.get_node_or_null("PauseTitle") as Label
		if p_title != null:
			p_title.text = "GAME MENU"
			p_title.add_theme_font_size_override("font_size", 20)
			p_title.add_theme_color_override("font_color", Color(0.48, 0.92, 1.0))

		pause_subtitle_label = Label.new()
		pause_subtitle_label.name = "PauseSubtitleLabel"
		pause_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pause_subtitle_label.add_theme_font_size_override("font_size", 11)
		pause_subtitle_label.add_theme_color_override("font_color", Color(0.74, 0.86, 0.96))
		pause_subtitle_label.text = "Rock 42: Outer Surface  •  Wave 1  •  Standard"
		pause_vbox.add_child(pause_subtitle_label)
		if p_title != null:
			pause_vbox.move_child(pause_subtitle_label, p_title.get_index() + 1)

		# Clean Top Tab Bar inside the Game Menu
		var tab_row := HBoxContainer.new()
		tab_row.name = "PauseTabRow"
		tab_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_row.add_theme_constant_override("separation", 8)
		pause_vbox.add_child(tab_row)
		pause_vbox.move_child(tab_row, pause_subtitle_label.get_index() + 1)

		var tab_defs: Array[Array] = [
			["menu", "Menu", Color(0.32, 0.86, 0.68)],
			["saves", "Saves (8 Slots)", Color(0.36, 0.78, 1.0)],
			["settings", "Settings", Color(0.68, 0.56, 0.96)],
			["guide", "Guide", Color(0.95, 0.78, 0.30)],
		]
		pause_tab_buttons.clear()
		pause_tab_pages.clear()
		for td in tab_defs:
			var tkey: String = str(td[0])
			var tbtn := Button.new()
			tbtn.name = "PauseTab_" + tkey
			tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tbtn.custom_minimum_size = Vector2(0.0, 34.0)
			tbtn.text = str(td[1])
			if tkey == "saves":
				tbtn.icon = UIIcons.create_icon("save")
				tbtn.expand_icon = false
			tbtn.add_theme_font_size_override("font_size", 12)
			var tk_copy: String = tkey
			tbtn.pressed.connect(func() -> void: _switch_pause_tab(tk_copy))
			UIIcons.apply_right_button_theme(tbtn, td[2])
			tab_row.add_child(tbtn)
			pause_tab_buttons[tkey] = tbtn

		var tab_sep := HSeparator.new()
		pause_vbox.add_child(tab_sep)
		pause_vbox.move_child(tab_sep, tab_row.get_index() + 1)

		# --- TAB 1: MENU (Clean 2x3 action card grid!) ---
		var menu_page := VBoxContainer.new()
		menu_page.name = "PauseTabPage_menu"
		menu_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		menu_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		menu_page.add_theme_constant_override("separation", 12)
		pause_vbox.add_child(menu_page)
		pause_tab_pages["menu"] = menu_page

		pause_action_grid = GridContainer.new()
		pause_action_grid.name = "PauseActionGrid"
		pause_action_grid.columns = 2
		pause_action_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_action_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pause_action_grid.add_theme_constant_override("h_separation", 12)
		pause_action_grid.add_theme_constant_override("v_separation", 12)
		menu_page.add_child(pause_action_grid)

		pause_resume_button.text = "Resume Game"
		pause_resume_button.custom_minimum_size = Vector2(0.0, 54.0)
		pause_resume_button.add_theme_font_size_override("font_size", 14)
		UIIcons.apply_right_button_theme(pause_resume_button, Color(0.28, 0.90, 0.62), true)
		pause_resume_button.reparent(pause_action_grid)

		pause_saves_button = Button.new()
		pause_saves_button.name = "PauseSavesButton"
		pause_saves_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_saves_button.custom_minimum_size = Vector2(0.0, 54.0)
		pause_saves_button.text = "Save / Load (8 Slots)"
		pause_saves_button.icon = UIIcons.create_icon("save")
		pause_saves_button.expand_icon = false
		pause_saves_button.add_theme_font_size_override("font_size", 13)
		pause_saves_button.pressed.connect(func() -> void: _switch_pause_tab("saves"))
		UIIcons.apply_right_button_theme(pause_saves_button, Color(0.36, 0.80, 1.0))
		pause_action_grid.add_child(pause_saves_button)

		pause_recipes_button = Button.new()
		pause_recipes_button.name = "PauseRecipesButton"
		pause_recipes_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_recipes_button.custom_minimum_size = Vector2(0.0, 54.0)
		pause_recipes_button.text = "Combinations Book"
		pause_recipes_button.icon = UIIcons.create_icon("book")
		pause_recipes_button.expand_icon = false
		pause_recipes_button.add_theme_font_size_override("font_size", 13)
		pause_recipes_button.pressed.connect(func() -> void:
			if pause_overlay.visible:
				_toggle_pause_menu()
			open_recipes_overlay()
		)
		UIIcons.apply_right_button_theme(pause_recipes_button, Color(0.95, 0.78, 0.30))
		pause_action_grid.add_child(pause_recipes_button)

		pause_settings_button = Button.new()
		pause_settings_button.name = "PauseSettingsButton"
		pause_settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_settings_button.custom_minimum_size = Vector2(0.0, 54.0)
		pause_settings_button.text = "Audio & Settings"
		pause_settings_button.add_theme_font_size_override("font_size", 13)
		pause_settings_button.pressed.connect(func() -> void: _switch_pause_tab("settings"))
		UIIcons.apply_right_button_theme(pause_settings_button, Color(0.68, 0.56, 0.96))
		pause_action_grid.add_child(pause_settings_button)

		pause_restart_button.text = "Restart Level"
		pause_restart_button.custom_minimum_size = Vector2(0.0, 54.0)
		pause_restart_button.add_theme_font_size_override("font_size", 13)
		UIIcons.apply_right_button_theme(pause_restart_button, Color(0.96, 0.64, 0.28))
		pause_restart_button.reparent(pause_action_grid)

		if pause_main_menu_button != null:
			pause_main_menu_button.text = "Title Screen"
			pause_main_menu_button.custom_minimum_size = Vector2(0.0, 54.0)
			pause_main_menu_button.add_theme_font_size_override("font_size", 13)
			UIIcons.apply_right_button_theme(pause_main_menu_button, Color(0.42, 0.72, 0.96))
			pause_main_menu_button.reparent(pause_action_grid)

		var old_pbtns := pause_vbox.get_node_or_null("PauseButtons") as Control
		if old_pbtns != null:
			old_pbtns.visible = false

		var tip_lbl := Label.new()
		tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip_lbl.add_theme_font_size_override("font_size", 11)
		tip_lbl.add_theme_color_override("font_color", Color(0.68, 0.80, 0.94))
		tip_lbl.text = "Saves always restore cleanly at the start of your current wave. Research Lab is on the Title Screen."
		menu_page.add_child(tip_lbl)

		# --- TAB 2: SAVES (Auto-Save + 8 Local Manual Save Slots) ---
		var saves_page := VBoxContainer.new()
		saves_page.name = "PauseTabPage_saves"
		saves_page.visible = false
		saves_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		saves_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		saves_page.add_theme_constant_override("separation", 8)
		pause_vbox.add_child(saves_page)
		pause_tab_pages["saves"] = saves_page

		pause_saves_status_label = Label.new()
		pause_saves_status_label.name = "PauseSavesStatusLabel"
		pause_saves_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pause_saves_status_label.add_theme_font_size_override("font_size", 11)
		pause_saves_status_label.add_theme_color_override("font_color", Color(0.62, 0.96, 0.78))
		pause_saves_status_label.text = "Auto-saves after every wave. Manual and auto saves resume at the start of the current wave."
		saves_page.add_child(pause_saves_status_label)

		var saves_scroll := ScrollContainer.new()
		saves_scroll.name = "PauseSavesScroll"
		saves_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		saves_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		saves_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		saves_page.add_child(saves_scroll)

		pause_saves_list_box = VBoxContainer.new()
		pause_saves_list_box.name = "PauseSavesListBox"
		pause_saves_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_saves_list_box.add_theme_constant_override("separation", 8)
		saves_scroll.add_child(pause_saves_list_box)

		# --- TAB 3: SETTINGS (Clean Audio + Gameplay & Accessibility Cards) ---
		var settings_page := VBoxContainer.new()
		settings_page.name = "PauseTabPage_settings"
		settings_page.visible = false
		settings_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		settings_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		settings_page.add_theme_constant_override("separation", 10)
		pause_vbox.add_child(settings_page)
		pause_tab_pages["settings"] = settings_page

		var audio_card := PanelContainer.new()
		audio_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		audio_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.95), Color(0.32, 0.56, 0.84), 8, 12.0, 10.0))
		settings_page.add_child(audio_card)
		var audio_vb := VBoxContainer.new()
		audio_vb.add_theme_constant_override("separation", 8)
		audio_card.add_child(audio_vb)

		var audio_hdr := Label.new()
		audio_hdr.text = "AUDIO"
		audio_hdr.add_theme_font_size_override("font_size", 11)
		audio_hdr.add_theme_color_override("font_color", Color(0.55, 0.90, 1.0))
		audio_vb.add_child(audio_hdr)

		var audio_row := HBoxContainer.new()
		audio_row.name = "PauseAudioRow"
		audio_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		audio_row.add_theme_constant_override("separation", 10)
		audio_vb.add_child(audio_row)

		pause_sfx_volume_label = Label.new()
		pause_sfx_volume_label.name = "PauseSfxVolumeLabel"
		pause_sfx_volume_label.text = "SFX: %d%%" % int(round(GameState.sfx_volume * 100.0))
		pause_sfx_volume_label.custom_minimum_size = Vector2(78.0, 0.0)
		audio_row.add_child(pause_sfx_volume_label)

		pause_sfx_volume_slider = HSlider.new()
		pause_sfx_volume_slider.name = "PauseSfxVolumeSlider"
		pause_sfx_volume_slider.min_value = 0.0
		pause_sfx_volume_slider.max_value = 100.0
		pause_sfx_volume_slider.step = 5.0
		pause_sfx_volume_slider.value = round(GameState.sfx_volume * 100.0)
		pause_sfx_volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_sfx_volume_slider.custom_minimum_size = Vector2(100.0, 24.0)
		pause_sfx_volume_slider.value_changed.connect(func(v: float) -> void:
			GameState.sfx_volume = clampf(v / 100.0, 0.0, 1.0)
			if pause_sfx_volume_label != null:
				pause_sfx_volume_label.text = "SFX: %d%%" % int(round(v))
			if SfxManager != null:
				SfxManager.set_volume_linear(GameState.sfx_volume)
		)
		pause_sfx_volume_slider.drag_ended.connect(func(_changed: bool) -> void:
			GameState.save_meta_progress()
			if SfxManager != null:
				SfxManager.play("ui")
		)
		audio_row.add_child(pause_sfx_volume_slider)

		pause_music_volume_label = Label.new()
		pause_music_volume_label.name = "PauseMusicVolumeLabel"
		pause_music_volume_label.text = "Music: %d%%" % int(round(GameState.music_volume * 100.0))
		pause_music_volume_label.custom_minimum_size = Vector2(88.0, 0.0)
		audio_row.add_child(pause_music_volume_label)

		pause_music_volume_slider = HSlider.new()
		pause_music_volume_slider.name = "PauseMusicVolumeSlider"
		pause_music_volume_slider.min_value = 0.0
		pause_music_volume_slider.max_value = 100.0
		pause_music_volume_slider.step = 5.0
		pause_music_volume_slider.value = round(GameState.music_volume * 100.0)
		pause_music_volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_music_volume_slider.custom_minimum_size = Vector2(100.0, 24.0)
		pause_music_volume_slider.value_changed.connect(func(v: float) -> void:
			GameState.music_volume = clampf(v / 100.0, 0.0, 1.0)
			if pause_music_volume_label != null:
				pause_music_volume_label.text = "Music: %d%%" % int(round(v))
			if SfxManager != null and SfxManager.has_method("set_music_volume_linear"):
				SfxManager.set_music_volume_linear(GameState.music_volume)
		)
		pause_music_volume_slider.drag_ended.connect(func(_changed: bool) -> void:
			GameState.save_meta_progress()
		)
		audio_row.add_child(pause_music_volume_slider)

		var voice_row := HBoxContainer.new()
		voice_row.name = "PauseVoiceRow"
		voice_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		voice_row.add_theme_constant_override("separation", 10)
		audio_vb.add_child(voice_row)

		pause_voice_volume_label = Label.new()
		pause_voice_volume_label.name = "PauseVoiceVolumeLabel"
		pause_voice_volume_label.text = "Voice: %d%%" % int(round(GameState.voice_volume * 100.0))
		pause_voice_volume_label.custom_minimum_size = Vector2(78.0, 0.0)
		pause_voice_volume_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		voice_row.add_child(pause_voice_volume_label)

		pause_voice_volume_slider = HSlider.new()
		pause_voice_volume_slider.name = "PauseVoiceVolumeSlider"
		pause_voice_volume_slider.min_value = 0.0
		pause_voice_volume_slider.max_value = 100.0
		pause_voice_volume_slider.step = 5.0
		pause_voice_volume_slider.value = round(GameState.voice_volume * 100.0)
		pause_voice_volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_voice_volume_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pause_voice_volume_slider.custom_minimum_size = Vector2(120.0, 24.0)
		pause_voice_volume_slider.value_changed.connect(func(v: float) -> void:
			GameState.voice_volume = clampf(v / 100.0, 0.0, 1.0)
			if pause_voice_volume_label != null:
				pause_voice_volume_label.text = "Voice: %d%%" % int(round(v))
			_apply_voice_volume()
		)
		pause_voice_volume_slider.drag_ended.connect(func(_changed: bool) -> void:
			GameState.save_meta_progress()
			_play_radio_squelch(true)
		)
		voice_row.add_child(pause_voice_volume_slider)

		pause_voice_mute_check = CheckBox.new()
		pause_voice_mute_check.name = "PauseVoiceMuteCheck"
		pause_voice_mute_check.text = "Mute Voices"
		pause_voice_mute_check.button_pressed = GameState.voice_muted
		UIIcons.style_checkbox(pause_voice_mute_check, Color(1.0, 0.80, 0.36))
		pause_voice_mute_check.toggled.connect(func(on: bool) -> void:
			GameState.voice_muted = on
			_apply_voice_volume()
			if on:
				_stop_voice_playback()
			GameState.save_meta_progress()
		)
		voice_row.add_child(pause_voice_mute_check)

		var gp_card := PanelContainer.new()
		gp_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gp_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.95), Color(0.32, 0.56, 0.84), 8, 12.0, 10.0))
		settings_page.add_child(gp_card)
		var gp_vb := VBoxContainer.new()
		gp_vb.add_theme_constant_override("separation", 8)
		gp_card.add_child(gp_vb)

		var gp_hdr := Label.new()
		gp_hdr.text = "GAMEPLAY & ACCESSIBILITY"
		gp_hdr.add_theme_font_size_override("font_size", 11)
		gp_hdr.add_theme_color_override("font_color", Color(0.55, 0.90, 1.0))
		gp_vb.add_child(gp_hdr)

		pause_extra_grid = GridContainer.new()
		pause_extra_grid.name = "PauseExtraOptions"
		pause_extra_grid.columns = 2
		pause_extra_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pause_extra_grid.add_theme_constant_override("h_separation", 16)
		pause_extra_grid.add_theme_constant_override("v_separation", 8)
		gp_vb.add_child(pause_extra_grid)

		pause_auto_wave_check = CheckBox.new()
		pause_auto_wave_check.name = "PauseAutoWaveCheck"
		pause_auto_wave_check.text = "Auto-Start Waves"
		pause_auto_wave_check.button_pressed = GameState.auto_wave_enabled
		pause_auto_wave_check.toggled.connect(func(on: bool) -> void:
			GameState.auto_wave_enabled = on
			GameState.save_meta_progress()
			_refresh_auto_wave_button()
		)
		UIIcons.style_checkbox(pause_auto_wave_check, Color(0.45, 0.88, 1.0))
		pause_extra_grid.add_child(pause_auto_wave_check)

		pause_sfx_mute_check = CheckBox.new()
		pause_sfx_mute_check.name = "PauseSfxMuteCheck"
		pause_sfx_mute_check.text = "Mute SFX"
		pause_sfx_mute_check.button_pressed = SfxManager.muted if SfxManager != null else false
		pause_sfx_mute_check.toggled.connect(func(on: bool) -> void:
			if SfxManager != null:
				SfxManager.set_muted(on)
			GameState.save_meta_progress()
		)
		UIIcons.style_checkbox(pause_sfx_mute_check, Color(0.45, 0.88, 1.0))
		pause_extra_grid.add_child(pause_sfx_mute_check)

		pause_dmg_popups_check = CheckBox.new()
		pause_dmg_popups_check.name = "PauseDmgPopupsCheck"
		pause_dmg_popups_check.text = "Crit Popups"
		pause_dmg_popups_check.button_pressed = GameState.show_damage_numbers
		pause_dmg_popups_check.toggled.connect(func(on: bool) -> void:
			GameState.show_damage_numbers = on
			GameState.save_meta_progress()
		)
		UIIcons.style_checkbox(pause_dmg_popups_check, Color(0.45, 0.88, 1.0))
		pause_extra_grid.add_child(pause_dmg_popups_check)

		pause_mute_check.reparent(pause_extra_grid)

		pause_reduce_shake_check = CheckBox.new()
		pause_reduce_shake_check.name = "PauseReduceShakeCheck"
		pause_reduce_shake_check.text = "Reduce Shake / Hit-Stop"
		pause_reduce_shake_check.button_pressed = GameState.reduce_screen_shake
		pause_reduce_shake_check.toggled.connect(func(on: bool) -> void:
			GameState.reduce_screen_shake = on
			GameState.save_meta_progress()
		)
		UIIcons.style_checkbox(pause_reduce_shake_check, Color(0.45, 0.88, 1.0))
		pause_extra_grid.add_child(pause_reduce_shake_check)

		pause_reduce_flashes_check = CheckBox.new()
		pause_reduce_flashes_check.name = "PauseReduceFlashesCheck"
		pause_reduce_flashes_check.text = "Reduce Flashes"
		pause_reduce_flashes_check.button_pressed = GameState.reduce_flashes
		pause_reduce_flashes_check.toggled.connect(func(on: bool) -> void:
			GameState.reduce_flashes = on
			GameState.save_meta_progress()
		)
		UIIcons.style_checkbox(pause_reduce_flashes_check, Color(0.45, 0.88, 1.0))
		pause_extra_grid.add_child(pause_reduce_flashes_check)

		# --- TAB 4: GUIDE (Clean How Time Works + Career/Analytics) ---
		var guide_page := VBoxContainer.new()
		guide_page.name = "PauseTabPage_guide"
		guide_page.visible = false
		guide_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		guide_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		guide_page.add_theme_constant_override("separation", 10)
		pause_vbox.add_child(guide_page)
		pause_tab_pages["guide"] = guide_page

		var how_scroll := pause_vbox.get_node_or_null("HowScroll") as Control
		if how_scroll != null:
			how_scroll.reparent(guide_page)
			how_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

		pause_analytics_button = Button.new()
		pause_analytics_button.name = "PauseAnalyticsButton"
		pause_analytics_button.custom_minimum_size = Vector2(0.0, 38.0)
		pause_analytics_button.text = "Playtest Analytics" if Balance.DEV_TOOLS_ENABLED else "Career & Alien Codex"
		pause_analytics_button.pressed.connect(func() -> void:
			if pause_overlay.visible:
				_toggle_pause_menu()
			open_analytics_overlay()
		)
		UIIcons.apply_right_button_theme(pause_analytics_button, Color(0.28, 0.86, 0.96))
		guide_page.add_child(pause_analytics_button)

		_switch_pause_tab("menu")


func _build_combine_and_sandbox_ui() -> void:
	# 1) Add Combine button to TowerPanelBox (just above SellButton)
	if tower_panel_box != null and combine_button == null:
		combine_button = Button.new()
		combine_button.name = "CombineButton"
		combine_button.custom_minimum_size = Vector2(0, 32)
		combine_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		combine_button.add_theme_font_size_override("font_size", 11)
		combine_button.text = "Combine w/ Tower..."
		combine_button.pressed.connect(_on_combine_button_pressed)
		tower_panel_box.add_child(combine_button)
		if sell_button != null:
			tower_panel_box.move_child(combine_button, sell_button.get_index())

	# 1b) Keep BuildRecipesButton hidden (Combinations now lives cleanly in Menu with a Book icon).
	if build_menu_box != null and build_recipes_button == null:
		build_recipes_button = Button.new()
		build_recipes_button.name = "BuildRecipesButton"
		build_recipes_button.visible = false
		build_recipes_button.text = "Combinations"
		build_recipes_button.pressed.connect(open_recipes_overlay)
		build_menu_box.add_child(build_recipes_button)

	# 1b2) Add Refinery Tech Tier Upgrade button inside ManipulatorBox (BTD5 Banana Farm / Bank ladder!)
	var manip_box := get_node_or_null("RightPanel/Margin/VBox/Scroll/ContentVBox/ManipulatorBox") as VBoxContainer
	if manip_box != null and refinery_tech_button == null:
		refinery_tech_button = Button.new()
		refinery_tech_button.name = "RefineryTechButton"
		refinery_tech_button.custom_minimum_size = Vector2(0, 28)
		refinery_tech_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		refinery_tech_button.add_theme_font_size_override("font_size", 11)
		refinery_tech_button.text = "Refinery T2: Chrono-Plant ($550)"
		refinery_tech_button.pressed.connect(_on_refinery_tech_pressed)
		manip_box.add_child(refinery_tech_button)

	# 1c) Build In-Game 21-Combination Recipe Book Modal
	recipes_overlay = PanelContainer.new()
	recipes_overlay.name = "RecipesOverlay"
	recipes_overlay.visible = false
	recipes_overlay.clip_contents = true
	recipes_overlay.position = Vector2(150.0, 74.0)
	recipes_overlay.size = Vector2(980.0, 560.0)
	recipes_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.98), Color(0.95, 0.78, 0.30), 10, 10.0, 8.0))
	add_child(recipes_overlay)

	var r_vbox := VBoxContainer.new()
	r_vbox.add_theme_constant_override("separation", 6)
	recipes_overlay.add_child(r_vbox)

	var r_top := HBoxContainer.new()
	r_top.add_theme_constant_override("separation", 8)
	r_vbox.add_child(r_top)

	codex_title_label = Label.new()
	codex_title_label.text = "ROCK 42 FIELD MANUAL — FUSIONS, TOWERS & ALIENS"
	codex_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	codex_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	codex_title_label.add_theme_font_size_override("font_size", 13)
	codex_title_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
	r_top.add_child(codex_title_label)

	recipes_search_edit = LineEdit.new()
	recipes_search_edit.name = "RecipesSearchEdit"
	recipes_search_edit.custom_minimum_size = Vector2(210, 28)
	recipes_search_edit.placeholder_text = "Search manual..."
	recipes_search_edit.text_changed.connect(func(_txt: String) -> void: _populate_recipes_list())
	r_top.add_child(recipes_search_edit)

	var r_close := Button.new()
	r_close.name = "RecipesCloseButton"
	r_close.custom_minimum_size = Vector2(78, 28)
	r_close.text = "Close"
	r_close.pressed.connect(func() -> void:
		recipes_overlay.visible = false
		_refresh_wave_intel_card()
	)
	UIIcons.apply_right_button_theme(r_close, Color(0.95, 0.45, 0.45))
	r_top.add_child(r_close)

	var codex_tabs_row := HBoxContainer.new()
	codex_tabs_row.add_theme_constant_override("separation", 6)
	r_vbox.add_child(codex_tabs_row)
	codex_tab_buttons.clear()
	for tdef in [
		{"key": "combos", "label": "28 Fusions"},
		{"key": "towers", "label": "Towers & Abilities (7)"},
		{"key": "aliens", "label": "Aliens & Stats (17)"},
	]:
		var tk: String = str(tdef["key"])
		var tbtn := Button.new()
		tbtn.name = "CodexTab_%s" % tk
		tbtn.text = str(tdef["label"])
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(0.0, 30.0)
		tbtn.pressed.connect(func() -> void: switch_codex_tab(tk))
		codex_tab_buttons[tk] = tbtn
		codex_tabs_row.add_child(tbtn)

	var r_scroll := ScrollContainer.new()
	r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r_vbox.add_child(r_scroll)

	recipes_list_box = VBoxContainer.new()
	recipes_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recipes_list_box.add_theme_constant_override("separation", 5)
	r_scroll.add_child(recipes_list_box)

	# 1c2) Build In-Game Playtest Analytics & Balance Telemetry Modal
	analytics_overlay = PanelContainer.new()
	analytics_overlay.name = "AnalyticsOverlay"
	analytics_overlay.visible = false
	analytics_overlay.clip_contents = true
	analytics_overlay.position = Vector2(140.0, 68.0)
	analytics_overlay.size = Vector2(1000.0, 570.0)
	analytics_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.98), Color(0.28, 0.88, 0.98), 10, 10.0, 8.0))
	add_child(analytics_overlay)

	var a_vbox := VBoxContainer.new()
	a_vbox.add_theme_constant_override("separation", 6)
	analytics_overlay.add_child(a_vbox)

	var a_top := HBoxContainer.new()
	a_top.add_theme_constant_override("separation", 8)
	a_vbox.add_child(a_top)

	var a_title := Label.new()
	a_title.text = "PLAYTEST ANALYTICS & REAL-DATA BALANCE TELEMETRY" if Balance.DEV_TOOLS_ENABLED else "COMMANDER CAREER & ALIEN CODEX"
	a_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a_title.add_theme_font_size_override("font_size", 13)
	a_title.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	a_top.add_child(a_title)

	analytics_include_sandbox_check = CheckBox.new()
	analytics_include_sandbox_check.name = "AnalyticsIncludeSandboxCheck"
	analytics_include_sandbox_check.text = "Include Sandbox"
	analytics_include_sandbox_check.button_pressed = false
	analytics_include_sandbox_check.visible = Balance.DEV_TOOLS_ENABLED
	analytics_include_sandbox_check.toggled.connect(func(_on: bool) -> void: _refresh_analytics_overlay())
	UIIcons.style_checkbox(analytics_include_sandbox_check, Color(0.45, 0.88, 1.0))
	a_top.add_child(analytics_include_sandbox_check)

	var a_close := Button.new()
	a_close.name = "AnalyticsCloseButton"
	a_close.custom_minimum_size = Vector2(78, 28)
	a_close.text = "Close"
	a_close.pressed.connect(func() -> void: analytics_overlay.visible = false)
	UIIcons.apply_right_button_theme(a_close, Color(0.95, 0.45, 0.45))
	a_top.add_child(a_close)

	analytics_kpi_label = Label.new()
	analytics_kpi_label.name = "AnalyticsKpiLabel"
	analytics_kpi_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	analytics_kpi_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	analytics_kpi_label.add_theme_font_size_override("font_size", 11)
	analytics_kpi_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	a_vbox.add_child(analytics_kpi_label)

	var a_scroll := ScrollContainer.new()
	a_scroll.name = "AnalyticsScroll"
	a_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	a_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	a_vbox.add_child(a_scroll)

	var a_body := VBoxContainer.new()
	a_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a_body.add_theme_constant_override("separation", 8)
	a_scroll.add_child(a_body)

	analytics_recs_label = _make_analytics_section(a_body, "AUTOMATED BALANCE DIAGNOSTICS" if Balance.DEV_TOOLS_ENABLED else "5-WORLD CAMPAIGN PROGRESS & STARS", Color(1.0, 0.76, 0.36))
	analytics_waves_label = _make_analytics_section(a_body, "WAVE LEAK HOTSPOTS & ECONOMY" if Balance.DEV_TOOLS_ENABLED else "ALIEN BESTIARY & 4x4 ARMOR MATRIX", Color(1.0, 0.56, 0.56))
	analytics_towers_label = _make_analytics_section(a_body, "TOWER & COMBINATION PERFORMANCE (DMG / $)" if Balance.DEV_TOOLS_ENABLED else "TOP PERFORMING TOWERS & FUSIONS", Color(0.45, 0.94, 0.74))
	analytics_runs_label = _make_analytics_section(a_body, "RECENT PLAYTEST RUNS" if Balance.DEV_TOOLS_ENABLED else "RECENT MISSIONS", Color(0.68, 0.86, 1.0))

	analytics_status_label = Label.new()
	analytics_status_label.name = "AnalyticsStatusLabel"
	analytics_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	analytics_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	analytics_status_label.add_theme_font_size_override("font_size", 11)
	analytics_status_label.add_theme_color_override("font_color", Color(0.62, 0.96, 0.72))
	analytics_status_label.text = "Play runs auto-save on every wave clear & mission end. Copy AI Report and paste into chat to rebalance from your data." if Balance.DEV_TOOLS_ENABLED else "All career stats, campaign stars, and combat records are stored locally on your device (100% offline)."
	a_vbox.add_child(analytics_status_label)

	analytics_btns_grid = GridContainer.new()
	analytics_btns_grid.name = "AnalyticsButtonsGrid"
	analytics_btns_grid.columns = 5 if Balance.DEV_TOOLS_ENABLED else 2
	analytics_btns_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	analytics_btns_grid.add_theme_constant_override("h_separation", 8)
	analytics_btns_grid.add_theme_constant_override("v_separation", 8)
	a_vbox.add_child(analytics_btns_grid)

	if Balance.DEV_TOOLS_ENABLED:
		var btn_copy_ai := Button.new()
		btn_copy_ai.name = "AnalyticsCopyReportButton"
		btn_copy_ai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_copy_ai.custom_minimum_size = Vector2(0, 34)
		btn_copy_ai.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_copy_ai.text = "Copy AI Report"
		btn_copy_ai.pressed.connect(func() -> void:
			if AnalyticsManager != null:
				AnalyticsManager.copy_report_to_clipboard(false)
				analytics_status_label.text = "Copied AI Balance Report to clipboard! Paste it directly in chat to tune towers & waves."
		)
		UIIcons.apply_right_button_theme(btn_copy_ai, Color(0.28, 0.88, 0.62))
		analytics_btns_grid.add_child(btn_copy_ai)

		var btn_copy_json := Button.new()
		btn_copy_json.name = "AnalyticsCopyJsonButton"
		btn_copy_json.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_copy_json.custom_minimum_size = Vector2(0, 34)
		btn_copy_json.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_copy_json.text = "Copy Raw JSON"
		btn_copy_json.pressed.connect(func() -> void:
			if AnalyticsManager != null:
				AnalyticsManager.copy_report_to_clipboard(true)
				analytics_status_label.text = "Copied full JSON telemetry payload to clipboard (importable into analytics.html)."
		)
		UIIcons.apply_right_button_theme(btn_copy_json, Color(0.38, 0.72, 0.98))
		analytics_btns_grid.add_child(btn_copy_json)

		var btn_dl_json := Button.new()
		btn_dl_json.name = "AnalyticsDownloadJsonButton"
		btn_dl_json.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_dl_json.custom_minimum_size = Vector2(0, 34)
		btn_dl_json.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_dl_json.text = "Export .JSON"
		btn_dl_json.pressed.connect(func() -> void:
			if AnalyticsManager != null:
				analytics_status_label.text = AnalyticsManager.download_json_export()
		)
		UIIcons.apply_right_button_theme(btn_dl_json, Color(0.68, 0.54, 0.96))
		analytics_btns_grid.add_child(btn_dl_json)

		var btn_web_dash := Button.new()
		btn_web_dash.name = "AnalyticsOpenDashboardButton"
		btn_web_dash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_web_dash.custom_minimum_size = Vector2(0, 34)
		btn_web_dash.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_web_dash.text = "Visual Dashboard"
		btn_web_dash.pressed.connect(func() -> void:
			if AnalyticsManager != null:
				if AnalyticsManager.open_web_dashboard():
					analytics_status_label.text = "Opened analytics.html visual dashboard in a new tab (auto-synced with localStorage)."
				else:
					analytics_status_label.text = "Open https://toxicw8st.github.io/time-defense/analytics.html and paste/drop your JSON export."
		)
		UIIcons.apply_right_button_theme(btn_web_dash, Color(0.95, 0.76, 0.28))
		analytics_btns_grid.add_child(btn_web_dash)
	else:
		var btn_open_recipes := Button.new()
		btn_open_recipes.name = "CareerOpenRecipesButton"
		btn_open_recipes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_open_recipes.custom_minimum_size = Vector2(0, 34)
		btn_open_recipes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_open_recipes.text = "Open Tower Combinations"
		btn_open_recipes.icon = UIIcons.create_icon("book")
		btn_open_recipes.expand_icon = false
		btn_open_recipes.pressed.connect(func() -> void:
			analytics_overlay.visible = false
			open_recipes_overlay()
		)
		UIIcons.apply_right_button_theme(btn_open_recipes, Color(0.95, 0.78, 0.30))
		analytics_btns_grid.add_child(btn_open_recipes)

	analytics_reset_button = Button.new()
	analytics_reset_button.name = "AnalyticsResetButton"
	analytics_reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	analytics_reset_button.custom_minimum_size = Vector2(116, 34)
	analytics_reset_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	analytics_reset_button.text = "Reset Data" if Balance.DEV_TOOLS_ENABLED else "Reset Career History"
	analytics_reset_button.pressed.connect(func() -> void:
		if not _analytics_reset_armed:
			_analytics_reset_armed = true
			analytics_reset_button.text = "Confirm Clear?"
			analytics_status_label.text = "Tap Confirm Clear? again to clear saved local mission history."
			return
		_analytics_reset_armed = false
		analytics_reset_button.text = "Reset Data" if Balance.DEV_TOOLS_ENABLED else "Reset Career History"
		if AnalyticsManager != null:
			AnalyticsManager.clear_analytics_history()
		analytics_status_label.text = "Cleared saved mission history."
		_refresh_analytics_overlay()
	)
	UIIcons.apply_right_button_theme(analytics_reset_button, Color(0.92, 0.42, 0.42))
	analytics_btns_grid.add_child(analytics_reset_button)

	# 1d) Build Floating Enemy Inspector Card (shown when tapping any active enemy on path)
	enemy_inspector_panel = PanelContainer.new()
	enemy_inspector_panel.name = "EnemyInspectorPanel"
	enemy_inspector_panel.visible = false
	enemy_inspector_panel.position = Vector2(12.0, 446.0)
	enemy_inspector_panel.size = Vector2(310.0, 90.0)
	enemy_inspector_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.17, 0.94), Color(0.38, 0.90, 1.0), 8, 8.0, 6.0))
	add_child(enemy_inspector_panel)
	if surge_banner != null and surge_banner.get_parent() == self:
		move_child(enemy_inspector_panel, surge_banner.get_index())

	var ei_vbox := VBoxContainer.new()
	ei_vbox.add_theme_constant_override("separation", 3)
	enemy_inspector_panel.add_child(ei_vbox)

	enemy_inspector_label = Label.new()
	enemy_inspector_label.name = "EnemyInspectorLabel"
	enemy_inspector_label.add_theme_font_size_override("font_size", 11)
	enemy_inspector_label.add_theme_color_override("font_color", Color(0.92, 0.97, 1.0))
	ei_vbox.add_child(enemy_inspector_label)

	# 2) Add Launch Sandbox button inside BetweenLevelsOverlay BottomButtons
	var lab_bottom := get_node_or_null("BetweenLevelsOverlay/Margin/VBox/BottomButtons") as HBoxContainer
	if lab_bottom != null and lab_sandbox_button == null:
		lab_sandbox_button = Button.new()
		lab_sandbox_button.name = "LabSandboxButton"
		lab_sandbox_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lab_sandbox_button.text = "Sandbox (Lv 1)"
		lab_sandbox_button.pressed.connect(func() -> void: _launch_selected_level(true))
		UIIcons.apply_right_button_theme(lab_sandbox_button, Color(0.95, 0.72, 0.25))
		lab_bottom.add_child(lab_sandbox_button)

	# 3) Add Sandbox toggle button in TopBar Row2 (visible when in Sandbox Mode)
	var top_row2 := get_node_or_null("TopBar/VBox/Row2") as HBoxContainer
	if top_row2 != null and sandbox_toggle_button == null:
		sandbox_toggle_button = Button.new()
		sandbox_toggle_button.name = "SandboxToggleButton"
		sandbox_toggle_button.custom_minimum_size = Vector2(90, 26)
		sandbox_toggle_button.add_theme_font_size_override("font_size", 11)
		sandbox_toggle_button.text = "Sandbox"
		sandbox_toggle_button.visible = false
		sandbox_toggle_button.pressed.connect(_toggle_sandbox_panel)
		UIIcons.apply_right_button_theme(sandbox_toggle_button, Color(0.96, 0.74, 0.24))
		top_row2.add_child(sandbox_toggle_button)
		if debug_button != null:
			top_row2.move_child(sandbox_toggle_button, debug_button.get_index())

	# 4) Build Floating Sandbox Tool Panel (hidden unless GameState.is_sandbox_mode)
	sandbox_panel = PanelContainer.new()
	sandbox_panel.name = "SandboxPanel"
	sandbox_panel.visible = false
	sandbox_panel.position = Vector2(12.0, 72.0)
	sandbox_panel.size = Vector2(292.0, 232.0)
	sandbox_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.09, 0.16, 0.94), Color(0.96, 0.74, 0.26), 8, 8.0, 6.0))
	add_child(sandbox_panel)
	if surge_banner != null and surge_banner.get_parent() == self:
		move_child(sandbox_panel, surge_banner.get_index())

	var sb_vbox := VBoxContainer.new()
	sb_vbox.add_theme_constant_override("separation", 5)
	sandbox_panel.add_child(sb_vbox)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	sb_vbox.add_child(hdr_row)

	var hdr_lbl := Label.new()
	hdr_lbl.text = "SANDBOX STUDIO ($INF)"
	hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_lbl.add_theme_font_size_override("font_size", 11)
	hdr_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
	hdr_row.add_child(hdr_lbl)

	sandbox_fast_build_button = Button.new()
	sandbox_fast_build_button.name = "SandboxFastBuildButton"
	sandbox_fast_build_button.custom_minimum_size = Vector2(82, 24)
	sandbox_fast_build_button.add_theme_font_size_override("font_size", 10)
	sandbox_fast_build_button.text = "Instant: ON"
	sandbox_fast_build_button.pressed.connect(func() -> void:
		GameState.sandbox_instant_build = not GameState.sandbox_instant_build
		_refresh_sandbox_ui()
	)
	UIIcons.apply_right_button_theme(sandbox_fast_build_button, Color(0.35, 0.92, 0.68))
	hdr_row.add_child(sandbox_fast_build_button)

	sandbox_collapse_button = Button.new()
	sandbox_collapse_button.name = "SandboxCollapseButton"
	sandbox_collapse_button.custom_minimum_size = Vector2(28, 24)
	sandbox_collapse_button.add_theme_font_size_override("font_size", 11)
	sandbox_collapse_button.text = "-"
	sandbox_collapse_button.pressed.connect(func() -> void:
		_sandbox_collapsed = not _sandbox_collapsed
		_refresh_sandbox_ui()
	)
	UIIcons.apply_right_button_theme(sandbox_collapse_button, Color(0.55, 0.72, 0.92))
	hdr_row.add_child(sandbox_collapse_button)

	sandbox_body_box = VBoxContainer.new()
	sandbox_body_box.name = "SandboxBody"
	sandbox_body_box.add_theme_constant_override("separation", 5)
	sb_vbox.add_child(sandbox_body_box)

	# Wave Picker & Launch row
	var w_row := HBoxContainer.new()
	w_row.add_theme_constant_override("separation", 4)
	sandbox_body_box.add_child(w_row)

	var w_minus := Button.new()
	w_minus.name = "SandboxWavePrev"
	w_minus.custom_minimum_size = Vector2(30, 26)
	w_minus.add_theme_font_size_override("font_size", 11)
	w_minus.text = "-1"
	w_minus.pressed.connect(func() -> void: _adjust_sandbox_wave(-1))
	UIIcons.apply_right_button_theme(w_minus, Color(0.38, 0.68, 0.96))
	w_row.add_child(w_minus)

	sandbox_wave_label = Label.new()
	sandbox_wave_label.name = "SandboxWaveLabel"
	sandbox_wave_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sandbox_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sandbox_wave_label.add_theme_font_size_override("font_size", 11)
	sandbox_wave_label.text = "Wave: 1"
	w_row.add_child(sandbox_wave_label)

	var w_plus := Button.new()
	w_plus.name = "SandboxWaveNext"
	w_plus.custom_minimum_size = Vector2(30, 26)
	w_plus.add_theme_font_size_override("font_size", 11)
	w_plus.text = "+1"
	w_plus.pressed.connect(func() -> void: _adjust_sandbox_wave(1))
	UIIcons.apply_right_button_theme(w_plus, Color(0.38, 0.68, 0.96))
	w_row.add_child(w_plus)

	var w_plus5 := Button.new()
	w_plus5.name = "SandboxWavePlus5"
	w_plus5.custom_minimum_size = Vector2(32, 26)
	w_plus5.add_theme_font_size_override("font_size", 11)
	w_plus5.text = "+5"
	w_plus5.pressed.connect(func() -> void: _adjust_sandbox_wave(5))
	UIIcons.apply_right_button_theme(w_plus5, Color(0.38, 0.68, 0.96))
	w_row.add_child(w_plus5)

	var w_run := Button.new()
	w_run.name = "SandboxRunWaveButton"
	w_run.custom_minimum_size = Vector2(78, 26)
	w_run.add_theme_font_size_override("font_size", 11)
	w_run.text = "RUN WAVE"
	w_run.pressed.connect(_on_sandbox_run_wave_pressed)
	UIIcons.apply_right_button_theme(w_run, Color(0.28, 0.88, 0.62))
	w_row.add_child(w_run)

	# Enemy Spawner buttons (2 compact rows)
	var sp_lbl := Label.new()
	sp_lbl.text = "Spawn Enemy (Wave Scale):"
	sp_lbl.add_theme_font_size_override("font_size", 10)
	sp_lbl.add_theme_color_override("font_color", Color(0.75, 0.86, 0.96))
	sandbox_body_box.add_child(sp_lbl)

	var sp_row1 := HBoxContainer.new()
	sp_row1.add_theme_constant_override("separation", 4)
	sandbox_body_box.add_child(sp_row1)
	for etype in ["crawler", "rusher", "brute"]:
		var eb := _make_sandbox_enemy_btn(etype)
		sp_row1.add_child(eb)

	var sp_row2 := HBoxContainer.new()
	sp_row2.add_theme_constant_override("separation", 4)
	sandbox_body_box.add_child(sp_row2)
	for etype in ["blitzer", "juggernaut", "colossus"]:
		var eb := _make_sandbox_enemy_btn(etype)
		sp_row2.add_child(eb)

	var sp_row2b := HBoxContainer.new()
	sp_row2b.add_theme_constant_override("separation", 4)
	sandbox_body_box.add_child(sp_row2b)
	for etype in ["stalker", "mender", "carrier", "conduit"]:
		var eb := _make_sandbox_enemy_btn(etype)
		sp_row2b.add_child(eb)

	var sp_row3 := HBoxContainer.new()
	sp_row3.add_theme_constant_override("separation", 4)
	sandbox_body_box.add_child(sp_row3)

	sandbox_qty_button = Button.new()
	sandbox_qty_button.name = "SandboxQtyButton"
	sandbox_qty_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sandbox_qty_button.custom_minimum_size = Vector2(0, 24)
	sandbox_qty_button.add_theme_font_size_override("font_size", 10)
	sandbox_qty_button.text = "Spawn Qty: x1"
	sandbox_qty_button.pressed.connect(func() -> void:
		_sandbox_spawn_qty = 5 if _sandbox_spawn_qty == 1 else 1
		_refresh_sandbox_ui()
	)
	UIIcons.apply_right_button_theme(sandbox_qty_button, Color(0.72, 0.56, 0.98))
	sp_row3.add_child(sandbox_qty_button)

	# Utility clear/exit row
	var util_row := HBoxContainer.new()
	util_row.add_theme_constant_override("separation", 4)
	sandbox_body_box.add_child(util_row)

	var clr_e := Button.new()
	clr_e.name = "SandboxClearEnemies"
	clr_e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clr_e.custom_minimum_size = Vector2(0, 26)
	clr_e.add_theme_font_size_override("font_size", 10)
	clr_e.text = "Clear Foes"
	clr_e.pressed.connect(func() -> void:
		if map_ref != null:
			map_ref.sandbox_clear_enemies()
	)
	UIIcons.apply_right_button_theme(clr_e, Color(0.95, 0.52, 0.36))
	util_row.add_child(clr_e)

	var clr_t := Button.new()
	clr_t.name = "SandboxClearTowers"
	clr_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clr_t.custom_minimum_size = Vector2(0, 26)
	clr_t.add_theme_font_size_override("font_size", 10)
	clr_t.text = "Clear Towers"
	clr_t.pressed.connect(func() -> void:
		if map_ref != null:
			map_ref.sandbox_clear_towers()
		_refresh_all()
	)
	UIIcons.apply_right_button_theme(clr_t, Color(0.95, 0.44, 0.44))
	util_row.add_child(clr_t)

	var rst_cd := Button.new()
	rst_cd.name = "SandboxResetCooldowns"
	rst_cd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rst_cd.custom_minimum_size = Vector2(0, 26)
	rst_cd.add_theme_font_size_override("font_size", 10)
	rst_cd.text = "Reset CDs"
	rst_cd.pressed.connect(func() -> void:
		if time_powers_ref != null:
			time_powers_ref.cooldowns = {"rewind": 0.0, "pause": 0.0, "haste": 0.0}
		GameState.mission.lives = Balance.PLAYER_STARTING_LIVES
		GameState.mission.surge_timer_seconds = Balance.SURGE_BASE_WINDOW
		_refresh_all()
	)
	UIIcons.apply_right_button_theme(rst_cd, Color(0.36, 0.84, 0.96))
	util_row.add_child(rst_cd)


func _make_sandbox_enemy_btn(enemy_type: String) -> Button:
	var b := Button.new()
	b.name = "SandboxSpawn_%s" % enemy_type
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 26)
	b.add_theme_font_size_override("font_size", 10)
	b.text = str(Balance.ENEMIES[enemy_type]["name"]).replace("Phase ", "").replace("Bio-", "").replace("Brood ", "").replace("Aegis ", "")
	var captured: String = enemy_type
	b.pressed.connect(func() -> void:
		if map_ref != null:
			map_ref.sandbox_spawn_enemy(captured, _sandbox_selected_wave, _sandbox_spawn_qty)
			_refresh_all()
	)
	UIIcons.apply_right_button_theme(b, Color(0.95, 0.28, 0.48) if (enemy_type == "juggernaut" or enemy_type == "colossus") else Color(0.38, 0.62, 0.88))
	return b


func open_recipes_overlay(tab: String = "combos") -> void:
	if recipes_overlay == null:
		return
	if analytics_overlay != null:
		analytics_overlay.visible = false
	if citadel_overlay != null:
		citadel_overlay.visible = false
	if type_guide_popover != null:
		type_guide_popover.visible = false
	_selected_sacrifice_ids.clear()
	_sacrifice_refinery_checked = false
	if AnalyticsManager != null:
		AnalyticsManager.record_feature_used("recipes_opened")
	codex_current_tab = tab if tab in ["combos", "towers", "aliens"] else "combos"
	_refresh_codex_tab_styles()
	_populate_recipes_list()
	recipes_overlay.visible = true
	_reapply_overlay_bounds()
	call_deferred("_reapply_overlay_bounds")


func switch_codex_tab(tab_key: String) -> void:
	codex_current_tab = tab_key if tab_key in ["combos", "towers", "aliens"] else "combos"
	_refresh_codex_tab_styles()
	_populate_recipes_list()


func _refresh_codex_tab_styles() -> void:
	for tk in codex_tab_buttons.keys():
		var btn: Button = codex_tab_buttons[tk]
		var active: bool = (tk == codex_current_tab)
		var col := Color(1.0, 0.86, 0.34) if tk == "combos" else (Color(0.38, 0.94, 1.0) if tk == "towers" else Color(1.0, 0.56, 0.42))
		UIIcons.apply_right_button_theme(btn, col, active)
		btn.modulate = Color.WHITE if active else Color(0.75, 0.82, 0.90)
	if codex_title_label != null:
		if codex_current_tab == "towers":
			codex_title_label.text = "TOWERS & NAMED ABILITIES (7 Base Towers • 3x5 Trees)"
		elif codex_current_tab == "aliens":
			codex_title_label.text = "ROCK 42 ALIEN FIELD GUIDE (17 Termites, Ants & Wave 40 Boss)"
		else:
			codex_title_label.text = "TOWER COMBINATIONS (28 Fusions — Upgrade Cash Carries Over 1:1)"
	if recipes_search_edit != null:
		recipes_search_edit.placeholder_text = "Search towers or abilities..." if codex_current_tab == "towers" else ("Search aliens, armor or traits..." if codex_current_tab == "aliens" else "Search combinations...")


func _make_analytics_section(parent_box: VBoxContainer, title_text: String, accent: Color) -> Label:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.96), accent, 6, 8.0, 6.0))
	parent_box.add_child(card)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	card.add_child(v)
	var hdr := Label.new()
	hdr.text = title_text
	hdr.add_theme_font_size_override("font_size", 11)
	hdr.add_theme_color_override("font_color", accent)
	v.add_child(hdr)
	var body := Label.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 11)
	body.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	v.add_child(body)
	return body


func open_analytics_overlay() -> void:
	if analytics_overlay == null:
		return
	if recipes_overlay != null:
		recipes_overlay.visible = false
	_analytics_reset_armed = false
	if analytics_reset_button != null:
		analytics_reset_button.text = "Reset Data" if Balance.DEV_TOOLS_ENABLED else "Reset Career History"
	_refresh_analytics_overlay()
	analytics_overlay.visible = true
	_reapply_overlay_bounds()
	call_deferred("_reapply_overlay_bounds")


func _refresh_analytics_overlay() -> void:
	if analytics_overlay == null or AnalyticsManager == null:
		return
	var inc_sb: bool = Balance.DEV_TOOLS_ENABLED and analytics_include_sandbox_check != null and analytics_include_sandbox_check.button_pressed
	var s: Dictionary = AnalyticsManager.compute_aggregate_summary(inc_sb)
	if not Balance.DEV_TOOLS_ENABLED:
		if analytics_kpi_label != null:
			var pfs_ui: Dictionary = s.get("perf_summary", {})
			var fps_tag: String = ("  |  Avg FPS: %.0f (p95 %.1fms)" % [float(pfs_ui["avg_fps"]), float(pfs_ui["p95_frame_ms"])]) if int(pfs_ui.get("runs_sampled", 0)) > 0 else ""
			analytics_kpi_label.text = "Campaign Stars: %d / %d  |  Runs: %d (W:%d L:%d)  |  Win Rate: %.0f%%  |  Meta-Research: %d R%s" % [
				GameState.get_total_campaign_stars(), GameState.get_max_campaign_stars(),
				int(s["total_runs"]), int(s["wins"]), int(s["losses"]),
				float(s["win_rate_pct"]), GameState.meta_research, fps_tag,
			]
		if analytics_recs_label != null:
			var plines: PackedStringArray = []
			for lid in range(1, Balance.MAX_MISSION_LEVELS + 1):
				var lcfg: Dictionary = Balance.LEVELS[lid]
				var st_cnt: int = GameState.get_level_stars(lid)
				var bw: int = GameState.get_level_best_wave(lid)
				var medal: Dictionary = GameState.level_medals.get(lid, {})
				var best_d: String = str(medal.get("best_difficulty", "standard")).capitalize()
				var status_s: String = ("CLEARED (%s) | Best W%d" % [best_d, bw]) if bool(medal.get("cleared", false)) else (("Best W%d / 40" % bw) if bw > 0 else "Unexplored")
				plines.append("%s  %s (%s)  —  %s" % [
					Balance.format_star_badge(st_cnt), str(lcfg["short_name"]), str(lcfg.get("biome", "")), status_s
				])
			plines.append("Star Rules: [*] Clear Wave 40  |  [**] 15+ Lives or Hard+  |  [***] 20/20 Lives or Hard+ 15+ Lives")
			analytics_recs_label.text = "\n".join(plines)
		if analytics_waves_label != null:
			var blines: PackedStringArray = [
				"4x4 ARMOR MATRIX: Normal (150% Mutated, 50% Armored)  |  Piercing (150% Armored, 180% Juggernaut)",
				"                  Laser (150% Standard, 135% Mutated, 10% Reflective)  |  Time (150% Reflective, 30% Mutated)",
				"",
			]
			for ek in ["crawler", "rusher", "brute", "blitzer", "stalker", "mender", "stutter_hopper", "carrier", "rust_belcher", "thermos_hauler", "freezer_moth", "conduit", "rewind_beetle", "scrap_barge_queen", "juggernaut", "colossus", "megala_moth"]:
				var ecfg: Dictionary = Balance.ENEMIES[ek]
				var tags: String = "+".join(ecfg["armour_tags"])
				blines.append("• %s [W%d+ | %d HP | %s] — %s" % [
					str(ecfg["name"]), int(ecfg.get("first_wave", 1)), int(ecfg["base_hp"]), tags, ComedyLines.get_enemy_flavor(ek)
				])
			analytics_waves_label.text = "\n".join(blines)
		if analytics_towers_label != null:
			var tlines: PackedStringArray = []
			var tb: Array = s["tower_board"]
			var lim_t: int = mini(12, tb.size())
			if lim_t == 0:
				tlines.append("Deploy towers and clear waves to build your Commander Tower Leaderboard.")
			for i in range(lim_t):
				var t: Dictionary = tb[i]
				var tag: String = "[FUSION] " if bool(t["is_combo"]) else ""
				tlines.append("%s%s  |  Built: %d  |  Dmg: %.0f  |  Kills: %d  |  %.1f Dmg/$" % [
					tag, str(t["name"]), int(t["built"]), float(t["damage"]), int(t["kills"]), float(t["dmg_per_dollar"]),
				])
			analytics_towers_label.text = "\n".join(tlines)
		if analytics_runs_label != null:
			var all_r: Array = AnalyticsManager.get_all_runs_including_active()
			var run_lines: PackedStringArray = []
			var shown: int = 0
			for i in range(all_r.size() - 1, -1, -1):
				var r: Dictionary = all_r[i]
				if bool(r.get("is_sandbox", false)):
					continue
				var r_lid: int = clampi(int(r.get("level", 1)), 1, Balance.MAX_MISSION_LEVELS)
				var pname: String = str(Balance.LEVELS[r_lid].get("planet_name", "Planet %d" % r_lid))
				run_lines.append("%s (%s) -> %s @ Wave %d  |  Lives: %d / %d" % [
					pname, str(r.get("difficulty", "standard")).capitalize(),
					str(r.get("outcome", "")).to_upper(), int(r.get("max_wave_reached", 1)),
					int(r.get("lives_remaining", 0)), Balance.PLAYER_STARTING_LIVES,
				])
				shown += 1
				if shown >= 8:
					break
			if run_lines.is_empty():
				run_lines.append("No completed shifts recorded yet. Launch Rock 42: Outer Surface to begin!")
			analytics_runs_label.text = "\n".join(run_lines)
		return
	if analytics_kpi_label != null:
		var pu: Dictionary = s["powers_used"]
		var uc: Dictionary = s["upgrade_counts"]
		var pfs_dev: Dictionary = s.get("perf_summary", {})
		var fps_dev: String = ("  |  FPS: %.0f (p95 %.1fms)" % [float(pfs_dev["avg_fps"]), float(pfs_dev["p95_frame_ms"])]) if int(pfs_dev.get("runs_sampled", 0)) > 0 else ""
		analytics_kpi_label.text = "Patch: %s  |  Runs: %d (W:%d L:%d)  |  Win%%: %.1f%%  |  Challenge: %.0f/100  |  KillPath: %.0f%% (Boss %.0f%%)  |  AvgSpd: %.2fx  |  Upg D:%d/R:%d/S:%d%s  |  Cloud: %s" % [
			str(s["balance_version"]), int(s["total_runs"]), int(s["wins"]), int(s["losses"]),
			float(s["win_rate_pct"]), float(s["avg_challenge_score"]), float(s["avg_kill_progress_pct"]), float(s["avg_boss_progress_pct"]),
			float(s["avg_game_speed"]), int(uc["damage"]), int(uc["range"]), int(uc["fire_rate"]), fps_dev, AnalyticsManager.cloud_sync_status,
		]
	if analytics_recs_label != null:
		var rlines: PackedStringArray = []
		for rec in s["recommendations"]:
			rlines.append("• " + str(rec))
		analytics_recs_label.text = "\n".join(rlines)
	if analytics_waves_label != null:
		var wlines: PackedStringArray = []
		var wh: Array = s["wave_hotspots"]
		var lim_w: int = mini(7, wh.size())
		if lim_w == 0:
			wlines.append("No wave telemetry recorded yet — clear or play a wave to populate path penetration, leak & cash data.")
		for i in range(lim_w):
			var h: Dictionary = wh[i]
			wlines.append("Wave %d  |  Plays: %d  |  Leaks: %d (%.0f%%)  |  Max Path: %.0f%%  |  Avg Cash End: $%.0f  |  Culprit: %s" % [
				int(h["wave"]), int(h["plays"]), int(h["leaks_total"]), float(h["leak_rate_pct"]), float(h["avg_max_pen_pct"]), float(h["avg_money_end"]),
				str(h["top_leaker"]) if str(h["top_leaker"]) != "" else "None",
			])
		analytics_waves_label.text = "\n".join(wlines)
	if analytics_towers_label != null:
		var tlines: PackedStringArray = []
		var tb: Array = s["tower_board"]
		var lim_t: int = mini(12, tb.size())
		if lim_t == 0:
			tlines.append("No tower combat data yet — build & fight waves to see per-tower Dmg/$, pick rate, and win rate.")
		for i in range(lim_t):
			var t: Dictionary = tb[i]
			var tag: String = "[COMBO] " if bool(t["is_combo"]) else ""
			tlines.append("%s%s  |  Built: %d  |  Spent: $%d  |  Dmg: %.0f  |  Kills: %d  |  %.1f Dmg/$  |  Pick: %.0f%%  |  WR: %.0f%%" % [
				tag, str(t["name"]), int(t["built"]), int(t["spent"]), float(t["damage"]), int(t["kills"]),
				float(t["dmg_per_dollar"]), float(t["pick_rate_pct"]), float(t["win_rate_pct"]),
			])
		analytics_towers_label.text = "\n".join(tlines)
	if analytics_runs_label != null:
		var all_r: Array = AnalyticsManager.get_all_runs_including_active()
		var run_lines: PackedStringArray = []
		var shown: int = 0
		for i in range(all_r.size() - 1, -1, -1):
			var r: Dictionary = all_r[i]
			if not inc_sb and bool(r.get("is_sandbox", false)):
				continue
			run_lines.append("[%s] Lv%d (%s%s) -> %s @ W%d  |  Lives: %d  |  HiveHP: %d  |  Shots: %d  |  Surges: %d  |  CashEnd: $%d" % [
				str(r.get("started_at", "")).substr(0, 16), int(r.get("level", 1)), str(r.get("difficulty", "standard")).capitalize(),
				" SANDBOX" if bool(r.get("is_sandbox", false)) else "", str(r.get("outcome", "")).to_upper(),
				int(r.get("max_wave_reached", 1)), int(r.get("lives_remaining", 0)), int(r.get("enemy_base_hp_remaining", 0)),
				int(r.get("charges_fired", 0)), int(r.get("surges_suffered", 0)), int(r.get("money_unspent_end", 0)),
			])
			shown += 1
			if shown >= 8:
				break
		if run_lines.is_empty():
			run_lines.append("No tracked runs yet.")
		analytics_runs_label.text = "\n".join(run_lines)


const COMBO_CARD_BLURBS: Dictionary = {
	"blaster+blaster": "Spin-up quad minigun that ramps up to +85% faster fire while shooting and cracks armor every 4th hit.",
	"blaster+mortar": "Shoots fast shrapnel rounds that explode on impact, tearing through crowds without losing armor punch.",
	"blaster+laser": "Smart ricochet bolts bounce between 2-5 nearby bugs, picking Piercing or Laser for every hit.",
	"blaster+slow": "Drops freezing traps right on the path and peppers the stuck aliens with rapid armor-piercing fire.",
	"blaster+railgun": "Fast-firing Shock rail carbine that breaks Conduit shields and fries Reflective bugs down the lane.",
	"blaster+annihilator": "Launches 3 rapid Piercing gunship drones that strafe armored squads and chew straight through boss plating.",
	"blaster+relay": "Fires piercing bursts while speeding up every tower linked to its network.",
	"mortar+mortar": "Map-wide aimed artillery! Tap Set Target to drop triple MIRV cluster shells on any spot on the rock.",
	"mortar+laser": "Superheated plasma shells explode into 4.5s molten slag pools that burn bugs crossing the track.",
	"mortar+slow": "Freezes whole packs inside icy craters so slow-moving aliens sit right in the kill box.",
	"mortar+railgun": "Long-range Shock gravity shells that shatter Conduit shields and slow whole packs with Time Decay.",
	"mortar+annihilator": "Launches 3 heavy Normal bomber drones that drop explosive canisters straight onto bug swarms.",
	"mortar+relay": "Spotter shells paint targets (+25..35% damage from ALL towers!) and unlock the Target Paint Barrage ability.",
	"laser+laser": "Aimed laser corridor (Set Aim) firing 5-pierce plasma beams; Tier 5 unleashes a nonstop Ray of Doom!",
	"laser+slow": "Projects a glowing stasis dome that slows aliens down and gently microwaves everyone inside.",
	"laser+railgun": "Fires a piercing Shock + Laser ion lance straight through lined-up bugs, cracking Reflective shells.",
	"laser+annihilator": "Launches 3 Laser cutting drones that sweep lanes and melt up to 3 stacks of bug armor.",
	"laser+relay": "Strips Conduit shields, shares Cloak detection across linked towers, and boosts allied firepower.",
	"slow+slow": "Creates a massive stasis bubble that slows packs to a crawl and drains their health over time.",
	"slow+railgun": "Long-range Shock sniper that drops a wide stasis bubble right where the EMP bolt lands.",
	"slow+annihilator": "Launches 3 Time stasis patrol drones that drop localized Stasis Lock Bubbles onto moving packs.",
	"slow+relay": "Temporal Lock field that jams alien blinks, rewinds, healing & frost — plus a map-wide System Jammer ability!",
	"railgun+railgun": "Full-map straight-line Shock supercollider punching through whole columns and shredding shields.",
	"railgun+annihilator": "Launches 3 Shock EMP spotter drones that pierce Conduit shields and zap Reflective bugs from the air.",
	"railgun+relay": "Long-range Shock sniper that paints bosses for extra team damage while stretching linked tower range.",
	"annihilator+annihilator": "6-drone Carrier Wing patrolling any route — trigger Scramble Swarm to double up to 12 drones for 10s!",
	"annihilator+relay": "3 Mobile Relay drones that buff towers as they fly, thaw frost, collect salvage cash, and trigger Salvage Sweep!",
	"relay+relay": "Master command hub with Overdrive Surge (+40% speed ability) and T5 map-wide Smart Fire Control.",
}

const TYPE_GUIDE_DATA: Dictionary = {
	"dmg_normal": {
		"title": "Normal Damage",
		"accent": Color(1.0, 0.62, 0.24),
		"desc": "Explosive shells and mining drone bursts (Mortar, Drone Bay). Great against swarms and Mutated aliens, weak into heavy armor.",
		"strong_label": "Strong Against:",
		"strong": ["def_mutated", "def_reflective"],
		"weak_label": "Weak Against:",
		"weak": ["def_armored"],
	},
	"dmg_piercing": {
		"title": "Piercing Damage",
		"accent": Color(0.45, 0.84, 1.0),
		"desc": "Heavy armor-piercing rounds (Blaster, Gunship Drones). Punches through Armored Brutes, Blitzers, and Juggernauts.",
		"strong_label": "Strong Against:",
		"strong": ["def_armored", "def_reflective"],
		"weak_label": "Weak Against:",
		"weak": ["def_standard", "def_mutated"],
	},
	"dmg_laser": {
		"title": "Laser Damage",
		"accent": Color(0.95, 0.42, 0.92),
		"desc": "Focused heat beams (Laser Spire). Melts Standard and Mutated aliens fast, but bounces off shiny Reflective hulls.",
		"strong_label": "Strong Against:",
		"strong": ["def_standard", "def_mutated"],
		"weak_label": "Weak Against:",
		"weak": ["def_reflective"],
	},
	"dmg_time": {
		"title": "Time Damage",
		"accent": Color(0.42, 0.96, 1.0),
		"desc": "Slow bubbles and Time Decay (Chrono Slow). Tears into Reflective and Armored foes, but Mutated flesh resists it.",
		"strong_label": "Strong Against:",
		"strong": ["def_reflective", "def_armored"],
		"weak_label": "Weak Against:",
		"weak": ["def_mutated"],
	},
	"dmg_shock": {
		"title": "Shock (EMP) Damage",
		"accent": Color(1.0, 0.92, 0.36),
		"desc": "High-voltage magnetic EMP rails (EMP Rail Gun). Shreds Reflective plating (+60%), Mutated bugs (+25%), and breaks Conduit Energy Shields; weaker against cheap Standard swarms.",
		"strong_label": "Strong Against:",
		"strong": ["def_reflective", "def_mutated", "def_armored"],
		"weak_label": "Weak Against:",
		"weak": ["def_standard"],
	},
	"dmg_support": {
		"title": "Support Aura",
		"accent": Color(0.32, 0.96, 0.78),
		"desc": "Command Relay network. Boosts linked towers' damage, fire rate, and range, and shares Cloak detection at Lv 2.",
		"strong_label": "Helps Counter:",
		"strong": ["def_cloaked"],
		"weak_label": "Limitation:",
		"weak": [],
	},
	"def_standard": {
		"title": "Standard Aliens",
		"accent": Color(0.76, 0.88, 0.98),
		"desc": "Basic alien hulls (Crawlers, Rushers) with no special armor plating. Lasers cut through them fastest.",
		"strong_label": "Weak Against (Use):",
		"strong": ["dmg_laser", "dmg_normal"],
		"weak_label": "Resists:",
		"weak": ["dmg_piercing"],
	},
	"def_armored": {
		"title": "Armored Defense",
		"accent": Color(1.0, 0.76, 0.34),
		"desc": "Heavy plating (Brutes, Juggernauts, Carriers, Colossus). Shrugs off Mortar blasts, so crack them with Piercing or Time.",
		"strong_label": "Weak Against (Use):",
		"strong": ["dmg_piercing", "dmg_time"],
		"weak_label": "Resists:",
		"weak": ["dmg_normal"],
	},
	"def_reflective": {
		"title": "Reflective Defense",
		"accent": Color(0.55, 0.86, 1.0),
		"desc": "Mirror-polished shells (Blitzers, Stalkers, Conduits, Juggernauts). Bounce Laser beams right off.",
		"strong_label": "Weak Against (Use):",
		"strong": ["dmg_shock", "dmg_time", "dmg_piercing", "dmg_normal"],
		"weak_label": "Resists:",
		"weak": ["dmg_laser"],
	},
	"def_mutated": {
		"title": "Mutated Defense",
		"accent": Color(0.42, 0.98, 0.54),
		"desc": "Bio-mutated tissue (Bio-Menders, Colossus). Regenerates health and shrugs off Time slowing, so burn it with Mortars and Lasers.",
		"strong_label": "Weak Against (Use):",
		"strong": ["dmg_normal", "dmg_laser", "dmg_shock"],
		"weak_label": "Resists:",
		"weak": ["dmg_time"],
	},
	"def_cloaked": {
		"title": "Cloaked Stealth",
		"accent": Color(0.94, 0.48, 1.0),
		"desc": "Phase Stalkers stay hidden from basic Blasters, Mortars, and Annihilators until Range Lv 2, a Laser/Time tower, or a Lv 2 Relay spots them.",
		"strong_label": "Revealed By:",
		"strong": ["dmg_laser", "dmg_time", "dmg_support"],
		"weak_label": "Avoid Basic:",
		"weak": ["dmg_normal", "dmg_piercing"],
	},
}

const TYPE_SHORT_NAMES: Dictionary = {
	"dmg_normal": "Normal",
	"dmg_piercing": "Piercing",
	"dmg_laser": "Laser",
	"dmg_time": "Time",
	"dmg_shock": "Shock",
	"dmg_support": "Support",
	"def_standard": "Standard",
	"def_armored": "Armored",
	"def_reflective": "Reflective",
	"def_mutated": "Mutated",
	"def_cloaked": "Cloaked",
}


func _damage_type_to_icon_key(dtype: String) -> String:
	match dtype.to_lower():
		"normal":
			return "dmg_normal"
		"piercing":
			return "dmg_piercing"
		"laser":
			return "dmg_laser"
		"time":
			return "dmg_time"
		"shock":
			return "dmg_shock"
		"support":
			return "dmg_support"
		_:
			return "dmg_normal"


func _enemy_defense_icon_keys(utype: String) -> Array[String]:
	var out: Array[String] = []
	var ecfg: Dictionary = Balance.ENEMIES.get(utype, {})
	if bool(ecfg.get("is_cloaked", false)):
		out.append("def_cloaked")
	var tags: Array = ecfg.get("armour_tags", [])
	for tag in tags:
		var k: String = "def_" + str(tag).to_lower()
		if TYPE_GUIDE_DATA.has(k) and not out.has(k):
			out.append(k)
	if out.is_empty():
		out.append("def_standard")
	return out


func _create_type_icon_button(type_key: String, icon_px: int = 20, show_label: bool = false) -> Button:
	var info: Dictionary = TYPE_GUIDE_DATA.get(type_key, {})
	var accent: Color = info.get("accent", Color(0.55, 0.85, 1.0))
	var short_lbl: String = str(TYPE_SHORT_NAMES.get(type_key, type_key))
	var btn := Button.new()
	btn.name = "TypeIconBtn_" + type_key
	btn.icon = UIIcons.create_icon(type_key)
	btn.expand_icon = not show_label
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if show_label else HORIZONTAL_ALIGNMENT_CENTER
	btn.text = (" " + short_lbl) if show_label else ""
	btn.tooltip_text = "%s — click for matchup guide" % str(info.get("title", short_lbl))
	if show_label:
		btn.custom_minimum_size = Vector2(0.0, float(icon_px) + 8.0)
		btn.add_theme_font_size_override("font_size", 11)
	else:
		btn.custom_minimum_size = Vector2(float(icon_px) + 4.0, float(icon_px) + 4.0)
	var sb_n := UIIcons.make_button_style(Color(0.08, 0.12, 0.20, 0.95), accent.darkened(0.15), 2)
	sb_n.content_margin_left = 3
	sb_n.content_margin_right = 4 if show_label else 3
	sb_n.content_margin_top = 2
	sb_n.content_margin_bottom = 2
	var sb_h := UIIcons.make_button_style(Color(0.16, 0.24, 0.36, 0.98), accent.lightened(0.25), 2)
	sb_h.content_margin_left = 3
	sb_h.content_margin_right = 4 if show_label else 3
	sb_h.content_margin_top = 2
	sb_h.content_margin_bottom = 2
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_n)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	var k_copy: String = type_key
	btn.pressed.connect(func() -> void: open_type_guide(k_copy))
	return btn


func _build_type_guide_popover() -> void:
	if type_guide_popover != null:
		return
	type_guide_popover = PanelContainer.new()
	type_guide_popover.name = "TypeGuidePopover"
	type_guide_popover.visible = false
	type_guide_popover.clip_contents = true
	type_guide_popover.mouse_filter = Control.MOUSE_FILTER_STOP
	type_guide_popover.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.18, 0.98), Color(0.45, 0.88, 1.0), 10, 12.0, 10.0))
	add_child(type_guide_popover)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	type_guide_popover.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 8)
	vb.add_child(hdr)

	type_guide_icon = TextureRect.new()
	type_guide_icon.custom_minimum_size = Vector2(28.0, 28.0)
	type_guide_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(type_guide_icon)

	type_guide_title = Label.new()
	type_guide_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_guide_title.add_theme_font_size_override("font_size", 15)
	type_guide_title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.52))
	hdr.add_child(type_guide_title)

	var close_btn := Button.new()
	close_btn.name = "TypeGuideCloseButton"
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(64.0, 26.0)
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.pressed.connect(func() -> void: type_guide_popover.visible = false)
	UIIcons.apply_right_button_theme(close_btn, Color(0.95, 0.45, 0.45))
	hdr.add_child(close_btn)

	type_guide_desc = Label.new()
	type_guide_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_guide_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	type_guide_desc.add_theme_font_size_override("font_size", 12)
	type_guide_desc.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	vb.add_child(type_guide_desc)

	type_guide_strong_lbl = Label.new()
	type_guide_strong_lbl.add_theme_font_size_override("font_size", 11)
	type_guide_strong_lbl.add_theme_color_override("font_color", Color(0.45, 0.98, 0.65))
	vb.add_child(type_guide_strong_lbl)

	type_guide_strong_box = HFlowContainer.new()
	type_guide_strong_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_guide_strong_box.add_theme_constant_override("h_separation", 6)
	type_guide_strong_box.add_theme_constant_override("v_separation", 4)
	vb.add_child(type_guide_strong_box)

	type_guide_weak_lbl = Label.new()
	type_guide_weak_lbl.add_theme_font_size_override("font_size", 11)
	type_guide_weak_lbl.add_theme_color_override("font_color", Color(1.0, 0.58, 0.48))
	vb.add_child(type_guide_weak_lbl)

	type_guide_weak_box = HFlowContainer.new()
	type_guide_weak_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_guide_weak_box.add_theme_constant_override("h_separation", 6)
	type_guide_weak_box.add_theme_constant_override("v_separation", 4)
	vb.add_child(type_guide_weak_box)


func open_type_guide(type_key: String) -> void:
	if type_guide_popover == null:
		_build_type_guide_popover()
	if not TYPE_GUIDE_DATA.has(type_key):
		return
	var info: Dictionary = TYPE_GUIDE_DATA[type_key]
	var accent: Color = info.get("accent", Color(0.45, 0.88, 1.0))
	type_guide_popover.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.18, 0.98), accent, 10, 12.0, 10.0))
	type_guide_icon.texture = UIIcons.create_icon(type_key, 48)
	type_guide_title.text = str(info.get("title", type_key))
	type_guide_title.add_theme_color_override("font_color", accent.lightened(0.25))
	type_guide_desc.text = str(info.get("desc", ""))
	type_guide_strong_lbl.text = str(info.get("strong_label", "Strong Against:"))
	type_guide_weak_lbl.text = str(info.get("weak_label", "Weak Against:"))

	for ch in type_guide_strong_box.get_children():
		ch.queue_free()
	var strong_list: Array = info.get("strong", [])
	for sk in strong_list:
		type_guide_strong_box.add_child(_create_type_icon_button(str(sk), 20, true))

	for ch in type_guide_weak_box.get_children():
		ch.queue_free()
	var weak_list: Array = info.get("weak", [])
	if weak_list.is_empty():
		var none_l := Label.new()
		none_l.text = "Deals no direct damage on its own."
		none_l.add_theme_font_size_override("font_size", 11)
		none_l.add_theme_color_override("font_color", Color(0.76, 0.82, 0.90))
		type_guide_weak_box.add_child(none_l)
	else:
		for wk in weak_list:
			type_guide_weak_box.add_child(_create_type_icon_button(str(wk), 20, true))

	var vp_sz: Vector2 = _get_effective_viewport_size()
	var is_port: bool = (_current_layout_mode == "portrait")
	var pop_sz := Vector2(minf(680.0, vp_sz.x - 48.0), 340.0) if is_port else Vector2(400.0, 232.0)
	_center_overlay(type_guide_popover, vp_sz, pop_sz)
	if type_guide_popover.get_parent() == self:
		move_child(type_guide_popover, get_child_count() - 1)
	type_guide_popover.visible = true
	if is_port:
		_scale_overlay_typography(type_guide_popover, true)


func _populate_recipes_list() -> void:
	if recipes_list_box == null:
		return
	for ch in recipes_list_box.get_children():
		recipes_list_box.remove_child(ch)
		ch.queue_free()
	var q: String = recipes_search_edit.text.strip_edges().to_lower() if recipes_search_edit != null else ""
	var is_port: bool = (_current_layout_mode == "portrait")
	if codex_current_tab == "towers":
		_populate_codex_towers(q, is_port)
		if is_port:
			_scale_overlay_typography(recipes_list_box, true)
		return
	if codex_current_tab == "aliens":
		_populate_codex_aliens(q, is_port)
		if is_port:
			_scale_overlay_typography(recipes_list_box, true)
		return
	var bkeys: Array[String] = Balance.BASE_TOWER_KEYS
	var base_ic_px: int = 44 if is_port else 34
	var res_ic_px: int = 54 if is_port else 42
	for i in range(bkeys.size()):
		for j in range(i, bkeys.size()):
			var ck: String = Balance.get_combo_key(bkeys[i], bkeys[j])
			if not Balance.TOWERS.has(ck):
				continue
			var cfg: Dictionary = Balance.TOWERS[ck]
			var na: String = str(Balance.TOWERS[bkeys[i]]["name"])
			var nb: String = str(Balance.TOWERS[bkeys[j]]["name"])
			var cname: String = str(cfg["name"])
			var dtype: String = str(cfg.get("damage_type", "Normal"))
			var blurb: String = str(COMBO_CARD_BLURBS.get(ck, ComedyLines.get_tower_flavor(ck)))
			var hay: String = ("%s %s %s %s %s" % [na, nb, cname, dtype, blurb]).to_lower()
			if q != "" and not hay.contains(q):
				continue

			var row := PanelContainer.new()
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var is_same: bool = (i == j)
			row.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.96), Color(0.95, 0.78, 0.30) if is_same else Color(0.35, 0.66, 0.92), 8, 10.0, 6.0))

			var card_hb := HBoxContainer.new()
			card_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card_hb.add_theme_constant_override("separation", 10)
			row.add_child(card_hb)

			# Visual equation: [Pic A] + [Pic B] = [Result Pic]
			var eq_box := HBoxContainer.new()
			eq_box.add_theme_constant_override("separation", 5)
			eq_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			card_hb.add_child(eq_box)

			var tex_a: Texture2D = SpriteLibrary.get_ui_badge_icon(bkeys[i], base_ic_px)
			if tex_a == null:
				tex_a = UIIcons.create_icon(bkeys[i])
			var pic_a := TextureRect.new()
			pic_a.texture = tex_a
			pic_a.custom_minimum_size = Vector2(base_ic_px, base_ic_px)
			pic_a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic_a.tooltip_text = na
			eq_box.add_child(pic_a)

			var plus_l := Label.new()
			plus_l.text = "+"
			plus_l.add_theme_font_size_override("font_size", 22 if is_port else 15)
			plus_l.add_theme_color_override("font_color", Color(0.65, 0.88, 1.0))
			plus_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			eq_box.add_child(plus_l)

			var tex_b: Texture2D = SpriteLibrary.get_ui_badge_icon(bkeys[j], base_ic_px)
			if tex_b == null:
				tex_b = UIIcons.create_icon(bkeys[j])
			var pic_b := TextureRect.new()
			pic_b.texture = tex_b
			pic_b.custom_minimum_size = Vector2(base_ic_px, base_ic_px)
			pic_b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic_b.tooltip_text = nb
			eq_box.add_child(pic_b)

			var eq_l := Label.new()
			eq_l.text = "="
			eq_l.add_theme_font_size_override("font_size", 22 if is_port else 15)
			eq_l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
			eq_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			eq_box.add_child(eq_l)

			var res_frame := PanelContainer.new()
			res_frame.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.96), Color(1.0, 0.84, 0.32) if is_same else Color(0.42, 0.92, 1.0), 6, 3.0, 3.0))
			var tex_r: Texture2D = SpriteLibrary.get_ui_badge_icon(ck, res_ic_px)
			if tex_r == null:
				tex_r = tex_a
			var pic_r := TextureRect.new()
			pic_r.texture = tex_r
			pic_r.custom_minimum_size = Vector2(res_ic_px, res_ic_px)
			pic_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic_r.tooltip_text = cname
			res_frame.add_child(pic_r)
			eq_box.add_child(res_frame)

			# Right text block: Result name + clickable Damage Type badge + short witty explanation
			var rv := VBoxContainer.new()
			rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			rv.add_theme_constant_override("separation", 3)
			card_hb.add_child(rv)

			var title_hb := HBoxContainer.new()
			title_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			title_hb.add_theme_constant_override("separation", 8)
			rv.add_child(title_hb)

			var top_l := Label.new()
			top_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			top_l.add_theme_font_size_override("font_size", 14)
			top_l.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42) if is_same else Color(0.55, 0.95, 1.0))
			top_l.text = "%s  (+$%d)" % [cname, Balance.get_merge_surcharge(bkeys[i], bkeys[j])]
			title_hb.add_child(top_l)

			var dmg_icon_btn := _create_type_icon_button(_damage_type_to_icon_key(dtype), 18, true)
			title_hb.add_child(dmg_icon_btn)

			var desc_l := Label.new()
			desc_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_l.add_theme_font_size_override("font_size", 11)
			desc_l.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
			desc_l.text = blurb
			rv.add_child(desc_l)

			recipes_list_box.add_child(row)
	if is_port:
		_scale_overlay_typography(recipes_list_box, true)


func _populate_codex_towers(q: String, is_port: bool) -> void:
	var ic_px: int = 56 if is_port else 44
	for tk in Balance.BASE_TOWER_KEYS:
		var cfg: Dictionary = Balance.TOWERS[tk]
		var tname: String = str(cfg["name"])
		var meta: Dictionary = TowerAbilitiesData.TRACK_META.get(tk, {})
		var lore_txt: String = str(meta.get("lore", str(cfg.get("role", ""))))
		var ab_tracks: Dictionary = TowerAbilitiesData.ABILITIES.get(tk, {})
		var hay: String = ("%s %s %s %s" % [tname, str(cfg.get("damage_type", "")), lore_txt, str(ab_tracks)]).to_lower()
		if q != "" and not hay.contains(q):
			continue
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.96), Color(0.36, 0.86, 1.0), 8, 10.0, 8.0))
		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)
		var hdr := HBoxContainer.new()
		hdr.add_theme_constant_override("separation", 10)
		cv.add_child(hdr)
		var tex: Texture2D = SpriteLibrary.get_ui_badge_icon(tk, ic_px)
		if tex == null:
			tex = UIIcons.create_icon(tk)
		var pic := TextureRect.new()
		pic.texture = tex
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.custom_minimum_size = Vector2(ic_px, ic_px)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hdr.add_child(pic)
		var hv := VBoxContainer.new()
		hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hv.add_theme_constant_override("separation", 2)
		hdr.add_child(hv)
		var title_l := Label.new()
		title_l.text = "%s  ($%d)  •  %s" % [tname, int(cfg["cost"]), str(cfg.get("damage_type_label", cfg.get("damage_type", "Normal")))]
		title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_l.add_theme_font_size_override("font_size", 14)
		title_l.add_theme_color_override("font_color", Color(0.55, 0.96, 1.0))
		hv.add_child(title_l)
		var stat_str: String = "Dmg %.1f  •  Rate %.2f/s  •  Range %dpx" % [float(cfg["damage"]), float(cfg["fire_rate"]), int(cfg["range"])]
		if bool(cfg.get("is_support_only", false)):
			stat_str = "Support Aura Hub  •  Radius %dpx  •  No Gun" % int(cfg.get("aura_radius", cfg["range"]))
		elif bool(cfg.get("radial_time_wave", false)):
			stat_str = "360° Time Wave  •  Rate %.2f/s  •  Radius %dpx  •  %d%% Slow" % [float(cfg["fire_rate"]), int(cfg["range"]), int(round(float(cfg.get("slow_pct", 0.30)) * 100.0))]
		var stat_l := Label.new()
		stat_l.text = "%s  —  %s" % [stat_str, lore_txt]
		stat_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stat_l.add_theme_font_size_override("font_size", 11)
		stat_l.add_theme_color_override("font_color", Color(0.84, 0.91, 0.98))
		hv.add_child(stat_l)
		var tracks_box: Container = VBoxContainer.new() if is_port else HBoxContainer.new()
		tracks_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tracks_box.add_theme_constant_override("separation", 6)
		cv.add_child(tracks_box)
		for sk_def in [
			{"key": "damage", "col": Color(1.0, 0.72, 0.42)},
			{"key": "fire_rate", "col": Color(0.95, 0.92, 0.45)},
			{"key": "range", "col": Color(0.45, 0.96, 0.92)},
		]:
			var sk: String = str(sk_def["key"])
			var scol: Color = sk_def["col"]
			var tpanel := PanelContainer.new()
			tpanel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tpanel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.92), Color(scol.r, scol.g, scol.b, 0.55), 6, 7.0, 5.0))
			var tv := VBoxContainer.new()
			tv.add_theme_constant_override("separation", 2)
			tpanel.add_child(tv)
			var th := Label.new()
			th.text = TowerAbilitiesData.get_track_name(tk, sk).to_upper()
			th.add_theme_font_size_override("font_size", 11)
			th.add_theme_color_override("font_color", scol)
			tv.add_child(th)
			var tiers: Array = ab_tracks.get(sk, [])
			var upg_ic_px: int = 26 if is_port else 22
			for ti in range(tiers.size()):
				var td: Dictionary = tiers[ti]
				var tcost: int = Balance.get_tower_upgrade_cost(sk, ti, tk)
				var row_h := HBoxContainer.new()
				row_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row_h.add_theme_constant_override("separation", 5)
				var u_tex: Texture2D = SpriteLibrary.get_upgrade_icon(tk, sk, ti + 1, upg_ic_px)
				if u_tex == null:
					u_tex = UIIcons.create_icon(sk, upg_ic_px)
				var u_pic := TextureRect.new()
				u_pic.texture = u_tex
				u_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				u_pic.custom_minimum_size = Vector2(upg_ic_px, upg_ic_px)
				u_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				u_pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				row_h.add_child(u_pic)
				var tl := Label.new()
				tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				tl.add_theme_font_size_override("font_size", 10)
				tl.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
				tl.text = "%d. %s ($%d): %s" % [ti + 1, str(td["name"]), tcost, str(td["desc"])]
				row_h.add_child(tl)
				tv.add_child(row_h)
			tracks_box.add_child(tpanel)
		recipes_list_box.add_child(card)


func _populate_codex_aliens(q: String, is_port: bool) -> void:
	var ic_px: int = 84 if is_port else 72
	for ek in TowerAbilitiesData.ENEMY_CODEX_ORDER:
		if not Balance.ENEMIES.has(ek):
			continue
		var cfg: Dictionary = Balance.ENEMIES[ek]
		var info: Dictionary = TowerAbilitiesData.get_enemy_codex_entry(ek)
		var ename: String = str(cfg["name"])
		var species: String = str(info["species"])
		var armor_lbl: String = str(cfg.get("armour_label", "Standard"))
		var ab_txt: String = str(info["abilities"])
		var ctr_txt: String = str(info["counter"])
		var hay: String = ("%s %s %s %s %s %s" % [ek, ename, species, armor_lbl, ab_txt, ctr_txt]).to_lower()
		if q != "" and not hay.contains(q):
			continue
		var is_boss: bool = (ek == "megala_moth" or ek == "colossus" or ek == "juggernaut" or ek == "rewind_beetle" or ek == "scrap_barge_queen")
		var border_col := Color(1.0, 0.45, 0.35) if ek == "megala_moth" else (Color(1.0, 0.78, 0.34) if is_boss else Color(0.45, 0.80, 0.96))
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.20, 0.96), border_col, 8, 10.0, 6.0))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		card.add_child(hb)
		var frame := PanelContainer.new()
		frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		frame.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.96), border_col, 6, 4.0, 4.0))
		var pic := TextureRect.new()
		pic.texture = SpriteLibrary.get_enemy_texture(ek)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.custom_minimum_size = Vector2(ic_px, ic_px)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.add_child(pic)
		hb.add_child(frame)
		var rv := VBoxContainer.new()
		rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rv.add_theme_constant_override("separation", 2)
		hb.add_child(rv)
		var hl := Label.new()
		hl.text = "%s  •  Wave %d+  •  %s" % [ename, int(cfg.get("first_wave", 1)), species]
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.add_theme_font_size_override("font_size", 14)
		hl.add_theme_color_override("font_color", border_col)
		rv.add_child(hl)
		var sl := Label.new()
		sl.text = "HP %d  •  Speed %.2fx  •  Bounty $%d  •  Leak -%d Lives  •  %s" % [
			int(round(float(cfg["base_hp"]))), float(cfg.get("speed_mult", 1.0)),
			int(cfg.get("bounty_b", 0)), int(cfg.get("leak_cost", 1)), armor_lbl,
		]
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.add_theme_font_size_override("font_size", 11)
		sl.add_theme_color_override("font_color", Color(0.68, 0.94, 1.0))
		rv.add_child(sl)
		var al := Label.new()
		al.text = "Abilities: %s" % ab_txt
		al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		al.add_theme_font_size_override("font_size", 11)
		al.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
		rv.add_child(al)
		var cl := Label.new()
		cl.text = "Counter: %s" % ctr_txt
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl.add_theme_font_size_override("font_size", 11)
		cl.add_theme_color_override("font_color", Color(0.62, 0.96, 0.72))
		rv.add_child(cl)
		recipes_list_box.add_child(card)


func _build_zoom_controls_ui() -> void:
	if zoom_bar != null:
		return
	zoom_bar = PanelContainer.new()
	zoom_bar.name = "ZoomControlsBar"
	zoom_bar.visible = false # Zoom buttons removed from HUD; pinch and scroll-wheel zoom remain active.
	zoom_bar.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.10, 0.16, 0.92), Color(0.36, 0.72, 0.96), 8, 4.0, 3.0))
	add_child(zoom_bar)
	# Keep zoom pill tucked cleanly under overlays
	if surge_banner != null and surge_banner.get_parent() == self:
		move_child(zoom_bar, surge_banner.get_index())

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	zoom_bar.add_child(hb)

	zoom_out_button = Button.new()
	zoom_out_button.name = "ZoomOutButton"
	zoom_out_button.text = "-"
	zoom_out_button.tooltip_text = "Zoom Out (-)"
	zoom_out_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zoom_out_button.pressed.connect(func() -> void: _step_map_zoom(-1))
	UIIcons.apply_right_button_theme(zoom_out_button, Color(0.42, 0.78, 1.0))
	hb.add_child(zoom_out_button)

	zoom_reset_button = Button.new()
	zoom_reset_button.name = "ZoomResetButton"
	zoom_reset_button.text = "1.0x"
	zoom_reset_button.tooltip_text = "Reset Battlefield Zoom (0) — Pinch or scroll wheel to zoom anytime!"
	zoom_reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zoom_reset_button.pressed.connect(_reset_map_zoom)
	UIIcons.apply_right_button_theme(zoom_reset_button, Color(0.55, 0.85, 1.0))
	hb.add_child(zoom_reset_button)

	zoom_in_button = Button.new()
	zoom_in_button.name = "ZoomInButton"
	zoom_in_button.text = "+"
	zoom_in_button.tooltip_text = "Zoom In (+) onto battlefield or selected tower"
	zoom_in_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zoom_in_button.pressed.connect(func() -> void: _step_map_zoom(1))
	UIIcons.apply_right_button_theme(zoom_in_button, Color(0.38, 0.95, 0.85))
	hb.add_child(zoom_in_button)


func _step_map_zoom(direction: int) -> void:
	if map_ref == null:
		return
	const STEPS: Array[float] = [1.0, 1.4, 1.85, 2.4]
	var cur: float = map_ref.user_zoom
	var target: float = cur
	if direction > 0:
		target = STEPS[STEPS.size() - 1]
		for s in STEPS:
			if s > cur + 0.06:
				target = s
				break
	else:
		target = STEPS[0]
		for i in range(STEPS.size() - 1, -1, -1):
			if STEPS[i] < cur - 0.06:
				target = STEPS[i]
				break
	if direction > 0 and _selected_tower != null and is_instance_valid(_selected_tower):
		map_ref.zoom_to_local_point(target, _selected_tower.position)
	else:
		map_ref.set_user_zoom(target)
	if AnalyticsManager != null:
		AnalyticsManager.record_zoom_event("button", map_ref.user_zoom)
	_refresh_zoom_controls()


func _reset_map_zoom() -> void:
	if map_ref != null:
		var was_z: bool = map_ref.user_zoom > 1.01
		map_ref.reset_user_zoom()
		if was_z and AnalyticsManager != null:
			AnalyticsManager.record_zoom_event("button", 1.0)
	_refresh_zoom_controls()


func _refresh_zoom_controls() -> void:
	if zoom_reset_button == null or map_ref == null:
		return
	var z: float = map_ref.user_zoom
	zoom_reset_button.text = "%.1fx" % z
	zoom_reset_button.modulate = Color(0.45, 0.98, 1.0) if z > 1.01 else Color.WHITE
	if zoom_out_button != null:
		zoom_out_button.disabled = (z <= 1.01)
	if zoom_in_button != null:
		zoom_in_button.disabled = (z >= GameMap.MAX_USER_ZOOM - 0.02)
	_refresh_placement_confirm_ui()


func _build_wave_intel_ui() -> void:
	if wave_intel_card != null:
		return
	var row1: HBoxContainer = get_node_or_null("TopBar/VBox/Row1") as HBoxContainer
	if row1 != null and wave_intel_button == null:
		wave_intel_button = Button.new()
		wave_intel_button.name = "WaveIntelButton"
		wave_intel_button.text = "Next Wave v"
		wave_intel_button.tooltip_text = "Show / Hide visual Next Wave Intel inside the Top-Right panel"
		wave_intel_button.custom_minimum_size = Vector2(104.0, 24.0)
		wave_intel_button.add_theme_font_size_override("font_size", 11)
		wave_intel_button.pressed.connect(_toggle_wave_intel_card)
		UIIcons.apply_right_button_theme(wave_intel_button, Color(0.32, 0.86, 1.0))
		row1.add_child(wave_intel_button)
		# The briefing is always docked in the RightPanel now, so the TopBar toggle stays hidden.
		wave_intel_button.visible = false

	# Float visual NextWaveIntelCard cleanly along the bottom-center of the battlefield
	# (always visible beside Time Powers without crowding the BTD6 far-right Tower Rail!)
	wave_intel_card = PanelContainer.new()
	wave_intel_card.name = "NextWaveIntelCard"
	wave_intel_card.visible = false
	wave_intel_card.clip_contents = true
	wave_intel_card.mouse_filter = Control.MOUSE_FILTER_STOP
	wave_intel_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.09, 0.16, 0.94), Color(0.35, 0.82, 1.0), 8, 8.0, 5.0))
	add_child(wave_intel_card)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	wave_intel_card.add_child(vb)

	var hdr_row := HBoxContainer.new()
	hdr_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_theme_constant_override("separation", 6)
	vb.add_child(hdr_row)

	wave_intel_title_label = Label.new()
	wave_intel_title_label.name = "WaveIntelTitleLabel"
	wave_intel_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_intel_title_label.clip_text = true
	wave_intel_title_label.add_theme_font_size_override("font_size", 12)
	wave_intel_title_label.add_theme_color_override("font_color", Color(0.55, 0.96, 1.0))
	wave_intel_title_label.text = "NEXT WAVE BRIEFING"
	hdr_row.add_child(wave_intel_title_label)

	wave_intel_bounty_label = Label.new()
	wave_intel_bounty_label.name = "WaveIntelBountyLabel"
	wave_intel_bounty_label.add_theme_font_size_override("font_size", 11)
	wave_intel_bounty_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	wave_intel_bounty_label.text = "Approx. Income: $80"
	hdr_row.add_child(wave_intel_bounty_label)

	# Kept for older callers; the briefing can no longer be hidden.
	wave_intel_hide_button = Button.new()
	wave_intel_hide_button.name = "WaveIntelHideButton"
	wave_intel_hide_button.text = "Hide"
	wave_intel_hide_button.visible = false
	wave_intel_hide_button.pressed.connect(_on_wave_intel_hide_pressed)
	hdr_row.add_child(wave_intel_hide_button)

	# Commander Vex + speech bubble with one short tip for the coming wave
	var vex_row := HBoxContainer.new()
	vex_row.name = "WaveIntelVexRow"
	vex_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vex_row.add_theme_constant_override("separation", 6)
	vb.add_child(vex_row)

	wave_intel_vex_rect = TextureRect.new()
	wave_intel_vex_rect.name = "WaveIntelVexPortrait"
	var earl_tex: Texture2D = SpriteLibrary.get_character_texture("earl")
	wave_intel_vex_rect.texture = earl_tex if earl_tex != null else SpriteLibrary.get_character_texture("vex")
	wave_intel_vex_rect.custom_minimum_size = Vector2(44.0, 44.0)
	wave_intel_vex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wave_intel_vex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wave_intel_vex_rect.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	wave_intel_vex_rect.tooltip_text = "Earl (Site Mechanic)"
	vex_row.add_child(wave_intel_vex_rect)

	wave_intel_bubble = PanelContainer.new()
	wave_intel_bubble.name = "WaveIntelSpeechBubble"
	wave_intel_bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_intel_bubble.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.10, 0.17, 0.27, 0.98), Color(0.55, 0.92, 1.0), 10, 7.0, 4.0))
	vex_row.add_child(wave_intel_bubble)

	wave_intel_tip_label = Label.new()
	wave_intel_tip_label.name = "WaveIntelTipLabel"
	wave_intel_tip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_intel_tip_label.custom_minimum_size = Vector2(150.0, 0.0)
	wave_intel_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wave_intel_tip_label.max_lines_visible = 3
	wave_intel_tip_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	wave_intel_tip_label.add_theme_font_size_override("font_size", 11)
	wave_intel_tip_label.add_theme_color_override("font_color", Color(0.92, 0.97, 1.0))
	wave_intel_tip_label.text = ""
	wave_intel_bubble.add_child(wave_intel_tip_label)

	# Bounded scrollable roster so big multi-enemy waves never push down the Build Shop
	wave_intel_body_scroll = ScrollContainer.new()
	wave_intel_body_scroll.name = "WaveIntelBodyScroll"
	wave_intel_body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_intel_body_scroll.custom_minimum_size = Vector2(0.0, 40.0)
	wave_intel_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	wave_intel_body_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vb.add_child(wave_intel_body_scroll)

	var body_vb := VBoxContainer.new()
	body_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_vb.add_theme_constant_override("separation", 4)
	wave_intel_body_scroll.add_child(body_vb)

	wave_intel_roster_box = HFlowContainer.new()
	wave_intel_roster_box.name = "WaveIntelRosterBox"
	wave_intel_roster_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_intel_roster_box.add_theme_constant_override("h_separation", 5)
	wave_intel_roster_box.add_theme_constant_override("v_separation", 4)
	body_vb.add_child(wave_intel_roster_box)

	wave_intel_mut_label = Label.new()
	wave_intel_mut_label.name = "WaveIntelMutLabel"
	wave_intel_mut_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wave_intel_mut_label.custom_minimum_size = Vector2(150.0, 0.0)
	wave_intel_mut_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wave_intel_mut_label.max_lines_visible = 2
	wave_intel_mut_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	wave_intel_mut_label.add_theme_font_size_override("font_size", 10)
	wave_intel_mut_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34))
	wave_intel_mut_label.visible = false
	body_vb.add_child(wave_intel_mut_label)
	_build_rp_cash_panel()


func _build_rp_cash_panel() -> void:
	# Cash readout docked right above the build / upgrade buttons so prices and balance sit together.
	if rp_cash_panel != null:
		return
	var right_vbox := get_node_or_null("RightPanel/Margin/VBox") as VBoxContainer
	var scroll_node := get_node_or_null("RightPanel/Margin/VBox/Scroll")
	if right_vbox == null or scroll_node == null:
		return
	rp_cash_panel = PanelContainer.new()
	rp_cash_panel.name = "RightPanelCashBadge"
	rp_cash_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rp_cash_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp_cash_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.16, 0.13, 0.04, 0.96), Color(1.0, 0.82, 0.30), 8, 8.0, 3.0))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	rp_cash_panel.add_child(hb)
	rp_cash_label = Label.new()
	rp_cash_label.name = "RightPanelCashLabel"
	rp_cash_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rp_cash_label.add_theme_font_size_override("font_size", 16)
	rp_cash_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	rp_cash_label.text = "Cash: $200"
	hb.add_child(rp_cash_label)
	rp_cash_income_label = Label.new()
	rp_cash_income_label.name = "RightPanelIncomeLabel"
	rp_cash_income_label.add_theme_font_size_override("font_size", 11)
	rp_cash_income_label.add_theme_color_override("font_color", Color(0.86, 0.80, 0.58))
	rp_cash_income_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(rp_cash_income_label)
	right_vbox.add_child(rp_cash_panel)
	right_vbox.move_child(rp_cash_panel, scroll_node.get_index())


func _toggle_wave_intel_card() -> void:
	if wave_manager_ref == null:
		return
	if wave_manager_ref.is_wave_active():
		_wave_intel_pinned_in_combat = not _wave_intel_pinned_in_combat
	else:
		var cur_w: int = GameState.mission.wave_number
		if _wave_intel_hidden_for_wave == cur_w:
			_wave_intel_hidden_for_wave = -1
		else:
			_wave_intel_hidden_for_wave = cur_w
	_last_wave_intel_sig = ""
	_refresh_wave_intel_card()


func _on_wave_intel_hide_pressed() -> void:
	if wave_manager_ref == null:
		return
	if wave_manager_ref.is_wave_active():
		_wave_intel_pinned_in_combat = false
	else:
		_wave_intel_hidden_for_wave = GameState.mission.wave_number
	_last_wave_intel_sig = ""
	_refresh_wave_intel_card()


func _get_enemy_trait_badge(utype: String) -> Dictionary:
	match utype:
		"crawler":
			return {"tag": "Swarm", "color": Color(0.76, 0.88, 0.98)}
		"rusher":
			return {"tag": "Fast 2x", "color": Color(1.0, 0.92, 0.48)}
		"brute":
			return {"tag": "Armored", "color": Color(1.0, 0.76, 0.34)}
		"blitzer":
			return {"tag": "Refl 3x", "color": Color(0.58, 0.80, 1.0)}
		"juggernaut":
			return {"tag": "BOSS • Arm+Refl", "color": Color(1.0, 0.50, 0.28)}
		"colossus":
			return {"tag": "BIO-TITAN • MUT+REGEN", "color": Color(1.0, 0.36, 0.28)}
		"stalker":
			return {"tag": "CLOAKED • Refl", "color": Color(0.95, 0.45, 1.0)}
		"mender":
			return {"tag": "MUTATED • REGEN 6%/s", "color": Color(0.45, 1.0, 0.58)}
		"carrier":
			return {"tag": "SPLITS x6", "color": Color(1.0, 0.68, 0.28)}
		"conduit":
			return {"tag": "SHIELD -35%", "color": Color(0.38, 0.94, 1.0)}
		"stutter_hopper":
			return {"tag": "TIME-SKIP", "color": Color(0.28, 0.98, 0.90)}
		"rust_belcher":
			return {"tag": "RUST CLOUD", "color": Color(0.98, 0.54, 0.22)}
		"thermos_hauler":
			return {"tag": "ECHO CARRIER", "color": Color(0.42, 0.92, 1.0)}
		"freezer_moth":
			return {"tag": "RARE • FROST", "color": Color(0.68, 0.96, 1.0)}
		"rewind_beetle":
			return {"tag": "REWIND • SLOW IT", "color": Color(1.0, 0.80, 0.30)}
		"scrap_barge_queen":
			return {"tag": "3x DROP PODS", "color": Color(0.96, 0.58, 0.26)}
		"megala_moth":
			return {"tag": "FINAL BOSS • 5 ZONES", "color": Color(1.0, 0.34, 0.50)}
		"megala_moth_wing":
			return {"tag": "BOSS WING", "color": Color(0.38, 0.96, 1.0)}
		_:
			return {"tag": "Alien", "color": Color(0.85, 0.90, 0.96)}


func _build_wave_intel_tactical_tip(wave_num: int, counts: Dictionary) -> String:
	if counts.has("megala_moth"):
		return "Earl: Megala-Moth! Set First for front wings, Last for rear wings, and Strongest for the armored body!"
	if counts.has("scrap_barge_queen"):
		return "Earl: Pod-Weaver drops a fresh pod of bugs every quarter hull! Bring Piercing and Mortar splash."
	if counts.has("rewind_beetle"):
		return "Earl: That bug stole the breakroom wall clock and undoes damage! Slow or Freeze it to jam its clock."
	if counts.has("freezer_moth"):
		return "Earl: Rare Freezer-Moth ahead—it frosts nearby guns on hit. Snipe it long-range or clear frost with Overclock."
	if counts.has("thermos_hauler"):
		return "Earl: That honeypot ant drank my good thermos! Watch for spilled Trap-Skippers and its half-health Time Echo."
	if counts.has("rust_belcher"):
		return "Earl: Rust-Poppers burst into tough dust clouds on death. Pop them early or shred armor through the haze."
	if counts.has("stutter_hopper"):
		return "Earl: Trap-Skippers snap forward and hiccup back. A Chrono Slow bubble pins them right down."
	if counts.has("stalker"):
		return "Earl: Ghost-Nymphs ate a stasis spring! Bring a Laser, Chrono Slow, or Railgun, or push Range to Lv 2."
	if counts.has("conduit"):
		return "Earl: Dish-Drummers incoming with jammed shield coils. Set a Railgun to Strongest and pop them first."
	if counts.has("colossus"):
		return "Earl: Mound-Titan hauling slag chimneys ahead. It shrugs off Slow and regrows fast, so pile on Lasers and Piercing."
	if counts.has("juggernaut"):
		return "Earl: Bore-Major soldiers take 5 lives if they slip past. Stack Piercing, Slow bubbles, and keep Time Freeze handy."
	if counts.has("carrier"):
		return "Earl: Grub-Sacks burst into Silver-Dashes and Zip-Wings on death. Pair Mortar splash with a Slow bubble."
	if counts.has("mender"):
		return "Earl: Mold-Nurses heal fast with breakroom fungus and ignore Time tricks. Burn them down with Mortars or Shred."
	if counts.has("blitzer"):
		return "Earl: Silver-Dash ants bounce Lasers and sprint fast. Meet them with Blasters, Annihilators, or a Slow trap."
	if counts.has("brute"):
		return "Earl: Plug-Head soldiers shrug off Mortar shells. Punch right through with Piercing Blasters or Railguns."
	if counts.has("rusher") and wave_num <= 4:
		return "Earl: Fast Zip-Wing swarmers buzzing down the belt. Lasers, Mortars, or a Slow bubble will swat them."
	if wave_num <= 1:
		return "Earl: Tight packs of little Gnawers up first. Two Blasters pop them in one shot each."
	return "Earl: Regular termites ahead. Lasers hit hardest, and pushing two towers to 3 total ranks unlocks Fusions."


func _refresh_wave_intel_card() -> void:
	if wave_intel_card == null or wave_manager_ref == null:
		return
	var in_combat: bool = wave_manager_ref.is_wave_active()
	var max_w: int = wave_manager_ref.max_waves_limit
	var cur_w: int = GameState.mission.wave_number
	var target_w: int = (cur_w + 1) if in_combat else cur_w
	if not GameState.is_endless_mode:
		target_w = mini(target_w, max_w)
	var preview: Dictionary = wave_manager_ref.get_preview_data(target_w)
	var counts: Dictionary = preview["counts"]
	var exam_title: String = str(preview.get("exam_title", ""))
	var is_cloak_wave: bool = counts.has("stalker")
	var is_boss_wave: bool = counts.has("megala_moth") or counts.has("juggernaut") or counts.has("colossus") or exam_title != ""

	var new_enemies: Array[String] = []
	for utype in ["megala_moth", "colossus", "scrap_barge_queen", "rewind_beetle", "juggernaut", "thermos_hauler", "conduit", "carrier", "freezer_moth", "rust_belcher", "mender", "stutter_hopper", "stalker", "blitzer", "brute", "rusher", "crawler"]:
		if counts.has(utype) and int(Balance.ENEMIES[utype].get("first_wave", 999)) == target_w and target_w > 1:
			new_enemies.append(utype)

	var overlay_blocked: bool = false
	for ov in [start_menu_overlay, pause_overlay, between_levels_overlay, end_overlay, recipes_overlay, analytics_overlay, btd6_codex, citadel_overlay]:
		if ov != null and ov.visible:
			overlay_blocked = true
			break
	# Next Wave Briefing is unlocked when at least one built Command Relay (or Relay fusion) is active on the map.
	var has_relay: bool = (map_ref != null and map_ref.has_method("has_active_command_relay") and map_ref.has_active_command_relay())
	var should_show: bool = has_relay and (not overlay_blocked) and (not GameState.mission.is_over)
	if wave_intel_button != null:
		wave_intel_button.visible = false
	if wave_intel_hide_button != null:
		wave_intel_hide_button.visible = false

	var prev_vis: bool = wave_intel_card.visible
	wave_intel_card.visible = should_show
	if prev_vis != should_show and _current_layout_mode == "portrait" and _last_layout_vp_size.y > 0.0:
		call_deferred("apply_responsive_layout", _last_layout_vp_size)
	if not should_show:
		return

	var muts: Array = preview["active_mutations"]
	var sig: String = "%d|%s|%s|%.3f|%d|%s" % [
		target_w,
		str(in_combat),
		_current_layout_mode,
		GameState.get_enemy_hp_multiplier(),
		muts.size(),
		GameState.difficulty_key,
	]
	if sig == _last_wave_intel_sig:
		return
	_last_wave_intel_sig = sig

	var is_port: bool = (_current_layout_mode == "portrait")
	var is_wide: bool = (_current_layout_mode == "landscape_wide")
	var rift_tier: int = Balance.get_rift_surge_tier(target_w)
	var border_col := Color(0.34, 0.80, 1.0)
	var title_col := Color(0.55, 0.96, 1.0)
	var heading_prefix: String = "UP NEXT" if in_combat else "NEXT WAVE BRIEFING"
	if is_cloak_wave and new_enemies.has("stalker"):
		heading_prefix += " • CLOAKED!"
		border_col = Color(0.92, 0.42, 1.0)
		title_col = Color(1.0, 0.60, 1.0)
	elif rift_tier > 0:
		heading_prefix += " • RIFT SURGE T%d" % rift_tier
		border_col = Color(1.0, 0.32, 0.82)
		title_col = Color(1.0, 0.70, 0.96)
	elif exam_title != "":
		heading_prefix += " • %s" % exam_title
		border_col = Color(1.0, 0.56, 0.24)
		title_col = Color(1.0, 0.78, 0.36)
	elif is_boss_wave:
		heading_prefix += " • BOSS WAVE"
		border_col = Color(1.0, 0.46, 0.28)
		title_col = Color(1.0, 0.68, 0.36)
	elif is_cloak_wave:
		heading_prefix += " • CLOAKED"
		border_col = Color(0.88, 0.45, 1.0)
		title_col = Color(0.98, 0.62, 1.0)
	elif not new_enemies.is_empty():
		var first_new_name: String = str(Balance.ENEMIES[new_enemies[0]]["name"]).to_upper()
		heading_prefix += " • NEW: %s" % first_new_name
		border_col = Color(1.0, 0.82, 0.30)
		title_col = Color(1.0, 0.90, 0.45)

	wave_intel_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.09, 0.16, 0.96), border_col, 8, 8.0 if is_port else 6.0, 6.0 if is_port else 4.0))
	wave_intel_title_label.text = heading_prefix
	wave_intel_title_label.add_theme_color_override("font_color", title_col)
	wave_intel_title_label.add_theme_font_size_override("font_size", 18 if is_port else (12 if is_wide else 10))

	var est_bounty: int = wave_manager_ref.get_wave_total_income(target_w) if (wave_manager_ref != null and wave_manager_ref.has_method("get_wave_total_income")) else int(round(float(preview.get("b_dollars", 0)) * GameState.get_enemy_bounty_multiplier(target_w)))
	wave_intel_bounty_label.text = "Approx. Income: $%d" % est_bounty
	wave_intel_bounty_label.add_theme_font_size_override("font_size", 17 if is_port else (11 if is_wide else 10))

	if wave_intel_vex_rect != null:
		var vex_sz: float = 52.0 if is_port else (32.0 if is_wide else 28.0)
		wave_intel_vex_rect.custom_minimum_size = Vector2(vex_sz, vex_sz)
	if wave_intel_bubble != null:
		wave_intel_bubble.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.10, 0.17, 0.27, 0.98), border_col.lightened(0.15), 9, 7.0, 3.0))

	for ch in wave_intel_roster_box.get_children():
		ch.queue_free()

	var icon_px: int = 32 if is_port else (22 if is_wide else 18)
	var chip_fs: int = 16 if is_port else (11 if is_wide else 10)
	var sub_fs: int = 13 if is_port else (9 if is_wide else 9)
	for utype in ["megala_moth", "colossus", "scrap_barge_queen", "rewind_beetle", "juggernaut", "thermos_hauler", "conduit", "carrier", "freezer_moth", "rust_belcher", "mender", "stutter_hopper", "stalker", "blitzer", "brute", "rusher", "crawler"]:
		if not counts.has(utype):
			continue
		var cnt: int = int(counts[utype])
		var ecfg: Dictionary = Balance.ENEMIES[utype]
		var ename: String = str(ecfg["name"])
		var ehp: int = GameState.get_enemy_wave_hp(utype, target_w)
		var leak_c: int = int(ecfg.get("leak_cost", 1))
		var badge: Dictionary = _get_enemy_trait_badge(utype)
		var tcol: Color = badge["color"]
		var is_new_e: bool = new_enemies.has(utype)

		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UIIcons.make_panel_style(
			Color(0.11, 0.14, 0.24, 0.96) if is_new_e else Color(0.08, 0.12, 0.20, 0.92),
			Color(1.0, 0.86, 0.30) if is_new_e else tcol.darkened(0.25),
			6, 5.0, 2.0
		))
		var chb := HBoxContainer.new()
		chb.add_theme_constant_override("separation", 5)
		chip.add_child(chb)

		var e_icon: ImageTexture = SpriteLibrary.get_ui_badge_icon(utype, icon_px)
		if e_icon != null:
			var tr := TextureRect.new()
			tr.texture = e_icon
			tr.custom_minimum_size = Vector2(icon_px, icon_px)
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			chb.add_child(tr)

		var tvb := VBoxContainer.new()
		tvb.add_theme_constant_override("separation", 0)
		chb.add_child(tvb)

		var top_l := Label.new()
		top_l.text = ("%s%dx %s" % ["NEW! " if is_new_e else "", cnt, ename])
		top_l.add_theme_font_size_override("font_size", chip_fs)
		top_l.add_theme_color_override("font_color", Color(1.0, 0.94, 0.55) if is_new_e else Color.WHITE)
		tvb.add_child(top_l)

		var sub_l := Label.new()
		var leak_tag: String = (" • -%dL" % leak_c) if leak_c > 1 else ""
		if rift_tier > 0:
			var rp: Dictionary = Balance.get_endless_mutation_profile(utype, target_w)
			var r_bits: PackedStringArray = []
			if float(rp["dr_pct"]) >= 0.10:
				r_bits.append("%d%%DR" % int(round(float(rp["dr_pct"]) * 100.0)))
			if float(rp["speed_mult"]) >= 1.25:
				r_bits.append("%.2fxSPD" % float(rp["speed_mult"]))
			if float(rp["regen_add"]) > 0.004:
				r_bits.append("+%.1f%%REG" % (float(rp["regen_add"]) * 100.0))
			if float(rp["shield_reduction_add"]) > 0.01:
				r_bits.append("-%d%%SHD" % int(round((0.35 + float(rp["shield_reduction_add"])) * 100.0)))
			if float(rp["reveal_dur_mult"]) < 0.95:
				r_bits.append("FAST-CLK")
			if int(rp["extra_split_rushers"]) > 0:
				r_bits.append("+%dBROOD" % int(rp["extra_split_rushers"]))
			var r_str: String = " ".join(r_bits) if not r_bits.is_empty() else str(rp["short_tag"])
			sub_l.text = "%d HP • %s%s" % [ehp, r_str, leak_tag]
		else:
			sub_l.text = "%d HP • %s%s" % [ehp, str(badge["tag"]), leak_tag]
		sub_l.add_theme_font_size_override("font_size", sub_fs)
		sub_l.add_theme_color_override("font_color", Color(1.0, 0.68, 0.96) if rift_tier > 0 else tcol)
		tvb.add_child(sub_l)

		# Clickable Enemy Defense type icon(s) right on each chip
		var def_ic_px: int = 24 if is_port else (18 if is_wide else 16)
		for dk in _enemy_defense_icon_keys(utype):
			var def_btn := _create_type_icon_button(dk, def_ic_px, false)
			def_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			chb.add_child(def_btn)

		wave_intel_roster_box.add_child(chip)

	wave_intel_tip_label.text = _build_wave_intel_tactical_tip(target_w, counts)
	var rp_w_now: float = right_panel.custom_minimum_size.x if (right_panel != null and right_panel.custom_minimum_size.x > 100.0) else (420.0 if is_wide else 320.0)
	var tip_floor_w: float = clampf(rp_w_now - 170.0, 120.0, 200.0)
	wave_intel_tip_label.custom_minimum_size = Vector2(tip_floor_w, 0.0)
	wave_intel_tip_label.add_theme_font_size_override("font_size", 16 if is_port else (11 if is_wide else 10))
	wave_intel_tip_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.98) if is_cloak_wave else Color(0.92, 0.97, 1.0))

	if muts.is_empty() and rift_tier <= 0:
		wave_intel_mut_label.visible = false
	else:
		var m_parts: PackedStringArray = []
		if rift_tier > 0:
			m_parts.append("Rift Surge T%d active (tougher armor, faster packs, stronger regen)" % rift_tier)
		for item in muts:
			m_parts.append("%s x%d (%s)" % [str(item["label"]), int(item["stacks"]), str(item["effect"])])
		wave_intel_mut_label.text = "Active Mutations: " + " | ".join(m_parts)
		wave_intel_mut_label.visible = true
		wave_intel_mut_label.add_theme_font_size_override("font_size", 15 if is_port else 10)
	if wave_intel_body_scroll != null:
		wave_intel_body_scroll.scroll_vertical = 0
		var est_body_h: float = 78.0 if is_port else (30.0 if is_wide else 28.0)
		wave_intel_body_scroll.custom_minimum_size = Vector2(0.0, est_body_h)


func _build_comms_toast_ui() -> void:
	if comms_toast_panel != null:
		return
	comms_toast_panel = PanelContainer.new()
	comms_toast_panel.name = "ChronoCommsToast"
	comms_toast_panel.visible = false
	comms_toast_panel.clip_contents = true
	comms_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	comms_toast_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.90), Color(0.38, 0.92, 1.0), 8, 10.0, 6.0))
	add_child(comms_toast_panel)
	if surge_banner != null and surge_banner.get_parent() == self:
		move_child(comms_toast_panel, surge_banner.get_index())

	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_theme_constant_override("separation", 8)
	comms_toast_panel.add_child(hb)

	comms_portrait_rect = TextureRect.new()
	comms_portrait_rect.name = "CommsPortraitRect"
	comms_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	comms_portrait_rect.custom_minimum_size = Vector2(32.0, 32.0)
	comms_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	comms_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	comms_portrait_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(comms_portrait_rect)

	comms_speaker_label = Label.new()
	comms_speaker_label.name = "CommsSpeakerLabel"
	comms_speaker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	comms_speaker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	comms_speaker_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	comms_speaker_label.add_theme_font_size_override("font_size", 12)
	comms_speaker_label.add_theme_color_override("font_color", Color(0.38, 0.96, 1.0))
	comms_speaker_label.text = "[EARL]"
	hb.add_child(comms_speaker_label)

	comms_text_label = Label.new()
	comms_text_label.name = "CommsTextLabel"
	comms_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	comms_text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comms_text_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	comms_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	comms_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comms_text_label.add_theme_font_size_override("font_size", 12)
	comms_text_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	comms_text_label.text = ""
	hb.add_child(comms_text_label)
	if _vo_player == null:
		_vo_player = AudioStreamPlayer.new()
		_vo_player.name = "CommsVoicePlayer"
		_vo_player.bus = &"Master"
		_vo_player.max_polyphony = 1
		_vo_player.process_mode = Node.PROCESS_MODE_ALWAYS
		_vo_player.finished.connect(_on_vo_finished)
		add_child(_vo_player)
	if _squelch_player == null:
		_squelch_player = AudioStreamPlayer.new()
		_squelch_player.name = "CommsRadioSquelchPlayer"
		_squelch_player.bus = &"Master"
		_squelch_player.max_polyphony = 2
		_squelch_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_squelch_player)
	_apply_voice_volume()


func _apply_voice_volume() -> void:
	var g: float = clampf(GameState.voice_volume, 0.0, 1.0)
	var muted: bool = GameState.voice_muted or g <= 0.001
	var lin: float = 0.0 if muted else (g * g)
	if _vo_player != null:
		_vo_player.volume_db = -80.0 if muted else (linear_to_db(lin) + 1.5)
	if _squelch_player != null:
		_squelch_player.volume_db = -80.0 if muted else (linear_to_db(lin) - 4.5)


func _stop_voice_playback() -> void:
	_vo_queue.clear()
	_vo_gap_timer = 0.0
	_vo_allow_end_overlay = false
	if _vo_player != null:
		_vo_player.stop()
	if _squelch_player != null:
		_squelch_player.stop()


func _play_radio_squelch(is_open: bool) -> void:
	if DisplayServer.get_name() == "headless" or _squelch_player == null:
		return
	if GameState.voice_muted or GameState.voice_volume <= 0.001:
		return
	var st: AudioStream = _load_vo_stream("radio_open" if is_open else "radio_close")
	if st != null:
		_squelch_player.stream = st
		_squelch_player.play()


func _on_vo_finished() -> void:
	_play_radio_squelch(false)
	if not _vo_queue.is_empty():
		_vo_gap_timer = 0.28


func play_comms_sequence(beats: Array, allow_during_end: bool = false) -> void:
	if beats.is_empty():
		return
	_stop_voice_playback()
	_vo_allow_end_overlay = allow_during_end
	for b in beats:
		if b is Dictionary:
			_vo_queue.append(b)
	_play_next_queued_beat()


func _play_next_queued_beat() -> void:
	if _vo_queue.is_empty():
		_vo_allow_end_overlay = false
		return
	var beat: Dictionary = _vo_queue.pop_front()
	var vid: String = str(beat.get("id", ""))
	var spk: String = str(beat.get("speaker", "earl"))
	var txt: String = str(beat.get("text", ""))
	if _vo_allow_end_overlay:
		_play_vo_clip(vid, true)
	elif txt != "":
		show_custom_comms(spk, txt, 5.4, true, vid)
	else:
		_play_vo_clip(vid, true)


func _load_vo_stream(vo_id: String) -> AudioStream:
	if vo_id.is_empty():
		return null
	if _vo_cache.has(vo_id):
		return _vo_cache[vo_id]
	var res_path: String = "res://assets/audio/vo/%s.ogg" % vo_id
	var st: AudioStream = null
	if ResourceLoader.exists(res_path):
		var loaded = ResourceLoader.load(res_path)
		if loaded is AudioStream:
			st = loaded
	if st == null and FileAccess.file_exists(res_path):
		st = AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(res_path))
	_vo_cache[vo_id] = st
	return st


func _play_vo_clip(vo_id: String, force_priority: bool) -> float:
	if vo_id.is_empty() or _vo_player == null:
		return 0.0
	if DisplayServer.get_name() == "headless":
		return 0.0
	if GameState.voice_muted or GameState.voice_volume <= 0.001:
		return 0.0
	if _vo_player.playing and not force_priority:
		return 0.0
	var st: AudioStream = _load_vo_stream(vo_id)
	if st == null:
		return 0.0
	_apply_voice_volume()
	_vo_player.stop()
	_play_radio_squelch(true)
	_vo_player.stream = st
	_vo_player.play()
	var dur: float = maxf(1.2, st.get_length())
	if SfxManager != null and SfxManager.has_method("duck_music"):
		SfxManager.duck_music(-5.5, dur, 0.45)
	return dur


func show_chrono_comms(category: String, force_priority: bool = false) -> void:
	if comms_toast_panel == null or comms_speaker_label == null or comms_text_label == null:
		return
	if start_menu_overlay != null and start_menu_overlay.visible:
		return
	if end_overlay != null and end_overlay.visible:
		return
	if not force_priority and (_comms_cooldown > 0.0 or (_vo_player != null and _vo_player.playing)):
		return
	var line: Dictionary = ComedyLines.pick_banter(category)
	if line.is_empty():
		return
	show_custom_comms(str(line.get("speaker", "earl")), str(line.get("text", "")), 5.4, force_priority, str(line.get("id", "")))


func show_custom_comms(speaker_key: String, text: String, duration: float = 5.8, force_priority: bool = true, vo_id: String = "") -> void:
	if comms_toast_panel == null or comms_speaker_label == null or comms_text_label == null or text == "":
		return
	if start_menu_overlay != null and start_menu_overlay.visible:
		return
	if end_overlay != null and end_overlay.visible:
		return
	if not force_priority and (_comms_cooldown > 0.0 or (_vo_player != null and _vo_player.playing)):
		return
	var spk: Dictionary = ComedyLines.SPEAKERS.get(speaker_key, ComedyLines.SPEAKERS["earl"])
	var scol: Color = spk["color"]
	var is_port: bool = (_current_layout_mode == "portrait")
	comms_toast_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.08, 0.14, 0.92), scol, 8, 12.0 if is_port else 10.0, 8.0 if is_port else 6.0))
	if comms_portrait_rect != null:
		var p_tex: Texture2D = SpriteLibrary.get_character_texture(speaker_key)
		if p_tex == null:
			p_tex = SpriteLibrary.get_character_texture("earl")
		if p_tex == null:
			p_tex = SpriteLibrary.get_character_texture("earl")
		comms_portrait_rect.texture = p_tex
		comms_portrait_rect.visible = (p_tex != null)
		var p_sz: float = 46.0 if is_port else 32.0
		comms_portrait_rect.custom_minimum_size = Vector2(p_sz, p_sz)
	comms_speaker_label.text = "[%s]" % str(spk["tag"])
	comms_speaker_label.add_theme_color_override("font_color", scol)
	comms_speaker_label.add_theme_font_size_override("font_size", 18 if is_port else 12)
	comms_text_label.text = text
	comms_text_label.add_theme_font_size_override("font_size", 18 if is_port else 12)
	comms_toast_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	comms_toast_panel.visible = true
	_reposition_comms_toast()
	var vo_dur: float = _play_vo_clip(vo_id, force_priority)
	_comms_timer = maxf(duration, vo_dur + 0.65)
	_comms_cooldown = maxf(4.5, vo_dur + 1.4)


func _reposition_comms_toast() -> void:
	if comms_toast_panel == null or get_viewport() == null:
		return
	var vp_size: Vector2 = _last_layout_vp_size if (_last_layout_vp_size.x > 0.0 and _last_layout_vp_size.y > 0.0) else _get_effective_viewport_size()
	var is_port: bool = (_current_layout_mode == "portrait")
	var tw: float = 540.0
	var x_pos: float = 12.0
	var top_safe_y: float = (top_bar.position.y + top_bar.size.y + 6.0) if top_bar != null else 48.0
	if is_port:
		tw = maxf(280.0, vp_size.x - 32.0)
		x_pos = 16.0
		top_safe_y = (top_bar.position.y + top_bar.size.y + 8.0) if top_bar != null else 156.0
	elif _current_layout_mode == "landscape_wide":
		var safe_x: float = clampf((vp_size.x - 1280.0) * 0.06, 0.0, 24.0)
		x_pos = safe_x + 12.0
		var max_right: float = (btd6_drawer.position.x - 12.0) if btd6_drawer != null else (right_panel.position.x - 16.0)
		tw = clampf(max_right - x_pos, 320.0, 620.0)
	else:
		var max_right_d: float = (btd6_drawer.position.x - 12.0) if btd6_drawer != null else (right_panel.position.x - 16.0)
		tw = clampf(max_right_d - x_pos, 320.0, 560.0)
	# Give the autowrapped text label a concrete width BEFORE sizing so Godot never wraps
	# at 1px width into a giant 550px-tall blank box that pushes text off the screen!
	var portrait_w: float = (54.0 if is_port else 40.0) if (comms_portrait_rect != null and comms_portrait_rect.visible) else 0.0
	var speaker_w: float = maxf(54.0, float(comms_speaker_label.text.length()) * (11.5 if is_port else 8.0) + 12.0)
	var text_w: float = maxf(160.0, tw - speaker_w - portrait_w - 36.0)
	comms_text_label.custom_minimum_size = Vector2(text_w, 0.0)
	var chars_per_line: float = maxf(16.0, text_w / (10.2 if is_port else 6.8))
	var est_lines: int = clampi(int(ceil(float(maxi(1, comms_text_label.text.length())) / chars_per_line)), 1, 3)
	var line_h: float = 24.0 if is_port else 17.0
	var toast_h: float = clampf(float(est_lines) * line_h + (22.0 if is_port else 18.0), 48.0 if is_port else 36.0, 102.0 if is_port else 72.0)
	comms_toast_panel.custom_minimum_size = Vector2(tw, toast_h)
	comms_toast_panel.size = Vector2(tw, toast_h)
	# Dock cleanly at top-left right beneath TopBar so radio banter NEVER overlaps Next Wave Briefing, BottomBar, or Citadel Lives!
	comms_toast_panel.position = Vector2(x_pos, top_safe_y)
	_position_tower_abilities_bar()


func _position_tower_abilities_bar() -> void:
	if tower_abilities_bar == null or bottom_bar == null:
		return
	var is_port: bool = (_current_layout_mode == "portrait")
	var vp_size: Vector2 = _last_layout_vp_size if (_last_layout_vp_size.x > 0.0 and _last_layout_vp_size.y > 0.0) else _get_effective_viewport_size()
	if is_port:
		tower_abilities_bar.position = Vector2(16.0, bottom_bar.position.y - 62.0)
		tower_abilities_bar.size = Vector2(maxf(200.0, vp_size.x - 32.0), 56.0)
	else:
		var ab_x: float = bottom_bar.position.x + 286.0
		var max_r: float = (btd6_drawer.position.x - 8.0) if (btd6_drawer != null and btd6_drawer.visible) else (bottom_bar.position.x + bottom_bar.size.x - 205.0)
		var ab_w: float = maxf(160.0, max_r - ab_x)
		tower_abilities_bar.position = Vector2(ab_x, bottom_bar.position.y + 4.0)
		tower_abilities_bar.size = Vector2(ab_w, 46.0)


func _on_lives_lost_comms(_enemy_type: String, _amount: int, _world_pos: Vector2) -> void:
	_wave_had_leak = true
	if not GameState.mission.is_over:
		var cat: String = "low_lives" if GameState.mission.lives <= 8 else "leak"
		show_chrono_comms(cat, false)


func _on_tower_placed_comms(tower_type: String) -> void:
	if GameState.mission.is_over or tower_type.contains("+"):
		return
	var cat: String = "build_" + tower_type
	if not ComedyLines.BANTER.has(cat):
		return
	var beats: Dictionary = GameState.mission.seen_radio_beats
	var first_key: String = "first_" + cat
	if not beats.get(first_key, false):
		beats[first_key] = true
		show_chrono_comms(cat, false)
	elif randf() < 0.25:
		show_chrono_comms(cat, false)


func _build_citadel_overlay_ui() -> void:
	if citadel_overlay != null:
		return
	citadel_overlay = PanelContainer.new()
	citadel_overlay.name = "CitadelCommandOverlay"
	citadel_overlay.visible = false
	citadel_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	citadel_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.04, 0.07, 0.13, 0.97), Color(1.0, 0.86, 0.34), 12, 16.0, 12.0))
	add_child(citadel_overlay)

	var main_vb := VBoxContainer.new()
	main_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vb.add_theme_constant_override("separation", 8)
	citadel_overlay.add_child(main_vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	main_vb.add_child(hdr)

	var title_l := Label.new()
	title_l.text = "* CHRONO-CITADEL ASCENSION & TIME ABILITY LAB"
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_l.add_theme_font_size_override("font_size", 17)
	title_l.add_theme_color_override("font_color", Color(1.0, 0.90, 0.40))
	hdr.add_child(title_l)

	citadel_close_button = Button.new()
	citadel_close_button.name = "CitadelCloseButton"
	citadel_close_button.text = "Close X"
	citadel_close_button.custom_minimum_size = Vector2(96.0, 34.0)
	citadel_close_button.pressed.connect(func() -> void:
		citadel_overlay.visible = false
		_refresh_all()
	)
	UIIcons.apply_right_button_theme(citadel_close_button, Color(0.92, 0.45, 0.45))
	hdr.add_child(citadel_close_button)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_vb.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)

	# --- SECTION A: PAID TIME ABILITY UPGRADES (T1 -> T5) ---
	var ab_hdr := Label.new()
	ab_hdr.text = "TIME ABILITY UPGRADES (ZERO SURGE, ZERO MUTATIONS — PAY CASH TO CAST & UPGRADE T1->T5)"
	ab_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ab_hdr.add_theme_font_size_override("font_size", 12)
	ab_hdr.add_theme_color_override("font_color", Color(0.45, 0.96, 1.0))
	body.add_child(ab_hdr)

	var ab_row := HBoxContainer.new()
	ab_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ab_row.add_theme_constant_override("separation", 8)
	body.add_child(ab_row)

	for ak in ["pause", "haste", "rewind"]:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_col := Color(0.36, 0.90, 1.0) if ak == "pause" else (Color(0.38, 1.0, 0.72) if ak == "haste" else Color(0.86, 0.50, 1.0))
		card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.07, 0.11, 0.19, 0.95), card_col, 8, 9.0, 7.0))
		ab_row.add_child(card)

		var cvb := VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.add_theme_constant_override("separation", 4)
		card.add_child(cvb)

		var t_lbl := Label.new()
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.add_theme_font_size_override("font_size", 13)
		t_lbl.add_theme_color_override("font_color", card_col)
		cvb.add_child(t_lbl)

		var d_lbl := Label.new()
		d_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.add_theme_font_size_override("font_size", 11)
		d_lbl.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
		cvb.add_child(d_lbl)

		var u_btn := Button.new()
		u_btn.name = "UpgradeAbility_%s" % ak
		u_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		u_btn.custom_minimum_size = Vector2(0.0, 38.0)
		var captured_k: String = ak
		u_btn.pressed.connect(func() -> void:
			if time_powers_ref != null and time_powers_ref.upgrade_ability(captured_k):
				_refresh_citadel_overlay()
				_refresh_all()
		)
		UIIcons.apply_right_button_theme(u_btn, card_col)
		cvb.add_child(u_btn)

		citadel_ability_cards[ak] = {"title": t_lbl, "desc": d_lbl, "btn": u_btn}

	var sep := HSeparator.new()
	body.add_child(sep)

	# --- SECTION B: 3-STAGE CHRONO-CITADEL ASCENSION ("SUN GOD") + OPT-IN SACRIFICE PICKER ---
	var cit_hdr := Label.new()
	cit_hdr.text = "CHRONO-CITADEL ASCENSION (AWAKEN YOUR BASE INTO AN ENDGAME SUPER-WEAPON!)"
	cit_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cit_hdr.add_theme_font_size_override("font_size", 13)
	cit_hdr.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	body.add_child(cit_hdr)

	citadel_status_label = Label.new()
	citadel_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	citadel_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	citadel_status_label.add_theme_font_size_override("font_size", 12)
	citadel_status_label.add_theme_color_override("font_color", Color(0.85, 0.96, 1.0))
	body.add_child(citadel_status_label)

	citadel_next_label = Label.new()
	citadel_next_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	citadel_next_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	citadel_next_label.add_theme_font_size_override("font_size", 12)
	citadel_next_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56))
	body.add_child(citadel_next_label)

	citadel_sac_box = VBoxContainer.new()
	citadel_sac_box.name = "CitadelSacrificeBox"
	citadel_sac_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	citadel_sac_box.add_theme_constant_override("separation", 4)
	body.add_child(citadel_sac_box)

	citadel_sac_preview_label = Label.new()
	citadel_sac_preview_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	citadel_sac_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	citadel_sac_preview_label.add_theme_font_size_override("font_size", 12)
	citadel_sac_preview_label.add_theme_color_override("font_color", Color(0.65, 1.0, 0.82))
	body.add_child(citadel_sac_preview_label)

	citadel_ascend_button = Button.new()
	citadel_ascend_button.name = "CitadelAscendButton"
	citadel_ascend_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	citadel_ascend_button.custom_minimum_size = Vector2(0.0, 48.0)
	citadel_ascend_button.add_theme_font_size_override("font_size", 15)
	citadel_ascend_button.pressed.connect(_on_citadel_ascend_pressed)
	UIIcons.apply_right_button_theme(citadel_ascend_button, Color(1.0, 0.84, 0.28), true)
	body.add_child(citadel_ascend_button)

	# Tower-style inline Citadel Inspector inside the RightPanel (click Citadel building on map to upgrade!)
	if tower_panel_box != null and tower_panel_box.get_parent() != null and citadel_panel_box == null:
		citadel_panel_box = VBoxContainer.new()
		citadel_panel_box.name = "CitadelPanelBox"
		citadel_panel_box.visible = false
		citadel_panel_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_box.add_theme_constant_override("separation", 3)
		var content_parent: Node = tower_panel_box.get_parent()
		content_parent.add_child(citadel_panel_box)
		content_parent.move_child(citadel_panel_box, 0)

		citadel_panel_header = Label.new()
		citadel_panel_header.text = "Chrono-Citadel (Base)"
		citadel_panel_header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_header.add_theme_font_size_override("font_size", 12)
		citadel_panel_header.add_theme_color_override("font_color", Color(1.0, 0.90, 0.48))
		citadel_panel_box.add_child(citadel_panel_header)

		citadel_panel_status = Label.new()
		citadel_panel_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_status.add_theme_font_size_override("font_size", 10)
		citadel_panel_status.add_theme_color_override("font_color", Color(0.76, 0.90, 0.98))
		citadel_panel_box.add_child(citadel_panel_status)

		# 1) Primary Base Upgrade button (Stage 0 -> Add Defense Turret, then Dreadnought, then Singularity)
		citadel_panel_ascend_btn = Button.new()
		citadel_panel_ascend_btn.name = "CitadelInlineAscendButton"
		citadel_panel_ascend_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_ascend_btn.custom_minimum_size = Vector2(0.0, 30.0)
		citadel_panel_ascend_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		citadel_panel_ascend_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_ascend_btn.add_theme_font_size_override("font_size", 10)
		citadel_panel_ascend_btn.pressed.connect(_on_citadel_inline_ascend_pressed)
		_init_styled_button(citadel_panel_ascend_btn, UIIcons.create_icon("blaster"), Color(1.0, 0.84, 0.28))
		citadel_panel_box.add_child(citadel_panel_ascend_btn)

		# 2) Paid Citadel Weapon & Economy Modules (Option C: tower-style upgrades, zero tower sacrificing!)
		var mod_hdr := Label.new()
		mod_hdr.name = "CitadelModulesHeader"
		mod_hdr.text = "CITADEL WEAPONS"
		mod_hdr.add_theme_font_size_override("font_size", 9)
		mod_hdr.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
		citadel_panel_box.add_child(mod_hdr)

		citadel_panel_modules_grid = GridContainer.new()
		citadel_panel_modules_grid.name = "CitadelModulesGrid"
		citadel_panel_modules_grid.columns = 2
		citadel_panel_modules_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_modules_grid.add_theme_constant_override("h_separation", 4)
		citadel_panel_modules_grid.add_theme_constant_override("v_separation", 3)
		citadel_panel_box.add_child(citadel_panel_modules_grid)

		for mk in Balance.CITADEL_MODULES_ORDER:
			var mcfg: Dictionary = Balance.CITADEL_MODULES[mk]
			var mbtn := Button.new()
			mbtn.name = "CitadelModule_" + mk
			mbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mbtn.custom_minimum_size = Vector2(0.0, 26.0)
			mbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			mbtn.clip_text = false
			mbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mbtn.add_theme_font_size_override("font_size", 10)
			var mk_copy: String = mk
			mbtn.pressed.connect(func() -> void:
				if base_attack_ref != null and base_attack_ref.buy_module(mk_copy):
					_refresh_all()
			)
			_init_styled_button(mbtn, UIIcons.create_icon(str(mcfg.get("icon", "hive_breaker"))), mcfg.get("accent", Color(0.45, 0.86, 1.0)))
			citadel_panel_modules_grid.add_child(mbtn)
			citadel_panel_module_btns[mk] = mbtn

		citadel_panel_close_btn = Button.new()
		citadel_panel_close_btn.name = "CitadelInlineBackButton"
		citadel_panel_close_btn.text = "Back to Towers"
		citadel_panel_close_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_close_btn.custom_minimum_size = Vector2(0.0, 26.0)
		citadel_panel_close_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_close_btn.clip_text = false
		citadel_panel_close_btn.add_theme_font_size_override("font_size", 10)
		citadel_panel_close_btn.pressed.connect(func() -> void:
			if map_ref != null:
				map_ref.clear_selection()
			else:
				_on_selection_cleared()
		)
		UIIcons.apply_right_button_theme(citadel_panel_close_btn, Color(0.45, 0.62, 0.82))
		citadel_panel_modules_grid.add_child(citadel_panel_close_btn)

		# 3) Time Ability Tier Upgrades (compact 3-column row inside the same Citadel panel!)
		var time_hdr := Label.new()
		time_hdr.name = "CitadelTimePowersHeader"
		time_hdr.text = "TIME POWER UPGRADES"
		time_hdr.add_theme_font_size_override("font_size", 9)
		time_hdr.add_theme_color_override("font_color", Color(0.55, 0.86, 1.0))
		citadel_panel_box.add_child(time_hdr)

		citadel_panel_abilities_grid = GridContainer.new()
		citadel_panel_abilities_grid.name = "CitadelAbilitiesGrid"
		citadel_panel_abilities_grid.columns = 1
		citadel_panel_abilities_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_abilities_grid.add_theme_constant_override("h_separation", 4)
		citadel_panel_abilities_grid.add_theme_constant_override("v_separation", 4)
		citadel_panel_box.add_child(citadel_panel_abilities_grid)

		for ak in ["pause", "haste", "rewind"]:
			var ab_btn := Button.new()
			ab_btn.name = "CitadelInlineAbility_" + ak
			ab_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ab_btn.custom_minimum_size = Vector2(0.0, 28.0)
			ab_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			ab_btn.clip_text = false
			ab_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ab_btn.add_theme_font_size_override("font_size", 10)
			var ak_copy: String = ak
			ab_btn.pressed.connect(func() -> void:
				if time_powers_ref != null and time_powers_ref.upgrade_ability(ak_copy):
					_refresh_all()
			)
			var acc: Color = Color(0.45, 0.86, 1.0) if ak == "pause" else (Color(0.38, 0.96, 0.72) if ak == "haste" else Color(0.84, 0.56, 1.0))
			var ic_kind: String = "time_freeze" if ak == "pause" else ("time_overclock" if ak == "haste" else "time_rewind")
			_init_styled_button(ab_btn, UIIcons.create_icon(ic_kind), acc)
			citadel_panel_abilities_grid.add_child(ab_btn)
			citadel_panel_ability_btns[ak] = ab_btn


func _on_citadel_selected() -> void:
	_citadel_selected = true
	_selected_tower = null
	_selected_pad_idx = -1
	_hovered_button = null
	_tapped_info_button = null
	_sell_confirm_armed = false
	if _right_scroll != null:
		_right_scroll.scroll_vertical = 0
	_refresh_selection_panel()
	_refresh_hover_info()


func _on_citadel_inline_ascend_pressed() -> void:
	if base_attack_ref == null:
		return
	if base_attack_ref.ascend_citadel([], false):
		_refresh_all()


func _refresh_citadel_inline_panel(money: int) -> void:
	if citadel_panel_box == null:
		return
	var m := GameState.mission
	var stage: int = m.citadel_stage
	var stage_name: String = "Base" if stage == 0 else str(Balance.CITADEL_STAGES[stage]["name"])
	citadel_panel_header.text = "Chrono-Citadel  •  %s" % stage_name
	if stage == 0:
		citadel_panel_status.text = "Add a Defense Turret first to unlock Citadel weapons."
	elif stage == 1:
		citadel_panel_status.text = "Twin Defense Turret active (250px). Add weapons or upgrade."
	elif stage == 2:
		citadel_panel_status.text = "Dreadnought active: map-wide lance + faster towers."
	else:
		citadel_panel_status.text = "Chrono-Singularity active: full power and 10s pulse."

	var nxt_stage: int = base_attack_ref.get_next_citadel_stage() if base_attack_ref != null else -1
	if nxt_stage < 0:
		citadel_panel_ascend_btn.text = "Citadel Core MAX (Stage 3)"
		citadel_panel_ascend_btn.disabled = true
		citadel_panel_ascend_btn.modulate = Color(1.0, 0.90, 0.42)
		_set_button_description(citadel_panel_ascend_btn, "Chrono-Singularity is at maximum tier.")
	else:
		var scfg: Dictionary = Balance.CITADEL_STAGES[nxt_stage]
		var scost: int = int(scfg["cost"])
		var can_asc: bool = base_attack_ref != null and base_attack_ref.can_ascend_citadel()
		if nxt_stage == 1:
			citadel_panel_ascend_btn.text = "Add Defense Turret ($%d)" % scost
		else:
			citadel_panel_ascend_btn.text = "Upgrade: %s ($%d)" % [str(scfg["name"]), scost]
		citadel_panel_ascend_btn.disabled = not can_asc
		citadel_panel_ascend_btn.modulate = Color(1.0, 0.92, 0.44) if can_asc else Color(0.96, 0.72, 0.68)
		_set_button_description(citadel_panel_ascend_btn, "%s ($%d): %s" % [str(scfg["name"]), scost, str(scfg["desc"])])

	var is_compact: bool = (_current_layout_mode == "desktop")
	for mk in Balance.CITADEL_MODULES_ORDER:
		var mbtn: Button = citadel_panel_module_btns.get(mk, null)
		if mbtn == null:
			continue
		var mcfg: Dictionary = Balance.CITADEL_MODULES[mk]
		var mlvl: int = base_attack_ref.get_module_level(mk) if base_attack_ref != null else 0
		var mcost: int = base_attack_ref.get_module_next_cost(mk) if base_attack_ref != null else -1
		var mlabel: String = str(mcfg["short_name"]) if is_compact else str(mcfg["name"])
		if mcost < 0:
			mbtn.text = "%s MAX" % mlabel
			mbtn.disabled = true
			mbtn.modulate = Color(0.62, 0.96, 0.78)
			_set_button_description(mbtn, "%s MAX (Lv 2/2): %s" % [str(mcfg["name"]), str(mcfg["desc"])])
		elif stage < 1:
			mbtn.text = "%s (Turret)" % mlabel
			mbtn.disabled = true
			mbtn.modulate = Color(0.66, 0.72, 0.80)
			_set_button_description(mbtn, "%s ($%d): Add the Defense Turret first. %s" % [str(mcfg["name"]), mcost, str(mcfg["desc"])])
		else:
			var can_m: bool = base_attack_ref != null and base_attack_ref.can_buy_module(mk)
			mbtn.text = "%s L%d %s" % [mlabel, mlvl + 1, _fmt_cash_short(mcost)]
			mbtn.disabled = not can_m
			mbtn.modulate = Color(0.84, 1.0, 0.88) if can_m else Color(0.96, 0.72, 0.70)
			_set_button_description(mbtn, "%s Lv %d ($%d): %s" % [str(mcfg["name"]), mlvl + 1, mcost, str(mcfg["desc"])])

	for ak in ["pause", "haste", "rewind"]:
		var btn: Button = citadel_panel_ability_btns.get(ak, null)
		if btn == null:
			continue
		var ab: Dictionary = Balance.TIME_ABILITIES[ak]
		var cur_t: int = GameState.get_ability_level(ak)
		var albl: String = str(ab["name"])
		if cur_t >= Balance.TIME_ABILITY_MAX_TIER:
			var cur_cfg: Dictionary = Balance.get_time_ability_tier_cfg(ak, cur_t)
			btn.text = "%s [MAX T5]" % albl
			btn.disabled = true
			btn.modulate = Color(0.60, 0.96, 0.78)
			_set_button_description(btn, "%s MAX: %s" % [str(cur_cfg["title"]), str(cur_cfg["desc"])])
		else:
			var nxt_cfg: Dictionary = Balance.get_time_ability_tier_cfg(ak, cur_t + 1)
			var ucost: int = int(nxt_cfg["upgrade_cost"])
			var can_u: bool = time_powers_ref != null and time_powers_ref.can_upgrade_ability(ak)
			btn.text = "%s T%d->T%d ($%d)" % [albl, cur_t, cur_t + 1, ucost]
			btn.disabled = not can_u
			btn.modulate = Color(0.76, 1.0, 0.88) if can_u else Color(0.95, 0.72, 0.72)
			_set_button_description(btn, "%s T%d ($%d): %s" % [str(nxt_cfg["title"]), cur_t + 1, ucost, str(nxt_cfg["desc"])])


func open_citadel_overlay() -> void:
	if citadel_overlay == null:
		return
	_selected_sacrifice_ids.clear()
	_sacrifice_refinery_checked = false
	citadel_overlay.visible = true
	_refresh_citadel_overlay()
	_reapply_overlay_bounds()
	call_deferred("_reapply_overlay_bounds")


func _get_chosen_sacrifice_towers() -> Array:
	var out: Array = []
	if map_ref == null:
		return out
	for t in map_ref.get_all_towers():
		if t != null and is_instance_valid(t) and bool(_selected_sacrifice_ids.get(t.tower_id, false)):
			out.append(t)
	return out


func _refresh_citadel_overlay() -> void:
	if citadel_overlay == null or not citadel_overlay.visible:
		return
	var money: int = GameState.mission.economy["money"]
	# 1) Refresh Time Ability T1->T5 upgrade cards
	for ak in ["pause", "haste", "rewind"]:
		var card: Dictionary = citadel_ability_cards[ak]
		var ab: Dictionary = Balance.TIME_ABILITIES[ak]
		var cur_t: int = GameState.get_ability_level(ak)
		var cur_cfg: Dictionary = Balance.get_time_ability_tier_cfg(ak, cur_t)
		(card["title"] as Label).text = "%s [T%d/5] (Cast $%d)" % [str(ab["name"]), cur_t, int(ab["cast_cost"])]
		var btn: Button = card["btn"]
		if cur_t >= Balance.TIME_ABILITY_MAX_TIER:
			(card["desc"] as Label).text = "MAX %s: %s" % [str(cur_cfg["title"]), str(cur_cfg["desc"])]
			btn.text = "* MAX TIER 5"
			btn.disabled = true
			btn.modulate = Color(0.55, 1.0, 0.80)
		else:
			var nxt_cfg: Dictionary = Balance.get_time_ability_tier_cfg(ak, cur_t + 1)
			var ucost: int = int(nxt_cfg["upgrade_cost"])
			(card["desc"] as Label).text = "Now: %s\nNext T%d (%s): %s" % [
				str(cur_cfg["desc"]), cur_t + 1, str(nxt_cfg["title"]), str(nxt_cfg["desc"])
			]
			var can_u: bool = time_powers_ref != null and time_powers_ref.can_upgrade_ability(ak)
			btn.text = "UPGRADE T%d ($%d)" % [cur_t + 1, ucost]
			btn.disabled = not can_u
			btn.modulate = Color(0.65, 1.0, 0.85) if can_u else Color(1.0, 0.65, 0.65)

	# 2) Refresh Chrono-Citadel Ascension status & opt-in sacrifice picker
	var m := GameState.mission
	var stage: int = m.citadel_stage
	var grafted: PackedStringArray = []
	for sk in ["kinetic", "explosive", "energy", "chrono", "economy"]:
		var sl: int = int(m.citadel_sacrifices.get(sk, 0))
		if sl > 0:
			grafted.append("%s%s" % [str(Balance.CITADEL_SACRIFICES[sk]["name"]), " *HYPER" if sl >= 2 else ""])
	var graft_txt: String = ", ".join(grafted) if not grafted.is_empty() else "None yet (Stage 2+ unlocks Sacrifices)"
	var stage_name: String = "Unawakened Base (Stage 0)" if stage == 0 else ("Stage %d: %s" % [stage, str(Balance.CITADEL_STAGES[stage]["name"])])
	citadel_status_label.text = "Current: %s  |  Citadel Dmg: %d  |  Kills: %d  |  Global Spd Aura: +%d%%\nGrafted Super-Weapons: %s" % [
		stage_name, int(round(m.citadel_total_damage)), m.citadel_total_kills,
		int(round(GameState.get_citadel_global_speed_bonus() * 100.0)), graft_txt
	]

	for ch in citadel_sac_box.get_children():
		ch.queue_free()

	var nxt_stage: int = base_attack_ref.get_next_citadel_stage() if base_attack_ref != null else -1
	if nxt_stage < 0:
		citadel_next_label.text = "* MAXIMUM ASCENSION REACHED — TRUE CHRONO-SINGULARITY ONLINE!"
		citadel_sac_preview_label.text = ""
		citadel_ascend_button.text = "* TRUE CHRONO-SINGULARITY MAX"
		citadel_ascend_button.disabled = true
		citadel_ascend_button.modulate = Color(1.0, 0.90, 0.42)
		return

	var scfg: Dictionary = Balance.CITADEL_STAGES[nxt_stage]
	var scost: int = int(scfg["cost"])
	citadel_next_label.text = "NEXT -> Stage %d: %s ($%d) — %s" % [nxt_stage, str(scfg["name"]), scost, str(scfg["desc"])]

	if bool(scfg.get("supports_sacrifice", false)) and map_ref != null and base_attack_ref != null:
		var sac_hdr := Label.new()
		sac_hdr.text = "OPTIONAL SUN-GOD SACRIFICES (Toggle placed towers to absorb; $%d+ in a category grafts its permanent super-weapon!):" % Balance.CITADEL_SACRIFICE_THRESHOLD
		sac_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sac_hdr.add_theme_font_size_override("font_size", 11)
		sac_hdr.add_theme_color_override("font_color", Color(1.0, 0.84, 0.40))
		citadel_sac_box.add_child(sac_hdr)

		var t_flow := HFlowContainer.new()
		t_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_flow.add_theme_constant_override("h_separation", 6)
		t_flow.add_theme_constant_override("v_separation", 4)
		citadel_sac_box.add_child(t_flow)

		var built_towers: Array[TowerUnit] = map_ref.get_all_towers()
		if built_towers.is_empty():
			var empty_l := Label.new()
			empty_l.text = "(No placed towers to sacrifice yet — you can still ascend without sacrifices!)"
			empty_l.add_theme_font_size_override("font_size", 11)
			t_flow.add_child(empty_l)
		else:
			for t in built_towers:
				if not t.is_built:
					continue
				var cb := CheckBox.new()
				var cats: Array[String] = Balance.get_tower_sacrifice_categories(t.tower_type)
				cb.text = "%s ($%d • %s)" % [str(Balance.TOWERS[t.tower_type]["name"]), t.total_spent, "+".join(cats).to_upper()]
				cb.button_pressed = bool(_selected_sacrifice_ids.get(t.tower_id, false))
				cb.add_theme_font_size_override("font_size", 11)
				UIIcons.style_checkbox(cb, Color(1.0, 0.84, 0.36))
				var tid: int = t.tower_id
				cb.toggled.connect(func(on: bool) -> void:
					_selected_sacrifice_ids[tid] = on
					_update_sacrifice_preview_text()
				)
				t_flow.add_child(cb)

		if int(m.economy.get("refineries_owned", 0)) >= 1:
			var rcb := CheckBox.new()
			rcb.text = "Sacrifice 1 Refinery for Chrono-Mint Core (+$350/w, +$700/w at S3)"
			rcb.button_pressed = _sacrifice_refinery_checked
			rcb.add_theme_font_size_override("font_size", 11)
			UIIcons.style_checkbox(rcb, Color(0.45, 0.96, 0.72))
			rcb.toggled.connect(func(on: bool) -> void:
				_sacrifice_refinery_checked = on
				_update_sacrifice_preview_text()
			)
			citadel_sac_box.add_child(rcb)

		_update_sacrifice_preview_text()
	else:
		citadel_sac_preview_label.text = "Stage 1 deploys directly — no sacrifices required! (Stage 2 & 3 unlock optional Sun-God Sacrifices.)"

	var can_asc: bool = base_attack_ref != null and base_attack_ref.can_ascend_citadel()
	citadel_ascend_button.text = "* ASCEND TO STAGE %d: %s ($%d)" % [nxt_stage, str(scfg["name"]).to_upper(), scost]
	citadel_ascend_button.disabled = not can_asc
	citadel_ascend_button.modulate = Color(1.0, 0.94, 0.48) if can_asc else Color(1.0, 0.65, 0.65)
	if not can_asc and not GameState.is_sandbox_mode:
		citadel_ascend_button.text += "  [Need $%d more]" % maxi(0, scost - money)


func _update_sacrifice_preview_text() -> void:
	if base_attack_ref == null or citadel_sac_preview_label == null:
		return
	var chosen: Array = _get_chosen_sacrifice_towers()
	var prev: Dictionary = base_attack_ref.preview_sacrifice_unlocks(chosen, _sacrifice_refinery_checked)
	var spent: Dictionary = prev["spent_by_cat"]
	var unl: Dictionary = prev["unlocked"]
	var lines: PackedStringArray = ["LIVE SACRIFICE WEAPON PREVIEW (%d tower(s) selected):" % chosen.size()]
	for c in ["kinetic", "explosive", "energy", "chrono"]:
		var cfg_c: Dictionary = Balance.CITADEL_SACRIFICES[c]
		var ok: bool = bool(unl.get(c, false))
		lines.append("  %s %s ($%d/$%d) -> %s" % [
			"[OK] UNLOCKED:" if ok else "•",
			c.to_upper(), int(spent.get(c, 0)), Balance.CITADEL_SACRIFICE_THRESHOLD,
			str(cfg_c["name"]) if ok else str(cfg_c["source_hint"]),
		])
	var eco_ok: bool = bool(unl.get("economy", false))
	lines.append("  %s ECONOMY -> %s" % [
		"[OK] UNLOCKED:" if eco_ok else "•",
		str(Balance.CITADEL_SACRIFICES["economy"]["name"]) if eco_ok else str(Balance.CITADEL_SACRIFICES["economy"]["source_hint"]),
	])
	citadel_sac_preview_label.text = "\n".join(lines)


func _on_citadel_ascend_pressed() -> void:
	if base_attack_ref == null:
		return
	var chosen: Array = _get_chosen_sacrifice_towers()
	if base_attack_ref.ascend_citadel(chosen, _sacrifice_refinery_checked):
		_selected_sacrifice_ids.clear()
		_sacrifice_refinery_checked = false
		_refresh_citadel_overlay()
		_refresh_all()


func _is_any_blocking_overlay_visible() -> bool:
	for ov in [start_menu_overlay, pause_overlay, between_levels_overlay, end_overlay, recipes_overlay, analytics_overlay, citadel_overlay, guide_panel, btd6_codex]:
		if ov != null and ov.visible:
			return true
	return false


func _is_point_in_battlefield_open(screen_pos: Vector2) -> bool:
	if map_ref == null or _is_any_blocking_overlay_visible():
		return false
	if not map_ref.get_viewport_rect_screen().has_point(screen_pos):
		return false
	# Transparent floating TopBar/BottomBar let empty center clicks pass straight through;
	# only block points directly over opaque panels, pills, or floating action buttons.
	for hud_ctrl in [
		right_panel, btd6_drawer, zoom_bar, wave_intel_card, sandbox_panel, debug_panel, enemy_inspector_panel,
		top_left_pill, top_right_pill, top_controls_pill, placement_confirm_bar,
		rewind_button, pause_button, haste_button, start_wave_button,
	]:
		if hud_ctrl != null and hud_ctrl.visible and hud_ctrl.get_global_rect().has_point(screen_pos):
			return false
	return true


func _build_guide_ui() -> void:
	# Full-screen interposing overlay: dims the entire battlefield and brings Chrono-Commander Vex
	# in at ~1/4 of the viewport beside/above a bold tactical speech callout box.
	guide_panel = Control.new()
	guide_panel.name = "GuidePanel"
	guide_panel.visible = false
	guide_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	guide_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	guide_panel.position = Vector2.ZERO
	guide_panel.size = Vector2(Balance.VIEWPORT_WIDTH, Balance.VIEWPORT_HEIGHT)
	add_child(guide_panel)

	guide_backdrop = ColorRect.new()
	guide_backdrop.name = "GuideBackdrop"
	guide_backdrop.color = Color(0.02, 0.05, 0.11, 0.74)
	guide_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	guide_backdrop.position = Vector2.ZERO
	guide_backdrop.size = Vector2(Balance.VIEWPORT_WIDTH, Balance.VIEWPORT_HEIGHT)
	guide_panel.add_child(guide_backdrop)

	guide_portrait = GuidePortraitScript.new()
	guide_portrait.name = "GuidePortrait"
	guide_portrait.process_mode = Node.PROCESS_MODE_ALWAYS
	guide_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guide_portrait.position = Vector2(28.0, 178.0)
	guide_portrait.size = Vector2(400.0, 520.0)
	guide_panel.add_child(guide_portrait)

	guide_speech_box = PanelContainer.new()
	guide_speech_box.name = "GuideSpeechBox"
	guide_speech_box.clip_contents = true
	guide_speech_box.position = Vector2(440.0, 270.0)
	guide_speech_box.size = Vector2(804.0, 360.0)
	guide_speech_box.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.10, 0.19, 0.97), Color(0.32, 0.94, 1.0), 14, 22.0, 18.0))
	guide_panel.add_child(guide_speech_box)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	guide_speech_box.add_child(vbox)

	guide_tag_label = Label.new()
	guide_tag_label.name = "GuideTagLabel"
	guide_tag_label.add_theme_font_size_override("font_size", 11)
	guide_tag_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.36))
	guide_tag_label.text = ">>  INCOMING CHRONO-TRANSMISSION  //  COMBAT PAUSED"
	vbox.add_child(guide_tag_label)

	guide_title_label = Label.new()
	guide_title_label.name = "GuideTitleLabel"
	guide_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_title_label.add_theme_font_size_override("font_size", 19)
	guide_title_label.add_theme_color_override("font_color", Color(0.42, 0.96, 1.0))
	guide_title_label.text = "EARL (SITE MECHANIC)"
	vbox.add_child(guide_title_label)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	var gscroll := ScrollContainer.new()
	gscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(gscroll)

	guide_body_label = Label.new()
	guide_body_label.name = "GuideBodyLabel"
	guide_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_body_label.add_theme_font_size_override("font_size", 17)
	guide_body_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	gscroll.add_child(guide_body_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	guide_ack_button = Button.new()
	guide_ack_button.name = "GuideAckButton"
	guide_ack_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_ack_button.custom_minimum_size = Vector2(0, 50)
	guide_ack_button.add_theme_font_size_override("font_size", 16)
	guide_ack_button.text = "Got It!"
	guide_ack_button.pressed.connect(_on_guide_ack_pressed)
	UIIcons.apply_right_button_theme(guide_ack_button, Color(0.28, 0.88, 0.65))
	btn_row.add_child(guide_ack_button)

	guide_dismiss_button = Button.new()
	guide_dismiss_button.name = "GuideDismissButton"
	guide_dismiss_button.custom_minimum_size = Vector2(180, 50)
	guide_dismiss_button.add_theme_font_size_override("font_size", 15)
	guide_dismiss_button.text = "Skip Guide"
	guide_dismiss_button.pressed.connect(_on_guide_dismiss_all_pressed)
	UIIcons.apply_right_button_theme(guide_dismiss_button, Color(0.92, 0.45, 0.45))
	btn_row.add_child(guide_dismiss_button)


func _setup_responsive_grids() -> void:
	_right_scroll = get_node_or_null("RightPanel/Margin/VBox/Scroll") as ScrollContainer
	if _right_scroll != null:
		_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var vbar: VScrollBar = _right_scroll.get_v_scroll_bar()
		if vbar != null:
			vbar.value_changed.connect(func(_val: float) -> void:
				var now_sec: float = float(Time.get_ticks_msec()) * 0.001
				if now_sec - _last_scroll_log_sec >= 0.65:
					_last_scroll_log_sec = now_sec
					if AnalyticsManager != null:
						AnalyticsManager.record_ui_scroll()
			)

	# 1) BTD6-style Far-Right Tower Portrait Rail: Green UPGRADES button + All/Base/Fuse filter + 2-col Portrait Grid (7 Base + Refinery + 28 Fusions!)
	var right_top_vb := get_node_or_null("RightPanel/Margin/VBox") as VBoxContainer
	if right_top_vb != null and btd6_upgrades_btn == null:
		btd6_upgrades_btn = Button.new()
		btd6_upgrades_btn.name = "Btd6UpgradesButton"
		btd6_upgrades_btn.text = "UPGRADES"
		btd6_upgrades_btn.tooltip_text = "Open Full BTD6 3x5 Upgrade Trees for all 35 towers"
		btd6_upgrades_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btd6_upgrades_btn.custom_minimum_size = Vector2(0.0, 32.0)
		btd6_upgrades_btn.add_theme_font_size_override("font_size", 13)
		btd6_upgrades_btn.add_theme_stylebox_override("normal", UIIcons.make_button_style(Color(0.16, 0.56, 0.22, 0.96), Color(0.46, 0.98, 0.52), 2))
		btd6_upgrades_btn.add_theme_stylebox_override("hover", UIIcons.make_button_style(Color(0.22, 0.68, 0.28, 0.98), Color(0.65, 1.0, 0.70), 2))
		btd6_upgrades_btn.add_theme_stylebox_override("pressed", UIIcons.make_button_style(Color(0.12, 0.44, 0.18, 0.98), Color(0.46, 0.98, 0.52), 2))
		btd6_upgrades_btn.pressed.connect(func() -> void: open_btd6_upgrade_codex(""))
		right_top_vb.add_child(btd6_upgrades_btn)
		right_top_vb.move_child(btd6_upgrades_btn, 0)

		var filt_row := HBoxContainer.new()
		filt_row.name = "Btd6ShopFilterRow"
		filt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filt_row.add_theme_constant_override("separation", 3)
		right_top_vb.add_child(filt_row)
		right_top_vb.move_child(filt_row, 2 if rp_cash_panel != null else 1)
		for fspec in [["all", "All"], ["base", "Base"], ["fusion", "Fusions"]]:
			var fb := Button.new()
			fb.text = fspec[1]
			fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fb.custom_minimum_size = Vector2(0.0, 22.0)
			fb.add_theme_font_size_override("font_size", 10)
			var fk: String = fspec[0]
			fb.pressed.connect(func() -> void: _set_shop_filter_mode(fk))
			filt_row.add_child(fb)
			shop_filter_btns[fk] = fb

	if build_menu_box != null and build_buttons_grid == null:
		build_buttons_grid = GridContainer.new()
		build_buttons_grid.name = "BuildButtonsGrid"
		build_buttons_grid.columns = 2
		build_buttons_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		build_buttons_grid.add_theme_constant_override("h_separation", 5)
		build_buttons_grid.add_theme_constant_override("v_separation", 5)
		build_menu_box.add_child(build_buttons_grid)
		var shop_btns: Array[Button] = [
			build_blaster_button, build_mortar_button, build_laser_button,
			build_slow_button, build_railgun_button, build_annihilator_button, build_relay_button,
		]
		var shop_keys: Array[String] = ["blaster", "mortar", "laser", "slow", "railgun", "annihilator", "relay"]
		for idx_b in range(shop_btns.size()):
			var b: Button = shop_btns[idx_b]
			if b != null and b.get_parent() != null:
				b.reparent(build_buttons_grid)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.icon = SpriteLibrary.get_tower_portrait(shop_keys[idx_b], 40)
				b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
				b.alignment = HORIZONTAL_ALIGNMENT_CENTER
				b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				b.custom_minimum_size = Vector2(0.0, 76.0)
		# Slot #8 in the 2x4 Base grid: Build Refinery right alongside the base towers!
		if refinery_button != null and refinery_button.get_parent() != null:
			refinery_button.reparent(build_buttons_grid)
			refinery_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			refinery_button.icon = SpriteLibrary.get_tower_portrait("refinery", 40)
			refinery_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			refinery_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			refinery_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
			refinery_button.clip_text = false
			refinery_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			refinery_button.custom_minimum_size = Vector2(0.0, 76.0)

		# Mount Refinery Tech button right below Base grid (visible only once >=1 Refinery is owned!)
		if refinery_tech_button != null and refinery_tech_button.get_parent() != null:
			refinery_tech_button.reparent(build_menu_box)
			refinery_tech_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		# Direct-Buy Fusion Section: All 28 Fusions with outright combined cost!
		fusion_divider_lbl = Label.new()
		fusion_divider_lbl.name = "FusionShopDividerLabel"
		fusion_divider_lbl.text = "— FUSIONS (DIRECT BUY) —"
		fusion_divider_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fusion_divider_lbl.add_theme_font_size_override("font_size", 10)
		fusion_divider_lbl.add_theme_color_override("font_color", Color(0.84, 0.68, 1.0))
		build_menu_box.add_child(fusion_divider_lbl)

		fusion_buttons_grid = GridContainer.new()
		fusion_buttons_grid.name = "FusionButtonsGrid"
		fusion_buttons_grid.columns = 2
		fusion_buttons_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fusion_buttons_grid.add_theme_constant_override("h_separation", 5)
		fusion_buttons_grid.add_theme_constant_override("v_separation", 5)
		build_menu_box.add_child(fusion_buttons_grid)
		for tk_f in Balance.TOWERS.keys():
			if not Balance.is_combo_tower(tk_f):
				continue
			var fbtn := Button.new()
			fbtn.name = "BuildFusion_%s" % tk_f.replace("+", "_")
			fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fbtn.custom_minimum_size = Vector2(0.0, 76.0)
			fbtn.icon = SpriteLibrary.get_tower_portrait(tk_f, 40)
			fbtn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			fbtn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			fbtn.alignment = HORIZONTAL_ALIGNMENT_CENTER
			fbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fbtn.add_theme_font_size_override("font_size", 10)
			UIIcons.apply_right_button_theme(fbtn, Color(0.68, 0.48, 0.98), false)
			var cap_fk: String = tk_f
			fbtn.pressed.connect(func() -> void: _build_tower(cap_fk))
			_connect_tower_drag(fbtn, cap_fk)
			fusion_buttons_grid.add_child(fbtn)
			fusion_shop_buttons[cap_fk] = fbtn

		# Compact clickable Damage Type icon legend neatly below the shop
		build_type_legend_box = HBoxContainer.new()
		build_type_legend_box.name = "BuildDamageTypeLegend"
		build_type_legend_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		build_type_legend_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		build_type_legend_box.alignment = BoxContainer.ALIGNMENT_CENTER
		build_type_legend_box.add_theme_constant_override("separation", 4)
		var leg_lbl := Label.new()
		leg_lbl.name = "DamageLegendHint"
		leg_lbl.text = "Types:"
		leg_lbl.add_theme_font_size_override("font_size", 10)
		leg_lbl.add_theme_color_override("font_color", Color(0.68, 0.80, 0.94))
		build_type_legend_box.add_child(leg_lbl)
		for dk in ["dmg_normal", "dmg_piercing", "dmg_laser", "dmg_time", "dmg_shock", "dmg_support"]:
			build_type_legend_box.add_child(_create_type_icon_button(dk, 18, false))
		build_menu_box.add_child(build_type_legend_box)
		_set_shop_filter_mode("all")

	# 2) Selected tower header row (name + clickable Damage Type icon + Eye Cloak icon) & actions grid
	if tower_panel_box != null and tower_header_row == null and tower_header_label != null:
		tower_header_row = HBoxContainer.new()
		tower_header_row.name = "TowerHeaderRow"
		tower_header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tower_header_row.add_theme_constant_override("separation", 5)
		var hdr_idx: int = tower_header_label.get_index()
		tower_panel_box.add_child(tower_header_row)
		tower_panel_box.move_child(tower_header_row, hdr_idx)
		tower_header_label.reparent(tower_header_row)
		tower_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tower_header_label.clip_text = false
		tower_header_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tower_dmg_type_btn = Button.new()
		tower_dmg_type_btn.name = "TowerDamageTypeIconButton"
		tower_dmg_type_btn.icon = UIIcons.create_icon("dmg_piercing")
		tower_dmg_type_btn.expand_icon = true
		tower_dmg_type_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tower_dmg_type_btn.custom_minimum_size = Vector2(22.0, 22.0)
		var dmg_sb := UIIcons.make_button_style(Color(0.08, 0.12, 0.20, 0.95), Color(0.45, 0.84, 1.0), 2)
		dmg_sb.content_margin_left = 2
		dmg_sb.content_margin_right = 2
		dmg_sb.content_margin_top = 2
		dmg_sb.content_margin_bottom = 2
		tower_dmg_type_btn.add_theme_stylebox_override("normal", dmg_sb)
		tower_dmg_type_btn.add_theme_stylebox_override("hover", dmg_sb)
		tower_dmg_type_btn.pressed.connect(func() -> void: open_type_guide(_selected_tower_dmg_key))
		tower_header_row.add_child(tower_dmg_type_btn)
		tower_cloak_eye_btn = _create_type_icon_button("def_cloaked", 18, false)
		tower_cloak_eye_btn.name = "TowerCloakEyeIconButton"
		tower_cloak_eye_btn.icon = UIIcons.create_icon("eye")
		tower_cloak_eye_btn.tooltip_text = "Detects Cloaked — click for Cloaked guide"
		tower_cloak_eye_btn.visible = false
		tower_header_row.add_child(tower_cloak_eye_btn)

	if tower_panel_box != null and tower_buttons_grid == null:
		tower_buttons_grid = GridContainer.new()
		tower_buttons_grid.name = "TowerButtonsGrid"
		tower_buttons_grid.columns = 1
		tower_buttons_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tower_buttons_grid.add_theme_constant_override("h_separation", 6)
		tower_buttons_grid.add_theme_constant_override("v_separation", 4)
		tower_panel_box.add_child(tower_buttons_grid)
		var t_btns: Array[Button] = [
			upg_dmg_button, upg_spd_button, upg_rng_button,
		]
		if combine_button != null:
			t_btns.append(combine_button)
		t_btns.append(target_mode_button)
		t_btns.append(sell_button)
		for b in t_btns:
			if b != null and b.get_parent() != null:
				b.reparent(tower_buttons_grid)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# 2b) Inline 1-tap Combine Partner Picker right inside TowerPanelBox (no fat-finger map taps required!)
	if tower_panel_box != null and combine_partner_box == null:
		combine_partner_box = VBoxContainer.new()
		combine_partner_box.name = "CombinePartnerBox"
		combine_partner_box.visible = false
		combine_partner_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		combine_partner_box.add_theme_constant_override("separation", 5)
		tower_panel_box.add_child(combine_partner_box)

	# 2c) Mount BTD6 Slide-Out Upgrade Drawer & Full-Screen 3x5 Upgrade Tree Codex!
	if btd6_drawer == null:
		btd6_drawer = Btd6UpgradeDrawerScript.new()
		add_child(btd6_drawer)
		btd6_drawer.build_drawer_ui(
			upg_dmg_button, upg_spd_button, upg_rng_button, target_mode_button,
			combine_button, sell_button, tower_dmg_type_btn, tower_cloak_eye_btn,
			combine_partner_box, citadel_panel_box
		)
		btd6_drawer.close_requested.connect(func() -> void:
			if map_ref != null:
				map_ref.clear_selection()
		)
		btd6_drawer.info_codex_requested.connect(func(ttype: String) -> void:
			open_btd6_upgrade_codex(ttype)
		)
		btd6_drawer.target_step_requested.connect(_step_selected_target_mode)
		btd6_drawer.aim_pick_requested.connect(func() -> void:
			if map_ref == null or _selected_tower == null or not is_instance_valid(_selected_tower):
				return
			if map_ref.aim_picking_tower == _selected_tower:
				map_ref.cancel_aim_pick()
			else:
				map_ref.begin_aim_pick(_selected_tower)
				map_ref.spawn_floater(_selected_tower.position + Vector2(-46.0, -34.0), "TAP MAP TO SET AIM!", Color(1.0, 0.80, 0.30))
			_refresh_selection_panel()
		)
		if tower_panel_box != null:
			tower_panel_box.visible = false

	if btd6_codex == null:
		btd6_codex = Btd6UpgradeCodexScript.new()
		add_child(btd6_codex)
		btd6_codex.build_codex_ui()
		btd6_codex.closed.connect(func() -> void: _hud_dirty = true)

	# 3) Floating Bottom HUD over map: Time Ability buttons bottom-left + click-through spacer + Start Wave bottom-right
	var bot_vbox := get_node_or_null("BottomBar/VBox") as VBoxContainer
	var old_row2 := get_node_or_null("BottomBar/VBox/Row2") as HBoxContainer
	if bottom_bar != null:
		bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bot_vbox != null:
		bot_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bot_vbox != null and old_row2 != null and bottom_actions_grid == null:
		bottom_actions_grid = GridContainer.new()
		bottom_actions_grid.name = "BottomActionsGrid"
		bottom_actions_grid.columns = 5
		bottom_actions_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom_actions_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bottom_actions_grid.add_theme_constant_override("h_separation", 8)
		bottom_actions_grid.add_theme_constant_override("v_separation", 6)
		bot_vbox.add_child(bottom_actions_grid)
		bot_vbox.move_child(bottom_actions_grid, old_row2.get_index())
		for b in [rewind_button, pause_button, haste_button]:
			if b != null and b.get_parent() != null:
				b.reparent(bottom_actions_grid)
				b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				b.autowrap_mode = TextServer.AUTOWRAP_OFF
		bottom_spacer = Control.new()
		bottom_spacer.name = "BottomActionsSpacer"
		bottom_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bottom_actions_grid.add_child(bottom_spacer)
		if start_wave_button != null and start_wave_button.get_parent() != null:
			start_wave_button.reparent(bottom_actions_grid)
			start_wave_button.size_flags_horizontal = Control.SIZE_SHRINK_END
			start_wave_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if charge_button != null:
			charge_button.visible = false
		old_row2.visible = false

	if tower_abilities_bar == null:
		tower_abilities_bar = HBoxContainer.new()
		tower_abilities_bar.name = "TowerAbilitiesBar"
		tower_abilities_bar.visible = false
		tower_abilities_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tower_abilities_bar.add_theme_constant_override("separation", 6)
		add_child(tower_abilities_bar)
		for ab_tk in ["annihilator+annihilator", "slow+relay", "relay+relay", "annihilator+relay", "mortar+relay"]:
			var ab_cfg: Dictionary = Balance.ACTIVE_TOWER_ABILITIES.get(ab_tk, {})
			var ab_btn := Button.new()
			ab_btn.name = "TowerAbilityBtn_" + ab_tk.replace("+", "_")
			ab_btn.visible = false
			ab_btn.custom_minimum_size = Vector2(76.0, 42.0)
			ab_btn.icon = SpriteLibrary.get_tower_portrait(ab_tk, 26)
			ab_btn.expand_icon = false
			ab_btn.add_theme_font_size_override("font_size", 10)
			ab_btn.tooltip_text = "%s: %s" % [str(ab_cfg.get("name", "")), str(ab_cfg.get("desc", ""))]
			var ab_col: Color = ab_cfg.get("color", Color(0.42, 0.90, 1.0))
			UIIcons.apply_right_button_theme(ab_btn, ab_col, true)
			var captured_tk: String = ab_tk
			ab_btn.pressed.connect(func() -> void:
				if map_ref != null and map_ref.trigger_tower_ability_group(captured_tk):
					_refresh_tower_abilities_bar()
					_refresh_all()
			)
			tower_abilities_bar.add_child(ab_btn)
			_tower_ability_buttons[ab_tk] = ab_btn

	# 4) Floating Top HUD over map: transparent bar with sleek dark-glass pills left/right + click-through center
	var top_vbox := get_node_or_null("TopBar/VBox") as VBoxContainer
	if top_bar != null:
		top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if top_vbox != null:
		top_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if top_vbox != null and top_controls_row == null:
		top_controls_pill = PanelContainer.new()
		top_controls_pill.name = "PortraitControlsPill"
		top_controls_pill.visible = false
		top_controls_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_controls_pill.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.09, 0.16, 0.86), Color(0.32, 0.56, 0.82, 0.72), 10, 8.0, 4.0))
		top_vbox.add_child(top_controls_pill)
		top_controls_row = HBoxContainer.new()
		top_controls_row.name = "PortraitControlsRow"
		top_controls_row.visible = false
		top_controls_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_controls_row.add_theme_constant_override("separation", 8)
		top_controls_pill.add_child(top_controls_row)

	# 5) Floating Top pills: Left pill (Wave + Ref) | transparent click-through spacer | Right pill (Speed + Auto + Book + Menu + Clock)
	var top_row2 := get_node_or_null("TopBar/VBox/Row2") as HBoxContainer
	var top_row1 := get_node_or_null("TopBar/VBox/Row1") as HBoxContainer
	if top_row2 != null:
		top_row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if top_row1 != null:
			top_row1.visible = false
		if enemy_base_bar != null:
			enemy_base_bar.visible = false
		if research_label != null:
			research_label.visible = false
		if level_picker_button != null:
			level_picker_button.visible = false
		if fullscreen_button != null:
			fullscreen_button.visible = false
		if download_button != null:
			download_button.visible = false

		# Single-button Speed Cycler (Pause -> 0.5x -> 1x -> 1.5x) inside SpeedBox
		var spd_box := speed_pause_button.get_parent() as HBoxContainer if speed_pause_button != null else null
		if spd_box != null and speed_cycle_button == null:
			for old_sb in [speed_pause_button, speed_1x_button, speed_2x_button, speed_3x_button]:
				if old_sb != null:
					old_sb.visible = false
			speed_cycle_button = Button.new()
			speed_cycle_button.name = "SpeedCycleButton"
			speed_cycle_button.custom_minimum_size = Vector2(46.0, 26.0)
			speed_cycle_button.add_theme_font_size_override("font_size", 11)
			speed_cycle_button.text = "1x"
			speed_cycle_button.tooltip_text = "Cycle game speed: Pause -> 0.5x -> 1x -> 1.5x"
			speed_cycle_button.pressed.connect(func() -> void:
				GameState.cycle_game_speed()
				_refresh_speed_buttons()
			)
			UIIcons.apply_right_button_theme(speed_cycle_button, Color(0.36, 0.72, 0.96))
			spd_box.add_child(speed_cycle_button)

		# One-tap Auto-Wave toggle
		if auto_wave_button == null:
			auto_wave_button = Button.new()
			auto_wave_button.name = "AutoWaveButton"
			auto_wave_button.custom_minimum_size = Vector2(56, 26)
			auto_wave_button.add_theme_font_size_override("font_size", 10)
			auto_wave_button.text = "Auto:OFF"
			auto_wave_button.tooltip_text = "Auto-Start Waves between rounds (toggle in 1 tap)."
			auto_wave_button.pressed.connect(_on_auto_wave_button_pressed)
			UIIcons.apply_right_button_theme(auto_wave_button, Color(0.36, 0.68, 0.90))
			top_row2.add_child(auto_wave_button)

		# Combinations Book icon button positioned right beside the Menu icon button!
		if top_recipes_button == null:
			top_recipes_button = Button.new()
			top_recipes_button.name = "TopRecipesButton"
			top_recipes_button.custom_minimum_size = Vector2(32, 26)
			top_recipes_button.text = ""
			top_recipes_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			top_recipes_button.tooltip_text = "Combinations Book"
			top_recipes_button.pressed.connect(open_recipes_overlay)
			UIIcons.apply_right_button_theme(top_recipes_button, Color(0.95, 0.78, 0.30))
			top_row2.add_child(top_recipes_button)

		# Build left & right floating dark-glass pills with click-through center spacer
		if top_left_pill == null:
			var pill_sb := UIIcons.make_panel_style(Color(0.05, 0.09, 0.16, 0.86), Color(0.32, 0.56, 0.82, 0.72), 10, 8.0, 3.0)
			top_left_pill = PanelContainer.new()
			top_left_pill.name = "TopLeftPill"
			top_left_pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			top_left_pill.add_theme_stylebox_override("panel", pill_sb)
			top_row2.add_child(top_left_pill)
			top_row2.move_child(top_left_pill, 0)
			top_left_box = HBoxContainer.new()
			top_left_box.name = "TopLeftBox"
			top_left_box.add_theme_constant_override("separation", 10)
			top_left_pill.add_child(top_left_box)
			if wave_label != null:
				wave_label.reparent(top_left_box)
				wave_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			if refineries_label != null:
				refineries_label.reparent(top_left_box)
				refineries_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

			top_spacer = Control.new()
			top_spacer.name = "TopBarSpacer"
			top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row2.add_child(top_spacer)
			top_row2.move_child(top_spacer, 1)

			top_right_pill = PanelContainer.new()
			top_right_pill.name = "TopRightPill"
			top_right_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
			top_right_pill.add_theme_stylebox_override("panel", pill_sb.duplicate())
			top_row2.add_child(top_right_pill)
			top_row2.move_child(top_right_pill, 2)
			top_right_box = HBoxContainer.new()
			top_right_box.name = "TopRightBox"
			top_right_box.add_theme_constant_override("separation", 5)
			top_right_pill.add_child(top_right_box)
			for r_ctrl in [spd_box, auto_wave_button, top_recipes_button, menu_button, sandbox_toggle_button, debug_button, download_button, clock_label]:
				if r_ctrl != null and r_ctrl.get_parent() != top_right_box:
					r_ctrl.reparent(top_right_box)


func _hook_button_analytics(root: Node) -> void:
	if root is BaseButton:
		var btn: BaseButton = root as BaseButton
		if not btn.has_meta("_td_analytics_hooked"):
			btn.set_meta("_td_analytics_hooked", true)
			var bname: String = btn.name
			btn.pressed.connect(func() -> void:
				if AnalyticsManager != null:
					AnalyticsManager.record_button_press(bname, false)
			)
			btn.gui_input.connect(func(ev: InputEvent) -> void:
				if not btn.disabled:
					return
				var pressed_ev: bool = (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and ev.device != InputEvent.DEVICE_ID_EMULATION)
				if pressed_ev and AnalyticsManager != null:
					AnalyticsManager.record_button_press(bname, true)
			)
	for ch in root.get_children():
		_hook_button_analytics(ch)


func _build_research_buttons() -> void:
	for key in RESEARCH_ORDER:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 32)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func() -> void:
			if economy_ref != null:
				economy_ref.buy_research(key, true)
				_refresh_all()
		)
		research_list_box.add_child(btn)
		_research_buttons[key] = btn


func _setup_right_panel_buttons() -> void:
	right_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.11, 0.17, 0.96), Color(0.28, 0.42, 0.62), 0, 0.0, 0.0))
	pause_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.07, 0.10, 0.16, 0.98), Color(0.38, 0.62, 0.92), 8, 4.0, 4.0))
	between_levels_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.07, 0.10, 0.16, 0.98), Color(0.38, 0.72, 0.96), 8, 4.0, 4.0))
	end_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.07, 0.10, 0.16, 0.98), Color(0.42, 0.68, 0.96), 8, 4.0, 4.0))
	debug_panel.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.08, 0.13, 0.94), Color(0.32, 0.52, 0.75), 6, 4.0, 4.0))
	prompt_banner.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.10, 0.15, 0.24, 0.96), Color(0.42, 0.78, 1.0), 6, 8.0, 4.0))
	surge_banner.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.24, 0.09, 0.14, 0.96), Color(1.0, 0.42, 0.42), 6, 8.0, 4.0))
	UIIcons.style_progress_bar(enemy_base_bar, Color(0.88, 0.24, 0.30), Color(0.55, 0.25, 0.32))
	UIIcons.style_progress_bar(surge_bar, Color(0.28, 0.78, 0.98), Color(0.28, 0.45, 0.68))
	hover_info_panel.visible = false # Removed ("Hover or tap any button..." box replaced by expanded Next Wave Briefing)
	hover_info_panel.custom_minimum_size = Vector2.ZERO
	var rp_hsep := get_node_or_null("RightPanel/Margin/VBox/HSeparator") as Control
	if rp_hsep != null:
		rp_hsep.visible = false

	var icon_keys: Array[String] = [
		"blaster", "mortar", "laser", "slow", "railgun", "annihilator", "relay", "target", "damage", "range", "fire_rate", "sell", "manipulator",
		"rapid_cycling", "reinforced_shots", "extended_optics", "efficient_manipulator", "hive_breaker",
		"book", "eye", "dmg_normal", "dmg_piercing", "dmg_laser", "dmg_time", "dmg_shock", "dmg_support",
		"def_standard", "def_armored", "def_reflective", "def_mutated", "def_cloaked",
		"menu", "time_freeze", "time_overclock", "time_rewind", "refinery", "fuse", "save",
	]
	for k in icon_keys:
		_icons[k] = UIIcons.create_icon(k)

	_init_styled_button(build_blaster_button, SpriteLibrary.get_tower_portrait("blaster", 40), Color(0.28, 0.62, 0.95))
	_init_styled_button(build_mortar_button, SpriteLibrary.get_tower_portrait("mortar", 40), Color(0.32, 0.78, 0.54))
	_init_styled_button(build_laser_button, SpriteLibrary.get_tower_portrait("laser", 40), Color(0.85, 0.35, 0.82))
	_init_styled_button(build_slow_button, SpriteLibrary.get_tower_portrait("slow", 40), Color(0.25, 0.82, 0.92))
	_init_styled_button(build_railgun_button, SpriteLibrary.get_tower_portrait("railgun", 40), Color(0.68, 0.42, 0.95))
	_init_styled_button(build_annihilator_button, SpriteLibrary.get_tower_portrait("annihilator", 40), Color(1.0, 0.72, 0.25))
	_init_styled_button(build_relay_button, SpriteLibrary.get_tower_portrait("relay", 40), Color(0.30, 0.96, 0.86))
	_init_styled_button(refinery_button, SpriteLibrary.get_tower_portrait("refinery", 40), Color(0.38, 0.88, 0.62))
	_init_styled_button(target_mode_button, _icons["target"], Color(0.95, 0.85, 0.40))
	_init_styled_button(upg_dmg_button, _icons["damage"], Color(0.92, 0.48, 0.35))
	_init_styled_button(upg_rng_button, _icons["range"], Color(0.35, 0.82, 0.95))
	_init_styled_button(upg_spd_button, _icons["fire_rate"], Color(0.95, 0.82, 0.32))
	_init_styled_button(sell_button, _icons["sell"], Color(0.88, 0.72, 0.25))
	if combine_button != null:
		_init_styled_button(combine_button, _icons["fuse"], Color(1.0, 0.82, 0.30))
	if build_recipes_button != null:
		_init_styled_button(build_recipes_button, _icons["book"], Color(0.95, 0.78, 0.30))
		_set_button_description(build_recipes_button, "Browse all 28 tower combinations.")
	_init_styled_button(manip_upgrade_button, _icons["manipulator"], Color(0.68, 0.52, 0.95))
	if refinery_tech_button != null:
		_init_styled_button(refinery_tech_button, _icons["refinery"], Color(0.35, 0.88, 0.65))

	for key in RESEARCH_ORDER:
		var btn: Button = _research_buttons[key]
		_init_styled_button(btn, _icons[key], Color(0.42, 0.72, 0.92))

	# Compact icon buttons for Temporal Rewind, Time Freeze, and Overclock
	for pair in [
		[rewind_button, _icons["time_rewind"], Color(0.75, 0.58, 0.95)],
		[pause_button, _icons["time_freeze"], Color(0.42, 0.78, 0.98)],
		[haste_button, _icons["time_overclock"], Color(0.42, 0.92, 0.72)],
	]:
		var pbtn: Button = pair[0]
		if pbtn != null:
			_init_styled_button(pbtn, pair[1], pair[2])
			pbtn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			pbtn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
			pbtn.alignment = HORIZONTAL_ALIGNMENT_CENTER
			pbtn.add_theme_constant_override("h_separation", 6)
	if event_feed_label != null:
		event_feed_label.visible = false # Freed vertical space goes to the playable map!
	UIIcons.apply_right_button_theme(charge_button, Color(0.95, 0.62, 0.28))
	UIIcons.apply_right_button_theme(start_wave_button, Color(0.38, 0.78, 1.0))

	# Icon-only Menu button & Combinations Book icon button right beside it!
	if menu_button != null:
		menu_button.text = ""
		menu_button.icon = _icons["menu"]
		menu_button.expand_icon = false
		menu_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		menu_button.tooltip_text = "Menu & Saves"
	if top_recipes_button != null:
		top_recipes_button.text = ""
		top_recipes_button.icon = _icons["book"]
		top_recipes_button.expand_icon = false
		top_recipes_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		top_recipes_button.tooltip_text = "Combinations Book"

	for top_btn in [speed_pause_button, speed_1x_button, speed_2x_button, speed_3x_button, speed_cycle_button, level_picker_button, menu_button, debug_button, fullscreen_button, download_button]:
		if top_btn != null:
			UIIcons.apply_right_button_theme(top_btn, Color(0.36, 0.56, 0.82))
	if top_recipes_button != null:
		UIIcons.apply_right_button_theme(top_recipes_button, Color(0.95, 0.78, 0.30))


func _init_styled_button(btn: Button, icon_tex: Texture2D, accent: Color) -> void:
	btn.icon = icon_tex
	btn.expand_icon = false
	UIIcons.apply_right_button_theme(btn, accent)
	btn.mouse_entered.connect(func() -> void:
		_hovered_button = btn
		_refresh_hover_info()
	)
	btn.mouse_exited.connect(func() -> void:
		if _hovered_button == btn:
			_hovered_button = null
			_refresh_hover_info()
	)
	btn.pressed.connect(func() -> void:
		_tapped_info_button = btn
		_refresh_hover_info()
	)
	# Also respond to touch/click even when disabled so mobile users can tap any button to inspect it
	btn.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
			_tapped_info_button = btn
			_refresh_hover_info()
	)


func _set_button_description(btn: Button, desc: String) -> void:
	_hover_descriptions[btn] = desc
	btn.tooltip_text = desc
	if _hovered_button == btn or _tapped_info_button == btn:
		_refresh_hover_info()


func _refresh_hover_info() -> void:
	var active_btn: Button = _hovered_button if _hovered_button != null else _tapped_info_button
	if active_btn != null and is_instance_valid(active_btn) and active_btn.is_visible_in_tree() and _hover_descriptions.has(active_btn):
		hover_info_label.text = _hover_descriptions[active_btn]
		hover_info_label.modulate = Color(0.95, 0.98, 1.0)
	elif _selected_tower != null and is_instance_valid(_selected_tower):
		hover_info_label.text = "\"%s\"" % ComedyLines.get_tower_flavor(_selected_tower.tower_type)
		hover_info_label.modulate = Color(0.70, 0.94, 0.98)
	else:
		hover_info_label.text = "Hover or tap any button below for details."
		hover_info_label.modulate = Color(0.68, 0.76, 0.88)


func set_main_ref(p_main: Node) -> void:
	main_ref = p_main


func close_all_modals() -> void:
	if pause_overlay != null:
		pause_overlay.visible = false
	if between_levels_overlay != null:
		between_levels_overlay.visible = false
	if end_overlay != null:
		end_overlay.visible = false
	if start_menu_overlay != null:
		start_menu_overlay.visible = false
	if recipes_overlay != null:
		recipes_overlay.visible = false
	if analytics_overlay != null:
		analytics_overlay.visible = false
	if citadel_overlay != null:
		citadel_overlay.visible = false
	if type_guide_popover != null:
		type_guide_popover.visible = false
	if guide_panel != null:
		guide_panel.visible = false
		_guide_paused_game = false
	get_tree().paused = false


func return_to_title_screen(page: String = "home") -> void:
	GameState.pending_title_page = page
	close_all_modals()
	var is_real_root: bool = (get_parent() != null and get_parent().get_parent() == get_tree().root)
	if is_real_root and ResourceLoader.exists("res://scenes/title_screen.tscn"):
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
		return
	open_start_menu()


func _switch_pause_tab(tab_key: String) -> void:
	pause_current_tab = tab_key
	for tk in pause_tab_pages.keys():
		var pg: Control = pause_tab_pages[tk]
		if pg != null:
			pg.visible = (tk == tab_key)
	for tk in pause_tab_buttons.keys():
		var tb: Button = pause_tab_buttons[tk]
		if tb != null:
			tb.modulate = Color(1.0, 0.98, 0.80) if (tk == tab_key) else Color(0.76, 0.82, 0.90)
	if tab_key == "saves":
		_refresh_pause_saves_list()


func _get_save_base_dir() -> String:
	if main_ref != null and "save_base_dir" in main_ref:
		return str(main_ref.save_base_dir)
	return SaveManager.DEFAULT_SAVES_DIR


func _refresh_pause_saves_list(status_msg: String = "") -> void:
	if pause_saves_list_box == null:
		return
	if pause_saves_status_label != null:
		if status_msg != "":
			pause_saves_status_label.text = status_msg
		else:
			pause_saves_status_label.text = "Auto-saves after every wave. Manual and auto saves resume at the start of the current wave."
	for ch in pause_saves_list_box.get_children():
		pause_saves_list_box.remove_child(ch)
		ch.queue_free()

	var base_dir: String = _get_save_base_dir()
	var is_port: bool = (_current_layout_mode == "portrait")
	var btn_fs: int = 19 if is_port else 11
	var title_fs: int = 22 if is_port else 12
	var sub_fs: int = 18 if is_port else 10
	var btn_h: float = 54.0 if is_port else 28.0

	# 1) Dedicated Auto-Save Card on top
	var auto_sum: Dictionary = SaveManager.get_slot_summary(SaveManager.AUTOSAVE_SLOT_ID, base_dir)
	var auto_card := PanelContainer.new()
	auto_card.name = "PauseAutoSaveCard"
	auto_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.11, 0.14, 0.08, 0.96), Color(1.0, 0.84, 0.30), 8, 10.0, 8.0))
	pause_saves_list_box.add_child(auto_card)

	var auto_hb := HBoxContainer.new()
	auto_hb.add_theme_constant_override("separation", 10)
	auto_card.add_child(auto_hb)

	var auto_vb := VBoxContainer.new()
	auto_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_vb.add_theme_constant_override("separation", 2)
	auto_hb.add_child(auto_vb)

	var auto_t := Label.new()
	auto_t.text = "AUTO-SAVE (Latest Completed Wave)"
	auto_t.add_theme_font_size_override("font_size", title_fs)
	auto_t.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
	auto_vb.add_child(auto_t)

	var auto_s := Label.new()
	auto_s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	auto_s.add_theme_font_size_override("font_size", sub_fs)
	if bool(auto_sum.get("exists", false)):
		auto_s.text = "%s  •  Wave %d  •  $%d  •  %d/%d Lives  •  %d Towers  (%s)" % [
			str(auto_sum["map_name"]),
			int(auto_sum["wave_number"]),
			int(auto_sum["money"]),
			int(auto_sum["lives"]),
			Balance.PLAYER_STARTING_LIVES,
			int(auto_sum["tower_count"]),
			str(auto_sum["saved_at_text"]),
		]
		auto_s.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	else:
		auto_s.text = "Empty (auto-saves after finishing a wave; resets if you start a different level)"
		auto_s.add_theme_color_override("font_color", Color(0.68, 0.74, 0.82))
	auto_vb.add_child(auto_s)

	var auto_load_btn := Button.new()
	auto_load_btn.name = "PauseLoadAutoButton"
	auto_load_btn.text = "Load"
	auto_load_btn.custom_minimum_size = Vector2(110.0 if is_port else 74.0, btn_h)
	auto_load_btn.add_theme_font_size_override("font_size", btn_fs)
	auto_load_btn.disabled = not bool(auto_sum.get("exists", false))
	auto_load_btn.pressed.connect(func() -> void:
		if main_ref != null and main_ref.has_method("load_run_from_slot"):
			if main_ref.load_run_from_slot(SaveManager.AUTOSAVE_SLOT_ID):
				if SfxManager != null:
					SfxManager.play("ui")
	)
	UIIcons.apply_right_button_theme(auto_load_btn, Color(1.0, 0.84, 0.30))
	auto_hb.add_child(auto_load_btn)

	# 2) 8 Manual Local Save Slots in a clean 2x4 grid
	pause_saves_grid = GridContainer.new()
	pause_saves_grid.name = "PauseManualSavesGrid"
	pause_saves_grid.columns = 1 if is_port else 2
	pause_saves_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause_saves_grid.add_theme_constant_override("h_separation", 8)
	pause_saves_grid.add_theme_constant_override("v_separation", 8)
	pause_saves_list_box.add_child(pause_saves_grid)

	for i in range(1, SaveManager.MANUAL_SLOT_COUNT + 1):
		var sid: String = "slot_%d" % i
		var ssum: Dictionary = SaveManager.get_slot_summary(sid, base_dir)
		var exists: bool = bool(ssum.get("exists", false))

		var card := PanelContainer.new()
		card.name = "PauseSaveCard_%d" % i
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.08, 0.12, 0.19, 0.96), Color(0.36, 0.72, 0.96) if exists else Color(0.22, 0.30, 0.44), 8, 10.0, 7.0))
		pause_saves_grid.add_child(card)

		var cvb := VBoxContainer.new()
		cvb.add_theme_constant_override("separation", 4)
		card.add_child(cvb)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 6)
		cvb.add_child(top_row)

		var slot_lbl := Label.new()
		slot_lbl.text = "Slot %d" % i
		slot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_lbl.add_theme_font_size_override("font_size", title_fs)
		slot_lbl.add_theme_color_override("font_color", Color(0.55, 0.94, 1.0) if exists else Color(0.70, 0.78, 0.88))
		top_row.add_child(slot_lbl)

		if exists:
			var ts_lbl := Label.new()
			ts_lbl.text = str(ssum["saved_at_text"])
			ts_lbl.add_theme_font_size_override("font_size", sub_fs)
			ts_lbl.add_theme_color_override("font_color", Color(0.62, 0.74, 0.86))
			top_row.add_child(ts_lbl)

		var info_lbl := Label.new()
		info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_lbl.add_theme_font_size_override("font_size", sub_fs)
		if exists:
			info_lbl.text = "%s  •  Wave %d  •  $%d  •  %d/%d Lives  •  %d Towers" % [
				str(ssum["map_name"]),
				int(ssum["wave_number"]),
				int(ssum["money"]),
				int(ssum["lives"]),
				Balance.PLAYER_STARTING_LIVES,
				int(ssum["tower_count"]),
			]
			info_lbl.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
		else:
			info_lbl.text = "Empty Slot"
			info_lbl.add_theme_color_override("font_color", Color(0.56, 0.62, 0.72))
		cvb.add_child(info_lbl)

		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 6)
		cvb.add_child(brow)

		var sid_copy: String = sid
		var idx_copy: int = i
		var save_btn := Button.new()
		save_btn.name = "PauseSaveSlot_%d" % i
		save_btn.text = "Overwrite" if exists else "Save Here"
		save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		save_btn.custom_minimum_size = Vector2(0.0, btn_h)
		save_btn.add_theme_font_size_override("font_size", btn_fs)
		save_btn.disabled = (GameState.mission == null or GameState.mission.is_over)
		save_btn.pressed.connect(func() -> void:
			if main_ref != null and main_ref.has_method("save_run_to_slot"):
				if main_ref.save_run_to_slot(sid_copy):
					if SfxManager != null:
						SfxManager.play("ui")
					_refresh_pause_saves_list("Saved start of Wave %d to Slot %d." % [GameState.mission.wave_number, idx_copy])
		)
		UIIcons.apply_right_button_theme(save_btn, Color(0.28, 0.86, 0.62))
		brow.add_child(save_btn)

		var load_btn := Button.new()
		load_btn.name = "PauseLoadSlot_%d" % i
		load_btn.text = "Load"
		load_btn.custom_minimum_size = Vector2(96.0 if is_port else 62.0, btn_h)
		load_btn.add_theme_font_size_override("font_size", btn_fs)
		load_btn.disabled = not exists
		load_btn.pressed.connect(func() -> void:
			if main_ref != null and main_ref.has_method("load_run_from_slot"):
				if main_ref.load_run_from_slot(sid_copy):
					if SfxManager != null:
						SfxManager.play("ui")
		)
		UIIcons.apply_right_button_theme(load_btn, Color(0.38, 0.78, 1.0))
		brow.add_child(load_btn)

		var del_btn := Button.new()
		del_btn.name = "PauseDeleteSlot_%d" % i
		del_btn.text = "Del"
		del_btn.custom_minimum_size = Vector2(76.0 if is_port else 46.0, btn_h)
		del_btn.add_theme_font_size_override("font_size", btn_fs)
		del_btn.disabled = not exists
		del_btn.pressed.connect(func() -> void:
			if SaveManager.delete_slot(sid_copy, _get_save_base_dir()):
				if SfxManager != null:
					SfxManager.play("ui")
				_refresh_pause_saves_list("Deleted Slot %d." % idx_copy)
		)
		UIIcons.apply_right_button_theme(del_btn, Color(0.92, 0.38, 0.40))
		brow.add_child(del_btn)


func set_references(
	p_map: GameMap,
	p_wm: WaveManager,
	p_econ: EconomyManager = null,
	p_surge: SurgeManager = null,
	p_tp: TimePowersManager = null,
	p_ba: BaseAttackManager = null
) -> void:
	map_ref = p_map
	wave_manager_ref = p_wm
	economy_ref = p_econ
	surge_ref = p_surge
	time_powers_ref = p_tp
	base_attack_ref = p_ba
	if map_ref != null:
		map_ref.pad_selected.connect(_on_pad_selected)
		map_ref.tower_selected.connect(_on_tower_selected)
		map_ref.selection_cleared.connect(_on_selection_cleared)
		map_ref.enemy_inspected.connect(_on_enemy_inspected)
		map_ref.citadel_clicked.connect(_on_citadel_selected)
		map_ref.staged_placement_changed.connect(_on_staged_placement_changed)
	map_ref.tower_placed.connect(_on_tower_placed_comms)
	if wave_manager_ref != null:
		wave_manager_ref.wave_summary_updated.connect(_on_wave_summary_updated)
		wave_manager_ref.state_changed.connect(_on_wave_state_changed)
	if surge_ref != null:
		surge_ref.surge_banner_triggered.connect(_on_surge_banner_triggered)
	if time_powers_ref != null:
		time_powers_ref.power_activated.connect(func(pname: String) -> void: show_chrono_comms(pname, true))
		time_powers_ref.ability_upgraded.connect(func(_pk: String, _nt: int) -> void: show_chrono_comms("ability_upgrade", true))
	if base_attack_ref != null:
		base_attack_ref.citadel_ascended.connect(func(st: int, _sacs: Dictionary) -> void:
			show_chrono_comms("citadel_s%d" % clampi(st, 1, 3), true)
		)
	if get_viewport() != null:
		apply_responsive_layout(_get_effective_viewport_size())
	_check_teaching_prompt()
	_refresh_all()


func _connect_tower_drag(btn: Button, tower_type: String) -> void:
	btn.gui_input.connect(func(ev: InputEvent) -> void:
		if GameState.mission.is_over:
			return
		var cost: int = Balance.get_tower_buy_cost(tower_type)
		if not GameState.is_sandbox_mode and GameState.mission.economy["money"] < cost:
			return
		if ev is InputEventMouseButton and ev.device != InputEvent.DEVICE_ID_EMULATION and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			_drag_candidate_type = tower_type
			_drag_start_screen_pos = ev.global_position
			_drag_started_in_right_panel = right_panel.get_global_rect().has_point(ev.global_position)
			_drag_is_touch = false
			_is_dragging_tower = false
		elif ev is InputEventScreenTouch and ev.pressed:
			var gpos: Vector2 = btn.get_global_transform_with_canvas() * ev.position
			_drag_candidate_type = tower_type
			_drag_start_screen_pos = gpos
			_drag_started_in_right_panel = right_panel.get_global_rect().has_point(gpos)
			_drag_is_touch = true
			_is_dragging_tower = false
	)


func _build_placement_confirm_ui() -> void:
	if placement_confirm_bar != null:
		return
	placement_confirm_bar = PanelContainer.new()
	placement_confirm_bar.name = "PlacementConfirmBar"
	placement_confirm_bar.visible = false
	placement_confirm_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	placement_confirm_bar.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.05, 0.10, 0.17, 0.96), Color(0.36, 0.94, 0.72), 10, 6.0, 5.0))
	add_child(placement_confirm_bar)
	if surge_banner != null and surge_banner.get_parent() == self:
		move_child(placement_confirm_bar, surge_banner.get_index())

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	placement_confirm_bar.add_child(hb)

	placement_confirm_btn = Button.new()
	placement_confirm_btn.name = "PlacementConfirmButton"
	placement_confirm_btn.text = "Place"
	placement_confirm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	placement_confirm_btn.pressed.connect(_on_placement_confirm_pressed)
	UIIcons.apply_right_button_theme(placement_confirm_btn, Color(0.28, 0.92, 0.62), true)
	hb.add_child(placement_confirm_btn)

	placement_cancel_btn = Button.new()
	placement_cancel_btn.name = "PlacementCancelButton"
	placement_cancel_btn.text = "Cancel"
	placement_cancel_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	placement_cancel_btn.pressed.connect(_on_placement_cancel_pressed)
	UIIcons.apply_right_button_theme(placement_cancel_btn, Color(0.96, 0.42, 0.42), false)
	hb.add_child(placement_cancel_btn)


func _on_staged_placement_changed(_active: bool) -> void:
	_refresh_placement_confirm_ui()
	_refresh_selection_panel()


func _on_placement_confirm_pressed() -> void:
	if map_ref == null or not map_ref.has_staged_placement():
		return
	_repositioning_staged = false
	_staged_drag_moved = false
	map_ref.confirm_staged_placement()
	_refresh_all()


func _on_placement_cancel_pressed() -> void:
	_repositioning_staged = false
	_staged_drag_moved = false
	if map_ref != null:
		map_ref.cancel_staged_placement()
	_refresh_all()


func _refresh_placement_confirm_ui() -> void:
	# Floating Place / Can't Place / Cancel confirmation bar removed per player preference:
	# valid drops place/fuse immediately on release; invalid drops stay parked in red to slide off-track!
	if placement_confirm_bar != null:
		placement_confirm_bar.visible = false
	return


func drag_and_drop_tower(tower_type: String, target_screen_pos: Vector2) -> TowerUnit:
	if map_ref == null:
		return null
	map_ref.update_drag_placement(tower_type, target_screen_pos)
	if map_ref.stage_drag_placement(tower_type, target_screen_pos) and map_ref.is_staged_placement_valid():
		var built: TowerUnit = map_ref.confirm_staged_placement()
		_refresh_all()
		return built
	map_ref.cancel_staged_placement()
	_refresh_all()
	return null


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not _seen_touch_input:
		_seen_touch_input = true
		if _current_layout_mode == "desktop":
			call_deferred("_reapply_overlay_bounds")
	if event is InputEventKey and event.pressed and not event.echo:
		if guide_panel != null and guide_panel.visible and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
			_on_guide_ack_pressed()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F1:
			if Balance.DEV_TOOLS_ENABLED:
				debug_panel.visible = not debug_panel.visible
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			handle_back_request()
			get_viewport().set_input_as_handled()
		elif not _is_any_blocking_overlay_visible():
			if map_ref != null and map_ref.has_staged_placement() and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE):
				_on_placement_confirm_pressed()
				get_viewport().set_input_as_handled()
				return
			if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
				_step_map_zoom(1)
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
				_step_map_zoom(-1)
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_0 or event.keycode == KEY_KP_0:
				_reset_map_zoom()
				get_viewport().set_input_as_handled()
		return

	# Staged Tower Repositioning: press & drag ANYWHERE on the battlefield to slide the parked red tower
	# strictly RELATIVE to its original dropped location (zero teleporting under your finger!).
	if map_ref != null and map_ref.has_staged_placement() and _drag_candidate_type == "" and not _is_dragging_tower and not _is_any_blocking_overlay_visible():
		var is_emulated_mouse: bool = (event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION)
		if is_emulated_mouse:
			# Swallow touch-emulated mouse clicks/drags on the battlefield so they NEVER leak into map_click_area and teleport the tower!
			if _repositioning_staged or _is_point_in_battlefield_open(event.position):
				get_viewport().set_input_as_handled()
				return
		else:
			if (event is InputEventScreenTouch and event.pressed and _active_touches.is_empty()) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
				var ppos: Vector2 = event.position
				if _is_point_in_battlefield_open(ppos):
					_repositioning_staged = true
					_staged_drag_start_pos = ppos
					_staged_ghost_origin_screen = map_ref.get_staged_screen_pos()
					_staged_drag_moved = false
					_refresh_placement_confirm_ui()
					get_viewport().set_input_as_handled()
					return
			elif _repositioning_staged and (event is InputEventScreenDrag or event is InputEventMouseMotion):
				var mpos: Vector2 = event.position
				var delta_drag: Vector2 = mpos - _staged_drag_start_pos
				if delta_drag.length() >= 4.0:
					_staged_drag_moved = true
				map_ref.update_staged_placement(_staged_ghost_origin_screen + delta_drag)
				get_viewport().set_input_as_handled()
				return
			elif _repositioning_staged and ((event is InputEventScreenTouch and not event.pressed) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed)):
				var rpos: Vector2 = event.position
				_repositioning_staged = false
				var was_moved: bool = _staged_drag_moved
				_staged_drag_moved = false
				var final_ghost_pos: Vector2 = _staged_ghost_origin_screen + (rpos - _staged_drag_start_pos)
				var in_shop_tray: bool = (right_panel != null and right_panel.visible and (right_panel.get_global_rect().has_point(rpos) or right_panel.get_global_rect().has_point(final_ghost_pos)))
				if in_shop_tray:
					map_ref.cancel_staged_placement()
				elif was_moved:
					map_ref.finish_staged_reposition(final_ghost_pos)
					if map_ref.is_staged_placement_valid():
						map_ref.confirm_staged_placement()
				elif map_ref.is_screen_pos_near_staged(rpos, 34.0):
					# Quick tap directly on the red parked ghost dismisses it cleanly ($0 spent)
					map_ref.cancel_staged_placement()
				else:
					# Brief tap elsewhere without dragging leaves the red ghost right where it was (never teleports!)
					map_ref.cancel_drag_placement()
				_suppress_build_press_until_ms = Time.get_ticks_msec() + 280
				if event is InputEventScreenTouch:
					_swallow_emulated_mouse_until_ms = Time.get_ticks_msec() + 280
				if get_viewport() != null:
					get_viewport().gui_release_focus()
				_refresh_all()
				get_viewport().set_input_as_handled()
				return

	# Battlefield Zoom & Pan Gestures (Wheel Zoom, 2-Finger Pinch-to-Zoom, 1-Finger / Drag-to-Pan when zoomed)
	if map_ref != null and _drag_candidate_type == "" and not _is_dragging_tower and not _is_any_blocking_overlay_visible():
		if event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP and _is_point_in_battlefield_open(event.position):
				map_ref.set_user_zoom(map_ref.user_zoom * 1.18, event.position)
				_refresh_zoom_controls()
				var now_w1: float = float(Time.get_ticks_msec()) * 0.001
				if now_w1 - _last_wheel_log_sec >= 0.6 and AnalyticsManager != null:
					_last_wheel_log_sec = now_w1
					AnalyticsManager.record_zoom_event("wheel", map_ref.user_zoom)
				get_viewport().set_input_as_handled()
				return
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and _is_point_in_battlefield_open(event.position):
				map_ref.set_user_zoom(map_ref.user_zoom / 1.18, event.position)
				_refresh_zoom_controls()
				var now_w2: float = float(Time.get_ticks_msec()) * 0.001
				if now_w2 - _last_wheel_log_sec >= 0.6 and AnalyticsManager != null:
					_last_wheel_log_sec = now_w2
					AnalyticsManager.record_zoom_event("wheel", map_ref.user_zoom)
				get_viewport().set_input_as_handled()
				return
			elif (event.button_index == MOUSE_BUTTON_MIDDLE or (event.button_index == MOUSE_BUTTON_LEFT and map_ref.user_zoom > 1.01)) and _is_point_in_battlefield_open(event.position):
				_pan_pointer_active = true
				_pan_is_middle = (event.button_index == MOUSE_BUTTON_MIDDLE)
				_pan_start_pos = event.position
				_pan_last_pos = event.position
				_is_panning_map = false
		elif event is InputEventMouseButton and not event.pressed:
			if _pan_pointer_active and (event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_MIDDLE):
				var was_panning: bool = _is_panning_map
				_pan_pointer_active = false
				_pan_is_middle = false
				_is_panning_map = false
				if was_panning:
					if AnalyticsManager != null:
						AnalyticsManager.record_zoom_event("pan", map_ref.user_zoom)
					get_viewport().set_input_as_handled()
					return
		elif event is InputEventMouseMotion and _pan_pointer_active and map_ref.user_zoom > 1.01:
			var moved: float = event.position.distance_to(_pan_start_pos)
			if not _is_panning_map and (_pan_is_middle or moved >= 12.0):
				_is_panning_map = true
			if _is_panning_map:
				map_ref.pan_by_screen_delta(event.position - _pan_last_pos)
				_pan_last_pos = event.position
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventScreenTouch:
			if event.pressed:
				if _is_point_in_battlefield_open(event.position) or not _active_touches.is_empty():
					_active_touches[event.index] = event.position
					if _active_touches.size() == 2:
						var pts: Array = _active_touches.values()
						_pinch_prev_dist = maxf(10.0, (pts[0] as Vector2).distance_to(pts[1] as Vector2))
						_pinch_prev_mid = ((pts[0] as Vector2) + (pts[1] as Vector2)) * 0.5
						_pinch_zoom_changed = false
						_pan_pointer_active = false
						_is_panning_map = false
			else:
				_active_touches.erase(event.index)
				if _active_touches.size() < 2:
					if _pinch_zoom_changed and AnalyticsManager != null:
						AnalyticsManager.record_zoom_event("pinch", map_ref.user_zoom)
					_pinch_zoom_changed = false
					_pinch_prev_dist = 0.0
		elif event is InputEventScreenDrag and _active_touches.has(event.index):
			_active_touches[event.index] = event.position
			if _active_touches.size() == 2:
				var pts2: Array = _active_touches.values()
				var p0: Vector2 = pts2[0]
				var p1: Vector2 = pts2[1]
				var cur_dist: float = maxf(10.0, p0.distance_to(p1))
				var cur_mid: Vector2 = (p0 + p1) * 0.5
				if _pinch_prev_dist > 10.0:
					var ratio: float = cur_dist / _pinch_prev_dist
					var prev_z: float = map_ref.user_zoom
					map_ref.pan_by_screen_delta(cur_mid - _pinch_prev_mid)
					map_ref.set_user_zoom(map_ref.user_zoom * ratio, cur_mid)
					if absf(map_ref.user_zoom - prev_z) >= 0.015:
						_pinch_zoom_changed = true
					_refresh_zoom_controls()
				_pinch_prev_dist = cur_dist
				_pinch_prev_mid = cur_mid
				get_viewport().set_input_as_handled()
				return

	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION and Time.get_ticks_msec() < _swallow_emulated_mouse_until_ms:
		get_viewport().set_input_as_handled()
		return

	if _drag_candidate_type != "":
		var is_emulated_drag_mouse: bool = (event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION)
		if is_emulated_drag_mouse:
			if _is_dragging_tower:
				get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseMotion or event is InputEventScreenDrag:
			var gpos: Vector2 = event.position
			var delta_v: Vector2 = gpos - _drag_start_screen_pos
			var threshold: float = 22.0 if (_drag_is_touch or _current_layout_mode == "portrait") else 10.0
			if not _is_dragging_tower and delta_v.length() >= threshold:
				# On touch devices in scrollable single-column landscape, let mostly-vertical swipes scroll smoothly!
				if _drag_is_touch and _drag_started_in_right_panel and _current_layout_mode != "portrait" and absf(delta_v.y) > absf(delta_v.x) * 1.25:
					_drag_candidate_type = ""
					_is_dragging_tower = false
					_suppress_build_press_until_ms = Time.get_ticks_msec() + 280
					if map_ref != null:
						map_ref.set_pending_build_type("")
					return
				_is_dragging_tower = true
				if map_ref != null:
					map_ref.cancel_staged_placement()
					map_ref.set_pending_build_type(_drag_candidate_type)
				if build_pad_label != null and Balance.TOWERS.has(_drag_candidate_type):
					build_pad_label.text = "DROP %s ANYWHERE OFF TRACK" % Balance.TOWERS[_drag_candidate_type]["name"].to_upper()
			if _is_dragging_tower and map_ref != null:
				map_ref.update_drag_placement(_drag_candidate_type, gpos)
				get_viewport().set_input_as_handled()
				return
		elif (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) or (event is InputEventScreenTouch and not event.pressed):
			var was_dragging: bool = _is_dragging_tower
			var was_touch_drag: bool = _drag_is_touch
			if was_dragging and map_ref != null:
				var dropped_in_shop: bool = (right_panel != null and right_panel.visible and right_panel.get_global_rect().has_point(event.position))
				if dropped_in_shop:
					map_ref.cancel_drag_placement()
					map_ref.cancel_staged_placement()
					map_ref.set_pending_build_type("")
				else:
					# Instant drop-to-place when valid; invalid/track drops stay parked in RED (no popup buttons!) so player can drag anywhere to slide off-track!
					map_ref.stage_drag_placement(_drag_candidate_type, event.position)
					if map_ref.is_staged_placement_valid():
						map_ref.confirm_staged_placement()
				_suppress_build_press_until_ms = Time.get_ticks_msec() + 280
				if was_touch_drag:
					_swallow_emulated_mouse_until_ms = Time.get_ticks_msec() + 280
				if get_viewport() != null:
					get_viewport().gui_release_focus()
				_refresh_placement_confirm_ui()
				_refresh_all()
			_drag_candidate_type = ""
			_is_dragging_tower = false
			if was_dragging:
				get_viewport().set_input_as_handled()
				return


var _hud_dirty: bool = true
var _hud_poll_accum: float = 0.0


func _mark_hud_dirty() -> void:
	_hud_dirty = true


func _mark_hud_dirty_arg1(_a = null) -> void:
	_hud_dirty = true


func _mark_hud_dirty_arg2(_a = null, _b = null) -> void:
	_hud_dirty = true


func _has_active_hud_timers() -> bool:
	if debug_panel != null and debug_panel.visible:
		return true
	if _early_call_armed_timer > 0.0:
		return true
	if _selected_tower != null and is_instance_valid(_selected_tower) and _selected_tower.current_job != null:
		return true
	if economy_ref != null and (economy_ref.refinery_job != null or economy_ref.refinery_tech_job != null):
		return true
	if time_powers_ref != null and (GameState.is_enemies_frozen or GameState.is_haste_active):
		return true
	if _inspected_enemy != null and is_instance_valid(_inspected_enemy) and _inspected_enemy.is_alive():
		return true
	return false


func _process(delta: float) -> void:
	var real_dt_all: float = delta / maxf(0.1, Engine.time_scale)
	var pause_vo_now: bool = get_tree().paused and not _vo_allow_end_overlay
	if _vo_player != null and _vo_player.playing:
		_vo_player.stream_paused = pause_vo_now
	if _vo_gap_timer > 0.0 and not pause_vo_now:
		_vo_gap_timer = maxf(0.0, _vo_gap_timer - real_dt_all)
		if _vo_gap_timer <= 0.0:
			_play_next_queued_beat()
	if not get_tree().paused:
		_pulse_accum += delta
		if _banner_timer > 0.0:
			_banner_timer = maxf(0.0, _banner_timer - delta)
			if _banner_timer <= 0.0:
				surge_banner.visible = false
		var real_dt: float = delta / maxf(0.1, Engine.time_scale)
		if _comms_cooldown > 0.0:
			_comms_cooldown = maxf(0.0, _comms_cooldown - real_dt)
		if _comms_timer > 0.0:
			_comms_timer = maxf(0.0, _comms_timer - real_dt)
			if comms_toast_panel != null:
				if _comms_timer <= 0.0:
					comms_toast_panel.visible = false
				elif _comms_timer < 0.6:
					comms_toast_panel.modulate.a = clampf(_comms_timer / 0.6, 0.0, 1.0)
		if wave_manager_ref != null and wave_manager_ref.state == WaveManager.State.SPAWNING and not GameState.mission.is_over:
			if _mid_wave_banter_timer > 0.0:
				_mid_wave_banter_timer -= real_dt
				if _mid_wave_banter_timer <= 0.0:
					if _comms_cooldown <= 0.0 and (_vo_player == null or not _vo_player.playing):
						show_chrono_comms("mid_wave", false)
						_mid_wave_banter_timer = randf_range(24.0, 36.0)
					else:
						_mid_wave_banter_timer = 5.0
	if _early_call_armed_timer > 0.0:
		_early_call_armed_timer = maxf(0.0, _early_call_armed_timer - delta)
		if _early_call_armed_timer <= 0.0:
			_hud_dirty = true

	# Event-driven HUD refresh: immediate on state signals, throttled for live clocks/cooldowns/timers
	_hud_poll_accum += delta
	var poll_interval: float = 0.16 if (GameState.is_wave_active or _has_active_hud_timers()) else 0.45
	if _hud_dirty or _hud_poll_accum >= poll_interval:
		_refresh_all()


func _refresh_all() -> void:
	_hud_dirty = false
	_hud_poll_accum = 0.0
	var m := GameState.mission
	top_status_label.text = "Lives: %d / %d" % [m.lives, Balance.PLAYER_STARTING_LIVES]
	top_status_label.visible = false # Lives now sit right beside the Citadel on the map.
	var max_w: int = wave_manager_ref.max_waves_limit if wave_manager_ref != null else WavesData.MISSION_TARGET_WAVE
	var best_w: int = maxi(GameState.get_level_best_wave(GameState.selected_map_level), int(m.stats.get("waves_completed", 0)))
	enemy_base_bar.max_value = float(max_w)
	enemy_base_bar.value = float(mini(m.wave_number, max_w))
	var c_stage: int = m.citadel_stage
	var c_tag: String = "*TIME GOD" if c_stage >= 3 else ("Stage %d" % c_stage if c_stage >= 1 else "Base")
	if _current_layout_mode == "portrait":
		enemy_base_label.text = ("ENDLESS | Best W%d | Cit:%s" % [best_w, c_tag]) if GameState.is_endless_mode else ("Best W%d | Cit:%s" % [best_w, c_tag])
	else:
		enemy_base_label.text = ("ENDLESS FREEPLAY  |  Best: W%d  |  Chrono-Citadel: %s" % [best_w, c_tag]) if GameState.is_endless_mode else ("Best: W%d  |  Chrono-Citadel: %s" % [best_w, c_tag])

	var mode_tag: String = " [SANDBOX]" if GameState.is_sandbox_mode else (" [ENDLESS]" if GameState.is_endless_mode else "")
	_refresh_zoom_controls()
	var cur_pname: String = str(GameState.get_level_cfg().get("planet_name", "Planet %d" % GameState.selected_map_level))
	if GameState.is_endless_mode:
		wave_label.text = "%s  •  Wave %d%s" % [cur_pname, m.wave_number, mode_tag]
	else:
		wave_label.text = "%s  •  Wave %d / %d%s" % [cur_pname, m.wave_number, max_w, mode_tag]
	money_label.text = "Money: $INF (SANDBOX)" if GameState.is_sandbox_mode else ("Money: $%d" % m.economy["money"])
	money_label.visible = false # Cash now sits right beside the build/upgrade buttons in RightPanel.
	research_label.visible = false # Research removed from in-wave gameplay view
	enemy_base_bar.visible = false # Top red progress bar removed
	var top_row1_ref := get_node_or_null("TopBar/VBox/Row1") as Control
	if top_row1_ref != null:
		top_row1_ref.visible = false
	var r_tier: int = GameState.get_refinery_tier()
	var r_rate: float = GameState.get_refinery_rate_per_sec()
	var owned_refs: int = int(m.economy["refineries_owned"])
	if rp_cash_label != null:
		rp_cash_label.text = "Cash: Unlimited" if GameState.is_sandbox_mode else ("Cash: $%d" % m.economy["money"])
	if rp_cash_income_label != null:
		rp_cash_income_label.text = ("+$%.2f/s" % (float(owned_refs) * r_rate)) if owned_refs > 0 else ""
		rp_cash_income_label.visible = owned_refs > 0
	if r_tier > 1:
		refineries_label.text = "Ref: %d [T%d] (+$%.2f/s)" % [
			m.economy["refineries_owned"],
			r_tier,
			float(m.economy["refineries_owned"]) * r_rate,
		]
	else:
		refineries_label.text = "Ref: %d (+$%.2f/s)" % [
			m.economy["refineries_owned"],
			float(m.economy["refineries_owned"]) * r_rate,
		]

	_refresh_speed_buttons()
	_refresh_auto_wave_button()

	var mins: int = int(GameState.mission_elapsed_seconds) / 60
	var secs: int = int(GameState.mission_elapsed_seconds) % 60
	clock_label.text = "Time: %02d:%02d (%s)" % [mins, secs, GameState.get_relative_speed_label()]

	_refresh_preview_panel()
	_refresh_wave_intel_card()
	_refresh_selection_panel()
	_refresh_manipulator_panel()
	_refresh_refinery_tech_button()
	_refresh_research_panel()
	if Balance.SURGE_ENABLED:
		_refresh_surge_bar()
	_refresh_power_buttons()
	_refresh_tower_abilities_bar()
	_refresh_refinery_button()
	_refresh_charge_button()
	_refresh_start_wave_button()
	_refresh_sandbox_ui()
	_refresh_enemy_inspector()

	if debug_panel.visible:
		_refresh_debug_overlay()


func _refresh_speed_buttons() -> void:
	var paused: bool = GameState.is_speed_paused
	var spd: float = GameState.game_speed
	speed_pause_button.modulate = Color(1.0, 0.65, 0.35) if paused else Color.WHITE
	speed_1x_button.modulate = Color(0.45, 0.95, 1.0) if (not paused and absf(spd - Balance.SPEED_OPTION_SLOW) < 0.15) else Color.WHITE
	speed_2x_button.modulate = Color(0.45, 0.95, 1.0) if (not paused and absf(spd - Balance.SPEED_OPTION_NORMAL) < 0.15) else Color.WHITE
	speed_3x_button.modulate = Color(0.45, 0.95, 1.0) if (not paused and absf(spd - Balance.SPEED_OPTION_FAST) < 0.15) else Color.WHITE
	if speed_cycle_button != null:
		if paused:
			speed_cycle_button.text = "||"
			speed_cycle_button.modulate = Color(1.0, 0.65, 0.35)
		elif absf(spd - Balance.SPEED_OPTION_SLOW) < 0.15:
			speed_cycle_button.text = "0.5x"
			speed_cycle_button.modulate = Color(0.68, 0.88, 1.0)
		elif absf(spd - Balance.SPEED_OPTION_FAST) < 0.15:
			speed_cycle_button.text = "1.5x"
			speed_cycle_button.modulate = Color(0.45, 1.0, 0.72)
		else:
			speed_cycle_button.text = "1x"
			speed_cycle_button.modulate = Color(0.45, 0.95, 1.0)


func _on_auto_wave_button_pressed() -> void:
	GameState.auto_wave_enabled = not GameState.auto_wave_enabled
	if pause_auto_wave_check != null and pause_auto_wave_check.button_pressed != GameState.auto_wave_enabled:
		pause_auto_wave_check.button_pressed = GameState.auto_wave_enabled
	GameState.save_meta_progress()
	_refresh_auto_wave_button()


func _refresh_auto_wave_button() -> void:
	if auto_wave_button == null:
		return
	auto_wave_button.text = "Auto:ON" if GameState.auto_wave_enabled else "Auto:OFF"
	auto_wave_button.modulate = Color(0.42, 0.98, 0.72) if GameState.auto_wave_enabled else Color(0.84, 0.88, 0.94)


func _refresh_surge_bar() -> void:
	var m := GameState.mission
	var win: float = surge_ref.get_surge_window() if surge_ref != null else Balance.SURGE_BASE_WINDOW
	surge_bar.max_value = win
	surge_bar.value = clampf(m.surge_timer_seconds, 0.0, win)

	var paused: bool = surge_ref.is_surge_paused() if surge_ref != null else false
	var pause_tag: String = " [PAUSED]" if paused else ""
	if _current_layout_mode == "portrait":
		surge_label.text = "SURGE: W%d (%.0fs)%s - use Time Power (+5w)" % [
			m.surge_deadline_wave,
			maxf(0.0, m.surge_timer_seconds),
			pause_tag,
		]
	else:
		surge_label.text = "SURGE DEADLINE: Start of Wave %d (%.0fs)%s - use any time power to reset (+5 waves)" % [
			m.surge_deadline_wave,
			maxf(0.0, m.surge_timer_seconds),
			pause_tag,
		]

	if m.surge_count > 0:
		var pct: int = int(round(pow(Balance.SURGE_ATTACK_SPEED_FACTOR, m.surge_count) * 100.0))
		surge_penalty_label.text = "Towers at %d%% speed - %d surge%s (for the rest of this mission)" % [
			pct,
			m.surge_count,
			"s" if m.surge_count > 1 else "",
		]
	else:
		surge_penalty_label.text = "0 surges"

	var rem: float = m.surge_timer_seconds
	if rem <= Balance.SURGE_WARNING_RED or m.wave_number + 1 >= m.surge_deadline_wave:
		var pulse: float = 0.6 + 0.4 * sin(_pulse_accum * 10.0)
		surge_bar.modulate = Color(1.0, 0.25, 0.25, pulse)
		surge_label.modulate = Color(1.0, 0.35, 0.35)
	elif rem <= Balance.SURGE_WARNING_AMBER or m.wave_number + 2 >= m.surge_deadline_wave:
		surge_bar.modulate = Color(1.0, 0.72, 0.22)
		surge_label.modulate = Color(1.0, 0.8, 0.32)
	else:
		surge_bar.modulate = Color(0.35, 0.78, 0.95)
		surge_label.modulate = Color(0.85, 0.92, 1.0)


func _refresh_tower_abilities_bar() -> void:
	if tower_abilities_bar == null or map_ref == null:
		return
	var groups: Array[Dictionary] = map_ref.get_active_ability_groups()
	var active_map: Dictionary = {}
	for g in groups:
		active_map[str(g["tower_type"])] = g
	var any_shown: bool = not groups.is_empty()
	tower_abilities_bar.visible = any_shown
	if not any_shown:
		return
	for tk in _tower_ability_buttons.keys():
		var btn: Button = _tower_ability_buttons[tk]
		if btn == null:
			continue
		if not active_map.has(tk):
			btn.visible = false
			continue
		btn.visible = true
		var g: Dictionary = active_map[tk]
		var cfg: Dictionary = g["cfg"]
		var short_n: String = str(cfg.get("short", "ACT"))
		var ready_n: int = int(g["ready"])
		var tot_n: int = int(g["total"])
		var min_cd: float = float(g["min_cd"])
		var act_rem: float = float(g["active_rem"])
		var col: Color = cfg.get("color", Color(0.42, 0.90, 1.0))
		var cnt_tag: String = (" x%d" % ready_n) if ready_n > 1 else ""
		if ready_n > 0:
			btn.text = "%s%s" % [short_n, cnt_tag]
			btn.disabled = false
			btn.modulate = Color.WHITE
			UIIcons.set_button_state_accent(btn, col, col.lightened(0.28))
		elif act_rem > 0.1:
			btn.text = "%s\nON %ds" % [short_n, int(ceil(act_rem))]
			btn.disabled = true
			btn.modulate = Color(1.0, 0.96, 0.72)
			UIIcons.set_button_state_accent(btn, col.lightened(0.20), Color(1.0, 0.96, 0.68))
		elif not GameState.is_wave_active and not GameState.is_sandbox_mode:
			btn.text = "%s\nWAVE" % short_n
			btn.disabled = true
			btn.modulate = Color(0.75, 0.80, 0.88)
			UIIcons.set_button_state_accent(btn, Color(0.32, 0.40, 0.52), Color(0.65, 0.72, 0.82))
		else:
			btn.text = "%s\n%ds" % [short_n, maxi(1, int(ceil(min_cd)))]
			btn.disabled = true
			btn.modulate = Color(0.76, 0.80, 0.86)
			UIIcons.set_button_state_accent(btn, Color(0.32, 0.40, 0.52), Color(0.65, 0.72, 0.82))
		btn.tooltip_text = "%s (%d/%d ready): %s" % [str(cfg.get("name", short_n)), ready_n, tot_n, str(cfg.get("desc", ""))]


func _refresh_power_buttons() -> void:
	if time_powers_ref == null:
		return
	var offline: bool = GameState.is_base_locked()
	var offline_str: String = _format_mmss(GameState.mission.manipulator_upgrading_remaining)
	var hive_charging: bool = GameState.is_base_charging()
	_style_power_button(rewind_button, "rewind", offline, offline_str, hive_charging)
	_style_power_button(pause_button, "pause", offline, offline_str, hive_charging)
	_style_power_button(haste_button, "haste", offline, offline_str, hive_charging)


func _style_power_button(btn: Button, power_name: String, _offline: bool, _offline_str: String, _hive_charging: bool) -> void:
	var ab: Dictionary = Balance.TIME_ABILITIES[power_name]
	var tier: int = GameState.get_ability_level(power_name)
	var tcfg: Dictionary = GameState.get_ability_tier_cfg(power_name)
	var cast_cost: int = int(ab["cast_cost"])
	var effect: String = str(tcfg.get("desc", ""))

	var money: int = GameState.mission.economy["money"]
	var badge: String = "$%d" % cast_cost
	var detail_status: String = "Ready ($%d)" % cast_cost
	if power_name == "pause" and time_powers_ref.pause_remaining > 0.0:
		badge = "%.1fs" % time_powers_ref.pause_remaining
		detail_status = "Active (%.1fs left)" % time_powers_ref.pause_remaining
	elif power_name == "haste" and time_powers_ref.haste_remaining > 0.0:
		badge = "%.1fs" % time_powers_ref.haste_remaining
		detail_status = "Active (%.1fs left)" % time_powers_ref.haste_remaining
	elif time_powers_ref.cooldowns.get(power_name, 0.0) > 0.0:
		badge = "CD %.0fs" % ceilf(time_powers_ref.cooldowns[power_name])
		detail_status = "Cooling down (%.0fs)" % ceilf(time_powers_ref.cooldowns[power_name])
	elif not GameState.is_wave_active:
		badge = "$%d" % cast_cost
		detail_status = "$%d (use during wave)" % cast_cost
	elif not GameState.is_sandbox_mode and money < cast_cost:
		badge = "$%d" % cast_cost
		detail_status = "Need $%d" % cast_cost
	elif power_name == "rewind" and not time_powers_ref.can_use_power("rewind"):
		badge = "$%d" % cast_cost
		detail_status = "No aliens on path yet"

	btn.text = badge
	btn.tooltip_text = "%s (T%d) — %s\n%s" % [str(ab["name"]), tier, detail_status, effect]
	_set_button_description(btn, "%s T%d (%s): %s" % [str(ab["name"]), tier, detail_status, effect])
	var usable: bool = time_powers_ref.can_use_power(power_name)
	btn.disabled = not usable
	if (power_name == "pause" and time_powers_ref.pause_remaining > 0.0) or (power_name == "haste" and time_powers_ref.haste_remaining > 0.0):
		btn.modulate = Color(0.45, 0.95, 1.0)
	elif usable:
		btn.modulate = Color.WHITE
	elif not GameState.is_sandbox_mode and GameState.is_wave_active and money < cast_cost:
		btn.modulate = Color(1.0, 0.62, 0.62)
	else:
		btn.modulate = Color(0.88, 0.92, 0.98)


func _format_mmss(seconds: float) -> String:
	var s: int = int(ceilf(maxf(0.0, seconds)))
	return "%d:%02d" % [s / 60, s % 60]


func _refresh_manipulator_panel() -> void:
	var m := GameState.mission
	var st: int = m.citadel_stage
	var st_lbl: String = "*TIME GOD" if st >= 3 else ("Stage %d/3" % st)
	manip_status_label.text = "Citadel %s | Frz T%d • Ovr T%d • Rew T%d" % [
		st_lbl,
		GameState.get_ability_level("pause"),
		GameState.get_ability_level("haste"),
		GameState.get_ability_level("rewind"),
	]
	manip_status_label.modulate = Color(1.0, 0.90, 0.42) if st >= 2 else Color(0.78, 0.92, 1.0)
	var nxt_c: int = base_attack_ref.get_next_citadel_cost() if base_attack_ref != null else -1
	var can_asc: bool = base_attack_ref != null and base_attack_ref.can_ascend_citadel()
	if nxt_c > 0:
		manip_upgrade_button.text = "Citadel S%d ($%d) & Abilities..." % [st + 1, nxt_c]
	else:
		manip_upgrade_button.text = "* Citadel MAX & Abilities..."
	manip_upgrade_button.disabled = GameState.mission.is_over
	manip_upgrade_button.modulate = Color(1.0, 0.94, 0.48) if can_asc else Color.WHITE
	_set_button_description(manip_upgrade_button, "Upgrade Time Abilities (T1-T5) or Ascend Chrono-Citadel into a Super-Weapon!")


func _refresh_refinery_tech_button() -> void:
	if refinery_tech_button == null or economy_ref == null:
		return
	var owned: int = int(GameState.mission.economy.get("refineries_owned", 0))
	var cur_tier: int = GameState.get_refinery_tier()
	refinery_tech_button.visible = (owned >= 1 or GameState.is_sandbox_mode or economy_ref.refinery_tech_job != null)
	if not refinery_tech_button.visible:
		return
	if economy_ref.refinery_tech_job != null:
		var phase_tag: String = "" if GameState.is_wave_active else " [in wave]"
		refinery_tech_button.text = "Refinery Tech T%d (%.1fs)%s" % [cur_tier + 1, economy_ref.refinery_tech_job.remaining_time, phase_tag]
		refinery_tech_button.disabled = true
		refinery_tech_button.modulate = Color(1.0, 0.88, 0.40)
		_set_button_description(refinery_tech_button, "Upgrading Refinery Annex tech tier (accelerated by Overclock).")
		return
	if cur_tier >= Balance.REFINERY_MAX_TIER:
		var max_cfg: Dictionary = Balance.get_refinery_tier_cfg(Balance.REFINERY_MAX_TIER)
		refinery_tech_button.text = "Refinery T4: Singularity Mint MAX"
		refinery_tech_button.disabled = true
		refinery_tech_button.modulate = Color(0.55, 0.98, 0.85)
		_set_button_description(refinery_tech_button, "MAX Tier 4: $%.2f/s per Refinery plus wave-end Bank interest (up to $%d/wave)." % [
			float(max_cfg["rate_per_sec"]),
			int(max_cfg["bank_interest_cap"]),
		])
		return
	var next_t: int = cur_tier + 1
	var tcfg: Dictionary = Balance.get_refinery_tier_cfg(next_t)
	var cost: int = int(tcfg["cost"])
	var can_upg: bool = economy_ref.can_upgrade_refinery_tier()
	refinery_tech_button.text = "Ref T%d: %s ($%d)" % [next_t, str(tcfg["name"]), cost]
	refinery_tech_button.disabled = not can_upg
	refinery_tech_button.modulate = Color.WHITE if can_upg else Color(1.0, 0.65, 0.65)
	_set_button_description(refinery_tech_button, "T%d %s ($%d): %s" % [next_t, str(tcfg["name"]), cost, str(tcfg["desc"])])


func _refresh_preview_panel() -> void:
	if wave_manager_ref == null:
		return
	var preview: Dictionary = wave_manager_ref.get_preview_data()
	var wave_num: int = preview["wave_number"]
	var max_w: int = wave_manager_ref.max_waves_limit
	var exam_title: String = str(preview.get("exam_title", ""))
	if exam_title != "":
		preview_title_label.text = "* W%d %s  •  Reward $%d" % [
			wave_num,
			exam_title,
			int(round(float(preview.get("b_dollars", 0)) * GameState.get_enemy_bounty_multiplier())),
		]
		preview_title_label.modulate = Color(1.0, 0.72, 0.32)
	elif GameState.is_endless_mode:
		preview_title_label.text = "ENDLESS WAVE %d  •  Reward ~$%d" % [
			wave_num,
			int(round(float(preview.get("b_dollars", 0)) * GameState.get_enemy_bounty_multiplier())),
		]
		preview_title_label.modulate = Color(0.86, 0.62, 1.0)
	else:
		preview_title_label.text = "WAVE %d / %d  •  Reward ~$%d" % [
			wave_num,
			max_w,
			int(round(float(preview.get("b_dollars", 0)) * GameState.get_enemy_bounty_multiplier())),
		]
		preview_title_label.modulate = Color(0.76, 0.94, 1.0)

	var counts: Dictionary = preview["counts"]
	var unit_parts: PackedStringArray = []
	for utype in ["megala_moth", "colossus", "scrap_barge_queen", "rewind_beetle", "juggernaut", "thermos_hauler", "conduit", "carrier", "freezer_moth", "rust_belcher", "mender", "stutter_hopper", "stalker", "blitzer", "brute", "rusher", "crawler"]:
		if counts.has(utype):
			var uname: String = Balance.ENEMIES[utype]["name"]
			unit_parts.append("%d %s (HP %d)" % [counts[utype], uname, GameState.get_enemy_wave_hp(utype, wave_num)])
	var counter_tags: PackedStringArray = []
	if counts.has("megala_moth"):
		counter_tags.append("5-ZONE BOSS: First=Front Wings, Last=Rear Wings, Strongest=Body")
	if counts.has("conduit"):
		counter_tags.append("SHIELD AURA: Snipe Conduit!")
	if counts.has("carrier"):
		counter_tags.append("SPLIT: AoE!")
	if counts.has("scrap_barge_queen"):
		counter_tags.append("DROP PODS: Splash+Piercing")
	if counts.has("rewind_beetle"):
		counter_tags.append("REWIND: Slow/Freeze")
	if counts.has("freezer_moth"):
		counter_tags.append("FROST: Snipe/Overclock")
	if counts.has("thermos_hauler"):
		counter_tags.append("TIME ECHO: AoE")
	if counts.has("rust_belcher"):
		counter_tags.append("RUST CLOUD: Shred/Snipe")
	if counts.has("stutter_hopper"):
		counter_tags.append("TIME-SKIP: Slow")
	if counts.has("stalker"):
		counter_tags.append("CLOAK: Time/Laser/Rng2+")
	if counts.has("mender"):
		counter_tags.append("REGEN: Decay/Shred")
	if counter_tags.is_empty():
		if counts.has("colossus") or counts.has("juggernaut"):
			counter_tags.append("BOSS: Piercing 180%")
		elif counts.has("blitzer"):
			counter_tags.append("REFL: Avoid Laser")
		elif counts.has("brute"):
			counter_tags.append("ARMORED: Piercing 150%")
	var counter_tag: String = (" [" + " | ".join(counter_tags) + "]") if not counter_tags.is_empty() else ""
	preview_body_label.text = "Incoming: " + ", ".join(unit_parts) + counter_tag

	var muts: Array = preview["active_mutations"]
	if muts.is_empty():
		preview_mutations_label.text = "Mutations: No mutations"
		preview_mutations_label.modulate = Color(0.75, 0.85, 0.95)
	else:
		var lines: PackedStringArray = ["Active Mutations (mission):"]
		var has_new: bool = false
		for item in muts:
			var prefix: String = "[NEW] " if item["is_new"] else ""
			if item["is_new"]:
				has_new = true
			lines.append("%s%s x%d - %s" % [prefix, item["label"], item["stacks"], item["effect"]])
		preview_mutations_label.text = "\n".join(lines)
		preview_mutations_label.modulate = Color(1.0, 0.78, 0.32) if has_new else Color(0.95, 0.58, 0.45)

	# Wave-clear toast banner ("Wave X cleared! (b$120)") is permanently retired.
	wave_summary_label.text = ""
	wave_summary_label.visible = false

	# Eliminate redundant plain-text wave info whenever the visual NextWaveIntelCard exists (always floating & visible)
	var intel_active: bool = (wave_intel_card != null)
	preview_title_label.visible = not intel_active
	preview_body_label.visible = not intel_active
	preview_mutations_label.visible = (not intel_active) and (not muts.is_empty())


func open_btd6_upgrade_codex(tower_type: String = "") -> void:
	if btd6_codex != null:
		btd6_codex.open_for_tower(tower_type)
		_refresh_wave_intel_card()
		_hud_dirty = true


func _set_shop_filter_mode(mode: String) -> void:
	shop_filter_mode = mode
	for fk in shop_filter_btns.keys():
		var fb: Button = shop_filter_btns[fk]
		UIIcons.apply_right_button_theme(fb, Color(0.36, 0.94, 0.62) if fk == mode else Color(0.45, 0.66, 0.90), fk == mode)
	if build_buttons_grid != null:
		build_buttons_grid.visible = (mode == "all" or mode == "base")
	if fusion_divider_lbl != null:
		fusion_divider_lbl.visible = (mode == "all" or mode == "fusion")
	if fusion_buttons_grid != null:
		fusion_buttons_grid.visible = (mode == "all" or mode == "fusion")


func _step_selected_target_mode(dir: int) -> void:
	if _selected_tower == null or not is_instance_valid(_selected_tower):
		return
	if _selected_tower.is_pure_support_tower() or _selected_tower.is_radial_time_wave():
		return
	if _selected_tower.has_method("is_drone_bay") and _selected_tower.is_drone_bay():
		_selected_tower.cycle_drone_path_mode(dir)
		if AnalyticsManager != null:
			AnalyticsManager.record_target_mode_change()
		_refresh_selection_panel()
		return
	var idx: int = Balance.TARGETING_MODES.find(_selected_tower.target_mode)
	var next_idx: int = (idx + dir + Balance.TARGETING_MODES.size()) % Balance.TARGETING_MODES.size()
	_selected_tower.set_target_mode(Balance.TARGETING_MODES[next_idx])
	if AnalyticsManager != null:
		AnalyticsManager.record_target_mode_change()
	_refresh_selection_panel()


func _refresh_btd6_shop_rail(money: int) -> void:
	var pending: String = map_ref.pending_build_type if map_ref != null else ""
	if build_pad_label != null:
		if _is_dragging_tower and _drag_candidate_type != "":
			build_pad_label.text = "DROP %s" % Balance.TOWERS[_drag_candidate_type]["name"].to_upper()
		elif map_ref != null and map_ref.has_staged_placement():
			build_pad_label.text = "DRAG TO MOVE"
		elif pending != "":
			build_pad_label.text = "TAP TO PLACE"
		else:
			build_pad_label.text = "TOWERS & FUSIONS"
	_style_build_button(build_blaster_button, "blaster", money, pending == "blaster")
	_style_build_button(build_mortar_button, "mortar", money, pending == "mortar")
	_style_build_button(build_laser_button, "laser", money, pending == "laser")
	_style_build_button(build_slow_button, "slow", money, pending == "slow")
	_style_build_button(build_railgun_button, "railgun", money, pending == "railgun")
	_style_build_button(build_annihilator_button, "annihilator", money, pending == "annihilator")
	_style_build_button(build_relay_button, "relay", money, pending == "relay")
	for fk in fusion_shop_buttons.keys():
		var fbtn: Button = fusion_shop_buttons[fk]
		if fbtn != null:
			_style_build_button(fbtn, fk, money, pending == fk)


func _refresh_selection_panel() -> void:
	var money: int = GameState.mission.economy["money"]
	var manip_box := get_node_or_null("RightPanel/Margin/VBox/Scroll/ContentVBox/ManipulatorBox") as Control
	var meta_hint := get_node_or_null("RightPanel/Margin/VBox/Scroll/ContentVBox/MetaHintLabel") as Control
	if manip_box != null:
		manip_box.visible = false
	if meta_hint != null:
		meta_hint.visible = false
	# BTD6 Layout: Right Build Rail stays live & visible even when a tower is selected!
	build_menu_box.visible = true
	tower_panel_box.visible = false
	_refresh_btd6_shop_rail(money)
	if _citadel_selected and citadel_panel_box != null:
		citadel_panel_box.visible = true
		if btd6_drawer != null:
			btd6_drawer.show_citadel()
		if combine_partner_box != null:
			combine_partner_box.visible = false
			_last_combine_list_sig = ""
		_refresh_citadel_inline_panel(money)
		return
	if citadel_panel_box != null:
		citadel_panel_box.visible = false
	if _selected_tower != null and is_instance_valid(_selected_tower):

		var cfg: Dictionary = Balance.TOWERS[_selected_tower.tower_type]
		var loc_tag: String = "Pad P%d" % (_selected_tower.pad_index + 1) if _selected_tower.pad_index >= 0 else "Tower Zone"
		var apex_hdr_tag: String = " [*T5]" if _selected_tower.apex_tier >= 2 else (" [T4]" if _selected_tower.apex_tier == 1 else "")
		tower_header_label.text = "%s%s (%s)" % [cfg["name"], apex_hdr_tag, loc_tag]
		if tower_dmg_type_btn != null:
			_selected_tower_dmg_key = _damage_type_to_icon_key(str(cfg.get("damage_type", "Normal")))
			tower_dmg_type_btn.icon = UIIcons.create_icon(_selected_tower_dmg_key)
			var td_info: Dictionary = TYPE_GUIDE_DATA.get(_selected_tower_dmg_key, {})
			tower_dmg_type_btn.tooltip_text = "%s — click for matchup guide" % str(td_info.get("title", "Damage Type"))
		if tower_cloak_eye_btn != null:
			var sees_cloaked: bool = _selected_tower.can_detect_cloaked() or (_selected_tower.is_pure_support_tower() and bool(_selected_tower.get_provided_aura().get("camo", false)))
			tower_cloak_eye_btn.visible = sees_cloaked
			tower_cloak_eye_btn.tooltip_text = ("Shares Cloak Detection — click for Cloaked guide" if _selected_tower.is_pure_support_tower() else "Detects Cloaked — click for Cloaked guide")
		var eff_dps: float = _selected_tower.get_estimated_dps()
		var eff_dmg: float = _selected_tower.get_effective_damage()
		var eff_rate: float = _selected_tower.get_effective_fire_rate()
		var eff_rng: float = _selected_tower.get_effective_range()
		var is_pure_sup: bool = _selected_tower.is_pure_support_tower()
		var is_relay_t: bool = _selected_tower.is_relay_tower()
		var linked_cnt: int = map_ref.get_relay_linked_count(_selected_tower) if (is_relay_t and map_ref != null and map_ref.has_method("get_relay_linked_count")) else 0
		if is_pure_sup:
			var prov_s: String = _selected_tower.get_provided_aura_summary()
			tower_ratings_label.text = "HUB (%d linked) | Aura %.0fpx\n%s" % [linked_cnt, _selected_tower.get_effective_aura_radius(), prov_s]
		elif _selected_tower.is_radial_time_wave():
			var w_slow_pct: int = int(round(minf(Balance.MAX_TOWER_SLOW_PCT, float(cfg.get("slow_pct", 0.25)) + _selected_tower.get_apex_mod_float("bubble_slow_add", 0.0)) * 100.0))
			var wave_txt: String = "360° Time Wave | -%d%% Slow | Rng %.0f | %.2f/s" % [w_slow_pct, eff_rng, eff_rate]
			if eff_dps > 0.05:
				wave_txt = "DPS %.1f | -%d%% Wave | Rng %.0f" % [eff_dps, w_slow_pct, eff_rng]
			if is_relay_t:
				wave_txt += "\nAURA (%d): %s" % [linked_cnt, _selected_tower.get_provided_aura_summary()]
			tower_ratings_label.text = wave_txt
		elif _selected_tower.spawner_creates_bubble():
			var bub_txt: String = "DPS %.1f | Bub %.0fpx (%.1fs) | Rng %.0f" % [
				eff_dps,
				_selected_tower.get_effective_bubble_radius(),
				float(cfg.get("bubble_duration", 3.5)) + _selected_tower.get_apex_mod_float("bubble_duration_add", 0.0),
				eff_rng,
			]
			if is_relay_t:
				bub_txt += "\nAURA (%d): %s" % [linked_cnt, _selected_tower.get_provided_aura_summary()]
			tower_ratings_label.text = bub_txt
		else:
			var gun_txt: String = "DPS %.1f | %.0f @ %.2f/s | Rng %.0f" % [
				eff_dps,
				eff_dmg,
				eff_rate,
				eff_rng,
			]
			if is_relay_t:
				gun_txt += "\nAURA (%d): %s" % [linked_cnt, _selected_tower.get_provided_aura_summary()]
			tower_ratings_label.text = gun_txt
		if _selected_tower.current_job != null:
			var kind_txt: String = "Building" if not _selected_tower.is_built else ("Combining..." if _selected_tower.current_job.kind == "tower_combine" else ("Evolving T%s..." % _selected_tower.current_job.target_key if _selected_tower.current_job.kind == "tower_apex" else ("Upgrading %s" % _selected_tower.current_job.target_key.capitalize())))
			var wave_tag: String = "" if (GameState.is_wave_active or GameState.is_sandbox_mode) else " [starts in wave]"
			tower_status_label.text = "%s: %.1f s left (cannot fire)%s" % [kind_txt, _selected_tower.current_job.remaining_time, wave_tag]
			tower_status_label.modulate = Color(1.0, 0.85, 0.35)
		else:
			var status_bits: PackedStringArray = []
			if _selected_tower.apex_tier >= 2:
				status_bits.append("Apex")
			elif _selected_tower.apex_tier == 1:
				status_bits.append("Tier 4")
			elif Balance.is_combo_tower(_selected_tower.tower_type):
				status_bits.append("Combo")
			if is_pure_sup:
				var a_cloak: String = "Shares Cloak Detection" if bool(_selected_tower.get_provided_aura().get("camo", false)) else "Shares Cloak at Lv 2"
				status_bits.append(a_cloak)
				status_bits.append("Wave Intel Active")
				tower_status_label.text = "Aura Active • %d Linked • %s" % [linked_cnt, " • ".join(status_bits)]
				tower_status_label.modulate = Color(0.38, 1.0, 0.90) if _selected_tower.apex_tier < 2 else Color(1.0, 0.90, 0.42)
			else:
				if _selected_tower.can_detect_cloaked():
					status_bits.append("Detects Cloaked")
				var buff_line: String = ""
				if _selected_tower.aura_source_count > 0 or _selected_tower.smart_targeting_active:
					buff_line = "\n[+] RELAY: %s" % _selected_tower.get_aura_buffs_summary()
				var status_tail: String = (" • " + " • ".join(status_bits)) if not status_bits.is_empty() else ""
				tower_status_label.text = "Ready%s%s" % [status_tail, buff_line]
				tower_status_label.modulate = Color(0.45, 0.98, 1.0) if (_selected_tower.apex_tier >= 2 or _selected_tower.aura_source_count > 0 or _selected_tower.smart_targeting_active) else (Color(1.0, 0.90, 0.45) if Balance.is_combo_tower(_selected_tower.tower_type) else Color(0.55, 0.95, 0.65))

		var compact_2col: bool = (_current_layout_mode == "landscape_wide")
		if is_pure_sup:
			target_mode_button.text = "AURA HUB"
			target_mode_button.disabled = true
			_set_button_description(target_mode_button, "Command Relays buff linked allies (highest aura only; never buffs other pure Relays).")
		elif _selected_tower.is_radial_time_wave():
			target_mode_button.text = "360 WAVE"
			target_mode_button.disabled = true
			_set_button_description(target_mode_button, "Pulses a radial Time Wave sphere around itself. Fuse with any weapon tower to shoot outward!")
		elif _selected_tower.has_method("is_drone_bay") and _selected_tower.is_drone_bay():
			target_mode_button.text = _selected_tower.get_drone_mode_label()
			target_mode_button.disabled = GameState.mission.is_over
			var d_cnt: int = _selected_tower.get_desired_drone_count()
			_set_button_description(target_mode_button, "Flight Path (%d Drones): Lv0 Circle/Fig-8/Line | Range Lv2 Lock Spot | Range Lv3 Pursuit." % d_cnt)
		else:
			var tlabel: String = str(Balance.TARGETING_LABELS.get(_selected_tower.target_mode, "First"))
			target_mode_button.text = tlabel.to_upper()
			target_mode_button.disabled = GameState.mission.is_over
			_set_button_description(target_mode_button, "Targeting (%s): First/Last/Strongest/Weakest/Fastest/Slowest." % tlabel)

		if is_pure_sup:
			_style_upgrade_button(upg_dmg_button, "Amp" if compact_2col else "Damage Amp", "damage", _selected_tower, money, "Boosts linked towers' damage")
			_style_upgrade_button(upg_rng_button, "Rad" if compact_2col else "Aura Radius", "range", _selected_tower, money, "Expands aura reach and ally range; Lv 2 shares Cloak detection")
			_style_upgrade_button(upg_spd_button, "Ovd" if compact_2col else "Overdrive", "fire_rate", _selected_tower, money, "Boosts linked towers' fire speed")
		elif _selected_tower.uses_decay_upgrades():
			var decay_desc: String = "Stronger Time Decay inside the radial Time Wave sphere" if _selected_tower.is_radial_time_wave() else ("Stronger Time Decay and wider Stasis Bubbles" if _selected_tower.spawner_creates_bubble() else "Stronger Time Decay damage over time")
			var decay_lbl: String = "Decay" if compact_2col else ("Wave Decay" if _selected_tower.is_radial_time_wave() else ("Decay+Rad" if _selected_tower.spawner_creates_bubble() else "Decay DoT"))
			_style_upgrade_button(upg_dmg_button, decay_lbl, "damage", _selected_tower, money, decay_desc)
			_style_upgrade_button(upg_rng_button, "Rad" if (compact_2col and _selected_tower.is_radial_time_wave()) else ("Wave Radius" if _selected_tower.is_radial_time_wave() else ("Rng" if compact_2col else "Range")), "range", _selected_tower, money, "Expands radial Time Wave sphere radius" if _selected_tower.is_radial_time_wave() else "Wider reach; Lv 2 detects Cloaked aliens and deals bonus damage to them")
			_style_upgrade_button(upg_spd_button, "Spd" if compact_2col else ("Wave Speed" if _selected_tower.is_radial_time_wave() else "Fire Rate"), "fire_rate", _selected_tower, money, "Faster radial Time Wave pulses" if _selected_tower.is_radial_time_wave() else "Faster shots per second")
		else:
			_style_upgrade_button(upg_dmg_button, "Dmg" if compact_2col else "Damage", "damage", _selected_tower, money, "Stronger damage on every hit")
			_style_upgrade_button(upg_rng_button, "Rng" if compact_2col else "Range", "range", _selected_tower, money, "Wider reach; Lv 2 detects Cloaked aliens and deals bonus damage to them")
			_style_upgrade_button(upg_spd_button, "Spd" if compact_2col else "Fire Rate", "fire_rate", _selected_tower, money, "Faster shots per second")

		if combine_button != null:
			var is_already_combo: bool = Balance.is_combo_tower(_selected_tower.tower_type)
			if not is_already_combo:
				var is_picking: bool = (map_ref != null and map_ref.combine_source_tower == _selected_tower)
				if is_picking:
					map_ref.refresh_combine_partner_badges()
				var best_q: Dictionary = map_ref.get_best_combine_quote_for(_selected_tower) if map_ref != null else {}
				var can_fuse_ready: bool = (not best_q.is_empty() and bool(best_q.get("meets_ranks", false)) and bool(best_q.get("can_afford", false)))
				# Hide Fuse button until the selected tower actually meets requirements to fuse with a partner!
				combine_button.visible = is_picking or can_fuse_ready
				if is_picking:
					if not best_q.is_empty() and bool(best_q.get("meets_ranks", false)):
						var min_c: int = int(best_q["total_cost"])
						combine_button.text = ("Cancel ($%d+)" % min_c) if compact_2col else ("Tap Tagged Tower ($%d+) - Cancel" % min_c)
						_set_button_description(combine_button, "Green = ready now. Cheapest merge: %s ($%d)." % [str(best_q["combo_name"]), min_c])
					else:
						combine_button.text = "Cancel Fuse"
						_set_button_description(combine_button, "Select a partner tower to fuse, or tap Cancel.")
					combine_button.disabled = false
					UIIcons.set_button_state_accent(combine_button, Color(1.0, 0.85, 0.30), Color(1.0, 0.94, 0.58))
				elif can_fuse_ready:
					var min_cost: int = int(best_q["total_cost"])
					combine_button.text = ("Fuse ($%d+)" % min_cost) if compact_2col else ("Fuse (from $%d)..." % min_cost)
					UIIcons.set_button_state_accent(combine_button, Color(0.38, 0.92, 0.60), Color(0.76, 1.0, 0.84))
					combine_button.disabled = not _selected_tower.can_combine()
					_set_button_description(combine_button, "Ready to fuse! Cheapest: %s ($%d). Prior upgrade dollars carry over as track credit." % [str(best_q["combo_name"]), min_cost])
				else:
					if not best_q.is_empty() and bool(best_q.get("meets_ranks", false)):
						var min_cost_hidden: int = int(best_q["total_cost"])
						combine_button.text = "Fuse (from $%d)..." % min_cost_hidden
					else:
						combine_button.text = "Fuse..."
					combine_button.disabled = true
			else:
				combine_button.visible = true
				# Tier-4 Milestone Perk -> Tier-5 APEX OVERDRIVE slot!
				if _selected_tower.apex_tier >= 2:
					var t5_done: Dictionary = Balance.get_combo_evolution_cfg(_selected_tower.tower_type, 2)
					combine_button.text = "* APEX T5 MAX"
					combine_button.disabled = true
					UIIcons.set_button_state_accent(combine_button, Color(0.40, 0.92, 1.0), Color(0.72, 0.98, 1.0))
					_set_button_description(combine_button, "* %s: %s" % [str(t5_done.get("name", "APEX")), str(t5_done.get("desc", ""))])
				elif _selected_tower.is_apex_blocked_by_map_limit():
					var t5_lim: Dictionary = _selected_tower.get_next_apex_cfg()
					combine_button.text = "APEX LIMIT (1/1)"
					combine_button.disabled = true
					UIIcons.set_button_state_accent(combine_button, Color(0.72, 0.62, 0.44), Color(0.85, 0.78, 0.64))
					_set_button_description(combine_button, "Only 1 %s Apex (%s) is allowed on the map at a time." % [str(cfg["name"]), str(t5_lim.get("name", "Apex"))])
				else:
					var next_tier: int = _selected_tower.apex_tier + 1
					var next_evo: Dictionary = _selected_tower.get_next_apex_cfg()
					var evo_name: String = str(next_evo.get("name", "Evolve"))
					var evo_cost: int = _selected_tower.get_apex_cost_effective()
					var can_evo: bool = _selected_tower.can_evolve_apex()
					if next_tier == 1:
						combine_button.text = ("T4 %s ($%d)" % [evo_name, evo_cost]) if compact_2col else ("Evolve T4: %s ($%d)" % [evo_name, evo_cost])
						UIIcons.set_button_state_accent(combine_button, Color(1.0, 0.84, 0.32) if can_evo else Color(0.65, 0.40, 0.40), Color(1.0, 0.94, 0.60) if can_evo else Color(0.86, 0.62, 0.62))
					else:
						combine_button.text = ("*T5 %s ($%d)" % [evo_name, evo_cost]) if compact_2col else ("* APEX T5: %s ($%d)" % [evo_name, evo_cost])
						UIIcons.set_button_state_accent(combine_button, Color(0.42, 0.94, 1.0) if can_evo else Color(0.65, 0.40, 0.40), Color(0.72, 0.98, 1.0) if can_evo else Color(0.86, 0.62, 0.62))
					combine_button.disabled = not can_evo
					_set_button_description(combine_button, "%s ($%d): %s" % [evo_name, evo_cost, str(next_evo.get("desc", ""))])

		var is_undo: bool = _selected_tower.can_undo_placement()
		var refund: int = _selected_tower.get_sell_refund()
		sell_button.disabled = GameState.mission.is_over
		if is_undo:
			_set_button_description(sell_button, "Undo placement for a full $%d refund while still in this build phase." % refund)
			sell_button.text = ("Undo +$%d" % refund) if compact_2col else ("Undo Placement (+$%d)" % refund)
			UIIcons.set_button_state_accent(sell_button, Color(0.36, 0.90, 0.66), Color(0.76, 1.0, 0.88))
		else:
			_set_button_description(sell_button, "Sell tower for $%d and free this pad." % refund)
			if _sell_confirm_armed:
				sell_button.text = ("CONFIRM +$%d" % refund) if compact_2col else ("CONFIRM SELL (+$%d)" % refund)
				UIIcons.set_button_state_accent(sell_button, Color(0.98, 0.42, 0.36), Color(1.0, 0.78, 0.72))
			else:
				sell_button.text = "SELL"
				UIIcons.set_button_state_accent(sell_button, Color(0.92, 0.30, 0.28), Color(1.0, 0.96, 0.94))
		_refresh_combine_partner_list()
		if btd6_drawer != null:
			btd6_drawer.refresh_for_tower(_selected_tower, tower_ratings_label.text, tower_status_label.text, tower_status_label.modulate)
	else:
		if combine_partner_box != null:
			combine_partner_box.visible = false
			_last_combine_list_sig = ""
		if btd6_drawer != null:
			btd6_drawer.hide_drawer()


func _refresh_research_panel() -> void:
	var res: int = GameState.meta_research
	var sel_lvl: int = GameState.selected_mission_level
	var sel_map: int = GameState.selected_map_level
	var map_cfg: Dictionary = Balance.LEVELS.get(sel_map, Balance.LEVELS[1])
	meta_research_status_label.text = "Persistent Meta-Research: %d R | Selected: %s (%s | Goal: Wave %d -> Endless)" % [
		res,
		map_cfg["name"],
		map_cfg["zone_type"],
		WavesData.MISSION_TARGET_WAVE,
	]
	var lvl_btns: Array[Button] = [level_1_button, level_2_button, level_3_button, level_4_button, level_5_button]
	for idx in range(lvl_btns.size()):
		if lvl_btns[idx] != null:
			var lab_lid: int = idx + 1
			var lab_cfg: Dictionary = Balance.LEVELS[lab_lid]
			lvl_btns[idx].text = "%s %s" % [str(lab_cfg["short_name"]), Balance.format_star_badge(GameState.get_level_stars(lab_lid))]
			lvl_btns[idx].modulate = Color(0.45, 0.95, 1.0) if sel_map == lab_lid else Color.WHITE

	if start_menu_overlay != null:
		if start_subtitle_label != null:
			start_subtitle_label.text = "ROCK 42 CAMPAIGN  •  STARS: %d / %d" % [
				GameState.get_total_campaign_stars(),
				GameState.get_max_campaign_stars(),
			]
		for idx in range(start_level_buttons.size()):
			var sbtn: Button = start_level_buttons[idx]
			var lid: int = idx + 1
			var lcfg: Dictionary = Balance.LEVELS[lid]
			var is_active: bool = (sel_map == lid)
			var stars_n: int = GameState.get_level_stars(lid)
			var star_badge: String = Balance.format_star_badge(stars_n)
			var bw: int = GameState.get_level_best_wave(lid)
			var best_tag: String = ("Best W%d" % bw) if bw > 0 else "Goal W40"
			sbtn.text = "%s\n%s %s" % [lcfg["short_name"], star_badge, best_tag]
			sbtn.modulate = Color(0.45, 0.98, 1.0) if is_active else Color.WHITE
		for dk in start_diff_buttons.keys():
			var dbtn: Button = start_diff_buttons[dk]
			dbtn.modulate = Color(0.45, 0.98, 1.0) if GameState.difficulty_key == dk else Color(0.76, 0.80, 0.86)
		if start_level_title_label != null:
			start_level_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var sel_bw: int = GameState.get_level_best_wave(sel_map)
			var sel_stars: String = Balance.format_star_badge(GameState.get_level_stars(sel_map))
			var bw_str: String = (" | Best W%d" % sel_bw) if sel_bw > 0 else ""
			start_level_title_label.text = "CH.%d: %s  %s%s" % [
				int(map_cfg.get("campaign_chapter", sel_map)),
				str(map_cfg["name"]).to_upper(),
				sel_stars,
				bw_str,
			]
		if start_level_desc_label != null:
			var mod_txt: String = str(map_cfg.get("modifier_label", ""))
			var diff_cfg: Dictionary = GameState.get_difficulty_cfg()
			var extra_line: String = ("\n%s  |  Difficulty: %s (%s)" % [mod_txt, str(diff_cfg["name"]), str(diff_cfg["desc"])]) if mod_txt != "" else ("\nDifficulty: %s (%s)" % [str(diff_cfg["name"]), str(diff_cfg["desc"])])
			start_level_desc_label.text = str(map_cfg["description"]) + extra_line + "\n" + ComedyLines.get_level_lore(sel_map)
		if start_meta_label != null:
			start_meta_label.text = "Persistent Meta-Research: %d R  •  Campaign Stars: %d / %d (Max %d R / mission)" % [
				res, GameState.get_total_campaign_stars(), GameState.get_max_campaign_stars(), Balance.MAX_RESEARCH_PER_MISSION
			]
		if start_play_button != null:
			start_play_button.text = "DEPLOY: %s" % str(map_cfg.get("planet_name", map_cfg["name"])).to_upper()
		if start_sandbox_button != null:
			start_sandbox_button.text = "SANDBOX (%s)" % str(map_cfg.get("planet_name", "LV %d" % sel_map)).to_upper()
	if lab_sandbox_button != null:
		lab_sandbox_button.text = "Sandbox (%s)" % str(map_cfg.get("planet_name", "Lv %d" % sel_map))

	var can_spend_now: bool = not GameState.is_wave_active and (GameState.mission.wave_number == 1 or GameState.mission.is_over)
	for key in RESEARCH_ORDER:
		var btn: Button = _research_buttons[key]
		var cfg: Dictionary = Balance.RESEARCH_NODES[key]
		var rank: int = GameState.get_research_rank(key)
		var max_rank: int = cfg["rank_costs"].size()
		var cost: int = GameState.get_next_research_cost(key)
		if rank >= max_rank or cost < 0:
			_set_button_description(btn, "MAX Rank (%d/%d): %s. %s" % [rank, max_rank, cfg["description"], ComedyLines.get_research_flavor(key)])
			btn.text = "%s [Rank %d/%d MAX]" % [cfg["name"], rank, max_rank]
			btn.disabled = true
			btn.modulate = Color(0.62, 0.95, 0.72)
		else:
			_set_button_description(btn, "Rank %d->%d (%d R): %s. %s" % [
				rank,
				rank + 1,
				cost,
				cfg["description"],
				ComedyLines.get_research_flavor(key),
			])
			btn.text = "%s [Rank %d/%d] (%d R)" % [cfg["name"], rank, max_rank, cost]
			var affordable: bool = res >= cost and can_spend_now
			btn.disabled = not affordable
			btn.modulate = Color.WHITE if affordable else Color(1.0, 0.65, 0.65)


func _fmt_cash_short(amount: int) -> String:
	if amount >= 10000:
		return "$%.0fk" % (float(amount) / 1000.0)
	if amount >= 1000:
		return "$%.1fk" % (float(amount) / 1000.0)
	return "$%d" % amount


func _refresh_charge_button() -> void:
	# Citadel upgrades removed from BottomBar: players click the Citadel building on the map directly.
	if charge_button != null:
		charge_button.visible = false
		charge_button.disabled = true


func _on_charge_button_pressed() -> void:
	if map_ref != null:
		map_ref.select_citadel()
	else:
		_on_citadel_selected()


func _refresh_refinery_button() -> void:
	if economy_ref == null:
		refinery_button.disabled = true
		return
	var is_compact_desk: bool = (_current_layout_mode == "desktop")
	if economy_ref.refinery_job != null:
		refinery_button.text = "Refinery %.0fs" % economy_ref.refinery_job.remaining_time
		refinery_button.disabled = true
		refinery_button.modulate = Color(1.0, 0.88, 0.4)
		_set_button_description(refinery_button, "Refinery under construction (%.1fs left)." % economy_ref.refinery_job.remaining_time)
		return
	var owned_refs: int = int(GameState.mission.economy.get("refineries_owned", 0))
	var r_tier: int = GameState.get_refinery_tier()
	var r_rate: float = GameState.get_refinery_rate_per_sec()
	if owned_refs >= Balance.REFINERY_MAX_OWNED:
		refinery_button.text = "Ref MAX (%d/%d)" % [owned_refs, Balance.REFINERY_MAX_OWNED]
		refinery_button.disabled = true
		refinery_button.modulate = Color(0.55, 0.96, 0.82)
		_set_button_description(refinery_button, "Max Refineries built (%d/%d), earning +$%.2f/sec during waves." % [owned_refs, Balance.REFINERY_MAX_OWNED, r_rate * float(owned_refs)])
		return
	var cost: int = economy_ref.get_next_refinery_cost()
	var affordable: bool = (GameState.is_sandbox_mode or GameState.mission.economy["money"] >= cost) and not GameState.mission.is_over
	refinery_button.text = "Refinery\n%s" % _fmt_cash_short(cost)
	refinery_button.disabled = not affordable
	refinery_button.modulate = Color.WHITE if affordable else Color(1.0, 0.65, 0.65)
	_set_button_description(refinery_button, "Build Refinery #%d ($%d): generates +$%.2f/sec during waves (Tier %d)." % [owned_refs + 1, cost, r_rate, r_tier])


func _style_build_button(btn: Button, tower_type: String, money: int, is_armed: bool = false) -> void:
	var cfg: Dictionary = Balance.TOWERS[tower_type]
	var cost: int = Balance.get_tower_buy_cost(tower_type)
	var affordable: bool = (GameState.is_sandbox_mode or money >= cost) and not GameState.mission.is_over
	var short_names := {
		"blaster": "Blaster",
		"mortar": "Mortar",
		"laser": "Laser",
		"slow": "Slow",
		"railgun": "Railgun",
		"annihilator": "Drone Bay",
		"relay": "Relay",
	}
	var disp_name: String = str(short_names.get(tower_type, ""))
	if disp_name == "":
		var parts_n: PackedStringArray = str(cfg["name"]).split(" ")
		disp_name = parts_n[0] if parts_n.size() == 1 else ("%s %s" % [parts_n[0], parts_n[1]])
		if disp_name.length() > 13:
			disp_name = parts_n[0]
	var armed_tag: String = "[ARM] " if is_armed else ""
	btn.text = "%s%s\n$%d" % [armed_tag, disp_name, cost]
	btn.disabled = not affordable
	if _armed_style_state.get(tower_type, false) != is_armed:
		_armed_style_state[tower_type] = is_armed
		var accent := Color(0.28, 0.62, 0.95)
		if Balance.is_combo_tower(tower_type):
			accent = Color(0.72, 0.50, 1.0)
		elif tower_type == "mortar":
			accent = Color(0.32, 0.78, 0.54)
		elif tower_type == "laser":
			accent = Color(0.85, 0.35, 0.82)
		elif tower_type == "slow":
			accent = Color(0.25, 0.82, 0.92)
		elif tower_type == "railgun":
			accent = Color(0.68, 0.42, 0.95)
		elif tower_type == "annihilator":
			accent = Color(1.0, 0.72, 0.25)
		elif tower_type == "relay":
			accent = Color(0.30, 0.96, 0.86)
		UIIcons.apply_right_button_theme(btn, accent, is_armed)

	var build_tag: String = (" (%ds)" % int(cfg["build_time"])) if GameState.uses_construction_timers() else ""
	var desc: String = "$%d%s %s — %s" % [cost, build_tag, str(cfg["name"]), str(cfg.get("role", ""))]
	_set_button_description(btn, desc)

	if is_armed:
		btn.modulate = Color(0.75, 0.98, 1.0)
	else:
		btn.modulate = Color.WHITE if affordable else Color(0.88, 0.60, 0.62)


func _style_upgrade_button(btn: Button, title: String, key: String, tower: TowerUnit, money: int, desc_detail: String) -> void:
	var lvl: int = int(tower.levels.get(key, 0))
	var max_allowed: int = tower.get_crosspath_max_level(key)
	var track_name: String = TowerAbilitiesData.get_track_name(tower.tower_type, key)
	var display_tier: int = clampi(lvl + 1, 1, Balance.TOWER_UPGRADE_MAX_LEVEL)
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var custom_upg_ic: ImageTexture = SpriteLibrary.get_upgrade_icon(tower.tower_type, key, display_tier, 32)
	if custom_upg_ic != null:
		btn.icon = custom_upg_ic
	elif _icons.has(key):
		btn.icon = _icons[key]

	if lvl >= Balance.TOWER_UPGRADE_MAX_LEVEL:
		var max_info: Dictionary = TowerAbilitiesData.get_tier_info(tower.tower_type, key, Balance.TOWER_UPGRADE_MAX_LEVEL)
		var max_ab_name: String = str(max_info.get("name", title))
		var max_cloak: String = " • Detects Cloaked" if (key == "range" and tower.can_detect_cloaked()) else ""
		btn.text = "%s\nMAXED%s" % [max_ab_name, max_cloak]
		btn.disabled = true
		btn.modulate = Color(1.0, 0.96, 0.72)
		UIIcons.set_button_state_accent(btn, Color(1.0, 0.84, 0.28), Color(1.0, 0.96, 0.72))
		_set_button_description(btn, "%s MAX (5/5): %s" % [max_ab_name, str(max_info.get("desc", desc_detail))])
		return

	if tower.is_upgrade_path_closed(key):
		btn.icon = null
		btn.text = "PATH CLOSED\n(5-2-0 Rule)"
		btn.disabled = true
		btn.modulate = Color(0.68, 0.56, 0.60)
		UIIcons.set_button_state_accent(btn, Color(0.44, 0.24, 0.28), Color(0.84, 0.56, 0.60))
		var lock_msg: String = "Third path locked (2 paths already active)." if max_allowed == 0 else "Secondary crosspath capped at Tier 2 once another path reaches Tier 3."
		_set_button_description(btn, "%s — PATH CLOSED: %s" % [track_name, lock_msg])
		return

	var next_info: Dictionary = TowerAbilitiesData.get_tier_info(tower.tower_type, key, lvl + 1)
	var next_ab_short: String = str(next_info.get("name", title))
	var next_ab_desc: String = str(next_info.get("desc", desc_detail))
	var cost: int = tower.get_upgrade_cost_effective(key)
	var credit: int = tower.get_upgrade_credit(key)
	var full_cost: int = tower.get_upgrade_full_cost_effective(key)
	var can_buy: bool = tower.can_start_upgrade(key)
	var cloak_suffix: String = ""
	if key == "range":
		if tower.is_pure_support_tower():
			var shares_now: bool = bool(tower.get_provided_aura().get("camo", false))
			if shares_now:
				cloak_suffix = "Shares Cloak"
			elif lvl == 1:
				cloak_suffix = "+Shares Cloak"
			elif lvl == 0:
				cloak_suffix = "Cloak Lv 2"
		elif tower.can_detect_cloaked():
			cloak_suffix = "Detects Cloaked"
		elif lvl == 1:
			cloak_suffix = "+Detects Cloaked"
		elif lvl == 0:
			cloak_suffix = "Cloak Lv 2"
	var price_tag: String = "FREE" if cost <= 0 else ("$%d" % cost)
	btn.text = ("%s\n%s • %s" % [next_ab_short, cloak_suffix, price_tag]) if cloak_suffix != "" else ("%s\n%s" % [next_ab_short, price_tag])
	btn.disabled = not can_buy
	var credit_note: String = (" (fusion credit; base $%d)" % full_cost) if credit > 0 else ""
	_set_button_description(btn, "%s — %s Lv %d/5 ($%d%s): %s" % [track_name, next_ab_short, lvl + 1, cost, credit_note, next_ab_desc])
	if can_buy:
		btn.modulate = Color.WHITE
		UIIcons.set_button_state_accent(btn, Color(0.28, 0.92, 0.44), Color(0.98, 1.0, 0.96))
	else:
		btn.modulate = Color(0.92, 0.72, 0.74)
		UIIcons.set_button_state_accent(btn, Color(0.36, 0.44, 0.56), Color(0.82, 0.86, 0.92))


func _refresh_start_wave_button() -> void:
	if wave_manager_ref == null:
		start_wave_button.disabled = true
		return
	var can_start: bool = (wave_manager_ref.state == WaveManager.State.BUILD) and not GameState.mission.is_over
	var can_early: bool = wave_manager_ref.can_call_next_wave_early()
	start_wave_button.disabled = not (can_start or can_early)
	if can_start:
		_early_call_armed_timer = 0.0
		start_wave_button.text = "START WAVE %d" % GameState.mission.wave_number
		start_wave_button.modulate = Color.WHITE
	elif can_early:
		if _early_call_armed_timer > 0.0:
			start_wave_button.text = "CONFIRM EARLY W%d?\n(+$%d)" % [GameState.mission.wave_number + 1, wave_manager_ref.get_early_call_bonus()]
			start_wave_button.modulate = Color(1.0, 0.62, 0.25)
		else:
			start_wave_button.text = "EARLY W%d (+$%d)\n(Tap 2x)" % [GameState.mission.wave_number + 1, wave_manager_ref.get_early_call_bonus()]
			start_wave_button.modulate = Color(1.0, 0.90, 0.42)
	elif wave_manager_ref.state == WaveManager.State.SPAWNING:
		start_wave_button.text = "SPAWNING..."
		start_wave_button.modulate = Color.WHITE
	elif wave_manager_ref.state == WaveManager.State.FIGHTING:
		start_wave_button.text = "WAVE IN PROGRESS"
		start_wave_button.modulate = Color.WHITE
	else:
		start_wave_button.text = "WAVE COMPLETE"
		start_wave_button.modulate = Color.WHITE


func _refresh_debug_overlay() -> void:
	var m := GameState.mission
	var active_count: int = map_ref.get_active_enemies().size() if map_ref != null else 0
	var path_len: float = map_ref.get_path_length() if map_ref != null else 0.0
	var eff_crawler_speed: float = GameState.get_effective_enemy_speed("crawler")
	var wstats: Dictionary = WavesData.compute_wave_stats(m.wave_number, GameState.get_enemy_hp_multiplier())
	var lines: PackedStringArray = [
		"[DEBUG F1]",
		"Clock: %.1f s (%.0fx) | Path: %.0f px | Active aliens: %d" % [GameState.mission_elapsed_seconds, GameState.game_speed, path_len, active_count],
		"Wave: %d (s$%d, b$%d, DPS req %d) | Lives: %d | Enemy Base: %d HP" % [m.wave_number, wstats["s_dollars"], wstats["b_dollars"], wstats["dps_needed"], m.lives, m.enemy_base_hp],
		"Money: $%d | Meta-Research: %d R | Refineries: %d" % [m.economy["money"], GameState.meta_research, m.economy["refineries_owned"]],
		"Crawler Speed: %.1f px/s (balance base: %.1f px/s)" % [eff_crawler_speed, Balance.ENEMIES["crawler"]["speed"]],
		"Surge Deadline: Wave %d (%.0fs left, %d surges) | Manip Lv%d" % [m.surge_deadline_wave, m.surge_timer_seconds, m.surge_count, m.manipulator_level],
		"Mutations: Armoured x%d | Thaw x%d | Swift x%d" % [
			m.mutations["armoured_stacks"],
			m.mutations["thaw_stacks"],
			m.mutations["swift_stacks"],
		],
		"Enemy HP mult: %.2fx | Tower atk-spd mult: %.2fx" % [
			GameState.get_enemy_hp_multiplier(),
			GameState.get_tower_attack_speed_multiplier(),
		],
	]
	debug_label.text = "\n".join(lines)


func _activate_power(power_name: String) -> void:
	if time_powers_ref != null:
		time_powers_ref.activate_power(power_name)
		_refresh_all()


func _on_manip_upgrade_pressed() -> void:
	if map_ref != null:
		map_ref.select_citadel()
	else:
		_on_citadel_selected()


func _on_surge_banner_triggered(banner_text: String) -> void:
	surge_banner_label.text = banner_text
	surge_banner.visible = true
	_banner_timer = 3.5
	show_chrono_comms("surge", true)


func _on_event_logged(message: String) -> void:
	_event_feed.push_front(message)
	if _event_feed.size() > 5:
		_event_feed.resize(5)
	event_feed_label.text = "Events: " + "  |  ".join(_event_feed)
	if message.begins_with("* ALIEN RIFT SURGE"):
		show_chrono_comms("rift_surge", true)
	elif message.contains("Combined into") or message.contains("COMBINED:") or message.contains("MERGED:"):
		trigger_guide_beat("first_combine")
		var beats: Dictionary = GameState.mission.seen_radio_beats
		if (message.contains("Rail") or message.contains("Paradox") or message.contains("Singularity")) and not beats.get("absurd_combo_railgun", false):
			beats["absurd_combo_railgun"] = true
			show_chrono_comms("absurd_combo_railgun", true)
		elif (message.contains("Gravity") or message.contains("Stasis") or message.contains("Singularity Mortar")) and not beats.get("absurd_combo_mortar", false):
			beats["absurd_combo_mortar"] = true
			show_chrono_comms("absurd_combo_mortar", true)
		elif (message.contains("Twin-Gauss") or message.contains("Obliterator") or message.contains("Annihilator")) and not beats.get("absurd_combo_annihilator", false):
			beats["absurd_combo_annihilator"] = true
			show_chrono_comms("absurd_combo_annihilator", true)
		else:
			show_chrono_comms("combine", true)
	elif message.begins_with("* APEX T5"):
		show_chrono_comms("apex_t5", true)
	elif message.begins_with("TIER 4 EVOLVED"):
		show_chrono_comms("apex_t4", true)
	elif message.begins_with("Close call!"):
		show_chrono_comms("close_call", false)
	elif message.begins_with("Sold "):
		show_chrono_comms("sell", false)
	elif message.contains("Refinery") and message.contains("Tier"):
		show_chrono_comms("refinery_tech", false)
	elif message.contains("Refinery") and message.contains("built"):
		show_chrono_comms("refinery", false)


func _on_refinery_button_pressed() -> void:
	if economy_ref != null:
		economy_ref.start_build_refinery()
		_refresh_all()


func _on_refinery_tech_pressed() -> void:
	if economy_ref != null:
		economy_ref.start_upgrade_refinery_tier()
		_refresh_all()


func _build_tower(tower_type: String) -> void:
	if map_ref == null:
		return
	if Time.get_ticks_msec() < _suppress_build_press_until_ms:
		return
	if get_viewport() != null:
		get_viewport().gui_release_focus()
	map_ref.cancel_staged_placement()
	if _selected_pad_idx >= 0 and _selected_pad_idx < map_ref.pad_occupancy.size() and map_ref.pad_occupancy[_selected_pad_idx] == null:
		map_ref.build_tower_on_pad(_selected_pad_idx, tower_type)
	elif map_ref.selected_drop_pos.x >= 0.0:
		var built: TowerUnit = map_ref.build_tower_in_zone(map_ref.selected_drop_pos, tower_type, map_ref.selected_zone_index)
		if built != null:
			map_ref.selected_drop_pos = Vector2(-1.0, -1.0)
	else:
		if map_ref.pending_build_type == tower_type:
			map_ref.set_pending_build_type("")
		else:
			map_ref.set_pending_build_type(tower_type)
		_refresh_selection_panel()


func _set_preview_type(tower_type: String) -> void:
	if map_ref != null:
		map_ref.set_preview_tower_type(tower_type)


func _upgrade_selected(stat_key: String) -> void:
	if _selected_tower != null and is_instance_valid(_selected_tower):
		_sell_confirm_armed = false
		_selected_tower.start_upgrade(stat_key)
		_refresh_all()


func _on_sell_pressed() -> void:
	if _selected_tower == null or not is_instance_valid(_selected_tower):
		return
	if _selected_tower.can_undo_placement():
		_sell_confirm_armed = false
		if map_ref != null:
			map_ref.sell_tower(_selected_tower)
		return
	if not _sell_confirm_armed:
		_sell_confirm_armed = true
		_refresh_selection_panel()
		return
	_sell_confirm_armed = false
	if map_ref != null:
		map_ref.sell_tower(_selected_tower)


func _get_combo_synergy_tag(combo_key: String) -> String:
	match combo_key:
		"blaster+blaster": return "Armor-Crack DPS"
		"mortar+mortar": return "3x MIRV Splash"
		"laser+laser": return "Ramp + Chain"
		"slow+slow": return "Wide 40% Bubble"
		"railgun+railgun": return "3x Pierce Sniper"
		"annihilator+annihilator": return "Boss Assassin"
		"blaster+mortar": return "No-Blindspot Flak"
		"blaster+laser": return "Smart All-Armor"
		"blaster+slow": return "Fast Slow Bubble"
		"blaster+railgun": return "Fast Time Rifle"
		"blaster+annihilator": return "Rapid Boss Shred"
		"mortar+laser": return "Plasma Horde AoE"
		"mortar+slow": return "Cryo AoE Bubble"
		"mortar+railgun": return "Cross-Map AoE+Slow"
		"mortar+annihilator": return "Boss+Splash Siege"
		"laser+slow": return "Burn+Slow Bubble"
		"laser+railgun": return "290px Time Lance"
		"laser+annihilator": return "Armor-Melt +30%"
		"slow+railgun": return "Sniper + 55% Bubble"
		"slow+annihilator": return "Boss-Lock Bubble"
		"railgun+annihilator": return "Apex Boss Killer"
		"relay+relay": return "Master Aura + -10% $"
		"blaster+relay": return "Fire-Rate Hub"
		"mortar+relay": return "Flare Mark + Blast Aura"
		"laser+relay": return "Cloak Reveal + Dmg Hub"
		"slow+relay": return "Slow Foes + Haste Allies"
		"railgun+relay": return "Boss +20% Mark + Rng"
		"annihilator+relay": return "Dmg + Armor-Pen Hub"
		_: return "Combo"


func _refresh_combine_partner_list() -> void:
	if combine_partner_box == null:
		return
	var show_picker: bool = (
		_selected_tower != null
		and is_instance_valid(_selected_tower)
		and not Balance.is_combo_tower(_selected_tower.tower_type)
		and map_ref != null
		and map_ref.combine_source_tower == _selected_tower
	)
	if not show_picker:
		combine_partner_box.visible = false
		_last_combine_list_sig = ""
		return

	var money: int = int(GameState.mission.economy.get("money", 0))
	var entries: Array[Dictionary] = []
	for t in map_ref.get_all_towers():
		if t == _selected_tower or not t.can_combine():
			continue
		var q: Dictionary = map_ref.get_two_tower_combine_quote(_selected_tower, t)
		if q.is_empty():
			continue
		entries.append({"tower": t, "quote": q})

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var qa: Dictionary = a["quote"]
		var qb: Dictionary = b["quote"]
		var ra: int = (2 if (bool(qa["meets_ranks"]) and bool(qa["can_afford"])) else (1 if bool(qa["meets_ranks"]) else 0))
		var rb: int = (2 if (bool(qb["meets_ranks"]) and bool(qb["can_afford"])) else (1 if bool(qb["meets_ranks"]) else 0))
		if ra != rb:
			return ra > rb
		return int(qa["total_cost"]) < int(qb["total_cost"])
	)

	var sig_parts: PackedStringArray = [str(_selected_tower.tower_id), str(money), _current_layout_mode]
	for e in entries:
		var pt: TowerUnit = e["tower"]
		var q: Dictionary = e["quote"]
		sig_parts.append("%d:%s:%d:%s:%s" % [pt.tower_id, str(q["combo_key"]), int(q["total_cost"]), str(q["meets_ranks"]), str(q["can_afford"])])
	var new_sig: String = "|".join(sig_parts)
	combine_partner_box.visible = true
	if new_sig == _last_combine_list_sig:
		return
	_last_combine_list_sig = new_sig

	for ch in combine_partner_box.get_children():
		ch.queue_free()

	var is_port: bool = (_current_layout_mode == "portrait")
	var is_wide: bool = (_current_layout_mode == "landscape_wide")
	var hdr := Label.new()
	hdr.text = "TAP A PARTNER BELOW (OR ON MAP) TO FUSE:"
	hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr.add_theme_font_size_override("font_size", 18 if is_port else (12 if is_wide else 11))
	hdr.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
	combine_partner_box.add_child(hdr)

	if entries.is_empty():
		var empty_l := Label.new()
		empty_l.text = "No other built base tower on map yet. Build a 2nd base tower OR drag any tower from the shop onto this one!"
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_l.add_theme_font_size_override("font_size", 17 if is_port else 11)
		empty_l.add_theme_color_override("font_color", Color(0.86, 0.92, 0.98))
		combine_partner_box.add_child(empty_l)
		return

	var btn_h: float = 76.0 if is_port else (46.0 if is_wide else 34.0)
	var btn_fs: int = 19 if is_port else (13 if is_wide else 11)
	for e in entries:
		var partner_t: TowerUnit = e["tower"]
		var q: Dictionary = e["quote"]
		var combo_key: String = str(q["combo_key"])
		var combo_name: String = str(q["combo_name"])
		var total_c: int = int(q["total_cost"])
		var meets: bool = bool(q["meets_ranks"])
		var afford: bool = bool(q["can_afford"])
		var p_btn := Button.new()
		p_btn.name = "CombinePartnerBtn_%d" % partner_t.tower_id
		p_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_btn.custom_minimum_size = Vector2(0.0, btn_h)
		p_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		p_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_btn.add_theme_font_size_override("font_size", btn_fs)
		var c_icon: ImageTexture = SpriteLibrary.get_ui_badge_icon(combo_key, 34)
		if c_icon != null:
			p_btn.icon = c_icon
		var syn_tag: String = _get_combo_synergy_tag(combo_key)
		if meets and afford:
			p_btn.text = "FUSE $%d  ->  %s [%s]" % [total_c, combo_name, syn_tag]
			UIIcons.apply_right_button_theme(p_btn, Color(0.32, 0.98, 0.62), true)
			p_btn.modulate = Color(0.75, 1.0, 0.84)
		elif meets:
			p_btn.text = "NEED $%d  ->  %s [%s] (short $%d)" % [total_c, combo_name, syn_tag, int(q["shortfall"])]
			UIIcons.apply_right_button_theme(p_btn, Color(0.98, 0.42, 0.38), false)
			p_btn.modulate = Color(1.0, 0.78, 0.75)
		else:
			p_btn.text = "%d/%d RANKS  ->  %s [%s] ($%d)" % [int(q["combined_ranks"]), Balance.COMBINE_MIN_TOTAL_RANKS, combo_name, syn_tag, total_c]
			UIIcons.apply_right_button_theme(p_btn, Color(0.96, 0.76, 0.30), false)
			p_btn.modulate = Color(1.0, 0.90, 0.66)
		p_btn.pressed.connect(func() -> void:
			if _selected_tower != null and is_instance_valid(_selected_tower) and is_instance_valid(partner_t) and map_ref != null:
				map_ref.combine_two_towers(_selected_tower, partner_t)
				_refresh_all()
		)
		combine_partner_box.add_child(p_btn)


func _on_combine_button_pressed() -> void:
	if _selected_tower == null or not is_instance_valid(_selected_tower) or map_ref == null:
		return
	if Balance.is_combo_tower(_selected_tower.tower_type):
		if _selected_tower.start_apex_evolution():
			_refresh_all()
		return
	if map_ref.combine_source_tower == _selected_tower:
		map_ref.cancel_combine_partner_pick()
		_refresh_selection_panel()
		return
	var partner_count: int = map_ref.start_combine_partner_pick(_selected_tower)
	if partner_count == 0:
		var best_q: Dictionary = map_ref.get_best_combine_quote_for(_selected_tower)
		var best_sum: int = int(best_q.get("combined_ranks", _selected_tower.get_total_upgrade_ranks()))
		if not GameState.is_sandbox_mode and Balance.COMBINE_MIN_TOTAL_RANKS > 0 and best_sum < Balance.COMBINE_MIN_TOTAL_RANKS:
			map_ref.spawn_floater(_selected_tower.position + Vector2(-62.0, -32.0), "NEED %d+ COMBINED RANKS (%d/%d)!" % [Balance.COMBINE_MIN_TOTAL_RANKS, best_sum, Balance.COMBINE_MIN_TOTAL_RANKS], Color(1.0, 0.72, 0.32))
			GameState.event_logged.emit("Upgrade base towers to %d+ combined ranks (%d/%d) before fusing!" % [Balance.COMBINE_MIN_TOTAL_RANKS, best_sum, Balance.COMBINE_MIN_TOTAL_RANKS])
		else:
			map_ref.spawn_floater(_selected_tower.position + Vector2(-66.0, -32.0), "BUILD ANOTHER BASE TOWER OR DRAG SHOP!", Color(1.0, 0.84, 0.42))
			GameState.event_logged.emit("Drag any shop tower onto this tower OR build another base tower to combine!")
	else:
		var best_q2: Dictionary = map_ref.get_best_combine_quote_for(_selected_tower)
		var min_c: int = int(best_q2.get("total_cost", 0))
		var aff_str: String = "Tap a GREEN tag to fuse now!" if bool(best_q2.get("can_afford", false)) else ("Need $%d+ to fuse (red tags show cost)!" % min_c)
		GameState.event_logged.emit("Combine costs shown over %d partner(s) — %s" % [partner_count, aff_str])
	_refresh_selection_panel()


func _toggle_sandbox_panel() -> void:
	if not GameState.is_sandbox_mode:
		return
	if sandbox_panel != null:
		sandbox_panel.visible = not sandbox_panel.visible
		_refresh_sandbox_ui()


func _adjust_sandbox_wave(delta_w: int) -> void:
	_sandbox_selected_wave = clampi(_sandbox_selected_wave + delta_w, 1, 45)
	_refresh_sandbox_ui()


func _on_sandbox_run_wave_pressed() -> void:
	if wave_manager_ref != null:
		wave_manager_ref.start_sandbox_wave(_sandbox_selected_wave)
		_refresh_all()


func _refresh_sandbox_ui() -> void:
	var in_sb: bool = GameState.is_sandbox_mode
	if sandbox_toggle_button != null:
		sandbox_toggle_button.visible = in_sb
	if sandbox_panel == null:
		return
	if not in_sb:
		sandbox_panel.visible = false
		return
	if not sandbox_panel.visible and sandbox_toggle_button != null and sandbox_toggle_button.visible:
		# Keep visible by default on first entry to sandbox unless manually hidden
		pass
	if sandbox_body_box != null:
		sandbox_body_box.visible = not _sandbox_collapsed
	if sandbox_collapse_button != null:
		sandbox_collapse_button.text = "+" if _sandbox_collapsed else "-"
	if sandbox_fast_build_button != null:
		sandbox_fast_build_button.text = "Instant: ON" if GameState.sandbox_instant_build else "Instant: OFF"
		sandbox_fast_build_button.modulate = Color(0.45, 1.0, 0.72) if GameState.sandbox_instant_build else Color(0.88, 0.88, 0.92)
	if sandbox_wave_label != null:
		sandbox_wave_label.text = "Wave: %d" % _sandbox_selected_wave
	if sandbox_qty_button != null:
		sandbox_qty_button.text = "Spawn Qty: x%d" % _sandbox_spawn_qty
	sandbox_panel.size = Vector2(304.0, 38.0 if _sandbox_collapsed else 290.0)


func _on_enemy_inspected(enemy: EnemyUnit) -> void:
	_inspected_enemy = enemy
	if enemy != null and AnalyticsManager != null:
		AnalyticsManager.record_feature_used("enemies_inspected")
	_refresh_enemy_inspector()


func _refresh_enemy_inspector() -> void:
	if enemy_inspector_panel == null or enemy_inspector_label == null:
		return
	if _inspected_enemy == null or not is_instance_valid(_inspected_enemy) or not _inspected_enemy.is_alive():
		_inspected_enemy = null
		enemy_inspector_panel.visible = false
		return
	var cfg: Dictionary = Balance.ENEMIES.get(_inspected_enemy.enemy_type, {})
	var ename: String = str(cfg.get("name", _inspected_enemy.enemy_type.capitalize()))
	var armour: String = _inspected_enemy.armour_label
	var best_tip: String = "Laser 150%"
	if _inspected_enemy.enemy_type == "stalker":
		best_tip = "Time/Laser/Rng Lv2+ reveals Cloak!"
	elif _inspected_enemy.enemy_type == "mender":
		best_tip = "Normal 150% / Laser 135% | Resists Time 30% | Shred/Burn blocks Regen!"
	elif _inspected_enemy.enemy_type == "colossus":
		best_tip = "Piercing 128% / Laser 115% | Resists Time 36% | Shred/Burn stops 2.5%/s Regen!"
	elif _inspected_enemy.enemy_type == "carrier":
		best_tip = "Piercing 150% + AoE for 6-unit Split!"
	elif _inspected_enemy.enemy_type == "conduit":
		best_tip = "SNIPE FIRST! Shields allies -35% dmg"
	elif armour.contains("Armored") and armour.contains("Mutated"):
		best_tip = "Piercing 128% | Laser 115% | Resists Time"
	elif armour.contains("Armored") and armour.contains("Reflective"):
		best_tip = "Piercing 180% | Time 150%"
	elif armour.contains("Mutated"):
		best_tip = "Normal 150% | Laser 135% | Avoid Time (30%)"
	elif armour.contains("Reflective"):
		best_tip = "Time 150% | Avoid Laser"
	elif armour.contains("Armored"):
		best_tip = "Piercing 150%"
	var statuses: PackedStringArray = []
	if _inspected_enemy.is_effectively_cloaked():
		statuses.append("CLOAKED")
	elif _inspected_enemy.is_cloaked_type:
		statuses.append("Revealed")
	if _inspected_enemy.regen_pct_per_sec > 0.0:
		if _inspected_enemy.regen_suppressed_timer > 0.0 or _inspected_enemy.decay_ticks_remaining > 0 or _inspected_enemy.armor_shred_stacks > 0:
			statuses.append("Regen Blocked")
		else:
			statuses.append("Regen +%.1f%%/s" % (_inspected_enemy.regen_pct_per_sec * 100.0))
	if _inspected_enemy.is_shielded_by_conduit():
		statuses.append("Aegis -%d%% Dmg" % int(round(_inspected_enemy._cached_conduit_reduction * 100.0)))
	if _inspected_enemy.rift_mutation_tier > 0:
		var r_desc: PackedStringArray = ["RIFT T%d (%s)" % [_inspected_enemy.rift_mutation_tier, _inspected_enemy.rift_mutation_title]]
		if _inspected_enemy.rift_dr_pct >= 0.05:
			r_desc.append("%d%% DR" % int(round(_inspected_enemy.rift_dr_pct * 100.0)))
		if _inspected_enemy.rift_speed_mult >= 1.08:
			r_desc.append("%.2fx Spd" % _inspected_enemy.rift_speed_mult)
		statuses.append(" ".join(r_desc))
	if _inspected_enemy.damage_mark_timer > 0.0 and _inspected_enemy.damage_mark_pct > 0.0:
		statuses.append("Marked +%d%%" % int(round(_inspected_enemy.damage_mark_pct * 100.0)))
	if _inspected_enemy.splash_mark_timer > 0.0 and _inspected_enemy.splash_mark_pct > 0.0:
		statuses.append("Flared +%d%% AoE" % int(round(_inspected_enemy.splash_mark_pct * 100.0)))
	if _inspected_enemy.stun_remaining > 0.0:
		statuses.append("STUNNED")
	if _inspected_enemy.slow_remaining > 0.0 and _inspected_enemy.slow_pct > 0.0:
		statuses.append("Slow %d%%" % int(round(_inspected_enemy.slow_pct * 100.0)))
	if _inspected_enemy.decay_ticks_remaining > 0 and _inspected_enemy.decay_base_pct > 0.0:
		statuses.append("Decay %.0f/s" % _inspected_enemy.decay_base_pct)
	if _inspected_enemy.armor_shred_timer > 0.0 and _inspected_enemy.armor_shred_stacks > 0:
		statuses.append("Shred +%d%%" % (_inspected_enemy.armor_shred_stacks * 10))
	var status_str: String = ", ".join(statuses) if not statuses.is_empty() else "None"
	var cur_spd: float = _inspected_enemy.get_current_move_speed()
	enemy_inspector_label.text = "%s [%s]\nHP: %d / %d  |  Spd: %.0f px/s\nCounter: %s\nStatus: %s\n\"%s\"" % [
		ename,
		armour,
		int(ceil(_inspected_enemy.hp)),
		int(round(_inspected_enemy.max_hp)),
		cur_spd,
		best_tip,
		status_str,
		ComedyLines.get_enemy_flavor(_inspected_enemy.enemy_type),
	]
	enemy_inspector_panel.visible = true
	_reposition_comms_toast()


func _on_pad_selected(pad_idx: int) -> void:
	_citadel_selected = false
	_selected_pad_idx = pad_idx
	_selected_tower = null
	_hovered_button = null
	_tapped_info_button = null
	_sell_confirm_armed = false
	_refresh_selection_panel()
	_refresh_hover_info()


func _on_tower_selected(tower: TowerUnit) -> void:
	_citadel_selected = false
	_selected_tower = tower
	_selected_pad_idx = tower.pad_index
	_hovered_button = null
	_tapped_info_button = null
	_sell_confirm_armed = false
	if _right_scroll != null:
		_right_scroll.scroll_vertical = 0
	_refresh_selection_panel()
	_refresh_hover_info()
	_schedule_ui_bounds_audit("tower_selected")


func _toggle_debug_panel() -> void:
	debug_panel.visible = not debug_panel.visible
	_refresh_all()


func _on_cycle_target_mode_pressed() -> void:
	if _selected_tower != null and is_instance_valid(_selected_tower):
		if _selected_tower.has_method("is_drone_bay") and _selected_tower.is_drone_bay():
			var new_dmode: String = _selected_tower.cycle_drone_path_mode(1)
			if AnalyticsManager != null:
				AnalyticsManager.record_feature_used("target_mode_changes")
			GameState.event_logged.emit("%s flight path -> %s" % [Balance.TOWERS[_selected_tower.tower_type]["name"], new_dmode.to_upper()])
			_refresh_selection_panel()
			return
		var new_mode: String = _selected_tower.cycle_target_mode()
		if AnalyticsManager != null:
			AnalyticsManager.record_feature_used("target_mode_changes")
		var tlabel: String = str(Balance.TARGETING_LABELS.get(new_mode, "First"))
		GameState.event_logged.emit("%s (P%d) target -> %s" % [
			Balance.TOWERS[_selected_tower.tower_type]["name"],
			_selected_tower.pad_index + 1,
			tlabel,
		])
		_refresh_selection_panel()


func _on_download_button_pressed() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if (window.ttdOpenDownloads) window.ttdOpenDownloads();")
	else:
		GameState.event_logged.emit("Downloads & PWA Install: https://toxicw8st.github.io/time-defense/")


func _toggle_fullscreen() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if (window.ttdToggleLandscapeFullscreen) window.ttdToggleLandscapeFullscreen();")
		return
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _get_effective_viewport_size() -> Vector2:
	if get_viewport() == null:
		return Vector2(Balance.VIEWPORT_WIDTH, Balance.VIEWPORT_HEIGHT)
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	# Headless DisplayServer uses a square 1280x1280 dummy framebuffer under stretch/aspect="expand"
	if DisplayServer.get_name() == "headless" and is_equal_approx(vp_size.x, 1280.0) and is_equal_approx(vp_size.y, 1280.0):
		return Vector2(1280.0, 720.0)
	return vp_size


func _on_viewport_size_changed() -> void:
	apply_responsive_layout(_get_effective_viewport_size())


func _apply_bar_safe_margins(bar: PanelContainer, pad_x: float) -> void:
	if bar == null:
		return
	# Transparent floating HUD container over the battlefield (opaque pills hold individual controls)
	var sb := StyleBoxEmpty.new()
	sb.content_margin_left = 8.0 + pad_x
	sb.content_margin_right = 8.0 + pad_x
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	bar.add_theme_stylebox_override("panel", sb)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _set_bottom_button_widths(scale_mult: float, btn_height: float = 44.0, font_sz: int = 10, portrait_grid: bool = false) -> void:
	if bottom_spacer != null:
		bottom_spacer.visible = not portrait_grid
	var icon_w: float = 0.0 if portrait_grid else roundf(84.0 * scale_mult)
	for pbtn in [rewind_button, pause_button, haste_button]:
		if pbtn != null:
			pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL if portrait_grid else Control.SIZE_SHRINK_BEGIN
			pbtn.custom_minimum_size = Vector2(icon_w, btn_height)
			pbtn.add_theme_font_size_override("font_size", font_sz)
	if start_wave_button != null:
		start_wave_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if portrait_grid else Control.SIZE_SHRINK_END
		start_wave_button.custom_minimum_size = Vector2(0.0 if portrait_grid else roundf(180.0 * scale_mult), btn_height)
		start_wave_button.add_theme_font_size_override("font_size", font_sz + (2 if portrait_grid else 1))


func _scale_overlay_typography(ctrl: Node, is_portrait: bool) -> void:
	if ctrl == null:
		return
	if ctrl is BaseButton:
		var b: BaseButton = ctrl as BaseButton
		if not b.has_meta("_base_min_h"):
			b.set_meta("_base_min_h", b.custom_minimum_size.y)
			b.set_meta("_base_fs", b.get_theme_font_size("font_size") if b.has_theme_font_size_override("font_size") else 12)
		var bh: float = float(b.get_meta("_base_min_h"))
		var bfs: int = int(b.get_meta("_base_fs"))
		b.custom_minimum_size.y = maxf(68.0, bh * 1.65) if is_portrait else bh
		b.add_theme_font_size_override("font_size", maxi(20, int(round(float(bfs) * 1.75))) if is_portrait else bfs)
	elif ctrl is Label:
		var l: Label = ctrl as Label
		if not l.has_meta("_base_fs"):
			l.set_meta("_base_fs", l.get_theme_font_size("font_size") if l.has_theme_font_size_override("font_size") else 12)
		var lfs: int = int(l.get_meta("_base_fs"))
		l.add_theme_font_size_override("font_size", maxi(20, int(round(float(lfs) * 1.75))) if is_portrait else lfs)
	elif ctrl is LineEdit:
		var le: LineEdit = ctrl as LineEdit
		if not le.has_meta("_base_min_h"):
			le.set_meta("_base_min_h", le.custom_minimum_size.y)
		le.custom_minimum_size.y = 62.0 if is_portrait else float(le.get_meta("_base_min_h"))
		le.add_theme_font_size_override("font_size", 22 if is_portrait else 12)
	for ch in ctrl.get_children():
		_scale_overlay_typography(ch, is_portrait)


func _apply_responsive_ergonomics(mode: String) -> void:
	_current_layout_mode = mode
	var is_port: bool = (mode == "portrait")
	var is_wide: bool = (mode == "landscape_wide")

	# Streamlined TopBar: single sleek row on Desktop/Landscape, 2 crisp rows on Portrait (Row 1 red bar hidden!)
	var top_lbl_fs: int = 20 if is_port else (12 if is_wide else 12)
	var base_lbl_fs: int = 18 if is_port else (12 if is_wide else 11)
	var top_btn_h: float = 48.0 if is_port else (34.0 if is_wide else 28.0)
	var top_btn_fs: int = 17 if is_port else (12 if is_wide else 11)
	var speed_box_hbox := speed_pause_button.get_parent() as HBoxContainer if speed_pause_button != null else null
	if speed_box_hbox != null:
		speed_box_hbox.add_theme_constant_override("separation", 6 if is_port else 4)
	for lbl in [top_status_label, wave_label, money_label, research_label, refineries_label, clock_label]:
		if lbl != null:
			lbl.add_theme_font_size_override("font_size", top_lbl_fs)
	if enemy_base_label != null:
		enemy_base_label.add_theme_font_size_override("font_size", base_lbl_fs)
		enemy_base_label.clip_text = is_port
	var top_row2 := get_node_or_null("TopBar/VBox/Row2") as HBoxContainer
	var speed_box := speed_pause_button.get_parent() as Control if speed_pause_button != null else null
	var right_parent: HBoxContainer = top_right_box if top_right_box != null else top_row2
	if top_controls_row != null and right_parent != null:
		var ctrl_items: Array[Control] = []
		if speed_box != null:
			ctrl_items.append(speed_box)
		for b in [auto_wave_button, top_recipes_button, menu_button, sandbox_toggle_button, debug_button, download_button]:
			if b != null:
				ctrl_items.append(b)
		if is_port:
			if top_controls_pill != null:
				top_controls_pill.visible = true
			top_controls_row.visible = true
			for ci in ctrl_items:
				if ci.get_parent() != top_controls_row:
					ci.reparent(top_controls_row)
				ci.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			if top_controls_pill != null:
				top_controls_pill.visible = false
			top_controls_row.visible = false
			for ci in ctrl_items:
				if ci.get_parent() != right_parent:
					ci.reparent(right_parent)
				ci.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			if clock_label != null and clock_label.get_parent() == right_parent:
				right_parent.move_child(clock_label, right_parent.get_child_count() - 1)
	for tb in [speed_cycle_button, auto_wave_button, top_recipes_button, menu_button, debug_button, download_button, sandbox_toggle_button]:
		if tb != null:
			tb.custom_minimum_size.y = top_btn_h
			tb.add_theme_font_size_override("font_size", top_btn_fs)
	if is_port:
		if speed_cycle_button != null:
			speed_cycle_button.custom_minimum_size.x = 96.0
			speed_cycle_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if auto_wave_button != null:
			auto_wave_button.custom_minimum_size.x = 0.0
		if top_recipes_button != null:
			top_recipes_button.custom_minimum_size.x = 74.0
		if menu_button != null:
			menu_button.custom_minimum_size.x = 74.0
		debug_button.custom_minimum_size.x = 0.0
		download_button.custom_minimum_size.x = 0.0
		if sandbox_toggle_button != null:
			sandbox_toggle_button.custom_minimum_size.x = 0.0
	else:
		if speed_cycle_button != null:
			speed_cycle_button.custom_minimum_size.x = 58.0 if is_wide else 48.0
			speed_cycle_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		if auto_wave_button != null:
			auto_wave_button.custom_minimum_size.x = 64.0 if is_wide else 56.0
		if top_recipes_button != null:
			top_recipes_button.custom_minimum_size.x = 40.0 if is_wide else 34.0
		if menu_button != null:
			menu_button.custom_minimum_size.x = 40.0 if is_wide else 34.0
		debug_button.custom_minimum_size.x = 42.0 if is_wide else 36.0
		download_button.custom_minimum_size.x = 64.0 if is_wide else 58.0
		if sandbox_toggle_button != null:
			sandbox_toggle_button.custom_minimum_size.x = 84.0

	# Shop, Tower, Bottom & Overlay Responsive Grids (multi-col chunky cards on Portrait so nothing is elongated!)
	_apply_release_ui_visibility()
	if start_level_grid != null:
		start_level_grid.columns = 3 if is_port else 5
	if start_action_grid != null:
		var dl_vis: bool = (start_download_button != null and start_download_button.visible)
		start_action_grid.columns = 2 if is_port else (5 if dl_vis else 4)
		if start_download_button != null:
			start_download_button.custom_minimum_size.x = 0.0 if is_port else 128.0
		if start_analytics_button != null:
			start_analytics_button.custom_minimum_size.x = 0.0 if is_port else 124.0
	if pause_extra_grid != null:
		pause_extra_grid.columns = 1 if is_port else 2
	if pause_action_grid != null:
		pause_action_grid.columns = 1 if is_port else 2
	if analytics_btns_grid != null:
		analytics_btns_grid.columns = 2 if (is_port or not Balance.DEV_TOOLS_ENABLED) else 5
		if analytics_reset_button != null:
			analytics_reset_button.custom_minimum_size.x = 0.0 if is_port else 116.0
	var bl_title := get_node_or_null("BetweenLevelsOverlay/Margin/VBox/TitleLabel") as Label
	if bl_title != null:
		bl_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var bl_meta := get_node_or_null("BetweenLevelsOverlay/Margin/VBox/MetaResearchStatusLabel") as Label
	if bl_meta != null:
		bl_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for lb in [level_1_button, level_2_button, level_3_button, level_4_button, level_5_button]:
		if lb != null:
			lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if build_buttons_grid != null:
		build_buttons_grid.columns = 2
		build_buttons_grid.add_theme_constant_override("h_separation", 16 if is_port else (8 if is_wide else 5))
		build_buttons_grid.add_theme_constant_override("v_separation", 16 if is_port else (6 if is_wide else 4))
	if tower_buttons_grid != null:
		tower_buttons_grid.columns = 2 if (is_port or is_wide) else 1
		tower_buttons_grid.add_theme_constant_override("h_separation", 16 if is_port else (8 if is_wide else 6))
		tower_buttons_grid.add_theme_constant_override("v_separation", 16 if is_port else (6 if is_wide else 3))
	if bottom_actions_grid != null:
		bottom_actions_grid.columns = 4 if is_port else 5
		bottom_actions_grid.add_theme_constant_override("h_separation", 12 if is_port else 8)
		bottom_actions_grid.add_theme_constant_override("v_separation", 8 if is_port else 4)
	for ab_k in _tower_ability_buttons.keys():
		var ab_b: Button = _tower_ability_buttons[ab_k]
		if ab_b != null:
			ab_b.custom_minimum_size = Vector2(104.0, 54.0) if is_port else (Vector2(86.0, 44.0) if is_wide else Vector2(76.0, 42.0))
			ab_b.add_theme_font_size_override("font_size", 14 if is_port else 10)
	var right_main_vb := get_node_or_null("RightPanel/Margin/VBox") as VBoxContainer
	if right_main_vb != null:
		right_main_vb.add_theme_constant_override("separation", 10 if is_port else 3)
	var content_vb := get_node_or_null("RightPanel/Margin/VBox/Scroll/ContentVBox") as VBoxContainer
	if content_vb != null:
		content_vb.add_theme_constant_override("separation", 14 if is_port else 4)

	var is_two_col_shop: bool = true
	if build_recipes_button != null:
		build_recipes_button.text = "28 Combos" if is_two_col_shop else "28 Combos & Apex Overdrives..."
	for bgrid_btn in [build_blaster_button, build_mortar_button, build_laser_button, build_slow_button, build_railgun_button, build_annihilator_button, build_relay_button, refinery_button, build_recipes_button]:
		if bgrid_btn != null:
			bgrid_btn.clip_text = false
			bgrid_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			bgrid_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bgrid_btn.custom_minimum_size.x = 0.0

	var shop_btn_h: float = 112.0 if is_port else (44.0 if is_wide else 36.0)
	var shop_btn_fs: int = 18 if is_port else (12 if is_wide else 10)
	var shop_lbl_fs: int = 20 if is_port else (12 if is_wide else 11)
	for sb in [build_recipes_button, target_mode_button, combine_button, sell_button, manip_upgrade_button, refinery_tech_button]:
		if sb != null:
			sb.custom_minimum_size = Vector2(0.0, 56.0 if is_port else (34.0 if is_wide else 30.0))
			sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sb.clip_text = false
			sb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sb.add_theme_font_size_override("font_size", shop_btn_fs)
	var upg_card_h: float = 96.0 if is_port else (66.0 if is_wide else 62.0)
	var upg_card_fs: int = 15 if is_port else (11 if is_wide else 10)
	for ub in [upg_dmg_button, upg_rng_button, upg_spd_button]:
		if ub != null:
			ub.custom_minimum_size = Vector2(0.0, upg_card_h)
			ub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ub.clip_text = false
			ub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ub.add_theme_font_size_override("font_size", upg_card_fs)
	# Unified BTD6 Portrait Shop Tiles (all 7 Base + Refinery + all 28 Fusions!)
	var tile_icon_sz: int = 52 if is_port else (40 if is_wide else 38)
	var tile_h: float = 114.0 if is_port else (78.0 if is_wide else 74.0)
	var tile_fs: int = 15 if is_port else (11 if is_wide else 10)
	var base_tile_pairs := [
		[build_blaster_button, "blaster"], [build_mortar_button, "mortar"], [build_laser_button, "laser"],
		[build_slow_button, "slow"], [build_railgun_button, "railgun"], [build_annihilator_button, "annihilator"],
		[build_relay_button, "relay"], [refinery_button, "refinery"],
	]
	for pair_b in base_tile_pairs:
		var tb_btn: Button = pair_b[0]
		if tb_btn != null:
			tb_btn.icon = SpriteLibrary.get_tower_portrait(pair_b[1], tile_icon_sz)
			tb_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tb_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			tb_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
			tb_btn.custom_minimum_size = Vector2(0.0, tile_h)
			tb_btn.add_theme_font_size_override("font_size", tile_fs)
	for fk_e in fusion_shop_buttons.keys():
		var fb_btn: Button = fusion_shop_buttons[fk_e]
		if fb_btn != null:
			fb_btn.icon = SpriteLibrary.get_tower_portrait(fk_e, tile_icon_sz)
			fb_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			fb_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			fb_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
			fb_btn.custom_minimum_size = Vector2(0.0, tile_h)
			fb_btn.add_theme_font_size_override("font_size", tile_fs)
	if btd6_upgrades_btn != null:
		btd6_upgrades_btn.custom_minimum_size = Vector2(0.0, 52.0 if is_port else 32.0)
		btd6_upgrades_btn.add_theme_font_size_override("font_size", 20 if is_port else 12)
	for sfk in shop_filter_btns.keys():
		var sfb: Button = shop_filter_btns[sfk]
		sfb.custom_minimum_size = Vector2(0.0, 42.0 if is_port else 24.0)
		sfb.add_theme_font_size_override("font_size", 16 if is_port else 10)
	if fusion_divider_lbl != null:
		fusion_divider_lbl.add_theme_font_size_override("font_size", 16 if is_port else 10)
	if btd6_drawer != null and btd6_drawer.has_method("apply_responsive_scale"):
		btd6_drawer.apply_responsive_scale(is_port, is_wide)
	if btd6_codex != null and btd6_codex.has_method("apply_responsive_scale"):
		btd6_codex.apply_responsive_scale(is_port)
	var cit_btn_h: float = 76.0 if is_port else (36.0 if is_wide else 34.0)
	var cit_ab_fs: int = 20 if is_port else (11 if is_wide else 10)
	if citadel_panel_modules_grid != null:
		citadel_panel_modules_grid.columns = 2
		citadel_panel_modules_grid.add_theme_constant_override("h_separation", 12 if is_port else (6 if is_wide else 4))
		citadel_panel_modules_grid.add_theme_constant_override("v_separation", 10 if is_port else (3 if is_wide else 4))
	if citadel_panel_abilities_grid != null:
		citadel_panel_abilities_grid.columns = 1
		citadel_panel_abilities_grid.add_theme_constant_override("v_separation", 10 if is_port else (3 if is_wide else 4))
	for mk in citadel_panel_module_btns.keys():
		var mb: Button = citadel_panel_module_btns[mk]
		if mb != null:
			mb.custom_minimum_size = Vector2(0.0, cit_btn_h)
			mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mb.clip_text = false
			mb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mb.add_theme_font_size_override("font_size", shop_btn_fs)
	for ak in citadel_panel_ability_btns.keys():
		var cb: Button = citadel_panel_ability_btns[ak]
		if cb != null:
			cb.custom_minimum_size = Vector2(0.0, cit_btn_h + (8.0 if is_port else 2.0))
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cb.clip_text = false
			cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cb.add_theme_font_size_override("font_size", cit_ab_fs)
	if citadel_panel_ascend_btn != null:
		citadel_panel_ascend_btn.custom_minimum_size = Vector2(0.0, cit_btn_h + (12.0 if is_port else 4.0))
		citadel_panel_ascend_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_ascend_btn.clip_text = false
		citadel_panel_ascend_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_ascend_btn.add_theme_font_size_override("font_size", shop_btn_fs)
	if citadel_panel_close_btn != null:
		citadel_panel_close_btn.custom_minimum_size = Vector2(0.0, cit_btn_h)
		citadel_panel_close_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		citadel_panel_close_btn.clip_text = false
		citadel_panel_close_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_close_btn.add_theme_font_size_override("font_size", shop_btn_fs)
	if citadel_panel_header != null:
		citadel_panel_header.add_theme_font_size_override("font_size", 24 if is_port else (14 if is_wide else 12))
		citadel_panel_header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_header.custom_minimum_size.x = 0.0
	if citadel_panel_status != null:
		citadel_panel_status.add_theme_font_size_override("font_size", 19 if is_port else (12 if is_wide else 10))
		citadel_panel_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		citadel_panel_status.custom_minimum_size.x = 0.0
	if build_type_legend_box != null:
		var leg_sz: float = 48.0 if is_port else (24.0 if is_wide else 20.0)
		build_type_legend_box.add_theme_constant_override("separation", 8 if is_port else (3 if is_wide else 2))
		for ch in build_type_legend_box.get_children():
			if ch is Button:
				(ch as Button).custom_minimum_size = Vector2(leg_sz, leg_sz)
			elif ch is Label:
				(ch as Label).add_theme_font_size_override("font_size", 20 if is_port else (12 if is_wide else 10))
	if tower_dmg_type_btn != null:
		var th_sz: float = 40.0 if is_port else (26.0 if is_wide else 22.0)
		tower_dmg_type_btn.custom_minimum_size = Vector2(th_sz, th_sz)
	if tower_cloak_eye_btn != null:
		var te_sz: float = 40.0 if is_port else (26.0 if is_wide else 22.0)
		tower_cloak_eye_btn.custom_minimum_size = Vector2(te_sz, te_sz)
	if rp_cash_label != null:
		rp_cash_label.add_theme_font_size_override("font_size", 24 if is_port else (16 if is_wide else 14))
	if rp_cash_income_label != null:
		rp_cash_income_label.add_theme_font_size_override("font_size", 18 if is_port else (12 if is_wide else 10))
	for sl in [preview_title_label, preview_body_label, preview_mutations_label, wave_summary_label, build_pad_label, tower_header_label, tower_ratings_label, tower_status_label, manip_status_label]:
		if sl != null:
			sl.add_theme_font_size_override("font_size", shop_lbl_fs)
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl.custom_minimum_size.x = 0.0
	if _right_scroll != null:
		_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	if right_panel != null:
		right_panel.clip_contents = true
	var meta_hint := get_node_or_null("RightPanel/Margin/VBox/Scroll/ContentVBox/MetaHintLabel") as Label
	if meta_hint != null:
		meta_hint.add_theme_font_size_override("font_size", 19 if is_port else 10)
	hover_info_panel.visible = false
	hover_info_panel.custom_minimum_size = Vector2.ZERO
	if wave_intel_body_scroll != null:
		wave_intel_body_scroll.custom_minimum_size = Vector2(0.0, 78.0 if is_port else (30.0 if is_wide else 28.0))

	# BottomBar labels & Surge bar
	var bot_lbl_fs: int = 19 if is_port else (13 if is_wide else 12)
	surge_label.add_theme_font_size_override("font_size", bot_lbl_fs)
	surge_label.clip_text = is_port
	surge_penalty_label.add_theme_font_size_override("font_size", bot_lbl_fs)
	event_feed_label.add_theme_font_size_override("font_size", 18 if is_port else 12)
	surge_bar.custom_minimum_size = Vector2(210.0 if is_port else 320.0, 30.0 if is_port else (16.0 if is_wide else 22.0))
	var bot_vbox_erg := get_node_or_null("BottomBar/VBox") as VBoxContainer
	if bot_vbox_erg != null:
		bot_vbox_erg.add_theme_constant_override("separation", 8 if is_port else (3 if is_wide else 6))

	# Overlays typography (GuidePanel full-screen interposing layout is styled directly in _position_guide_panel)
	for ov in [start_menu_overlay, pause_overlay, between_levels_overlay, end_overlay, recipes_overlay, analytics_overlay, citadel_overlay]:
		_scale_overlay_typography(ov, is_port)
	if end_stats_scroll != null:
		end_stats_scroll.custom_minimum_size = Vector2(0.0, 560.0 if is_port else (260.0 if is_wide else 240.0))
	if end_actions_grid != null:
		end_actions_grid.columns = 2
	if _hud_tooltip_theme != null:
		_hud_tooltip_theme.set_font_size("font_size", "TooltipLabel", 20 if is_port else 14)


func _position_guide_panel(vp_size: Vector2) -> void:
	if guide_panel == null:
		return
	# Cover the entire game viewport so Vex dramatically interposes over gameplay (~1/4-screen character bust!)
	_place_overlay_exact(guide_panel, Vector2.ZERO, vp_size)
	if guide_backdrop != null:
		_place_overlay_exact(guide_backdrop, Vector2.ZERO, vp_size)

	if vp_size.x <= 1285.0 and vp_size.y <= 725.0:
		# Desktop 1280x720: Vex bust 400x520 (~22.6% of viewport) on left, bold speech box on right
		_place_overlay_exact(guide_portrait, Vector2(28.0, 178.0), Vector2(400.0, 520.0))
		_place_overlay_exact(guide_speech_box, Vector2(440.0, 270.0), Vector2(804.0, 360.0))
		if guide_tag_label != null:
			guide_tag_label.add_theme_font_size_override("font_size", 11)
		guide_title_label.add_theme_font_size_override("font_size", 19)
		guide_body_label.add_theme_font_size_override("font_size", 17)
		guide_ack_button.custom_minimum_size = Vector2(0.0, 50.0)
		guide_ack_button.add_theme_font_size_override("font_size", 16)
		guide_dismiss_button.custom_minimum_size = Vector2(180.0, 50.0)
		guide_dismiss_button.add_theme_font_size_override("font_size", 15)
	elif vp_size.x >= vp_size.y:
		# Phone / Wide Landscape (e.g. 1600x720): Vex bust ~460x548 (~22% of viewport) on left, spacious speech box on right
		var char_w: float = clampf(vp_size.x * 0.29, 380.0, 480.0)
		var char_h: float = clampf(vp_size.y * 0.76, 460.0, 560.0)
		var char_x: float = clampf(vp_size.x * 0.022, 20.0, 48.0)
		var char_y: float = vp_size.y - char_h - 14.0
		_place_overlay_exact(guide_portrait, Vector2(char_x, char_y), Vector2(char_w, char_h))
		var box_x: float = char_x + char_w + 18.0
		var box_w: float = maxf(420.0, vp_size.x - box_x - 36.0)
		var box_h: float = clampf(vp_size.y * 0.54, 340.0, 410.0)
		var box_y: float = clampf(vp_size.y * 0.30, 140.0, vp_size.y - box_h - 32.0)
		_place_overlay_exact(guide_speech_box, Vector2(box_x, box_y), Vector2(box_w, box_h))
		if guide_tag_label != null:
			guide_tag_label.add_theme_font_size_override("font_size", 13)
		guide_title_label.add_theme_font_size_override("font_size", 21)
		guide_body_label.add_theme_font_size_override("font_size", 19)
		guide_ack_button.custom_minimum_size = Vector2(0.0, 58.0)
		guide_ack_button.add_theme_font_size_override("font_size", 18)
		guide_dismiss_button.custom_minimum_size = Vector2(210.0, 58.0)
		guide_dismiss_button.add_theme_font_size_override("font_size", 17)
	else:
		# Phone Portrait (e.g. 1280x2844): Giant ~860x1000 Vex bust (~23.6% of viewport) centered above bold speech card!
		var p_char_w: float = clampf(vp_size.x * 0.68, 520.0, 880.0)
		var p_char_h: float = clampf(vp_size.y * 0.35, 580.0, 1020.0)
		var p_char_x: float = floorf((vp_size.x - p_char_w) * 0.5)
		var p_char_y: float = clampf(vp_size.y * 0.13, 180.0, 420.0)
		_place_overlay_exact(guide_portrait, Vector2(p_char_x, p_char_y), Vector2(p_char_w, p_char_h))
		var p_box_w: float = vp_size.x - 100.0
		var p_box_h: float = clampf(vp_size.y * 0.29, 540.0, 840.0)
		var p_box_y: float = minf(p_char_y + p_char_h + 18.0, vp_size.y - p_box_h - 40.0)
		_place_overlay_exact(guide_speech_box, Vector2(50.0, p_box_y), Vector2(p_box_w, p_box_h))
		if guide_tag_label != null:
			guide_tag_label.add_theme_font_size_override("font_size", 20)
		guide_title_label.add_theme_font_size_override("font_size", 30)
		guide_body_label.add_theme_font_size_override("font_size", 27)
		guide_ack_button.custom_minimum_size = Vector2(0.0, 96.0)
		guide_ack_button.add_theme_font_size_override("font_size", 26)
		guide_dismiss_button.custom_minimum_size = Vector2(310.0, 96.0)
		guide_dismiss_button.add_theme_font_size_override("font_size", 24)


func _center_overlay(ctrl: Control, vp_size: Vector2, default_size: Vector2) -> void:
	if ctrl == null:
		return
	var w: float = minf(default_size.x, maxf(300.0, vp_size.x - 24.0))
	var h: float = minf(default_size.y, maxf(260.0, vp_size.y - 24.0))
	var target_size := Vector2(w, h)
	var target_pos := Vector2(floorf((vp_size.x - w) * 0.5), floorf((vp_size.y - h) * 0.5))
	ctrl.position = target_pos
	ctrl.size = target_size
	ctrl.set_deferred("position", target_pos)
	ctrl.set_deferred("size", target_size)


func _place_overlay_exact(ctrl: Control, pos: Vector2, sz: Vector2) -> void:
	if ctrl == null:
		return
	ctrl.position = pos
	ctrl.size = sz
	ctrl.set_deferred("position", pos)
	ctrl.set_deferred("size", sz)


func _get_safe_area_insets(vp_size: Vector2) -> Dictionary:
	var out := {"left": 0.0, "right": 0.0, "top": 0.0, "bottom": 0.0}
	if DisplayServer.get_name() == "headless":
		return out
	var win_sz: Vector2i = DisplayServer.window_get_size()
	if win_sz.x <= 0 or win_sz.y <= 0:
		return out
	var safe_i: Rect2i = DisplayServer.get_display_safe_area()
	if safe_i.size.x <= 0 or safe_i.size.y <= 0:
		return out
	var win_pos: Vector2i = DisplayServer.window_get_position()
	var win_r := Rect2(Vector2(win_pos), Vector2(win_sz))
	var safe_r := Rect2(Vector2(safe_i.position), Vector2(safe_i.size))
	var inner: Rect2 = safe_r.intersection(win_r)
	if inner.size.x <= 0.0 or inner.size.y <= 0.0:
		return out
	var sx: float = vp_size.x / float(win_sz.x)
	var sy: float = vp_size.y / float(win_sz.y)
	out["left"] = clampf((inner.position.x - win_r.position.x) * sx, 0.0, 64.0)
	out["top"] = clampf((inner.position.y - win_r.position.y) * sy, 0.0, 64.0)
	out["right"] = clampf((win_r.end.x - inner.end.x) * sx, 0.0, 64.0)
	out["bottom"] = clampf((win_r.end.y - inner.end.y) * sy, 0.0, 64.0)
	return out


func apply_responsive_layout(vp_size: Vector2) -> void:
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	_last_layout_vp_size = vp_size
	if AnalyticsManager != null:
		AnalyticsManager.record_viewport_profile(vp_size, DisplayServer.is_touchscreen_available())
	var bg := get_parent().get_node_or_null("Background") as ColorRect
	if bg != null:
		bg.position = Vector2.ZERO
		bg.size = vp_size

	var use_touch_landscape: bool = (force_touch_ui or _seen_touch_input or DisplayServer.is_touchscreen_available())
	# 1) Non-touch Desktop Landscape (1280x720, 1280x741, etc.) — Compact BTD6 Far-Right Tower Rail (224px) + Slide-Out Upgrade Drawer + Floating Briefing!
	if vp_size.x >= vp_size.y and vp_size.x <= 1440.0 and not use_touch_landscape:
		_apply_responsive_ergonomics("desktop")
		_apply_bar_safe_margins(top_bar, 0.0)
		_apply_bar_safe_margins(bottom_bar, 2.0)
		_set_bottom_button_widths(1.0, 42.0, 10, false)
		var d_top_h: float = 40.0
		var d_bot_h: float = 54.0
		var d_rp_w: float = 224.0
		var d_avail_w: float = maxf(640.0, vp_size.x - d_rp_w)
		var d_avail_h: float = maxf(480.0, vp_size.y)
		top_bar.position = Vector2(0.0, 2.0)
		top_bar.size = Vector2(d_avail_w, d_top_h)
		bottom_bar.position = Vector2(0.0, d_avail_h - d_bot_h - 4.0)
		bottom_bar.size = Vector2(d_avail_w, d_bot_h)
		right_panel.custom_minimum_size = Vector2(d_rp_w, d_avail_h)
		right_panel.position = Vector2(d_avail_w, 0.0)
		right_panel.size = Vector2(d_rp_w, d_avail_h)
		right_panel.set_deferred("size", Vector2(d_rp_w, d_avail_h))
		if build_buttons_grid != null:
			build_buttons_grid.columns = 2
		if fusion_buttons_grid != null:
			fusion_buttons_grid.columns = 2
		var d_drawer_w: float = 292.0
		var d_drawer_x: float = right_panel.position.x - d_drawer_w - 4.0
		if btd6_drawer != null:
			_place_overlay_exact(btd6_drawer, Vector2(d_drawer_x, d_top_h + 8.0), Vector2(d_drawer_w, d_avail_h - d_top_h - d_bot_h - 16.0))
		if btd6_codex != null:
			_place_overlay_exact(btd6_codex, Vector2(20.0, 16.0), Vector2(vp_size.x - 40.0, vp_size.y - 32.0))
		if wave_intel_card != null:
			var wic_x: float = 10.0
			var wic_w: float = clampf(d_drawer_x - wic_x - 10.0, 320.0, 560.0)
			var wic_h: float = 108.0
			wave_intel_card.custom_minimum_size = Vector2.ZERO
			_place_overlay_exact(wave_intel_card, Vector2(wic_x, bottom_bar.position.y - wic_h - 6.0), Vector2(wic_w, wic_h))
		if map_ref != null:
			var d_scale: float = minf(d_avail_w / GameMap.MAP_WIDTH, d_avail_h / GameMap.MAP_HEIGHT)
			var d_ex_w: float = maxf(0.0, (d_avail_w / d_scale) - GameMap.MAP_WIDTH)
			var d_ex_l: float = floorf(d_ex_w * 0.5)
			var d_ex_r: float = d_ex_w - d_ex_l
			var d_ex_h: float = maxf(0.0, (d_avail_h / d_scale) - GameMap.MAP_HEIGHT)
			var d_ex_t: float = floorf(d_ex_h * 0.5)
			var d_ex_b: float = d_ex_h - d_ex_t
			map_ref.set_viewport_margins(d_ex_l, d_ex_r, d_ex_t, d_ex_b)
			map_ref.set_base_layout(
				Rect2(0.0, 0.0, d_avail_w, d_avail_h),
				Vector2(d_ex_l * d_scale, d_ex_t * d_scale),
				d_scale
			)
		if zoom_bar != null:
			_place_overlay_exact(zoom_bar, Vector2(right_panel.position.x - 144.0, d_top_h + 6.0), Vector2(138.0, 32.0))
			for zb in [zoom_out_button, zoom_reset_button, zoom_in_button]:
				if zb != null:
					zb.custom_minimum_size = Vector2(34.0, 24.0)
					zb.add_theme_font_size_override("font_size", 11)
		if wave_intel_button != null:
			wave_intel_button.custom_minimum_size = Vector2(104.0, 24.0)
			wave_intel_button.add_theme_font_size_override("font_size", 11)
		if wave_intel_card != null:
			_last_wave_intel_sig = ""
			_refresh_wave_intel_card()
		surge_banner.position = Vector2(150.0, d_top_h + 6.0)
		surge_banner.size = Vector2(410.0, 42.0)
		_place_overlay_exact(prompt_banner, Vector2(572.0, d_top_h + 4.0), Vector2(362.0, 48.0))
		_place_overlay_exact(pause_overlay, Vector2(240.0, 80.0), Vector2(800.0, 500.0))
		_place_overlay_exact(between_levels_overlay, Vector2(220.0, 74.0), Vector2(840.0, 480.0))
		_place_overlay_exact(end_overlay, Vector2(250.0, 74.0), Vector2(780.0, 560.0))
		_place_overlay_exact(start_menu_overlay, Vector2(180.0, 22.0), Vector2(920.0, 560.0))
		_place_overlay_exact(recipes_overlay, Vector2(150.0, 54.0), Vector2(980.0, 590.0))
		_place_overlay_exact(analytics_overlay, Vector2(140.0, 54.0), Vector2(1000.0, 590.0))
		_place_overlay_exact(citadel_overlay, Vector2(140.0, 54.0), Vector2(1000.0, 590.0))
		_position_guide_panel(vp_size)
		debug_panel.position = Vector2(16.0, d_top_h + 10.0)
		if sandbox_panel != null:
			sandbox_panel.position = Vector2(12.0, d_top_h + 8.0)
		if enemy_inspector_panel != null:
			enemy_inspector_panel.position = Vector2(12.0, bottom_bar.position.y - 98.0)
		_reposition_comms_toast()
		_schedule_ui_bounds_audit("layout_desktop")
		return

	# 2) Phone / Touch Landscape & Widescreen (1280x720 Touch AND Pixel 11 Pro 20:9 1600x720)
	# Floating Top/Bottom pills OVER full-height map + full-height RightPanel!
	if vp_size.x >= vp_size.y:
		_apply_responsive_ergonomics("landscape_wide")
		var hw_safe: Dictionary = _get_safe_area_insets(vp_size)
		var safe_l: float = float(hw_safe["left"])
		var safe_r: float = float(hw_safe["right"])
		var safe_t: float = float(hw_safe["top"])
		var safe_b: float = float(hw_safe["bottom"])
		var top_h: float = 48.0
		var bot_h: float = 60.0
		var rp_w: float = 248.0 if vp_size.x >= 1460.0 else 232.0
		var safe_x: float = clampf((vp_size.x - 1280.0) * 0.04, 0.0, 16.0)
		_apply_bar_safe_margins(top_bar, safe_x)
		_apply_bar_safe_margins(bottom_bar, safe_x)

		var full_h: float = maxf(480.0, vp_size.y - safe_t - safe_b)
		right_panel.custom_minimum_size = Vector2(rp_w, full_h)
		right_panel.position = Vector2(vp_size.x - rp_w - safe_r, safe_t)
		right_panel.size = Vector2(rp_w, full_h)
		right_panel.set_deferred("size", Vector2(rp_w, full_h))
		if build_buttons_grid != null:
			build_buttons_grid.columns = 2
		if fusion_buttons_grid != null:
			fusion_buttons_grid.columns = 2
		var w_drawer_w: float = 304.0
		var w_drawer_x: float = right_panel.position.x - w_drawer_w - 4.0
		if btd6_drawer != null:
			_place_overlay_exact(btd6_drawer, Vector2(w_drawer_x, safe_t + top_h + 8.0), Vector2(w_drawer_w, full_h - top_h - bot_h - 16.0))
		if btd6_codex != null:
			_place_overlay_exact(btd6_codex, Vector2(safe_l + 20.0, safe_t + 14.0), Vector2(vp_size.x - safe_l - safe_r - 40.0, full_h - 28.0))
		var avail_w: float = maxf(300.0, right_panel.position.x - safe_l)
		var avail_h: float = full_h
		top_bar.position = Vector2(safe_l, safe_t + 2.0)
		top_bar.size = Vector2(avail_w, top_h)

		bottom_bar.position = Vector2(safe_l, vp_size.y - safe_b - bot_h - 2.0)
		_set_bottom_button_widths(clampf(avail_w / 960.0, 0.92, 1.18), 48.0, 11, false)
		bottom_bar.size = Vector2(avail_w, bot_h)
		if wave_intel_card != null:
			var wwic_x: float = safe_l + 12.0
			var wwic_w: float = clampf(w_drawer_x - wwic_x - 10.0, 320.0, 620.0)
			var wwic_h: float = 122.0
			wave_intel_card.custom_minimum_size = Vector2.ZERO
			_place_overlay_exact(wave_intel_card, Vector2(wwic_x, bottom_bar.position.y - wwic_h - 6.0), Vector2(wwic_w, wwic_h))

		var playable_h: float = maxf(320.0, avail_h - top_h - bot_h)
		var map_scale: float = minf(avail_w / GameMap.MAP_WIDTH, playable_h / GameMap.MAP_HEIGHT)
		var extra_w: float = maxf(0.0, (avail_w / map_scale) - GameMap.MAP_WIDTH)
		var extra_left: float = floorf(extra_w * 0.5)
		var extra_right: float = extra_w - extra_left
		var map_screen_h: float = GameMap.MAP_HEIGHT * map_scale
		var map_top_px: float = top_h + floorf(maxf(0.0, (playable_h - map_screen_h) * 0.5))
		var extra_top: float = map_top_px / map_scale
		var extra_bot: float = maxf(0.0, (avail_h - map_top_px - map_screen_h) / map_scale)
		var map_y: float = safe_t + map_top_px
		if map_ref != null:
			map_ref.set_viewport_margins(extra_left, extra_right, extra_top, extra_bot)
			map_ref.set_base_layout(Rect2(safe_l, safe_t, avail_w, avail_h), Vector2(safe_l + extra_left * map_scale, map_y), map_scale)
		if zoom_bar != null:
			_place_overlay_exact(zoom_bar, Vector2(right_panel.position.x - 186.0, safe_t + top_h + 6.0), Vector2(178.0, 44.0))
			for zb in [zoom_out_button, zoom_reset_button, zoom_in_button]:
				if zb != null:
					zb.custom_minimum_size = Vector2(46.0, 36.0)
					zb.add_theme_font_size_override("font_size", 14)
		if wave_intel_button != null:
			wave_intel_button.custom_minimum_size = Vector2(128.0, 28.0)
			wave_intel_button.add_theme_font_size_override("font_size", 12)
		if wave_intel_card != null:
			_last_wave_intel_sig = ""
			_refresh_wave_intel_card()

		surge_banner.position = Vector2(safe_l + safe_x + 12.0, safe_t + top_h + 6.0)
		surge_banner.size = Vector2(410.0, 42.0)
		prompt_banner.position = Vector2(maxf(safe_l + safe_x + 12.0, right_panel.position.x - 368.0), safe_t + top_h + 6.0)
		prompt_banner.size = Vector2(362.0, 54.0)
		_center_overlay(pause_overlay, vp_size, Vector2(820.0, 520.0))
		_center_overlay(between_levels_overlay, vp_size, Vector2(920.0, 500.0))
		_center_overlay(end_overlay, vp_size, Vector2(860.0, 580.0))
		var sm_w: float = minf(1060.0, vp_size.x - 40.0)
		_place_overlay_exact(start_menu_overlay, Vector2(floorf((vp_size.x - sm_w) * 0.5), 22.0), Vector2(sm_w, 560.0))
		_center_overlay(recipes_overlay, vp_size, Vector2(1040.0, 590.0))
		_center_overlay(analytics_overlay, vp_size, Vector2(1060.0, 590.0))
		_center_overlay(citadel_overlay, vp_size, Vector2(1060.0, 590.0))
		_position_guide_panel(vp_size)
		debug_panel.position = Vector2(safe_l + safe_x + 16.0, safe_t + top_h + 10.0)
		if sandbox_panel != null:
			sandbox_panel.position = Vector2(safe_l + safe_x + 12.0, safe_t + top_h + 8.0)
		if enemy_inspector_panel != null:
			enemy_inspector_panel.position = Vector2(safe_l + safe_x + 12.0, bottom_bar.position.y - 98.0)
		_reposition_comms_toast()
		_schedule_ui_bounds_audit("layout_wide")
		return

	# 3) Phone Portrait Ergonomic Layout (e.g. 1280x2844)
	# Floating Top HUD over top of map + Floating Time Abilities & Start Wave over bottom of map + spacious RightPanel below!
	_apply_responsive_ergonomics("portrait")
	var hw_safe_p: Dictionary = _get_safe_area_insets(vp_size)
	var safe_top: float = maxf(36.0, float(hw_safe_p["top"]))
	var safe_bot: float = maxf(20.0, float(hw_safe_p["bottom"]))
	var p_top_h: float = 112.0
	var p_bot_h: float = 112.0
	_apply_bar_safe_margins(top_bar, maxf(10.0, maxf(float(hw_safe_p["left"]), float(hw_safe_p["right"]))))
	_apply_bar_safe_margins(bottom_bar, maxf(10.0, maxf(float(hw_safe_p["left"]), float(hw_safe_p["right"]))))

	var max_core_map_h: float = maxf(360.0, vp_size.y - safe_top - safe_bot - p_top_h - p_bot_h - 680.0)
	var p_scale: float = minf(vp_size.x / GameMap.MAP_WIDTH, max_core_map_h / GameMap.MAP_HEIGHT)
	var core_map_h: float = GameMap.MAP_HEIGHT * p_scale
	var total_map_h: float = p_top_h + core_map_h + p_bot_h
	if map_ref != null:
		var map_x: float = floorf(maxf(0.0, (vp_size.x - GameMap.MAP_WIDTH * p_scale) * 0.5))
		var p_ex_t: float = p_top_h / maxf(0.01, p_scale)
		var p_ex_b: float = p_bot_h / maxf(0.01, p_scale)
		map_ref.set_viewport_margins(0.0, 0.0, p_ex_t, p_ex_b)
		map_ref.set_base_layout(Rect2(0.0, safe_top, vp_size.x, total_map_h), Vector2(map_x, safe_top + p_top_h), p_scale)

	top_bar.position = Vector2(0.0, safe_top + 2.0)
	top_bar.size = Vector2(vp_size.x, p_top_h - 4.0)

	var map_bottom_y: float = safe_top + total_map_h
	bottom_bar.position = Vector2(0.0, map_bottom_y - p_bot_h + 4.0)
	_set_bottom_button_widths(1.0, 92.0, 20, true)
	bottom_bar.size = Vector2(vp_size.x, p_bot_h - 8.0)

	if zoom_bar != null:
		_place_overlay_exact(zoom_bar, Vector2(vp_size.x - 242.0, safe_top + p_top_h + 4.0), Vector2(232.0, 46.0))
		for zb in [zoom_out_button, zoom_reset_button, zoom_in_button]:
			if zb != null:
				zb.custom_minimum_size = Vector2(60.0, 38.0)
				zb.add_theme_font_size_override("font_size", 18)
	if wave_intel_button != null:
		wave_intel_button.custom_minimum_size = Vector2(190.0, 44.0)
		wave_intel_button.add_theme_font_size_override("font_size", 18)
	if wave_intel_card != null:
		_last_wave_intel_sig = ""
		_refresh_wave_intel_card()

	var port_has_relay: bool = (map_ref != null and map_ref.has_method("has_active_command_relay") and map_ref.has_active_command_relay())
	var wic_port_h: float = 198.0 if port_has_relay else 0.0
	if wave_intel_card != null and port_has_relay:
		_place_overlay_exact(wave_intel_card, Vector2(8.0, map_bottom_y + 4.0), Vector2(vp_size.x - 16.0, wic_port_h))

	var rp_top: float = map_bottom_y + (wic_port_h + 8.0 if port_has_relay else 4.0)
	var rp_h: float = maxf(400.0, vp_size.y - safe_bot - rp_top)
	right_panel.custom_minimum_size = Vector2(0.0, 400.0)
	right_panel.position = Vector2(0.0, rp_top)
	right_panel.size = Vector2(vp_size.x, rp_h)
	if build_buttons_grid != null:
		build_buttons_grid.columns = 4
	if fusion_buttons_grid != null:
		fusion_buttons_grid.columns = 4
	if btd6_drawer != null:
		_place_overlay_exact(btd6_drawer, Vector2(12.0, rp_top), Vector2(vp_size.x - 24.0, rp_h))
	if btd6_codex != null:
		var codex_h: float = minf(840.0, vp_size.y - safe_top - safe_bot - 80.0)
		var codex_y: float = safe_top + floorf(maxf(40.0, (vp_size.y - safe_top - safe_bot - codex_h) * 0.5))
		_place_overlay_exact(btd6_codex, Vector2(16.0, codex_y), Vector2(vp_size.x - 32.0, codex_h))

	surge_banner.position = Vector2(20.0, safe_top + p_top_h + 10.0)
	surge_banner.size = Vector2(minf(480.0, vp_size.x * 0.42), 56.0)
	prompt_banner.position = Vector2(maxf(16.0, vp_size.x - 378.0), rp_top + 8.0)
	prompt_banner.size = Vector2(362.0, 54.0)
	_center_overlay(pause_overlay, vp_size, Vector2(1180.0, 960.0))
	_center_overlay(between_levels_overlay, vp_size, Vector2(1180.0, 1180.0))
	_center_overlay(end_overlay, vp_size, Vector2(1160.0, 1360.0))
	_place_overlay_exact(start_menu_overlay, Vector2(40.0, 280.0), Vector2(vp_size.x - 80.0, 1480.0))
	_center_overlay(recipes_overlay, vp_size, Vector2(1180.0, 1460.0))
	_center_overlay(analytics_overlay, vp_size, Vector2(1180.0, 1520.0))
	_center_overlay(citadel_overlay, vp_size, Vector2(1180.0, 1520.0))
	_position_guide_panel(vp_size)
	debug_panel.position = Vector2(16.0, safe_top + p_top_h + 10.0)
	if sandbox_panel != null:
		sandbox_panel.position = Vector2(16.0, safe_top + p_top_h + 8.0)
	_reposition_comms_toast()
	if enemy_inspector_panel != null:
		enemy_inspector_panel.position = Vector2(20.0, bottom_bar.position.y - 120.0)
	_schedule_ui_bounds_audit("layout_portrait")


var _last_layout_vp_size: Vector2 = Vector2(1280.0, 720.0)
var _ui_audit_queued: bool = false
var _ui_audit_ctx: String = "runtime"


func _schedule_ui_bounds_audit(ctx: String) -> void:
	_ui_audit_ctx = ctx
	if _ui_audit_queued:
		return
	_ui_audit_queued = true
	call_deferred("_run_scheduled_ui_bounds_audit")


func _run_scheduled_ui_bounds_audit() -> void:
	_ui_audit_queued = false
	if not is_inside_tree():
		return
	audit_ui_bounds(_ui_audit_ctx, true)


## Verifies all visible primary HUD containers and RightPanel controls stay inside the viewport.
## Automatically reports any off-screen overflow (>3px) to AnalyticsManager so real phone/web layout clips are caught!
func audit_ui_bounds(context_tag: String = "runtime", report_to_analytics: bool = true) -> Array[Dictionary]:
	var overflows: Array[Dictionary] = []
	var vp: Vector2 = _last_layout_vp_size if (_last_layout_vp_size.x > 0.0 and _last_layout_vp_size.y > 0.0) else _get_effective_viewport_size()
	var tol: float = 3.0
	var primary_ctrls: Array = [right_panel, btd6_drawer, top_bar, bottom_bar, comms_toast_panel, wave_intel_card]
	for c in primary_ctrls:
		if c == null or not (c is Control) or not (c as Control).is_visible_in_tree():
			continue
		var ctrl: Control = c as Control
		var r: Rect2 = ctrl.get_global_rect()
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			continue
		var ov_px: float = maxf(maxf(-r.position.x, -r.position.y), maxf(r.end.x - vp.x, r.end.y - vp.y))
		if ov_px > tol:
			overflows.append({"node": ctrl.name, "rect": r, "vp": vp, "overflow_px": ov_px, "ctx": context_tag})
			if report_to_analytics and AnalyticsManager != null:
				AnalyticsManager.record_ui_overflow(ctrl.name, _current_layout_mode, vp, r, ov_px, context_tag)
	if right_panel != null and right_panel.is_visible_in_tree():
		var rpr: Rect2 = right_panel.get_global_rect()
		var rp_btns: Array = [
			build_blaster_button, build_mortar_button, build_laser_button, build_slow_button,
			build_railgun_button, build_annihilator_button, build_relay_button, refinery_button,
		]
		for b in rp_btns:
			if b == null or not (b is Control) or not (b as Control).is_visible_in_tree():
				continue
			var bc: Control = b as Control
			var br: Rect2 = bc.get_global_rect()
			if br.size.x <= 0.0:
				continue
			var ov_b: float = maxf(br.end.x - minf(vp.x, rpr.end.x), -br.position.x)
			if ov_b > tol:
				overflows.append({"node": bc.name, "rect": br, "vp": vp, "overflow_px": ov_b, "ctx": context_tag})
				if report_to_analytics and AnalyticsManager != null:
					AnalyticsManager.record_ui_overflow(bc.name, _current_layout_mode, vp, br, ov_b, context_tag)
	if btd6_drawer != null and btd6_drawer.is_visible_in_tree():
		var dr_r: Rect2 = btd6_drawer.get_global_rect()
		for db in [upg_dmg_button, upg_spd_button, upg_rng_button, target_mode_button, combine_button, sell_button]:
			if db == null or not (db is Control) or not (db as Control).is_visible_in_tree():
				continue
			var dbc: Control = db as Control
			var dbr: Rect2 = dbc.get_global_rect()
			if dbr.size.x <= 0.0:
				continue
			var ov_d: float = maxf(dbr.end.x - minf(vp.x, dr_r.end.x), -dbr.position.x)
			if ov_d > tol:
				overflows.append({"node": dbc.name, "rect": dbr, "vp": vp, "overflow_px": ov_d, "ctx": context_tag})
				if report_to_analytics and AnalyticsManager != null:
					AnalyticsManager.record_ui_overflow(dbc.name, _current_layout_mode, vp, dbr, ov_d, context_tag)
	return overflows


func _on_selection_cleared() -> void:
	_citadel_selected = false
	_selected_pad_idx = -1
	_selected_tower = null
	_tapped_info_button = null
	_sell_confirm_armed = false
	if _right_scroll != null:
		_right_scroll.scroll_vertical = 0
	_refresh_selection_panel()
	_refresh_hover_info()
	_schedule_ui_bounds_audit("selection_cleared")


func _on_wave_summary_updated(summary_text: String) -> void:
	_last_summary_text = summary_text


func _on_wave_state_changed(new_state: int) -> void:
	if new_state == WaveManager.State.SPAWNING:
		_wave_intel_pinned_in_combat = false
		_wave_had_leak = false
		_mid_wave_banter_timer = randf_range(7.5, 14.0)
	elif new_state == WaveManager.State.BUILD:
		_mid_wave_banter_timer = 0.0
		_wave_intel_hidden_for_wave = -1
		_wave_intel_pinned_in_combat = false
		var w_now: int = GameState.mission.wave_number
		if w_now != _comms_last_wave_banter and wave_manager_ref != null:
			_comms_last_wave_banter = w_now
			var prev_d: Dictionary = wave_manager_ref.get_preview_data(w_now)
			var cnts: Dictionary = prev_d.get("counts", {})
			var beats: Dictionary = GameState.mission.seen_radio_beats
			var fired_first: bool = false
			for ek_r in ["megala_moth", "scrap_barge_queen", "rewind_beetle", "freezer_moth", "thermos_hauler", "rust_belcher", "stutter_hopper"]:
				var bkey: String = "first_" + ek_r
				if cnts.has(ek_r) and not beats.get(bkey, false):
					beats[bkey] = true
					show_chrono_comms(bkey, true)
					fired_first = true
					break
			if fired_first:
				pass
			elif w_now == 1 and not beats.get("sector_log", false):
				beats["sector_log"] = true
				play_comms_sequence(ComedyLines.get_sector_intro(GameState.selected_map_level), false)
			elif Balance.get_rift_surge_tier(w_now) > 0 and ((w_now - Balance.ENDLESS_RIFT_START_WAVE) % Balance.ENDLESS_RIFT_SURGE_INTERVAL) == 0:
				show_chrono_comms("rift_surge", true)
			elif cnts.has("stalker") and w_now == 11:
				show_chrono_comms("cloak_wave", true)
			elif str(prev_d.get("exam_title", "")) != "":
				show_chrono_comms("exam_wave", true)
			elif cnts.has("juggernaut") or cnts.has("colossus"):
				show_chrono_comms("boss_wave", true)
			elif w_now >= 2 and not _wave_had_leak and (w_now == 2 or w_now % 2 == 1):
				show_chrono_comms("wave_clear", false)
	_last_wave_intel_sig = ""
	_check_teaching_prompt()
	_refresh_all()


func _populate_how_time_works() -> void:
	how_time_works_label.text = "\n".join([
		"HOW TIME DEFENSE WORKS:",
		"1. TIME FREEZE ($75): Freezes every alien while your towers keep firing. Upgrades expose Cloaked aliens, add Brittle damage, and shatter weak enemies.",
		"2. OVERCLOCK ($60): Speeds up tower fire and construction. Higher tiers add bonus damage and finish active builds right away.",
		"3. TEMPORAL REWIND ($100): Yanks every active alien backward along the track. Upgrades strip shields and regen, deal Paradox damage, and stun.",
		"4. COMMAND RELAYS & COMBINATIONS: Place Command Relays ($220) to boost nearby towers and share Cloak detection, or fuse any two base towers anytime — money already spent on upgrades carries straight into the combo's upgrade tracks.",
		"5. DAMAGE & DEFENSE MATCHUPS: Tap any damage or defense icon to see what beats Standard, Armored, Reflective, Mutated, and Cloaked aliens.",
		"6. CHRONO-CITADEL & ENDLESS: Click your Citadel to upgrade Time Abilities and awaken Stage 1-3 Citadel weapons. Clear Wave 40 to unlock Endless Freeplay.",
	])


func show_guide_startup() -> void:
	if guide_panel == null or GameState.prompts_muted or GameState.guide_completed:
		return
	_present_guide_beat(
		"startup",
		"EARL (SITE MECHANIC) - WORKSHOP INTERCOM",
		"Hey, Helper? It's Earl. Space termites chewed into the breakroom, ate my Stasis Lunchbox, and you bolted my workshop door shut. Want me to slide you my napkin sketches for your first shift, or do you already got this?",
		"excited",
		"Guide Me!"
	)


func trigger_guide_beat(beat_id: String) -> void:
	if guide_panel == null or GameState.prompts_muted or GameState.guide_completed or GameState.is_sandbox_mode:
		return
	if GameState.mission.shown_prompts.get(beat_id, false):
		return
	match beat_id:
		"first_combine":
			_present_guide_beat(
				"first_combine",
				"EARL - NAPKIN BLUEPRINT FUSION!",
				"Whoa, it actually worked! Yeah, I totally planned that. Fused turrets save pad space and share one upgrade track. Open the Combinations book up top anytime to check all 28 contraptions.",
				"proud",
				"Sweet!"
			)
		"first_boss":
			_present_guide_beat(
				"first_boss",
				"EARL: BIG BUG INCOMING!",
				"Uh, Helper? That giant armored termite is heading straight for my door! Stack Piercing guns, Slow bubbles, and hit Time Freeze before it flattens the building!",
				"alert",
				"Bring It On!"
			)
		"first_cloak":
			_present_guide_beat(
				"first_cloak",
				"EARL: CLOAKED BUGS ON CAMERA!",
				"Wait, why are those bugs flickering off the feed? They must've eaten a stasis spring! Blasters, Mortars, and Annihilators miss them until you push Range to Lv 2, link a Relay, or use Lasers, Slow, or Railguns.",
				"alert",
				"Sensors Ready!"
			)


func _release_guide_pause() -> void:
	if _guide_paused_game:
		_guide_paused_game = false
		if pause_overlay == null or not pause_overlay.visible:
			get_tree().paused = false


func _present_guide_beat(beat_id: String, title_txt: String, body_txt: String, mood: String = "smirk", ack_txt: String = "Got It!", speaker_id: String = "earl") -> void:
	if guide_panel == null:
		return
	if beat_id != "startup":
		GameState.mission.shown_prompts[beat_id] = true
	_current_guide_beat = beat_id
	prompt_banner.visible = false
	if guide_tag_label != null:
		if speaker_id == "helper":
			guide_tag_label.text = ">>  STATION AI INTERCOM  //  H.E.L.P.E.R."
		else:
			guide_tag_label.text = ">>  WORKSHOP INTERCOM  //  EARL" if beat_id == "startup" else ">>  ROCK 42 INTERCOM  //  SHIFT PAUSED"
	guide_title_label.text = title_txt
	guide_body_label.text = body_txt
	guide_ack_button.text = ack_txt
	# Always bring full-screen guide overlay to the very top of HUD
	if guide_panel.get_parent() == self:
		move_child(guide_panel, get_child_count() - 1)
	guide_panel.visible = true
	if beat_id != "startup" and not get_tree().paused:
		get_tree().paused = true
		_guide_paused_game = true
	if guide_portrait != null:
		guide_portrait.speaker = speaker_id
		if guide_portrait.has_method("trigger_talk"):
			guide_portrait.trigger_talk(mood, 3.4)
	if AnalyticsManager != null:
		AnalyticsManager.record_guide_event("shown", beat_id)
	_position_guide_panel(_get_effective_viewport_size())


func _check_teaching_prompt() -> void:
	prompt_banner.visible = false
	if GameState.prompts_muted or GameState.guide_completed or GameState.is_sandbox_mode or GameState.mission.is_over or wave_manager_ref == null:
		return
	if start_menu_overlay != null and start_menu_overlay.visible:
		return
	var w: int = GameState.mission.wave_number
	var st: int = wave_manager_ref.state
	var beat_id: String = ""
	var title_txt: String = ""
	var body_txt: String = ""
	var mood: String = "smirk"

	var speaker_id: String = "earl"
	if w == 1 and st == WaveManager.State.BUILD:
		var pcfg: Dictionary = GameState.get_level_cfg()
		beat_id = "w1_build"
		speaker_id = "helper"
		title_txt = "H.E.L.P.E.R. (1/8) - %s" % str(pcfg.get("campaign_briefing_title", "LOCK & LOAD"))
		body_txt = "%s\n\nSpend your starting $200 by placing a Blaster or Laser Spire on the deck, then tap START WAVE!" % str(pcfg.get("campaign_briefing_body", "Hold the line!"))
		mood = "excited"
	elif w == 1 and st == WaveManager.State.SPAWNING:
		beat_id = "w1_combat"
		title_txt = "EARL (2/8) - CAMERA SPEED & INTEL"
		body_txt = "Here they come! Tap the speed button up top to cycle Pause, 0.5x, 1x, or 1.5x anytime. Tap any damage or defense icon in the right panel to check matchups!"
		mood = "smirk"
	elif w == 2 and st == WaveManager.State.BUILD:
		beat_id = "w2_build"
		title_txt = "EARL (3/8) - UPGRADE, FUSE & APEX!"
		body_txt = "Nice! You can fuse any two base towers once you have the fusion cash — every dollar you already put into their upgrades carries straight into the combo's tracks. Keep upgrading to unlock Tier-4 Perks and Tier-5 Apex Overdrive!"
		mood = "excited"
	elif w == 2 and st == WaveManager.State.SPAWNING:
		beat_id = "w2_combat"
		title_txt = "EARL (4/8) - LUNCHBOX TIME POWERS"
		body_txt = "Look at the bottom left: TIME FREEZE ($75) pauses bugs solid, OVERCLOCK ($60) supercharges fire speed, and TEMPORAL REWIND ($100) yanks pests back down the track! Wait, did you really build all that out of my lunchbox?"
		mood = "smirk"
	elif w == 3 and st == WaveManager.State.BUILD:
		beat_id = "w3_build"
		title_txt = "EARL (5/8) - UPGRADE THE MAIN CORE!"
		body_txt = "Click our Citadel building on the map anytime to add its Defense Turret, buy core modules, and upgrade Time Freeze, Overclock, and Rewind up to Tier 5!"
		mood = "excited"
	elif w == 4 and st == WaveManager.State.BUILD:
		beat_id = "w4_build"
		title_txt = "EARL (6/8) - PEST MATCHUP CHEAT SHEET"
		body_txt = "Quick cheat sheet I wrote on my sleeve: Lasers melt Standard bugs but bounce off shiny Reflective shells; Piercing Blasters and Annihilators crack Armored shells; Chrono Slow melts shiny shells and stalls packs!"
		mood = "smirk"
	elif w == 5 and st == WaveManager.State.BUILD:
		beat_id = "w5_build"
		title_txt = "EARL (7/8) - ORE REFINERIES"
		body_txt = "Need extra salvage cash for big Apex fusions? Build an Ore Refinery ($250) right from the build grid, then upgrade Refinery Tech in the right panel to start earning wave interest!"
		mood = "proud"
	elif w == 6 and st == WaveManager.State.BUILD:
		beat_id = "w6_build"
		title_txt = "EARL (8/8) - HOLD UNTIL WAVE 40!"
		body_txt = "Last note: clear Wave 40 to lock down this sector, then keep pushing Endless to see how weird the lunchbox mutations get! Just... maybe don't break the timeline, okay?"
		mood = "proud"
	elif w == 10 and st == WaveManager.State.BUILD:
		trigger_guide_beat("first_boss")
		return
	elif w == 11 and st == WaveManager.State.BUILD:
		trigger_guide_beat("first_cloak")
		return

	if beat_id != "" and not GameState.mission.shown_prompts.get(beat_id, false):
		_present_guide_beat(beat_id, title_txt, body_txt, mood, "Got It!", speaker_id)


func _on_guide_ack_pressed() -> void:
	if guide_panel != null:
		guide_panel.visible = false
	_release_guide_pause()
	if _current_guide_beat == "startup":
		GameState.prompts_muted = false
		GameState.guide_completed = false
		if GameState.mission != null:
			GameState.mission.shown_prompts.clear()
		if pause_mute_check != null:
			pause_mute_check.button_pressed = false
	elif _current_guide_beat == "w6_build":
		GameState.guide_completed = true
		GameState.save_meta_progress()
		if AnalyticsManager != null:
			AnalyticsManager.record_guide_event("completed", _current_guide_beat)
	_current_guide_beat = ""


func _on_guide_dismiss_all_pressed() -> void:
	if AnalyticsManager != null:
		AnalyticsManager.record_guide_event("dismissed", _current_guide_beat)
	_current_guide_beat = ""
	_release_guide_pause()
	set_prompts_muted(true)


func _on_prompt_dismiss_pressed() -> void:
	prompt_banner.visible = false
	_on_guide_ack_pressed()


func _on_prompt_mute_pressed() -> void:
	_on_guide_dismiss_all_pressed()


func _on_pause_mute_toggled(toggled_on: bool) -> void:
	if not toggled_on:
		GameState.guide_completed = false
	set_prompts_muted(toggled_on)


func set_prompts_muted(muted: bool) -> void:
	GameState.prompts_muted = muted
	if pause_mute_check.button_pressed != muted:
		pause_mute_check.button_pressed = muted
	if muted:
		prompt_banner.visible = false
		if guide_panel != null:
			guide_panel.visible = false
		_release_guide_pause()
	GameState.save_meta_progress()


func _toggle_pause_menu() -> void:
	if GameState.mission.is_over:
		return
	var next_paused: bool = not pause_overlay.visible
	pause_overlay.visible = next_paused
	get_tree().paused = next_paused or (_guide_paused_game and guide_panel != null and guide_panel.visible)
	if next_paused:
		if pause_subtitle_label != null:
			var cur_pname: String = str(GameState.get_level_cfg().get("planet_name", "Planet %d" % GameState.selected_map_level))
			var diff_name: String = str(GameState.get_difficulty_cfg().get("name", "Standard"))
			pause_subtitle_label.text = "%s  •  Wave %d  •  %s" % [cur_pname, GameState.mission.wave_number, diff_name]
		if pause_sfx_volume_slider != null:
			pause_sfx_volume_slider.set_value_no_signal(round(GameState.sfx_volume * 100.0))
		if pause_sfx_volume_label != null:
			pause_sfx_volume_label.text = "SFX: %d%%" % int(round(GameState.sfx_volume * 100.0))
		if pause_music_volume_slider != null:
			pause_music_volume_slider.set_value_no_signal(round(GameState.music_volume * 100.0))
		if pause_music_volume_label != null:
			pause_music_volume_label.text = "Music: %d%%" % int(round(GameState.music_volume * 100.0))
		if pause_voice_volume_slider != null:
			pause_voice_volume_slider.set_value_no_signal(round(GameState.voice_volume * 100.0))
		if pause_voice_volume_label != null:
			pause_voice_volume_label.text = "Voice: %d%%" % int(round(GameState.voice_volume * 100.0))
		if pause_voice_mute_check != null:
			pause_voice_mute_check.set_pressed_no_signal(GameState.voice_muted)
		if pause_reduce_shake_check != null:
			pause_reduce_shake_check.set_pressed_no_signal(GameState.reduce_screen_shake)
		if pause_reduce_flashes_check != null:
			pause_reduce_flashes_check.set_pressed_no_signal(GameState.reduce_flashes)
		_switch_pause_tab("menu")
		if pause_resume_button != null:
			pause_resume_button.grab_focus()
		_reapply_overlay_bounds()
		call_deferred("_reapply_overlay_bounds")
	_refresh_wave_intel_card()


func _on_pause_restart_pressed() -> void:
	pause_overlay.visible = false
	get_tree().paused = false
	_on_restart_pressed()


func _on_mission_ended(outcome: String, reason: String) -> void:
	if end_overlay.get_parent() == self:
		move_child(end_overlay, get_child_count() - 1)
	if comms_toast_panel != null:
		comms_toast_panel.visible = false
	_stop_voice_playback()
	if enemy_inspector_panel != null:
		enemy_inspector_panel.visible = false
	end_overlay.visible = true
	var ov_border := Color(0.76, 0.56, 1.0) if outcome == "won" else Color(0.95, 0.40, 0.40)
	end_overlay.add_theme_stylebox_override("panel", UIIcons.make_panel_style(Color(0.06, 0.09, 0.16, 0.98), ov_border, 10, 6.0, 6.0))
	end_title_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42) if outcome == "won" else Color(1.0, 0.48, 0.44))
	end_stats_label.add_theme_color_override("font_color", Color(0.94, 0.98, 1.0))
	if end_endless_button != null:
		end_endless_button.visible = (outcome == "won" and not GameState.is_sandbox_mode)
	if end_stats_scroll != null:
		end_stats_scroll.scroll_vertical = 0
	_reapply_overlay_bounds()
	call_deferred("_reapply_overlay_bounds")
	var lcfg_end: Dictionary = GameState.get_level_cfg()
	var m := GameState.mission
	var run_stars: int = Balance.compute_campaign_stars(outcome == "won", m.lives, GameState.difficulty_key)
	var star_line: String = ""
	if outcome == "won":
		end_title_label.text = "* %s" % str(lcfg_end.get("campaign_victory_title", "SECTOR MILESTONE CLEARED (WAVE 40)!"))
		star_line = "CAMPAIGN STARS: %s (%d/3 this mission  •  Campaign Total: %d/%d)\n%s" % [
			Balance.format_star_badge(run_stars),
			run_stars,
			GameState.get_total_campaign_stars(),
			GameState.get_max_campaign_stars(),
			str(lcfg_end.get("campaign_victory_body", "")),
		]
	else:
		end_title_label.text = "DEFEAT - %s LOST (WAVE %d)" % [str(lcfg_end.get("planet_name", "CITADEL")).to_upper(), GameState.mission.wave_number]

	var best_w: int = GameState.get_level_best_wave(GameState.selected_map_level)
	var review: Dictionary = ComedyLines.get_end_of_run_review(outcome, m)
	var end_vo_beats: Array = review.get("vo_beats", [])
	if not end_vo_beats.is_empty():
		play_comms_sequence(end_vo_beats, true)
	var endless_hint: String = ""
	if outcome == "won":
		endless_hint = "Endless Milestones: W45 (+15R) • W50 (+25R) • W60 (+40R) • W75 (+60R)"
	elif GameState.is_endless_mode:
		var cleared_ms: PackedStringArray = []
		for mw in [45, 50, 60, 75]:
			if bool(m.cleared_waves.get(mw, false)):
				cleared_ms.append("W%d %s" % [mw, str(Balance.ENDLESS_MILESTONES[mw]["title"])])
		endless_hint = ("Endless Badges Earned: " + ", ".join(cleared_ms)) if not cleared_ms.is_empty() else "Next Endless Milestone: Wave 45 (+15 Bonus Research!)"
	end_stats_label.text = "\n".join(([star_line, ""] if star_line != "" else []) + [
		"* PERFORMANCE REVIEW: %s" % str(review.get("badge", "")),
		str(review.get("note", "")),
		"",
		reason,
		"Mission Time: %.1f s | Wave: %d | Waves Cleared: %d | Sector Best: Wave %d" % [
			GameState.mission_elapsed_seconds,
			m.wave_number,
			m.stats["waves_completed"],
			best_w,
		],
		"Time Abilities -> Freeze: %d (T%d) | Overclock: %d (T%d) | Rewind: %d (T%d)" % [
			m.stats["powers_used"]["pause"], GameState.get_ability_level("pause"),
			m.stats["powers_used"]["haste"], GameState.get_ability_level("haste"),
			m.stats["powers_used"]["rewind"], GameState.get_ability_level("rewind"),
		],
		"Chrono-Citadel -> Stage %d / 3 | Citadel Dmg: %d | Kills: %d" % [
			m.citadel_stage, int(round(m.citadel_total_damage)), m.citadel_total_kills
		],
		"Money Earned: $%d | Research Earned: %d R (Persistent Total: %d R)" % [
			m.stats["money_earned"],
			m.stats["research_earned"],
			GameState.meta_research,
		],
	] + _build_end_screen_top_towers_lines() + ([endless_hint] if endless_hint != "" else []))


func _build_end_screen_top_towers_lines() -> Array:
	if map_ref == null or not map_ref.has_method("get_all_towers"):
		return []
	var towers: Array = map_ref.get_all_towers()
	var entries: Array[Dictionary] = []
	for t in towers:
		if t == null or not is_instance_valid(t):
			continue
		var dmg: float = float(t.total_damage_dealt)
		var kills: int = int(t.total_kills)
		if dmg <= 0.0 and kills <= 0:
			continue
		var tname: String = str(Balance.TOWERS.get(t.tower_type, {}).get("name", t.tower_type))
		var tier_tag: String = " [Apex]" if t.apex_tier >= 2 else (" [T4]" if t.apex_tier == 1 else "")
		var pad_tag: String = (" (P%d)" % (t.pad_index + 1)) if t.pad_index >= 0 else ""
		entries.append({"label": "%s%s%s" % [tname, tier_tag, pad_tag], "dmg": dmg, "kills": kills})
	if entries.is_empty():
		return []
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a["dmg"]), float(b["dmg"])):
			return int(a["kills"]) > int(b["kills"])
		return float(a["dmg"]) > float(b["dmg"])
	)
	var lines: Array = ["", "TOP TOWERS (Damage & Kills):"]
	var show_n: int = mini(5, entries.size())
	for idx in range(show_n):
		var e: Dictionary = entries[idx]
		lines.append("  %d. %s: %d dmg | %d kills" % [idx + 1, str(e["label"]), int(round(float(e["dmg"]))), int(e["kills"])])
	return lines


func _on_mission_reset() -> void:
	end_overlay.visible = false
	if end_endless_button != null:
		end_endless_button.visible = false
	surge_banner.visible = false
	prompt_banner.visible = false
	pause_overlay.visible = false
	if guide_panel != null and _current_guide_beat != "startup":
		guide_panel.visible = false
		_current_guide_beat = ""
	if recipes_overlay != null:
		recipes_overlay.visible = false
	if analytics_overlay != null:
		analytics_overlay.visible = false
	if citadel_overlay != null:
		citadel_overlay.visible = false
	if type_guide_popover != null:
		type_guide_popover.visible = false
	_selected_sacrifice_ids.clear()
	_sacrifice_refinery_checked = false
	if enemy_inspector_panel != null:
		enemy_inspector_panel.visible = false
	_guide_paused_game = false
	get_tree().paused = false
	_banner_timer = 0.0
	_last_summary_text = ""
	_wave_intel_hidden_for_wave = -1
	_wave_intel_pinned_in_combat = false
	_last_wave_intel_sig = ""
	if comms_toast_panel != null:
		comms_toast_panel.visible = false
	_stop_voice_playback()
	_comms_timer = 0.0
	_comms_cooldown = 0.0
	_mid_wave_banter_timer = 0.0
	_wave_had_leak = false
	_comms_last_wave_banter = -1
	if pause_voice_volume_slider != null:
		pause_voice_volume_slider.value = round(GameState.voice_volume * 100.0)
	if pause_voice_volume_label != null:
		pause_voice_volume_label.text = "Voice: %d%%" % int(round(GameState.voice_volume * 100.0))
	if pause_voice_mute_check != null:
		pause_voice_mute_check.button_pressed = GameState.voice_muted
	_apply_voice_volume()
	_selected_pad_idx = -1
	_selected_tower = null
	_citadel_selected = false
	_inspected_enemy = null
	_hovered_button = null
	_tapped_info_button = null
	_sell_confirm_armed = false
	if pause_auto_wave_check != null:
		pause_auto_wave_check.button_pressed = GameState.auto_wave_enabled
	if pause_sfx_mute_check != null and SfxManager != null:
		pause_sfx_mute_check.button_pressed = SfxManager.muted
	if pause_dmg_popups_check != null:
		pause_dmg_popups_check.button_pressed = GameState.show_damage_numbers
	_event_feed.clear()
	event_feed_label.text = "Events: (none yet)"
	_check_teaching_prompt()
	_refresh_hover_info()


func _on_start_wave_pressed() -> void:
	if wave_manager_ref != null and wave_manager_ref.can_call_next_wave_early():
		if _early_call_armed_timer <= 0.0:
			_early_call_armed_timer = 3.0
			_refresh_all()
			return
		_early_call_armed_timer = 0.0
		wave_manager_ref.call_next_wave_early()
		_refresh_all()
		return
	_early_call_armed_timer = 0.0
	start_wave_requested.emit()


func _on_restart_pressed() -> void:
	GameState.reset_mission()
	restart_requested.emit()
