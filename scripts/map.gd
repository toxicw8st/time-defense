extends Node2D
class_name GameMap

signal pad_selected(pad_index: int)
signal tower_selected(tower: TowerUnit)
signal enemy_inspected(enemy: EnemyUnit)
signal citadel_clicked
signal selection_cleared
signal staged_placement_changed(active: bool)
signal tower_placed(tower_type: String)

const MAP_WIDTH: float = 940.0
const MAP_HEIGHT: float = 480.0

## Level 1 default S-path waypoints (~1891 px). Kept as static const for test suite compatibility.
const PATH_WAYPOINTS: Array[Vector2] = [
	Vector2(110, 75),
	Vector2(645, 75),
	Vector2(715, 130),
	Vector2(715, 185),
	Vector2(645, 240),
	Vector2(265, 240),
	Vector2(195, 295),
	Vector2(195, 350),
	Vector2(265, 405),
	Vector2(775, 405),
]

## Level 1 default 20 build slots organized strictly into 4 horizontal placement rows (y = 32, 157, 322, 449).
const BUILD_PAD_POSITIONS: Array[Vector2] = [
	Vector2(220, 32),  # P1  (Row 1)
	Vector2(380, 32),  # P2  (Row 1)
	Vector2(540, 32),  # P3  (Row 1)
	Vector2(250, 157), # P4  (Row 2)
	Vector2(380, 157), # P5  (Row 2)
	Vector2(510, 157), # P6  (Row 2)
	Vector2(640, 157), # P7  (Row 2)
	Vector2(770, 157), # P8  (Row 2)
	Vector2(765, 322), # P9  (Row 3)
	Vector2(295, 322), # P10 (Row 3)
	Vector2(430, 322), # P11 (Row 3)
	Vector2(565, 322), # P12 (Row 3)
	Vector2(380, 449), # P13 (Row 4)
	Vector2(570, 449), # P14 (Row 4)
	Vector2(300, 32),  # P15 (Row 1)
	Vector2(460, 32),  # P16 (Row 1)
	Vector2(665, 322), # P17 (Row 3)
	Vector2(285, 449), # P18 (Row 4)
	Vector2(475, 449), # P19 (Row 4)
	Vector2(665, 449), # P20 (Row 4)
]

const ROW_DEFS: Array[Dictionary] = [
	{"row": 1, "y": 32.0, "x_min": 200.0, "x_max": 560.0, "label": "ROW 1"},
	{"row": 2, "y": 157.0, "x_min": 230.0, "x_max": 790.0, "label": "ROW 2"},
	{"row": 3, "y": 322.0, "x_min": 275.0, "x_max": 785.0, "label": "ROW 3"},
	{"row": 4, "y": 449.0, "x_min": 265.0, "x_max": 685.0, "label": "ROW 4"},
]

const ENEMY_BASE_POS: Vector2 = Vector2(58, 75)
const PLAYER_BASE_POS: Vector2 = Vector2(842, 405)
const REFINERY_ANNEX_RECT: Rect2 = Rect2(16, 195, 134, 268)
const PAD_SIZE: float = 36.0
const PAD_TOUCH_RADIUS: float = 34.0
const PAD_DRAG_SNAP_RADIUS: float = 56.0
const ZONE_SNAP_MARGIN: float = 20.0
const MIN_TOWER_SPACING: float = 30.0
const MIN_PATH_CLEARANCE: float = 36.5

@onready var map_click_area: Control = $MapClickArea
@onready var enemy_path: Path2D = $EnemyPath
@onready var towers_container: Node2D = $TowersContainer
@onready var enemies_container: Node2D = $EnemiesContainer
@onready var projectiles_container: Node2D = $ProjectilesContainer
@onready var effects_container: Node2D = $EffectsContainer

var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
var tower_scene: PackedScene = preload("res://scenes/tower.tscn")
var projectile_scene: PackedScene = preload("res://scenes/projectile.tscn")

var current_level_id: int = 1
var active_path_waypoints: Array[Vector2] = []
var active_pad_positions: Array[Vector2] = []
var active_placement_zones: Array[Dictionary] = []
var active_enemy_base_pos: Vector2 = ENEMY_BASE_POS
var active_player_base_pos: Vector2 = PLAYER_BASE_POS

var next_enemy_id: int = 1
var next_tower_id: int = 1
var leak_flash_timer: float = 0.0
var hive_beam_timer: float = 0.0
var surge_explosion_timer: float = 0.0
var surge_explosion_max_timer: float = 1.65
var surge_explosion_sparks: Array[Dictionary] = []
var ability_fx_type: String = ""
var ability_fx_timer: float = 0.0
var ability_fx_max_timer: float = 1.65
var ability_fx_particles: Array[Dictionary] = []
var hovered_pad_index: int = -1
var selected_pad_index: int = -1
var selected_zone_index: int = -1
var selected_drop_pos: Vector2 = Vector2(-1.0, -1.0)
var selected_tower: TowerUnit = null
var selected_citadel: bool = false
var preview_tower_type: String = ""
var pending_build_type: String = ""
var pad_occupancy: Array[TowerUnit] = []
var placed_towers: Array[TowerUnit] = []
var floating_texts: Array[Dictionary] = []
var apex_shockwaves: Array[Dictionary] = []
var death_bursts: Array[Dictionary] = []
var rust_clouds: Array[Dictionary] = [] # Phase 5B: Rust-Belcher lingering DR dust clouds
var slag_pools: Array[Dictionary] = [] # Part 2: Solar Plasma Artillery (mortar+laser) lingering molten burn pools
var aim_picking_tower: TowerUnit = null # Part 2/3: Player picking aim point (laser+laser, mortar+mortar, Lock-Spot drones)
var citadel_beams: Array[Dictionary] = []
var rewind_trails: Array[Dictionary] = []
var active_relay_links: Array[Dictionary] = []
var economy_ref: Node = null
var extra_left_margin: float = 0.0
var extra_right_margin: float = 0.0
var extra_top_margin: float = 0.0
var extra_bottom_margin: float = 0.0
var visual_time: float = 0.0

# P0 Performance caches: static backdrop canvas, projectile pool, per-frame active enemy & Conduit shield caches
const MAX_PROJECTILE_POOL: int = 160
const MAX_ACTIVE_BUBBLES: int = 8
const MAX_ACTIVE_TRACERS: int = 48
const MAX_FLOATING_TEXTS: int = 24
const MAX_DEATH_BURSTS: int = 12
const MAX_APEX_SHOCKWAVES: int = 10
var _static_layer: Node2D = null
var _battlefield_fx_overlay: Node2D = null
var _tower_badges_layer: Node2D = null
var _projectile_pool: Array[ProjectileEffect] = []
var _active_bubbles: Array[ProjectileEffect] = []
var _active_tracers: Array[ProjectileEffect] = []
var _active_enemies_cache: Array[EnemyUnit] = []
var _live_conduits_cache: Array[EnemyUnit] = []
var _cached_path_pts: PackedVector2Array = PackedVector2Array()
var _cached_chevrons: Array[Dictionary] = []
var _enemies_cache_frame: int = -1
var _enemies_cache_dirty: bool = true
var _conduit_refresh_accum: float = 0.0
var _idle_redraw_accum: float = 0.0
var _combat_redraw_accum: float = 0.0
var _ambient_particles: Array[Dictionary] = []

var drag_tower_type: String = ""
var drag_local_pos: Vector2 = Vector2.ZERO
var drag_snap_pad_index: int = -1
var drag_zone_index: int = -1
var drag_valid_drop: bool = false
var drag_drop_pos: Vector2 = Vector2.ZERO
var drag_status_reason: String = ""
var drag_merge_target: TowerUnit = null
var drag_merge_combo_type: String = ""
var staged_tower_type: String = ""
var staged_drop_pos: Vector2 = Vector2(-1.0, -1.0)
var staged_zone_index: int = -1
var staged_snap_pad_index: int = -1
var staged_merge_target: TowerUnit = null
var staged_merge_combo_type: String = ""
var staged_merge_cost: int = 0
var staged_valid: bool = false
var staged_status_reason: String = ""
var combine_source_tower: TowerUnit = null
var inspected_enemy: EnemyUnit = null
var _shake_timer: float = 0.0
var _shake_intensity: float = 0.0
var _draw_shake_offset: Vector2 = Vector2.ZERO

# Interactive Battlefield Zoom & Pan Camera (1.0x full overview -> 2.5x close-up tower inspection)
const MIN_USER_ZOOM: float = 1.0
const MAX_USER_ZOOM: float = 2.5
var user_zoom: float = 1.0
var user_pan: Vector2 = Vector2.ZERO
var _base_viewport_rect: Rect2 = Rect2(0.0, 64.0, MAP_WIDTH, MAP_HEIGHT)
var _base_pos: Vector2 = Vector2(0.0, 64.0)
var _base_scale: float = 1.0


static func get_level_config(level_id: int) -> Dictionary:
	var lid: int = clampi(level_id, 1, 5)
	if lid == 1:
		return {
			"id": 1,
			"planet_id": "aegis_prime",
			"name": "ROCK 42: OUTER SURFACE",
			"biome": "Lunar Orbital Outpost",
			"zone_rule": "4 Horizontal Row Zones",
			"accent": Color(0.32, 0.74, 0.98),
			"bg_base": Color(0.055, 0.08, 0.13),
			"road_shadow": Color(0.02, 0.04, 0.08, 0.84),
			"road_curb": Color(0.24, 0.36, 0.50),
			"road_bed": Color(0.11, 0.16, 0.24),
			"road_center": Color(0.17, 0.24, 0.35),
			"zone_fill": Color(0.06, 0.12, 0.21, 0.72),
			"ambient_fx": "lunar_dust",
			"ambient_color": Color(0.72, 0.88, 1.0),
			"enemy_base_pos": ENEMY_BASE_POS,
			"player_base_pos": PLAYER_BASE_POS,
			"waypoints": PATH_WAYPOINTS.duplicate(),
			"zones": [
				{"id": 1, "label": "ROW 1", "rect": Rect2(165.0, 14.0, 495.0, 36.0)},
				{"id": 2, "label": "ROW 2", "rect": Rect2(180.0, 135.0, 485.0, 44.0)},
				{"id": 3, "label": "EAST RIDGE", "rect": Rect2(760.0, 56.0, 138.0, 240.0)},
				{"id": 4, "label": "ROW 3", "rect": Rect2(268.0, 300.0, 520.0, 44.0)},
				{"id": 5, "label": "ROW 4", "rect": Rect2(215.0, 431.0, 510.0, 36.0)},
			],
			"pads": BUILD_PAD_POSITIONS.duplicate(),
		}
	elif lid == 2:
		var z2: Array[Dictionary] = [
			{"id": 1, "label": "COL 1", "rect": Rect2(246.0, 68.0, 88.0, 306.0)},
			{"id": 2, "label": "COL 2", "rect": Rect2(476.0, 118.0, 88.0, 306.0)},
			{"id": 3, "label": "COL 3", "rect": Rect2(696.0, 68.0, 88.0, 306.0)},
			{"id": 4, "label": "WEST OVERLOOK", "rect": Rect2(18.0, 52.0, 108.0, 126.0)},
		]
		var p2: Array[Vector2] = [
			Vector2(290, 95), Vector2(290, 145), Vector2(290, 195), Vector2(290, 245), Vector2(290, 295), Vector2(290, 345),
			Vector2(520, 145), Vector2(520, 195), Vector2(520, 245), Vector2(520, 295), Vector2(520, 345), Vector2(520, 395),
			Vector2(740, 95), Vector2(740, 145), Vector2(740, 195), Vector2(740, 245), Vector2(740, 295), Vector2(740, 345),
			Vector2(272, 170), Vector2(538, 220),
		]
		return {
			"id": 2,
			"planet_id": "verdant_9",
			"name": "ROCK 42: UTILITY DECKS",
			"biome": "Bioluminescent Jungle Canyon",
			"zone_rule": "3 Vertical Column Zones",
			"accent": Color(0.32, 0.90, 0.62),
			"bg_base": Color(0.045, 0.095, 0.08),
			"road_shadow": Color(0.02, 0.05, 0.04, 0.84),
			"road_curb": Color(0.22, 0.42, 0.32),
			"road_bed": Color(0.10, 0.19, 0.15),
			"road_center": Color(0.15, 0.28, 0.21),
			"zone_fill": Color(0.05, 0.15, 0.12, 0.74),
			"ambient_fx": "jungle_spores",
			"ambient_color": Color(0.46, 1.0, 0.72),
			"enemy_base_pos": Vector2(175, 42),
			"player_base_pos": Vector2(845, 92),
			"waypoints": [
				Vector2(175, 85),
				Vector2(175, 390),
				Vector2(225, 430),
				Vector2(355, 430),
				Vector2(405, 390),
				Vector2(405, 100),
				Vector2(455, 60),
				Vector2(585, 60),
				Vector2(635, 100),
				Vector2(635, 390),
				Vector2(685, 430),
				Vector2(795, 430),
				Vector2(845, 390),
				Vector2(845, 150),
			],
			"zones": z2,
			"pads": p2,
		}
	elif lid == 3:
		var z3: Array[Dictionary] = [
			{"id": 1, "label": "ISLAND NW", "rect": Rect2(195.0, 114.0, 218.0, 88.0)},
			{"id": 2, "label": "ISLAND NE", "rect": Rect2(438.0, 114.0, 218.0, 88.0)},
			{"id": 3, "label": "ISLAND SW", "rect": Rect2(255.0, 288.0, 224.0, 84.0)},
			{"id": 4, "label": "ISLAND SE", "rect": Rect2(506.0, 288.0, 232.0, 84.0)},
			{"id": 5, "label": "NORTH RIDGE", "rect": Rect2(160.0, 8.0, 515.0, 28.0)},
			{"id": 6, "label": "EAST OVERLOOK", "rect": Rect2(760.0, 60.0, 146.0, 265.0)},
		]
		var p3: Array[Vector2] = [
			Vector2(235, 140), Vector2(305, 140), Vector2(375, 140), Vector2(270, 178), Vector2(340, 178),
			Vector2(475, 140), Vector2(545, 140), Vector2(615, 140), Vector2(510, 178), Vector2(580, 178),
			Vector2(295, 314), Vector2(370, 314), Vector2(445, 314), Vector2(332, 350), Vector2(408, 350),
			Vector2(545, 314), Vector2(625, 314), Vector2(705, 314), Vector2(585, 350), Vector2(665, 350),
		]
		return {
			"id": 3,
			"planet_id": "cryo_vesper",
			"name": "ROCK 42: CRYO-COOLANT",
			"biome": "Glacial Crystal Islands",
			"zone_rule": "4 Central Island Fortresses",
			"accent": Color(0.68, 0.54, 1.0),
			"bg_base": Color(0.055, 0.07, 0.15),
			"road_shadow": Color(0.02, 0.03, 0.09, 0.84),
			"road_curb": Color(0.38, 0.48, 0.76),
			"road_bed": Color(0.14, 0.19, 0.34),
			"road_center": Color(0.22, 0.30, 0.48),
			"zone_fill": Color(0.08, 0.11, 0.24, 0.74),
			"ambient_fx": "ice_snow",
			"ambient_color": Color(0.78, 0.90, 1.0),
			"enemy_base_pos": Vector2(58, 70),
			"player_base_pos": Vector2(842, 415),
			"waypoints": [
				Vector2(110, 70),
				Vector2(665, 70),
				Vector2(710, 115),
				Vector2(710, 205),
				Vector2(665, 245),
				Vector2(240, 245),
				Vector2(195, 285),
				Vector2(195, 375),
				Vector2(240, 415),
				Vector2(775, 415),
			],
			"zones": z3,
			"pads": p3,
		}
	elif lid == 4:
		var z4: Array[Dictionary] = [
			{"id": 1, "label": "NORTH BASTION", "rect": Rect2(240.0, 116.0, 245.0, 88.0)},
			{"id": 2, "label": "EAST SANCTUM", "rect": Rect2(570.0, 116.0, 158.0, 128.0)},
			{"id": 3, "label": "SOUTH BASTION", "rect": Rect2(255.0, 316.0, 255.0, 68.0)},
			{"id": 4, "label": "SE KEEP", "rect": Rect2(540.0, 280.0, 188.0, 104.0)},
			{"id": 5, "label": "EAST WALL", "rect": Rect2(834.0, 68.0, 88.0, 344.0)},
		]
		var p4: Array[Vector2] = [
			Vector2(275, 142), Vector2(355, 142), Vector2(435, 142), Vector2(315, 180), Vector2(395, 180),
			Vector2(605, 145), Vector2(685, 145), Vector2(645, 182), Vector2(605, 218), Vector2(685, 218),
			Vector2(295, 352), Vector2(360, 352), Vector2(420, 352), Vector2(480, 352), Vector2(325, 340),
			Vector2(575, 310), Vector2(635, 310), Vector2(695, 310), Vector2(605, 355), Vector2(675, 355),
		]
		return {
			"id": 4,
			"planet_id": "pyro_forge",
			"name": "ROCK 42: SMELTING TUNNELS",
			"biome": "Volcanic Caldera Spiral",
			"zone_rule": "4 Spiral Core & Bastion Pockets",
			"accent": Color(0.98, 0.62, 0.26),
			"bg_base": Color(0.10, 0.06, 0.05),
			"road_shadow": Color(0.05, 0.02, 0.01, 0.86),
			"road_curb": Color(0.56, 0.30, 0.16),
			"road_bed": Color(0.18, 0.10, 0.08),
			"road_center": Color(0.28, 0.15, 0.10),
			"zone_fill": Color(0.15, 0.09, 0.07, 0.76),
			"ambient_fx": "volcanic_embers",
			"ambient_color": Color(1.0, 0.68, 0.24),
			"enemy_base_pos": Vector2(58, 125),
			"player_base_pos": Vector2(495, 265),
			"waypoints": [
				Vector2(110, 125),
				Vector2(175, 125),
				Vector2(215, 70),
				Vector2(745, 70),
				Vector2(790, 115),
				Vector2(790, 385),
				Vector2(745, 430),
				Vector2(240, 430),
				Vector2(195, 385),
				Vector2(195, 305),
				Vector2(240, 265),
				Vector2(425, 265),
			],
			"zones": z4,
			"pads": p4,
		}
	else:
		var z5: Array[Dictionary] = [
			{"id": 1, "label": "PILLBOX 1", "rect": Rect2(128.0, 14.0, 225.0, 34.0)},
			{"id": 2, "label": "PILLBOX 2", "rect": Rect2(242.0, 224.0, 186.0, 122.0)},
			{"id": 3, "label": "PILLBOX 3", "rect": Rect2(520.0, 142.0, 100.0, 268.0)},
			{"id": 4, "label": "PILLBOX 4", "rect": Rect2(714.0, 86.0, 144.0, 256.0)},
			{"id": 5, "label": "PILLBOX 5", "rect": Rect2(185.0, 434.0, 520.0, 34.0)},
		]
		var p5: Array[Vector2] = [
			Vector2(155, 35), Vector2(215, 35), Vector2(275, 35),
			Vector2(275, 255), Vector2(335, 255), Vector2(395, 255), Vector2(305, 315), Vector2(375, 315),
			Vector2(570, 175), Vector2(570, 235), Vector2(570, 295), Vector2(570, 355),
			Vector2(755, 130), Vector2(815, 130), Vector2(785, 210), Vector2(755, 290), Vector2(815, 290),
			Vector2(260, 451), Vector2(430, 451), Vector2(600, 451),
		]
		return {
			"id": 5,
			"planet_id": "xeno_singularity",
			"name": "ROCK 42: PARADOX CORE",
			"biome": "Alien Hive Homeworld",
			"zone_rule": "5 Switchback Kill-Box Pillboxes",
			"accent": Color(0.96, 0.34, 0.56),
			"bg_base": Color(0.09, 0.04, 0.08),
			"road_shadow": Color(0.04, 0.01, 0.04, 0.86),
			"road_curb": Color(0.54, 0.20, 0.36),
			"road_bed": Color(0.17, 0.07, 0.13),
			"road_center": Color(0.27, 0.11, 0.20),
			"zone_fill": Color(0.14, 0.06, 0.12, 0.76),
			"ambient_fx": "void_ash",
			"ambient_color": Color(0.96, 0.48, 0.86),
			"enemy_base_pos": Vector2(58, 80),
			"player_base_pos": Vector2(860, 395),
			"waypoints": [
				Vector2(110, 80),
				Vector2(330, 80),
				Vector2(330, 175),
				Vector2(195, 175),
				Vector2(195, 395),
				Vector2(475, 395),
				Vector2(475, 95),
				Vector2(665, 95),
				Vector2(665, 395),
				Vector2(800, 395),
			],
			"zones": z5,
			"pads": p5,
		}


static func get_pad_row_number(pad_idx: int) -> int:
	if pad_idx < 0 or pad_idx >= BUILD_PAD_POSITIONS.size():
		return 1
	var py: float = BUILD_PAD_POSITIONS[pad_idx].y
	for rdef in ROW_DEFS:
		if absf(py - float(rdef["y"])) <= 6.0:
			return int(rdef["row"])
	return 1


func load_level(level_id: int) -> void:
	current_level_id = clampi(level_id, 1, 5)
	var cfg: Dictionary = get_level_config(current_level_id)
	active_path_waypoints.clear()
	for pt in cfg["waypoints"]:
		active_path_waypoints.append(pt)
	active_pad_positions.clear()
	for pt in cfg["pads"]:
		active_pad_positions.append(pt)
	active_placement_zones.clear()
	for z in cfg["zones"]:
		active_placement_zones.append(z.duplicate(true))
	active_enemy_base_pos = cfg["enemy_base_pos"]
	active_player_base_pos = cfg["player_base_pos"]
	_build_path_curve()
	_init_ambient_particles()
	cancel_staged_placement()
	clear_all_towers()
	reset_user_zoom()
	_queue_static_redraw()
	queue_redraw()


func _init_ambient_particles() -> void:
	_ambient_particles.clear()
	for i in range(24):
		var seed_a: float = float((i * 73 + current_level_id * 19) % 100) / 100.0
		var seed_b: float = float((i * 41 + current_level_id * 37) % 100) / 100.0
		_ambient_particles.append({
			"x": seed_a * MAP_WIDTH,
			"y": seed_b * MAP_HEIGHT,
			"phase": float(i) * 0.73,
			"size": 1.1 + float(i % 3) * 0.55,
			"speed": 6.0 + float((i * 17) % 14),
		})


func get_zone_label_for_pad(pad_idx: int) -> String:
	if pad_idx >= 0 and pad_idx < active_pad_positions.size():
		var z_idx: int = find_zone_for_point(active_pad_positions[pad_idx], 12.0)
		if z_idx >= 0 and z_idx < active_placement_zones.size():
			return str(active_placement_zones[z_idx]["label"])
	return "ROW %d" % get_pad_row_number(pad_idx)


func find_zone_for_point(local_pos: Vector2, snap_margin: float = ZONE_SNAP_MARGIN) -> int:
	for i in range(active_placement_zones.size()):
		var r: Rect2 = active_placement_zones[i]["rect"]
		if r.has_point(local_pos):
			return i
	var best_idx: int = -1
	var best_dist_sq: float = snap_margin * snap_margin
	for i in range(active_placement_zones.size()):
		var r: Rect2 = active_placement_zones[i]["rect"]
		var clamped := Vector2(
			clampf(local_pos.x, r.position.x, r.end.x),
			clampf(local_pos.y, r.position.y, r.end.y)
		)
		var d_sq: float = local_pos.distance_squared_to(clamped)
		if d_sq <= best_dist_sq:
			best_dist_sq = d_sq
			best_idx = i
	return best_idx


func clamp_point_to_zone(local_pos: Vector2, zone_idx: int) -> Vector2:
	if zone_idx < 0 or zone_idx >= active_placement_zones.size():
		return local_pos
	var r: Rect2 = active_placement_zones[zone_idx]["rect"]
	var margin_x: float = minf(16.0, r.size.x * 0.5)
	var margin_y: float = minf(16.0, r.size.y * 0.5)
	var cx: float = r.get_center().x if r.size.x <= 40.0 else clampf(local_pos.x, r.position.x + margin_x, r.end.x - margin_x)
	var cy: float = r.get_center().y if r.size.y <= 40.0 else clampf(local_pos.y, r.position.y + margin_y, r.end.y - margin_y)
	return Vector2(cx, cy)


func evaluate_drop_position(local_pos: Vector2, incoming_tower_type: String = "") -> Dictionary:
	var eff_in_type: String = incoming_tower_type if incoming_tower_type != "" else (drag_tower_type if drag_tower_type != "" else pending_build_type)
	if eff_in_type != "" and Balance.BASE_TOWER_KEYS.has(eff_in_type):
		var target_t: TowerUnit = _find_tower_at(local_pos, 28.0)
		if target_t != null and target_t.can_combine():
			var combo_key: String = Balance.get_combo_key(target_t.tower_type, eff_in_type)
			if Balance.TOWERS.has(combo_key):
				var cur_ranks: int = target_t.get_total_upgrade_ranks()
				var meets_ranks: bool = GameState.is_sandbox_mode or Balance.COMBINE_MIN_TOTAL_RANKS <= 0 or cur_ranks >= Balance.COMBINE_MIN_TOTAL_RANKS
				var total_cost: int = int(Balance.TOWERS[eff_in_type]["cost"]) + Balance.get_merge_surcharge(target_t.tower_type, eff_in_type)
				var can_pay: bool = GameState.is_sandbox_mode or GameState.mission.economy["money"] >= total_cost
				var rsn: String = "COMBINE -> %s ($%d)" % [str(Balance.TOWERS[combo_key]["name"]), total_cost]
				if not meets_ranks:
					rsn = "NEED %d+ UPGRADE RANKS (%d/%d)" % [Balance.COMBINE_MIN_TOTAL_RANKS, cur_ranks, Balance.COMBINE_MIN_TOTAL_RANKS]
				elif not can_pay:
					rsn = "NEED $%d TO COMBINE" % total_cost
				return {
					"valid": meets_ranks and can_pay,
					"mode": "combine",
					"pos": target_t.position,
					"zone_idx": find_zone_for_point(target_t.position, ZONE_SNAP_MARGIN),
					"pad_idx": target_t.pad_index,
					"zone_label": "COMBINE",
					"merge_target": target_t,
					"combo_type": combo_key,
					"merge_cost": total_cost,
					"reason": rsn,
				}

	# Freeform placement: anywhere on the asteroid surface outside the track, Refinery, Rift, Citadel, and other towers!
	var candidate_pos: Vector2 = local_pos
	if candidate_pos.x < 24.0 or candidate_pos.x > MAP_WIDTH - 24.0 or candidate_pos.y < 24.0 or candidate_pos.y > MAP_HEIGHT - 24.0:
		return {
			"valid": false,
			"mode": "build",
			"pos": Vector2(clampf(candidate_pos.x, 24.0, MAP_WIDTH - 24.0), clampf(candidate_pos.y, 24.0, MAP_HEIGHT - 24.0)),
			"zone_idx": -1,
			"pad_idx": -1,
			"zone_label": "OPEN DECK",
			"merge_target": null,
			"combo_type": "",
			"reason": "OUT OF BOUNDS",
		}

	if REFINERY_ANNEX_RECT.grow(14.0).has_point(candidate_pos):
		return {
			"valid": false,
			"mode": "build",
			"pos": candidate_pos,
			"zone_idx": -1,
			"pad_idx": -1,
			"zone_label": "OPEN DECK",
			"merge_target": null,
			"combo_type": "",
			"reason": "BLOCKED BY REFINERY",
		}

	if candidate_pos.distance_to(active_enemy_base_pos) < 46.0:
		return {
			"valid": false,
			"mode": "build",
			"pos": candidate_pos,
			"zone_idx": -1,
			"pad_idx": -1,
			"zone_label": "OPEN DECK",
			"merge_target": null,
			"combo_type": "",
			"reason": "TOO CLOSE TO RIFT",
		}

	if candidate_pos.distance_to(active_player_base_pos) < 52.0:
		return {
			"valid": false,
			"mode": "build",
			"pos": candidate_pos,
			"zone_idx": -1,
			"pad_idx": -1,
			"zone_label": "OPEN DECK",
			"merge_target": null,
			"combo_type": "",
			"reason": "TOO CLOSE TO CITADEL",
		}

	if enemy_path != null and enemy_path.curve != null and enemy_path.curve.point_count >= 2:
		var on_path: Vector2 = enemy_path.curve.get_closest_point(candidate_pos)
		if candidate_pos.distance_to(on_path) < MIN_PATH_CLEARANCE:
			return {
				"valid": false,
				"mode": "build",
				"pos": candidate_pos,
				"zone_idx": -1,
				"pad_idx": -1,
				"zone_label": "OPEN DECK",
				"merge_target": null,
				"combo_type": "",
				"reason": "CANNOT PLACE ON TRACK",
			}

	for t in get_all_towers():
		if candidate_pos.distance_to(t.position) < MIN_TOWER_SPACING:
			return {
				"valid": false,
				"mode": "build",
				"pos": candidate_pos,
				"zone_idx": -1,
				"pad_idx": -1,
				"zone_label": "OPEN DECK",
				"merge_target": null,
				"combo_type": "",
				"reason": "TOO CLOSE TO TOWER",
			}

	var snap_pad: int = -1
	var best_pad_d2: float = 10.0 * 10.0
	for i in range(active_pad_positions.size()):
		if pad_occupancy[i] != null:
			continue
		var d2: float = candidate_pos.distance_squared_to(active_pad_positions[i])
		if d2 <= best_pad_d2:
			best_pad_d2 = d2
			snap_pad = i

	return {
		"valid": true,
		"mode": "build",
		"pos": candidate_pos,
		"zone_idx": 0,
		"pad_idx": snap_pad,
		"zone_label": "OPEN DECK",
		"merge_target": null,
		"combo_type": "",
		"reason": "READY TO PLACE",
	}


func find_nearest_open_pad(local_pos: Vector2, max_radius: float = PAD_DRAG_SNAP_RADIUS) -> int:
	var best_idx: int = -1
	var best_dist_sq: float = max_radius * max_radius
	for i in range(active_pad_positions.size()):
		if pad_occupancy[i] != null:
			continue
		var d_sq: float = local_pos.distance_squared_to(active_pad_positions[i])
		if d_sq <= best_dist_sq:
			best_dist_sq = d_sq
			best_idx = i
	return best_idx


func update_drag_placement(tower_type: String, global_screen_pos: Vector2) -> int:
	drag_tower_type = tower_type
	var eff_scale: Vector2 = Vector2(maxf(0.01, scale.x), maxf(0.01, scale.y))
	drag_local_pos = (global_screen_pos - position) / eff_scale
	var eval: Dictionary = evaluate_drop_position(drag_local_pos, tower_type)
	drag_valid_drop = bool(eval["valid"])
	drag_drop_pos = eval["pos"]
	drag_zone_index = int(eval["zone_idx"])
	drag_snap_pad_index = int(eval["pad_idx"])
	drag_status_reason = str(eval["reason"])
	drag_merge_target = eval.get("merge_target", null)
	drag_merge_combo_type = str(eval.get("combo_type", ""))
	hovered_pad_index = drag_snap_pad_index
	queue_redraw()
	return (drag_zone_index if drag_zone_index >= 0 else 0) if drag_valid_drop else -1


func finish_drag_placement(tower_type: String, global_screen_pos: Vector2) -> TowerUnit:
	var eff_scale: Vector2 = Vector2(maxf(0.01, scale.x), maxf(0.01, scale.y))
	var local_pos: Vector2 = (global_screen_pos - position) / eff_scale
	var eval: Dictionary = evaluate_drop_position(local_pos, tower_type)
	drag_tower_type = ""
	drag_snap_pad_index = -1
	drag_zone_index = -1
	drag_valid_drop = false
	drag_merge_target = null
	drag_merge_combo_type = ""
	hovered_pad_index = -1
	queue_redraw()
	if bool(eval["valid"]):
		pending_build_type = ""
		if str(eval.get("mode", "build")) == "combine":
			var merge_t: TowerUnit = eval.get("merge_target", null)
			return combine_tower_with_shop(merge_t, tower_type)
		var p_idx: int = int(eval["pad_idx"])
		if p_idx >= 0 and pad_occupancy[p_idx] == null:
			return build_tower_on_pad(p_idx, tower_type)
		return build_tower_in_zone(eval["pos"], tower_type, int(eval["zone_idx"]))
	elif str(eval.get("mode", "")) == "combine":
		var fail_t: TowerUnit = eval.get("merge_target", null)
		var fail_pos: Vector2 = fail_t.position if fail_t != null else local_pos
		var rsn_txt: String = str(eval.get("reason", "CANNOT COMBINE"))
		spawn_floater(fail_pos + Vector2(-62.0, -32.0), rsn_txt + "!", Color(1.0, 0.45, 0.38))
		GameState.event_logged.emit(rsn_txt)
	return null


func cancel_drag_placement() -> void:
	drag_tower_type = ""
	drag_snap_pad_index = -1
	drag_zone_index = -1
	drag_valid_drop = false
	drag_merge_target = null
	drag_merge_combo_type = ""
	hovered_pad_index = -1
	pending_build_type = ""
	queue_redraw()


func has_staged_placement() -> bool:
	return staged_tower_type != ""


func is_staged_placement_valid() -> bool:
	return staged_tower_type != "" and staged_valid


func get_staged_screen_pos() -> Vector2:
	if not has_staged_placement():
		return Vector2(-1.0, -1.0)
	return staged_drop_pos * scale + position


func is_screen_pos_near_staged(global_screen_pos: Vector2, radius_px: float = 54.0) -> bool:
	if not has_staged_placement():
		return false
	return global_screen_pos.distance_to(get_staged_screen_pos()) <= radius_px


func get_staged_placement_cost() -> int:
	if not has_staged_placement():
		return 0
	if staged_merge_target != null and is_instance_valid(staged_merge_target) and staged_merge_cost > 0:
		return staged_merge_cost
	return Balance.get_tower_buy_cost(staged_tower_type)


func stage_drag_placement(tower_type: String, global_screen_pos: Vector2) -> bool:
	var eff_scale: Vector2 = Vector2(maxf(0.01, scale.x), maxf(0.01, scale.y))
	var local_pos: Vector2 = (global_screen_pos - position) / eff_scale
	drag_tower_type = ""
	drag_snap_pad_index = -1
	drag_zone_index = -1
	drag_valid_drop = false
	drag_merge_target = null
	drag_merge_combo_type = ""
	hovered_pad_index = -1
	# Dropped well outside the battlefield (e.g. back onto shop panel) cancels staging cleanly.
	if local_pos.x < -36.0 or local_pos.x > MAP_WIDTH + 36.0 or local_pos.y < -36.0 or local_pos.y > MAP_HEIGHT + 36.0:
		cancel_staged_placement()
		return false
	var clamped_local := Vector2(clampf(local_pos.x, 24.0, MAP_WIDTH - 24.0), clampf(local_pos.y, 24.0, MAP_HEIGHT - 24.0))
	var eval: Dictionary = evaluate_drop_position(clamped_local, tower_type)
	staged_tower_type = tower_type
	staged_drop_pos = eval["pos"]
	staged_zone_index = int(eval["zone_idx"])
	staged_snap_pad_index = int(eval["pad_idx"])
	staged_merge_target = eval.get("merge_target", null)
	staged_merge_combo_type = str(eval.get("combo_type", ""))
	staged_merge_cost = int(eval.get("merge_cost", 0))
	staged_valid = bool(eval["valid"])
	staged_status_reason = str(eval["reason"])
	pending_build_type = ""
	staged_placement_changed.emit(true)
	queue_redraw()
	return true


func update_staged_placement(global_screen_pos: Vector2) -> bool:
	if staged_tower_type == "":
		return false
	update_drag_placement(staged_tower_type, global_screen_pos)
	return drag_valid_drop


func finish_staged_reposition(global_screen_pos: Vector2) -> bool:
	if staged_tower_type == "":
		return false
	var eff_scale: Vector2 = Vector2(maxf(0.01, scale.x), maxf(0.01, scale.y))
	var local_pos: Vector2 = (global_screen_pos - position) / eff_scale
	var clamped_local := Vector2(clampf(local_pos.x, 24.0, MAP_WIDTH - 24.0), clampf(local_pos.y, 24.0, MAP_HEIGHT - 24.0))
	var eval: Dictionary = evaluate_drop_position(clamped_local, staged_tower_type)
	drag_tower_type = ""
	drag_snap_pad_index = -1
	drag_zone_index = -1
	drag_valid_drop = false
	drag_merge_target = null
	drag_merge_combo_type = ""
	hovered_pad_index = -1
	staged_drop_pos = eval["pos"]
	staged_zone_index = int(eval["zone_idx"])
	staged_snap_pad_index = int(eval["pad_idx"])
	staged_merge_target = eval.get("merge_target", null)
	staged_merge_combo_type = str(eval.get("combo_type", ""))
	staged_merge_cost = int(eval.get("merge_cost", 0))
	staged_valid = bool(eval["valid"])
	staged_status_reason = str(eval["reason"])
	staged_placement_changed.emit(true)
	queue_redraw()
	return staged_valid


func confirm_staged_placement() -> TowerUnit:
	if not is_staged_placement_valid():
		return null
	var t_type: String = staged_tower_type
	var pos: Vector2 = staged_drop_pos
	var eval: Dictionary = evaluate_drop_position(pos, t_type)
	cancel_staged_placement()
	if not bool(eval["valid"]):
		spawn_floater(pos + Vector2(-46.0, -28.0), str(eval.get("reason", "CANNOT PLACE")), Color(1.0, 0.45, 0.38))
		return null
	if str(eval.get("mode", "build")) == "combine":
		return combine_tower_with_shop(eval.get("merge_target", null), t_type)
	var p_idx: int = int(eval["pad_idx"])
	if p_idx >= 0 and pad_occupancy[p_idx] == null:
		return build_tower_on_pad(p_idx, t_type)
	return build_tower_in_zone(eval["pos"], t_type, int(eval["zone_idx"]))


func cancel_staged_placement() -> void:
	var was_staged: bool = (staged_tower_type != "")
	staged_tower_type = ""
	staged_drop_pos = Vector2(-1.0, -1.0)
	staged_zone_index = -1
	staged_snap_pad_index = -1
	staged_merge_target = null
	staged_merge_combo_type = ""
	staged_merge_cost = 0
	staged_valid = false
	staged_status_reason = ""
	pending_build_type = ""
	if was_staged:
		staged_placement_changed.emit(false)
		queue_redraw()


func set_viewport_margins(left_m: float, right_m: float, top_m: float = 0.0, bottom_m: float = 0.0) -> void:
	extra_left_margin = maxf(0.0, left_m)
	extra_right_margin = maxf(0.0, right_m)
	extra_top_margin = maxf(0.0, top_m)
	extra_bottom_margin = maxf(0.0, bottom_m)
	if map_click_area != null:
		map_click_area.offset_left = -extra_left_margin
		map_click_area.offset_top = -extra_top_margin
		map_click_area.offset_right = MAP_WIDTH + extra_right_margin
		map_click_area.offset_bottom = MAP_HEIGHT + extra_bottom_margin
	_queue_static_redraw()
	queue_redraw()


func set_base_layout(vp_rect: Rect2, base_pos: Vector2, base_scale: float) -> void:
	_base_viewport_rect = vp_rect
	_base_pos = base_pos
	_base_scale = maxf(0.1, base_scale)
	_apply_camera_transform()


func get_viewport_rect_screen() -> Rect2:
	return _base_viewport_rect


func _apply_camera_transform() -> void:
	if user_zoom <= 1.005:
		user_zoom = 1.0
		user_pan = Vector2.ZERO
		position = _base_pos
		scale = Vector2(_base_scale, _base_scale)
		queue_redraw()
		return

	var eff_scale: float = _base_scale * user_zoom
	var vc: Vector2 = _base_viewport_rect.get_center()
	var base_origin_from_vc: Vector2 = _base_pos - vc
	var raw_x: float = vc.x + base_origin_from_vc.x * user_zoom + user_pan.x
	var raw_y: float = vc.y + base_origin_from_vc.y * user_zoom + user_pan.y

	var map_w_px: float = MAP_WIDTH * eff_scale
	var map_h_px: float = MAP_HEIGHT * eff_scale
	var pos_x: float = raw_x
	var pos_y: float = raw_y

	if map_w_px <= _base_viewport_rect.size.x:
		pos_x = _base_viewport_rect.position.x + (_base_viewport_rect.size.x - map_w_px) * 0.5
	else:
		pos_x = clampf(raw_x, _base_viewport_rect.end.x - map_w_px, _base_viewport_rect.position.x)

	if map_h_px <= _base_viewport_rect.size.y:
		pos_y = _base_viewport_rect.position.y + (_base_viewport_rect.size.y - map_h_px) * 0.5
	else:
		pos_y = clampf(raw_y, _base_viewport_rect.end.y - map_h_px, _base_viewport_rect.position.y)

	user_pan = Vector2(
		pos_x - (vc.x + base_origin_from_vc.x * user_zoom),
		pos_y - (vc.y + base_origin_from_vc.y * user_zoom)
	)
	position = Vector2(pos_x, pos_y)
	scale = Vector2(eff_scale, eff_scale)
	queue_redraw()


func set_user_zoom(new_zoom: float, focus_screen_pos: Vector2 = Vector2(-1.0, -1.0)) -> void:
	var clamped_z: float = clampf(new_zoom, MIN_USER_ZOOM, MAX_USER_ZOOM)
	if clamped_z <= 1.01:
		reset_user_zoom()
		return
	var focus: Vector2 = focus_screen_pos if focus_screen_pos.x >= 0.0 else _base_viewport_rect.get_center()
	var cur_scale: float = maxf(0.01, scale.x)
	var world_pt: Vector2 = (focus - position) / cur_scale
	user_zoom = clamped_z
	var new_eff_scale: float = _base_scale * user_zoom
	var desired_pos: Vector2 = focus - world_pt * new_eff_scale
	var vc: Vector2 = _base_viewport_rect.get_center()
	var base_origin_from_vc: Vector2 = _base_pos - vc
	user_pan = desired_pos - (vc + base_origin_from_vc * user_zoom)
	_apply_camera_transform()


func zoom_to_local_point(new_zoom: float, local_pt: Vector2) -> void:
	var clamped_z: float = clampf(new_zoom, MIN_USER_ZOOM, MAX_USER_ZOOM)
	if clamped_z <= 1.01:
		reset_user_zoom()
		return
	user_zoom = clamped_z
	var new_eff_scale: float = _base_scale * user_zoom
	var vc: Vector2 = _base_viewport_rect.get_center()
	var desired_pos: Vector2 = vc - local_pt * new_eff_scale
	var base_origin_from_vc: Vector2 = _base_pos - vc
	user_pan = desired_pos - (vc + base_origin_from_vc * user_zoom)
	_apply_camera_transform()


func pan_by_screen_delta(screen_delta: Vector2) -> void:
	if user_zoom <= 1.01:
		return
	user_pan += screen_delta
	_apply_camera_transform()


func reset_user_zoom() -> void:
	user_zoom = 1.0
	user_pan = Vector2.ZERO
	_apply_camera_transform()


func set_economy_ref(p_econ: Node) -> void:
	economy_ref = p_econ


func set_pending_build_type(tower_type: String) -> void:
	pending_build_type = tower_type
	queue_redraw()


func show_refinery_tick_floaters(owned_count: int, per_tick: int = Balance.REFINERY_INCOME_PER_TICK) -> void:
	for i in range(owned_count):
		var col: int = i % 2
		var row: int = i / 2
		var rx: float = REFINERY_ANNEX_RECT.position.x + 24.0 + float(col) * 56.0
		var ry: float = REFINERY_ANNEX_RECT.position.y + 32.0 + float(row) * 44.0
		if ry <= REFINERY_ANNEX_RECT.end.y:
			spawn_floater(Vector2(rx, ry), "+%d$" % per_tick, Color(0.55, 0.95, 0.65))


func spawn_apex_shockwave(local_pos: Vector2, col: Color, max_rad: float = 92.0, duration: float = 0.55) -> void:
	if apex_shockwaves.size() >= MAX_APEX_SHOCKWAVES:
		apex_shockwaves.remove_at(0)
	apex_shockwaves.append({
		"pos": local_pos,
		"color": col,
		"max_rad": max_rad,
		"timer": duration,
		"max_timer": duration,
	})
	queue_redraw()


var _hit_stop_id: int = 0


func trigger_screen_shake(duration: float = 0.25, intensity: float = 3.5) -> void:
	_shake_timer = maxf(_shake_timer, duration)
	_shake_intensity = maxf(_shake_intensity, intensity)


func trigger_hit_stop(duration: float = 0.045, _slow_scale: float = 0.12) -> void:
	# Gameplay-sim-only micro hit-stop via GameState so Engine.time_scale stays 1.0
	# and music / AudioServer / UI NEVER slow down or hitch during rapid boss kills.
	if DisplayServer.get_name() == "headless":
		return
	if GameState.reduce_screen_shake or GameState.mission == null or GameState.mission.is_over:
		return
	if get_tree() == null or get_tree().paused:
		return
	GameState.trigger_sim_hit_stop(duration)


func trigger_rift_surge_effect(tier: int, wave_num: int) -> void:
	trigger_screen_shake(0.38, 4.6)
	spawn_apex_shockwave(active_enemy_base_pos, Color(1.0, 0.24, 0.72), 185.0, 0.85)
	spawn_apex_shockwave(active_enemy_base_pos, Color(0.68, 0.24, 1.0), 125.0, 0.60)
	spawn_floater(active_enemy_base_pos + Vector2(-38.0, -56.0), "RIFT SURGE T%d! (W%d MUTATED)" % [tier, wave_num], Color(1.0, 0.42, 0.86))
	if SfxManager != null:
		SfxManager.play("power")
	queue_redraw()


func trigger_hive_beam_effect(dmg: int = Balance.BASE_ATTACK_TEST_DAMAGE_OVERRIDE) -> void:
	hive_beam_timer = 0.85
	trigger_screen_shake(0.32, 4.5)
	spawn_floater(active_enemy_base_pos + Vector2(-20, -45), "-%d HP!" % dmg, Color(1.0, 0.72, 0.25))
	queue_redraw()


func trigger_hive_retaliation(remaining_hp: int, wave_num: int) -> void:
	if enemy_path == null or enemy_path.curve == null:
		return
	trigger_screen_shake(0.38, 5.2)
	var squad: Array[String] = ["rusher", "rusher", "rusher", "blitzer"]
	if remaining_hp <= 200 and wave_num >= 8:
		squad.append("juggernaut")
	for i in range(squad.size()):
		var e: EnemyUnit = spawn_enemy(squad[i], wave_num)
		if i > 0:
			e.advance_along_path(float(i) * 0.28)
	spawn_floater(active_enemy_base_pos + Vector2(-26, 36), "HIVE RETALIATION!", Color(1.0, 0.30, 0.36))
	GameState.event_logged.emit("HIVE RETALIATION! Enraged squad erupts from the Alien Base!")
	queue_redraw()


func trigger_surge_explosion(_surge_count: int = 1) -> void:
	surge_explosion_max_timer = 1.65
	surge_explosion_timer = surge_explosion_max_timer
	trigger_screen_shake(0.35, 4.8)
	surge_explosion_sparks.clear()
	for i in range(28):
		var ang: float = float(i) * TAU / 28.0 + sin(float(i) * 2.3) * 0.12
		var spd: float = 95.0 + float((i * 37) % 115)
		surge_explosion_sparks.append({
			"pos": active_player_base_pos,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"color": Color(0.45, 0.96, 1.0) if i % 3 == 0 else (Color(0.88, 0.42, 1.0) if i % 3 == 1 else Color(1.0, 0.88, 0.35)),
		})
	spawn_floater(active_player_base_pos + Vector2(-62, -62), "ELECTRICAL SURGE! (-5% SPD)", Color(0.88, 0.45, 1.0))
	queue_redraw()


func _on_surge_triggered(surge_count: int) -> void:
	trigger_surge_explosion(surge_count)


func trigger_ability_animation(power_name: String) -> void:
	if not (power_name in ["pause", "haste", "rewind"]):
		return
	ability_fx_type = power_name
	ability_fx_max_timer = 1.80 if power_name == "rewind" else 1.65
	ability_fx_timer = ability_fx_max_timer
	ability_fx_particles.clear()

	for i in range(28):
		var ang: float = float(i) * TAU / 28.0 + sin(float(i) * 1.9) * 0.14
		var spd: float = 115.0 + float((i * 41) % 135)
		var col := Color(0.45, 0.96, 1.0)
		var start_pos := active_player_base_pos
		if power_name == "pause":
			col = Color(0.55, 0.98, 1.0) if i % 2 == 0 else Color(0.92, 0.98, 1.0)
			spd = 95.0 + float((i * 33) % 110)
		elif power_name == "haste":
			col = Color(0.32, 1.0, 0.72) if i % 2 == 0 else Color(1.0, 0.88, 0.30)
			spd = 140.0 + float((i * 43) % 145)
		else: # "rewind" — starts wide and spirals/pulls + bursts across the base
			col = Color(0.84, 0.45, 1.0) if i % 2 == 0 else Color(1.0, 0.80, 0.32)
			start_pos = active_player_base_pos + Vector2(cos(ang), sin(ang)) * 14.0
			spd = 120.0 + float((i * 37) % 120)
		ability_fx_particles.append({
			"pos": start_pos,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"color": col,
			"angle": ang,
		})

	if power_name == "pause":
		spawn_floater(active_player_base_pos + Vector2(-58, -62), "TIME FREEZE! (STASIS)", Color(0.45, 0.96, 1.0))
	elif power_name == "haste":
		spawn_floater(active_player_base_pos + Vector2(-56, -62), "OVERCLOCK! (SUPERCHARGED)", Color(0.38, 1.0, 0.78))
	else:
		spawn_floater(active_player_base_pos + Vector2(-62, -62), "TEMPORAL REWIND! (YANKED)", Color(0.86, 0.52, 1.0))
	queue_redraw()


func _on_time_power_used(power_name: String) -> void:
	trigger_ability_animation(power_name)


func get_ability_fx_state() -> Dictionary:
	return {
		"active": ability_fx_timer > 0.0,
		"type": ability_fx_type,
		"timer": ability_fx_timer,
		"max_timer": ability_fx_max_timer,
		"particle_count": ability_fx_particles.size(),
	}


func _ensure_static_layer() -> void:
	if _static_layer != null and is_instance_valid(_static_layer):
		return
	_static_layer = Node2D.new()
	_static_layer.name = "StaticBackdropLayer"
	_static_layer.z_index = 0
	_static_layer.show_behind_parent = true
	add_child(_static_layer)
	move_child(_static_layer, 0)
	_static_layer.draw.connect(_draw_static_layer)


func _ensure_battlefield_fx_overlay() -> void:
	if _battlefield_fx_overlay != null and is_instance_valid(_battlefield_fx_overlay):
		return
	_battlefield_fx_overlay = Node2D.new()
	_battlefield_fx_overlay.name = "BattlefieldFxOverlay"
	_battlefield_fx_overlay.z_index = 15
	add_child(_battlefield_fx_overlay)
	_battlefield_fx_overlay.draw.connect(_draw_battlefield_fx_overlay)


func _ensure_tower_badges_layer() -> void:
	if _tower_badges_layer != null and is_instance_valid(_tower_badges_layer):
		return
	_tower_badges_layer = Node2D.new()
	_tower_badges_layer.name = "TowerBadgesLayer"
	_tower_badges_layer.z_index = 16
	add_child(_tower_badges_layer)
	_tower_badges_layer.draw.connect(_draw_tower_badges_layer)


func uses_batched_unit_overlays() -> bool:
	return _battlefield_fx_overlay != null and is_instance_valid(_battlefield_fx_overlay)


func queue_fx_overlay_redraw() -> void:
	if _battlefield_fx_overlay != null and is_instance_valid(_battlefield_fx_overlay):
		_battlefield_fx_overlay.queue_redraw()


func queue_tower_badges_redraw() -> void:
	if _tower_badges_layer != null and is_instance_valid(_tower_badges_layer):
		_tower_badges_layer.queue_redraw()


func _queue_static_redraw() -> void:
	if _static_layer != null and is_instance_valid(_static_layer):
		_static_layer.queue_redraw()


func _ready() -> void:
	_ensure_static_layer()
	_ensure_battlefield_fx_overlay()
	_ensure_tower_badges_layer()
	load_level(GameState.selected_map_level)
	if map_click_area != null:
		map_click_area.gui_input.connect(_on_map_gui_input)
	GameState.mission_reset.connect(_on_mission_reset)
	GameState.enemy_leaked.connect(_on_enemy_leaked)
	GameState.enemy_killed.connect(_on_enemy_killed)
	GameState.surge_triggered.connect(_on_surge_triggered)
	GameState.time_power_used.connect(_on_time_power_used)


func _exit_tree() -> void:
	_hit_stop_id += 1
	Engine.time_scale = 1.0
	_projectile_pool.clear()
	if GameState.mission_reset.is_connected(_on_mission_reset):
		GameState.mission_reset.disconnect(_on_mission_reset)
	if GameState.enemy_leaked.is_connected(_on_enemy_leaked):
		GameState.enemy_leaked.disconnect(_on_enemy_leaked)
	if GameState.enemy_killed.is_connected(_on_enemy_killed):
		GameState.enemy_killed.disconnect(_on_enemy_killed)
	if GameState.surge_triggered.is_connected(_on_surge_triggered):
		GameState.surge_triggered.disconnect(_on_surge_triggered)
	if GameState.time_power_used.is_connected(_on_time_power_used):
		GameState.time_power_used.disconnect(_on_time_power_used)


func _refresh_conduit_shields() -> void:
	_sync_enemy_caches()
	if _live_conduits_cache.is_empty():
		return
	var cur_f: int = Engine.get_process_frames()
	for enemy in _active_enemies_cache:
		if enemy.enemy_type == "conduit":
			enemy._cached_conduit_shielded = false
			enemy._conduit_cache_frame = cur_f
			continue
		var shielded: bool = false
		for c_unit in _live_conduits_cache:
			if c_unit.ability_jam_timer > 0.0:
				continue
			var r: float = c_unit.shield_aura_radius
			if r > 0.0 and enemy.position.distance_squared_to(c_unit.position) <= r * r:
				shielded = true
				break
		enemy._cached_conduit_shielded = shielded
		enemy._conduit_cache_frame = cur_f


func _process(delta: float) -> void:
	visual_time += delta
	if leak_flash_timer > 0.0:
		leak_flash_timer = maxf(0.0, leak_flash_timer - delta)
	if hive_beam_timer > 0.0:
		hive_beam_timer = maxf(0.0, hive_beam_timer - delta)
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
		if _shake_timer <= 0.0:
			_shake_intensity = 0.0
	if inspected_enemy != null and (not is_instance_valid(inspected_enemy) or not inspected_enemy.is_alive()):
		inspected_enemy = null
		enemy_inspected.emit(null)
	if surge_explosion_timer > 0.0:
		surge_explosion_timer = maxf(0.0, surge_explosion_timer - delta)
		for sp in surge_explosion_sparks:
			sp["pos"] += sp["vel"] * delta
			sp["vel"] *= pow(0.18, delta)
		if surge_explosion_timer <= 0.0:
			surge_explosion_sparks.clear()
	if ability_fx_timer > 0.0:
		ability_fx_timer = maxf(0.0, ability_fx_timer - delta)
		for p in ability_fx_particles:
			p["pos"] += p["vel"] * delta
			if ability_fx_type == "rewind":
				var tangent := Vector2(-p["vel"].y, p["vel"].x) * 0.45
				p["pos"] += tangent * delta
			p["vel"] *= pow(0.22, delta)
		if ability_fx_timer <= 0.0:
			ability_fx_type = ""
			ability_fx_particles.clear()

	if not floating_texts.is_empty():
		for i in range(floating_texts.size() - 1, -1, -1):
			floating_texts[i]["timer"] -= delta
			floating_texts[i]["pos"] += Vector2(0.0, -24.0 * delta)
			if floating_texts[i]["timer"] <= 0.0:
				floating_texts.remove_at(i)

	if not apex_shockwaves.is_empty():
		for i in range(apex_shockwaves.size() - 1, -1, -1):
			apex_shockwaves[i]["timer"] -= delta
			if apex_shockwaves[i]["timer"] <= 0.0:
				apex_shockwaves.remove_at(i)

	if not death_bursts.is_empty():
		for i in range(death_bursts.size() - 1, -1, -1):
			var db: Dictionary = death_bursts[i]
			db["timer"] = float(db["timer"]) - delta
			for sh in db["shards"]:
				sh["pos"] = (sh["pos"] as Vector2) + (sh["vel"] as Vector2) * delta
				sh["vel"] = (sh["vel"] as Vector2) * pow(0.14, delta)
			if float(db["timer"]) <= 0.0:
				death_bursts.remove_at(i)

	if not citadel_beams.is_empty():
		for i in range(citadel_beams.size() - 1, -1, -1):
			citadel_beams[i]["timer"] = float(citadel_beams[i]["timer"]) - delta
			if float(citadel_beams[i]["timer"]) <= 0.0:
				citadel_beams.remove_at(i)

	if not rewind_trails.is_empty():
		for i in range(rewind_trails.size() - 1, -1, -1):
			rewind_trails[i]["timer"] = float(rewind_trails[i]["timer"]) - delta
			if float(rewind_trails[i]["timer"]) <= 0.0:
				rewind_trails.remove_at(i)

	if not rust_clouds.is_empty():
		var sim_dt_rc: float = GameState.get_sim_delta(delta)
		for i in range(rust_clouds.size() - 1, -1, -1):
			rust_clouds[i]["timer"] = float(rust_clouds[i]["timer"]) - maxf(delta * 0.35, sim_dt_rc)
			if float(rust_clouds[i]["timer"]) <= 0.0:
				rust_clouds.remove_at(i)

	if not slag_pools.is_empty():
		var sim_dt_sp: float = GameState.get_sim_delta(delta)
		for i in range(slag_pools.size() - 1, -1, -1):
			var sp: Dictionary = slag_pools[i]
			sp["timer"] = float(sp["timer"]) - sim_dt_sp
			sp["tick"] = float(sp["tick"]) + sim_dt_sp
			if float(sp["tick"]) >= 0.25 and sim_dt_sp > 0.0:
				var tick_dt: float = float(sp["tick"])
				sp["tick"] = 0.0
				var sp_pos: Vector2 = sp["pos"]
				var sp_r2: float = float(sp["radius"]) * float(sp["radius"])
				var tick_dmg: float = float(sp["dps"]) * tick_dt
				var sp_src = sp["src"].get_ref() if sp["src"] != null else null
				var valid_src: Node = sp_src if (sp_src != null and is_instance_valid(sp_src)) else null
				for e in get_active_enemies():
					if is_instance_valid(e) and e.is_alive() and e.position.distance_squared_to(sp_pos) <= sp_r2:
						e.take_damage(tick_dmg, "Laser", valid_src, true)
						if e.is_alive():
							e.suppress_regen(1.2)
			if float(sp["timer"]) <= 0.0:
				slag_pools.remove_at(i)

	if has_live_conduits():
		_conduit_refresh_accum += delta
		if _conduit_refresh_accum >= 0.10:
			_conduit_refresh_accum = 0.0
			_refresh_conduit_shields()

	var is_high_freq_fx: bool = (
		_shake_timer > 0.0
		or drag_tower_type != ""
		or pending_build_type != ""
	)
	var is_heavy_swarm: bool = GameState.is_wave_active and _active_enemies_cache.size() > 18
	if is_high_freq_fx or not is_heavy_swarm:
		# Full smooth 60 FPS in Standby / Build Phase and normal waves (static backdrop & tower badges
		# are cached on separate GPU layers, so idle redraws cost ~2ms and never stutter at 8 FPS!).
		_idle_redraw_accum = 0.0
		_combat_redraw_accum = 0.0
		queue_redraw()
		queue_fx_overlay_redraw()
	else:
		# During dense late-game swarms (>18 live aliens), run FX overlay at 40 Hz while Sprite2D units stay 60+ FPS.
		_idle_redraw_accum = 0.0
		_combat_redraw_accum += delta
		if _combat_redraw_accum >= 0.025:
			_combat_redraw_accum = 0.0
			queue_redraw()
			queue_fx_overlay_redraw()


func _find_tower_at(local_pos: Vector2, search_radius: float = 36.0) -> TowerUnit:
	var best_t: TowerUnit = null
	var best_d2: float = search_radius * search_radius
	for t in get_all_towers():
		var d2: float = local_pos.distance_squared_to(t.position)
		if d2 <= best_d2:
			best_d2 = d2
			best_t = t
	return best_t


func _find_combinable_partner_at(local_pos: Vector2, source_tower: TowerUnit, search_radius: float = 46.0) -> TowerUnit:
	var best_t: TowerUnit = null
	var best_d2: float = search_radius * search_radius
	for t in get_all_towers():
		if t == source_tower or not t.can_combine():
			continue
		var d2: float = local_pos.distance_squared_to(t.position)
		if d2 <= best_d2:
			best_d2 = d2
			best_t = t
	return best_t


func _find_enemy_at(local_pos: Vector2) -> EnemyUnit:
	var best_e: EnemyUnit = null
	var best_d2: float = 32.0 * 32.0
	for e in get_active_enemies():
		var d2: float = local_pos.distance_squared_to(e.position)
		if d2 <= best_d2:
			best_d2 = d2
			best_e = e
	return best_e


func inspect_enemy(enemy: EnemyUnit) -> void:
	if inspected_enemy != null and is_instance_valid(inspected_enemy):
		inspected_enemy.is_inspected = false
		inspected_enemy.queue_redraw()
	inspected_enemy = enemy
	if inspected_enemy != null and is_instance_valid(inspected_enemy):
		inspected_enemy.is_inspected = true
		inspected_enemy.queue_redraw()
	enemy_inspected.emit(inspected_enemy)
	queue_redraw()


func _on_map_gui_input(event: InputEvent) -> void:
	if GameState.mission.is_over:
		return
	if not (event is InputEventMouse):
		return
	var click_offset: Vector2 = map_click_area.position if map_click_area != null else Vector2.ZERO
	var local_pos: Vector2 = event.position + click_offset
	var map_bounds := Rect2(Vector2(-extra_left_margin, -extra_top_margin), Vector2(MAP_WIDTH + extra_left_margin + extra_right_margin, MAP_HEIGHT + extra_top_margin + extra_bottom_margin))
	var in_map: bool = map_bounds.has_point(local_pos)

	if event is InputEventMouseMotion:
		var new_hover: int = _find_pad_at(local_pos) if in_map else -1
		if new_hover != hovered_pad_index:
			hovered_pad_index = new_hover
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if has_staged_placement():
			cancel_staged_placement()
			map_click_area.accept_event()
		elif aim_picking_tower != null:
			cancel_aim_pick()
			map_click_area.accept_event()
		elif combine_source_tower != null:
			cancel_combine_partner_pick()
			map_click_area.accept_event()
		elif pending_build_type != "":
			pending_build_type = ""
			clear_selection()
			map_click_area.accept_event()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not in_map:
			return
		# -1) While a red placement ghost is parked, NEVER teleport it on stray clicks; HUD handles relative drag smoothly!
		if has_staged_placement():
			map_click_area.accept_event()
			return
		# -0.5) If picking an aim/target spot for an aimed fusion (laser+laser, mortar+mortar, Lock-Spot drones)
		if aim_picking_tower != null and is_instance_valid(aim_picking_tower):
			aim_picking_tower.set_aim_target(local_pos)
			var picked_t: TowerUnit = aim_picking_tower
			aim_picking_tower = null
			spawn_floater(local_pos + Vector2(-28.0, -18.0), "TARGET LOCKED!", Color(1.0, 0.78, 0.28))
			select_tower_unit(picked_t)
			map_click_area.accept_event()
			return
		# 0) If combining two placed towers, use a generous 46px partner search so slight thumb misses don't cancel Combine!
		if combine_source_tower != null and is_instance_valid(combine_source_tower):
			var partner: TowerUnit = _find_combinable_partner_at(local_pos, combine_source_tower, 46.0)
			if partner != null:
				combine_two_towers(combine_source_tower, partner)
				map_click_area.accept_event()
				return
			# Tapping directly on the source tower cancels cleanly; tapping a busy/building tower explains why; empty space warns without losing Combine arm
			if local_pos.distance_to(combine_source_tower.position) <= 32.0:
				cancel_combine_partner_pick()
				select_tower_unit(combine_source_tower)
			else:
				var near_t: TowerUnit = _find_tower_at(local_pos, 46.0)
				if near_t != null and near_t != combine_source_tower and not near_t.is_built:
					spawn_floater(local_pos, "Wait for tower to finish building!", Color(1.0, 0.72, 0.35))
				elif near_t != null and near_t != combine_source_tower and Balance.is_combo_tower(near_t.tower_type):
					spawn_floater(local_pos, "Already a combo tower — pick a base tower!", Color(1.0, 0.72, 0.35))
				else:
					spawn_floater(local_pos, "Tap a glowing base tower (or Cancel)", Color(1.0, 0.88, 0.42))
			map_click_area.accept_event()
			return

		# 1) If a tower build type is armed, check combine target or placement zone / open pad
		if pending_build_type != "":
			var eval_armed: Dictionary = evaluate_drop_position(local_pos, pending_build_type)
			if str(eval_armed.get("mode", "")) == "combine":
				if bool(eval_armed["valid"]):
					combine_tower_with_shop(eval_armed.get("merge_target", null), pending_build_type)
					pending_build_type = ""
				else:
					var fail_t2: TowerUnit = eval_armed.get("merge_target", null)
					var fail_p2: Vector2 = fail_t2.position if fail_t2 != null else local_pos
					var rsn2: String = str(eval_armed.get("reason", "CANNOT COMBINE"))
					spawn_floater(fail_p2 + Vector2(-62.0, -32.0), rsn2 + "!", Color(1.0, 0.45, 0.38))
					GameState.event_logged.emit(rsn2)
				map_click_area.accept_event()
				return
			# If player clicked directly on an existing non-combinable tower (e.g. combo tower or selecting a tower),
			# select it & disarm cleanly instead of nudging a duplicate tower next to it!
			var clicked_existing_armed: TowerUnit = _find_tower_at(local_pos)
			if clicked_existing_armed != null:
				pending_build_type = ""
				inspect_enemy(null)
				select_tower_unit(clicked_existing_armed)
				map_click_area.accept_event()
				return
			var clicked_pad_armed: int = _find_pad_at(local_pos)
			if clicked_pad_armed != -1 and pad_occupancy[clicked_pad_armed] == null:
				build_tower_on_pad(clicked_pad_armed, pending_build_type)
				pending_build_type = ""
				map_click_area.accept_event()
				return
			if bool(eval_armed["valid"]):
				var p_idx: int = int(eval_armed["pad_idx"])
				if p_idx >= 0 and pad_occupancy[p_idx] == null:
					build_tower_on_pad(p_idx, pending_build_type)
				else:
					build_tower_in_zone(eval_armed["pos"], pending_build_type, int(eval_armed["zone_idx"]))
				pending_build_type = ""
				map_click_area.accept_event()
				return
			# Invalid/on-track tap while a tower is armed: park the red ghost right here so player can slide it off-track!
			var existing_under_arm: TowerUnit = _find_tower_at(local_pos)
			if existing_under_arm == null:
				var screen_tap_pos: Vector2 = position + local_pos * scale
				stage_drag_placement(pending_build_type, screen_tap_pos)
				map_click_area.accept_event()
				return

		# 2) Check if clicking an existing tower (including free-dropped towers)
		var existing_t: TowerUnit = _find_tower_at(local_pos)
		if existing_t != null:
			pending_build_type = ""
			inspect_enemy(null)
			select_tower_unit(existing_t)
			map_click_area.accept_event()
			return

		# 2b) Check if clicking an active enemy on the path for live Enemy Inspector
		var clicked_enemy: EnemyUnit = _find_enemy_at(local_pos)
		if clicked_enemy != null:
			pending_build_type = ""
			inspect_enemy(clicked_enemy)
			map_click_area.accept_event()
			return
		inspect_enemy(null)

		# 2c) Check if clicking the Player Citadel Base to inspect Citadel & Time Ability upgrades!
		if local_pos.distance_to(active_player_base_pos) <= 46.0:
			pending_build_type = ""
			inspect_enemy(null)
			select_citadel()
			map_click_area.accept_event()
			return

		# 3) Check if clicking a pad or a placement zone
		var clicked_pad: int = _find_pad_at(local_pos)
		if clicked_pad != -1:
			pending_build_type = ""
			select_pad(clicked_pad)
			map_click_area.accept_event()
			return

		var eval_sel: Dictionary = evaluate_drop_position(local_pos)
		if bool(eval_sel["valid"]):
			pending_build_type = ""
			selected_zone_index = int(eval_sel["zone_idx"])
			selected_drop_pos = eval_sel["pos"]
			selected_pad_index = int(eval_sel["pad_idx"])
			if selected_tower != null and is_instance_valid(selected_tower):
				selected_tower.is_selected = false
				selected_tower.queue_redraw()
			selected_tower = null
			pad_selected.emit(selected_pad_index if selected_pad_index >= 0 else 0)
			queue_redraw()
			map_click_area.accept_event()
			return

		pending_build_type = ""
		clear_selection()
		map_click_area.accept_event()


func select_citadel() -> void:
	cancel_staged_placement()
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.is_selected = false
		selected_tower.queue_redraw()
	selected_tower = null
	selected_pad_index = -1
	selected_zone_index = -1
	selected_drop_pos = Vector2(-1.0, -1.0)
	preview_tower_type = ""
	selected_citadel = true
	citadel_clicked.emit()
	queue_redraw()


func select_tower_unit(tower: TowerUnit) -> void:
	cancel_staged_placement()
	selected_citadel = false
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.is_selected = false
		selected_tower.queue_redraw()
	selected_tower = tower
	selected_pad_index = tower.pad_index if tower != null else -1
	selected_zone_index = -1
	selected_drop_pos = Vector2(-1.0, -1.0)
	preview_tower_type = ""
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.is_selected = true
		selected_tower.queue_redraw()
		tower_selected.emit(selected_tower)
	queue_redraw()


func select_pad(pad_idx: int) -> void:
	selected_citadel = false
	selected_pad_index = pad_idx
	selected_zone_index = find_zone_for_point(active_pad_positions[pad_idx], 12.0) if (pad_idx >= 0 and pad_idx < active_pad_positions.size()) else -1
	selected_drop_pos = active_pad_positions[pad_idx] if (pad_idx >= 0 and pad_idx < active_pad_positions.size()) else Vector2(-1.0, -1.0)
	preview_tower_type = ""
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.is_selected = false
		selected_tower.queue_redraw()
	selected_tower = pad_occupancy[pad_idx] if (pad_idx >= 0 and pad_idx < pad_occupancy.size()) else null
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.is_selected = true
		selected_tower.queue_redraw()
		tower_selected.emit(selected_tower)
	else:
		selected_tower = null
		pad_selected.emit(pad_idx)
	queue_redraw()


func clear_selection() -> void:
	cancel_staged_placement()
	selected_citadel = false
	selected_pad_index = -1
	selected_zone_index = -1
	selected_drop_pos = Vector2(-1.0, -1.0)
	preview_tower_type = ""
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.is_selected = false
		selected_tower.queue_redraw()
	selected_tower = null
	selection_cleared.emit()
	queue_redraw()


func set_preview_tower_type(tower_type: String) -> void:
	preview_tower_type = tower_type
	queue_redraw()


func build_tower_on_pad(pad_idx: int, tower_type: String) -> TowerUnit:
	if pad_idx < 0 or pad_idx >= active_pad_positions.size():
		return null
	if pad_occupancy[pad_idx] != null:
		return null
	var cost: int = Balance.get_tower_buy_cost(tower_type)
	if not GameState.spend_money(cost, true):
		return null

	var tower: TowerUnit = tower_scene.instantiate()
	towers_container.add_child(tower)
	tower.setup(next_tower_id, tower_type, pad_idx, active_pad_positions[pad_idx], self)
	next_tower_id += 1
	pad_occupancy[pad_idx] = tower
	placed_towers.append(tower)
	GameState.record_tower_constructed(tower_type)
	recompute_support_auras()
	preview_tower_type = ""
	pending_build_type = ""
	selected_drop_pos = Vector2(-1.0, -1.0)
	if AnalyticsManager != null:
		AnalyticsManager.record_tower_build(tower_type, cost, get_zone_label_for_pad(pad_idx))
	select_pad(pad_idx)
	queue_redraw()
	tower_placed.emit(tower_type)
	return tower


func build_tower_in_zone(drop_pos: Vector2, tower_type: String, zone_idx: int = -1) -> TowerUnit:
	var eval: Dictionary = evaluate_drop_position(drop_pos)
	if not bool(eval["valid"]):
		return null
	var p_idx: int = int(eval["pad_idx"])
	if p_idx >= 0 and pad_occupancy[p_idx] == null:
		return build_tower_on_pad(p_idx, tower_type)

	var cost: int = Balance.get_tower_buy_cost(tower_type)
	if not GameState.spend_money(cost, true):
		return null

	var final_pos: Vector2 = eval["pos"]
	var nearest_pad: int = find_nearest_open_pad(final_pos, 38.0)
	var assigned_pad: int = nearest_pad
	var tower: TowerUnit = tower_scene.instantiate()
	towers_container.add_child(tower)
	tower.setup(next_tower_id, tower_type, assigned_pad, final_pos, self)
	next_tower_id += 1
	if assigned_pad >= 0 and assigned_pad < pad_occupancy.size() and pad_occupancy[assigned_pad] == null:
		pad_occupancy[assigned_pad] = tower
	placed_towers.append(tower)
	GameState.record_tower_constructed(tower_type)
	recompute_support_auras()
	preview_tower_type = ""
	pending_build_type = ""
	selected_drop_pos = Vector2(-1.0, -1.0)
	selected_zone_index = zone_idx
	if AnalyticsManager != null:
		var zlbl: String = str(active_placement_zones[zone_idx]["label"]) if (zone_idx >= 0 and zone_idx < active_placement_zones.size()) else str(eval.get("zone_label", ""))
		AnalyticsManager.record_tower_build(tower_type, cost, zlbl)
	select_tower_unit(tower)
	queue_redraw()
	tower_placed.emit(tower_type)
	return tower


func restore_tower_from_snapshot(td: Dictionary) -> TowerUnit:
	var ttype: String = str(td.get("tower_type", ""))
	if not Balance.TOWERS.has(ttype):
		return null
	var tower: TowerUnit = tower_scene.instantiate()
	towers_container.add_child(tower)
	tower.restore_from_snapshot(next_tower_id, td, self)
	next_tower_id += 1
	var p_idx: int = tower.pad_index
	if p_idx >= 0 and p_idx < pad_occupancy.size() and pad_occupancy[p_idx] == null:
		pad_occupancy[p_idx] = tower
	placed_towers.append(tower)
	return tower


func _clear_combine_highlights() -> void:
	for t in get_all_towers():
		if t.is_combine_highlighted or t.combine_badge_text != "":
			t.is_combine_highlighted = false
			t.combine_badge_text = ""
			t.combine_badge_affordable = false
			t.combine_badge_meets_ranks = false
			t.queue_redraw()
	queue_tower_badges_redraw()


func get_two_tower_combine_quote(tower_a: TowerUnit, tower_b: TowerUnit) -> Dictionary:
	if tower_a == null or tower_b == null or tower_a == tower_b:
		return {}
	if not is_instance_valid(tower_a) or not is_instance_valid(tower_b):
		return {}
	if not tower_a.can_combine() or not tower_b.can_combine():
		return {}
	var combo_key: String = Balance.get_combo_key(tower_a.tower_type, tower_b.tower_type)
	if not Balance.TOWERS.has(combo_key):
		return {}
	var combined_ranks: int = tower_a.get_total_upgrade_ranks() + tower_b.get_total_upgrade_ranks()
	var meets_ranks: bool = GameState.is_sandbox_mode or Balance.COMBINE_MIN_TOTAL_RANKS <= 0 or combined_ranks >= Balance.COMBINE_MIN_TOTAL_RANKS
	var base_fee: int = Balance.get_merge_surcharge(tower_a.tower_type, tower_b.tower_type)
	var xfer_fee: int = 0
	var total_cost: int = base_fee
	var money: int = int(GameState.mission.economy.get("money", 0))
	var can_afford: bool = GameState.is_sandbox_mode or money >= total_cost
	return {
		"combo_key": combo_key,
		"combo_name": str(Balance.TOWERS[combo_key]["name"]),
		"base_fee": base_fee,
		"xfer_fee": xfer_fee,
		"total_cost": total_cost,
		"combined_ranks": combined_ranks,
		"meets_ranks": meets_ranks,
		"can_afford": can_afford,
		"shortfall": maxi(0, total_cost - money),
	}


func has_other_apex_of_type(t_type: String, exclude_tower: TowerUnit = null) -> bool:
	for t in get_all_towers():
		if t == null or not is_instance_valid(t) or t == exclude_tower:
			continue
		if t.tower_type != t_type:
			continue
		if t.apex_tier >= 2:
			return true
		if t.current_job != null and t.current_job.kind == "tower_apex" and t.current_job.target_key == "2":
			return true
	return false


func has_eligible_fuse_option(source_tower: TowerUnit) -> bool:
	if source_tower == null or not is_instance_valid(source_tower) or not source_tower.can_combine():
		return false
	var best_q: Dictionary = get_best_combine_quote_for(source_tower)
	if not best_q.is_empty() and bool(best_q.get("meets_ranks", false)) and bool(best_q.get("can_afford", false)):
		return true
	return false


func get_best_combine_quote_for(source_tower: TowerUnit) -> Dictionary:
	if source_tower == null or not is_instance_valid(source_tower) or not source_tower.can_combine():
		return {}
	var best_valid: Dictionary = {}
	var best_any: Dictionary = {}
	for t in get_all_towers():
		if t == source_tower or not t.can_combine():
			continue
		var q: Dictionary = get_two_tower_combine_quote(source_tower, t)
		if q.is_empty():
			continue
		if best_any.is_empty() or int(q["combined_ranks"]) > int(best_any["combined_ranks"]):
			best_any = q
		if bool(q["meets_ranks"]):
			if best_valid.is_empty() or int(q["total_cost"]) < int(best_valid["total_cost"]):
				best_valid = q
	return best_valid if not best_valid.is_empty() else best_any


func refresh_combine_partner_badges() -> int:
	if combine_source_tower == null or not is_instance_valid(combine_source_tower) or not combine_source_tower.can_combine():
		_clear_combine_highlights()
		return 0
	var ready_rank_count: int = 0
	for t in get_all_towers():
		if t == combine_source_tower or not t.can_combine():
			t.is_combine_highlighted = false
			t.combine_badge_text = ""
			t.combine_badge_affordable = false
			t.combine_badge_meets_ranks = false
			t.queue_redraw()
			continue
		var q: Dictionary = get_two_tower_combine_quote(combine_source_tower, t)
		if q.is_empty():
			continue
		var meets: bool = bool(q["meets_ranks"])
		var afford: bool = bool(q["can_afford"])
		var cost_i: int = int(q["total_cost"])
		t.is_combine_highlighted = true
		t.combine_badge_meets_ranks = meets
		t.combine_badge_affordable = afford
		if meets:
			ready_rank_count += 1
			t.combine_badge_text = ("FUSE $%d" % cost_i) if afford else ("NEED $%d" % cost_i)
		else:
			t.combine_badge_text = "%d/%d RK" % [int(q["combined_ranks"]), Balance.COMBINE_MIN_TOTAL_RANKS]
		t.queue_redraw()
	queue_tower_badges_redraw()
	return ready_rank_count


func start_combine_partner_pick(source_tower: TowerUnit) -> int:
	cancel_combine_partner_pick()
	if source_tower == null or not is_instance_valid(source_tower) or not source_tower.can_combine():
		return 0
	combine_source_tower = source_tower
	pending_build_type = ""
	var count: int = refresh_combine_partner_badges()
	queue_redraw()
	return count


func cancel_combine_partner_pick() -> void:
	combine_source_tower = null
	_clear_combine_highlights()
	queue_redraw()


func begin_aim_pick(tower: TowerUnit) -> void:
	if tower == null or not is_instance_valid(tower):
		return
	cancel_combine_partner_pick()
	pending_build_type = ""
	aim_picking_tower = tower
	queue_redraw()


func cancel_aim_pick() -> void:
	aim_picking_tower = null
	queue_redraw()


func get_active_ability_groups() -> Array[Dictionary]:
	var by_type: Dictionary = {}
	for t in get_all_towers():
		if not is_instance_valid(t) or not t.is_built or t.current_job != null:
			continue
		if not t.has_active_ability():
			continue
		var tk: String = t.tower_type
		if not by_type.has(tk):
			by_type[tk] = {
				"tower_type": tk,
				"total": 0,
				"ready": 0,
				"min_cd": 9999.0,
				"active_rem": 0.0,
				"cfg": t.get_active_ability_cfg(),
			}
		var g: Dictionary = by_type[tk]
		g["total"] = int(g["total"]) + 1
		if t.is_active_ability_ready():
			g["ready"] = int(g["ready"]) + 1
			g["min_cd"] = 0.0
		else:
			g["min_cd"] = minf(float(g["min_cd"]), t.active_ability_cd)
		g["active_rem"] = maxf(float(g["active_rem"]), t.active_ability_active_timer)
	var ordered_keys: Array[String] = ["annihilator+annihilator", "slow+relay", "relay+relay", "annihilator+relay", "mortar+relay"]
	var out: Array[Dictionary] = []
	for ok in ordered_keys:
		if by_type.has(ok):
			out.append(by_type[ok])
	return out


func trigger_tower_ability_group(tower_type: String) -> bool:
	for t in get_all_towers():
		if is_instance_valid(t) and t.tower_type == tower_type and t.is_active_ability_ready():
			return t.trigger_active_ability()
	return false


func get_nearest_track_point(pos: Vector2) -> Vector2:
	if enemy_path != null and enemy_path.curve != null and enemy_path.curve.get_baked_length() > 1.0:
		return enemy_path.curve.get_closest_point(pos)
	return Vector2(MAP_WIDTH * 0.5, MAP_HEIGHT * 0.5)


func spawn_slag_pool(pos: Vector2, radius: float, dps: float, duration: float = 4.5, source_tower: Node = null) -> void:
	# Deduplicate overlapping pools on the same spot so alpha stays crisp and FPS stays locked at 60+
	for sp in slag_pools:
		if (sp["pos"] as Vector2).distance_squared_to(pos) <= 26.0 * 26.0:
			sp["timer"] = maxf(float(sp["timer"]), duration)
			sp["max_timer"] = maxf(float(sp["max_timer"]), duration)
			sp["dps"] = maxf(float(sp["dps"]), dps)
			sp["radius"] = maxf(float(sp["radius"]), radius)
			return
	if slag_pools.size() >= 10:
		slag_pools.remove_at(0)
	slag_pools.append({
		"pos": pos,
		"radius": maxf(24.0, radius),
		"dps": maxf(4.0, dps),
		"timer": maxf(0.5, duration),
		"max_timer": maxf(0.5, duration),
		"tick": 0.0,
		"src": weakref(source_tower) if source_tower != null else null,
	})


func combine_tower_with_shop(target_tower: TowerUnit, shop_type: String) -> TowerUnit:
	if target_tower == null or not is_instance_valid(target_tower) or not target_tower.can_combine():
		return null
	if not Balance.BASE_TOWER_KEYS.has(shop_type):
		return null
	var cur_ranks: int = target_tower.get_total_upgrade_ranks()
	if not GameState.is_sandbox_mode and Balance.COMBINE_MIN_TOTAL_RANKS > 0 and cur_ranks < Balance.COMBINE_MIN_TOTAL_RANKS:
		spawn_floater(target_tower.position + Vector2(-58.0, -30.0), "NEED %d+ UPGRADE RANKS (%d/%d)!" % [Balance.COMBINE_MIN_TOTAL_RANKS, cur_ranks, Balance.COMBINE_MIN_TOTAL_RANKS], Color(1.0, 0.62, 0.32))
		return null
	var combo_key: String = Balance.get_combo_key(target_tower.tower_type, shop_type)
	if not Balance.TOWERS.has(combo_key):
		return null
	var base_shop: int = int(Balance.TOWERS[shop_type]["cost"])
	var merge_fee: int = Balance.get_merge_surcharge(target_tower.tower_type, shop_type)
	var cost: int = base_shop + merge_fee
	if not GameState.spend_money(cost, true):
		var have: int = int(GameState.mission.economy.get("money", 0))
		spawn_floater(target_tower.position + Vector2(-62.0, -32.0), "NEED $%d TO FUSE (HAVE $%d)!" % [cost, have], Color(1.0, 0.42, 0.38))
		GameState.event_logged.emit("Need $%d to fuse %s ($%d tower + $%d fusion fee) — have $%d!" % [
			cost, str(Balance.TOWERS[combo_key]["name"]), base_shop, merge_fee, have
		])
		return null
	var prev_type_a: String = target_tower.tower_type
	var merged_res: Dictionary = Balance.compute_merged_upgrade_tracks(
		prev_type_a, target_tower.levels, target_tower.upgrade_credit,
		shop_type, {}, {}, combo_key
	)
	var b_time: float = Balance.get_merge_build_time(prev_type_a, shop_type)
	cancel_combine_partner_pick()
	target_tower.transform_to_combo(combo_key, cost, merged_res["levels"], b_time, false, merged_res["credits"])
	recompute_support_auras()
	if AnalyticsManager != null:
		AnalyticsManager.record_tower_combine(prev_type_a, shop_type, combo_key, cost, target_tower.total_spent, "drag_shop")
	select_tower_unit(target_tower)
	if SfxManager != null:
		SfxManager.play("combine")
	spawn_apex_shockwave(target_tower.position, Color(1.0, 0.86, 0.34), 84.0, 0.50)
	spawn_floater(target_tower.position + Vector2(-46.0, -32.0), "COMBINED: %s!" % str(Balance.TOWERS[combo_key]["name"]), Color(1.0, 0.88, 0.35))
	var carried_dollars: int = int(merged_res.get("total_dollar_credit", 0))
	if carried_dollars > 0:
		GameState.event_logged.emit("Fused %s! $%d in prior upgrades carried over into its upgrade tracks." % [str(Balance.TOWERS[combo_key]["name"]), carried_dollars])
	queue_redraw()
	return target_tower


func combine_two_towers(tower_a: TowerUnit, tower_b: TowerUnit) -> TowerUnit:
	if tower_a == null or tower_b == null or tower_a == tower_b:
		return null
	if not is_instance_valid(tower_a) or not is_instance_valid(tower_b):
		return null
	if not tower_a.can_combine() or not tower_b.can_combine():
		return null
	var q: Dictionary = get_two_tower_combine_quote(tower_a, tower_b)
	if q.is_empty():
		return null
	if not bool(q["meets_ranks"]):
		spawn_floater(tower_b.position + Vector2(-60.0, -30.0), "NEED %d+ COMBINED RANKS (%d/%d)!" % [Balance.COMBINE_MIN_TOTAL_RANKS, int(q["combined_ranks"]), Balance.COMBINE_MIN_TOTAL_RANKS], Color(1.0, 0.62, 0.32))
		GameState.event_logged.emit("Need %d+ combined upgrade ranks (%d/%d) before fusing!" % [Balance.COMBINE_MIN_TOTAL_RANKS, int(q["combined_ranks"]), Balance.COMBINE_MIN_TOTAL_RANKS])
		return null
	var combo_key: String = str(q["combo_key"])
	var surcharge: int = int(q["total_cost"])
	if not GameState.spend_money(surcharge, true):
		var have: int = int(GameState.mission.economy.get("money", 0))
		spawn_floater(tower_b.position + Vector2(-64.0, -32.0), "NEED $%d TO FUSE (HAVE $%d)!" % [surcharge, have], Color(1.0, 0.42, 0.38))
		GameState.event_logged.emit("Need $%d to fuse %s — have $%d!" % [
			surcharge, str(q["combo_name"]), have
		])
		refresh_combine_partner_badges()
		return null
	var prev_a: String = tower_a.tower_type
	var prev_b: String = tower_b.tower_type
	var merged_res: Dictionary = Balance.compute_merged_upgrade_tracks(
		prev_a, tower_a.levels, tower_a.upgrade_credit,
		prev_b, tower_b.levels, tower_b.upgrade_credit, combo_key
	)
	tower_a.total_damage_dealt += tower_b.total_damage_dealt
	tower_a.total_kills += tower_b.total_kills
	var added_spent: int = tower_b.total_spent + surcharge
	var b_pad: int = tower_b.pad_index
	if b_pad >= 0 and b_pad < pad_occupancy.size() and pad_occupancy[b_pad] == tower_b:
		pad_occupancy[b_pad] = null
	placed_towers.erase(tower_b)
	tower_b.queue_free()
	var b_time: float = Balance.get_merge_build_time(prev_a, prev_b)
	cancel_combine_partner_pick()
	tower_a.transform_to_combo(combo_key, added_spent, merged_res["levels"], b_time, false, merged_res["credits"])
	recompute_support_auras()
	if AnalyticsManager != null:
		AnalyticsManager.record_tower_combine(prev_a, prev_b, combo_key, surcharge, tower_a.total_spent, "two_tower")
	select_tower_unit(tower_a)
	if SfxManager != null:
		SfxManager.play("combine")
	spawn_apex_shockwave(tower_a.position, Color(1.0, 0.86, 0.34), 84.0, 0.50)
	spawn_floater(tower_a.position + Vector2(-46.0, -32.0), "MERGED: %s!" % str(Balance.TOWERS[combo_key]["name"]), Color(1.0, 0.88, 0.35))
	var carried_dollars: int = int(merged_res.get("total_dollar_credit", 0))
	if carried_dollars > 0:
		GameState.event_logged.emit("Merged %s! $%d in prior upgrades carried over into its upgrade tracks." % [str(Balance.TOWERS[combo_key]["name"]), carried_dollars])
	queue_redraw()
	return tower_a


func sell_tower(tower: TowerUnit) -> int:
	if tower == null or not is_instance_valid(tower):
		return 0
	var sold_type: String = tower.tower_type
	var sold_dmg: float = tower.total_damage_dealt
	var sold_kills: int = tower.total_kills
	var was_undo: bool = tower.can_undo_placement()
	var refund: int = tower.get_sell_refund()
	var pad_idx: int = tower.pad_index
	if pad_idx >= 0 and pad_idx < pad_occupancy.size() and pad_occupancy[pad_idx] == tower:
		pad_occupancy[pad_idx] = null
	placed_towers.erase(tower)
	GameState.add_money(refund, false)
	var sold_pos: Vector2 = tower.position
	if AnalyticsManager != null:
		AnalyticsManager.record_tower_sell(sold_type, refund, sold_dmg, sold_kills)
	if was_undo:
		spawn_floater(sold_pos + Vector2(-28.0, -24.0), "UNDONE! +$%d" % refund, Color(0.50, 0.98, 0.84))
		GameState.event_logged.emit("Undid %s placement (+$%d full refund)" % [Balance.TOWERS[sold_type]["name"], refund])
	else:
		spawn_floater(sold_pos + Vector2(-30.0, -24.0), "RECYCLED! +$%d" % refund, Color(0.76, 0.92, 1.0))
		GameState.event_logged.emit("Sold %s (+%d money)" % [Balance.TOWERS[sold_type]["name"], refund])
	if selected_tower == tower:
		selected_tower = null
	tower.queue_free()
	recompute_support_auras()
	if pad_idx >= 0:
		select_pad(pad_idx)
	else:
		clear_selection()
	queue_redraw()
	return refund


## Zero-cost event-driven Command Relay Aura Engine!
## Called ONLY when a tower is built, upgraded, combined, evolved, sold, or absorbed.
## Anti-cheese rules:
## 1) Strict HIGHEST-ONLY per stat across overlapping Relays (NEVER additive stacking!)
## 2) Pure support Relays (relay, relay+relay) NEVER buff each other and no tower buffs itself!
func recompute_support_auras() -> void:
	active_relay_links.clear()
	var towers: Array[TowerUnit] = get_all_towers()
	var global_smart: bool = false
	for t in towers:
		t.reset_aura_buffs()
	for relay in towers:
		if not relay.is_built or relay.current_job != null or not relay.is_relay_tower():
			continue
		var aura: Dictionary = relay.get_provided_aura()
		if aura.is_empty():
			continue
		if bool(aura.get("global_smart_targeting", false)):
			global_smart = true
		var rad: float = relay.get_effective_aura_radius()
		var rad_sq: float = rad * rad
		for target_t in towers:
			if target_t == relay or target_t.is_pure_support_tower():
				continue
			if relay.position.distance_squared_to(target_t.position) <= rad_sq:
				target_t.aura_rate_bonus = maxf(target_t.aura_rate_bonus, float(aura["rate"]))
				target_t.aura_dmg_bonus = maxf(target_t.aura_dmg_bonus, float(aura["dmg"]))
				target_t.aura_range_bonus = maxf(target_t.aura_range_bonus, float(aura["range"]))
				target_t.aura_splash_bonus = maxf(target_t.aura_splash_bonus, float(aura["splash"]))
				target_t.aura_discount_pct = maxf(target_t.aura_discount_pct, float(aura["discount"]))
				target_t.aura_bounty_bonus = maxf(target_t.aura_bounty_bonus, float(aura["bounty_bonus"]))
				target_t.aura_boss_dmg_bonus = maxf(target_t.aura_boss_dmg_bonus, float(aura["boss_dmg_bonus"]))
				target_t.aura_execute_hp_pct = maxf(target_t.aura_execute_hp_pct, float(aura["execute_hp_pct"]))
				target_t.aura_armor_pen_pct = maxf(target_t.aura_armor_pen_pct, float(aura["armor_pen_pct"]))
				target_t.aura_laser_echo_pct = maxf(target_t.aura_laser_echo_pct, float(aura["laser_echo_pct"]))
				if bool(aura["camo"]):
					target_t.aura_camo_grant = true
				if bool(aura["strip_shield"]):
					target_t.aura_strip_shield = true
				if bool(aura["adaptive_mib"]):
					target_t.aura_adaptive_mib = true
				if bool(aura["armor_crack"]):
					target_t.aura_armor_crack = true
				if bool(aura["ignore_reflective"]):
					target_t.aura_ignore_reflective = true
				target_t.aura_source_count += 1
				active_relay_links.append({
					"source": relay,
					"target": target_t,
					"is_nexus": (relay.tower_type == "relay+relay"),
				})
	if global_smart:
		for t in towers:
			if not t.is_pure_support_tower():
				t.smart_targeting_active = true
	for t in towers:
		t.queue_redraw()
	queue_tower_badges_redraw()
	queue_fx_overlay_redraw()
	queue_redraw()


## Returns true if at least one built Command Relay (or Relay fusion) is active on the map.
func has_active_command_relay() -> bool:
	for t in get_all_towers():
		if t.is_built and t.current_job == null and t.is_relay_tower():
			return true
	return false


## Returns true if a T5 Apex Omniscience Core (relay+relay) is providing Map-Wide Smart Fire Control.
func has_global_smart_targeting() -> bool:
	for t in get_all_towers():
		if t.is_built and t.current_job == null and t.is_relay_tower() and t.has_apex_mod("global_smart_targeting"):
			return true
	return false


func get_relay_linked_count(relay_tower: TowerUnit) -> int:
	if relay_tower == null or not is_instance_valid(relay_tower):
		return 0
	var cnt: int = 0
	for lnk in active_relay_links:
		if lnk["source"] == relay_tower:
			cnt += 1
	return cnt


func get_all_towers() -> Array[TowerUnit]:
	var list: Array[TowerUnit] = []
	for t in placed_towers:
		if t != null and is_instance_valid(t):
			list.append(t)
	for t in pad_occupancy:
		if t != null and is_instance_valid(t) and not list.has(t):
			list.append(t)
	return list


func _build_path_curve() -> void:
	var curve := Curve2D.new()
	var pts_src: Array[Vector2] = active_path_waypoints if not active_path_waypoints.is_empty() else PATH_WAYPOINTS
	for pt in pts_src:
		curve.add_point(pt)
	if enemy_path != null:
		enemy_path.curve = curve
	_cached_path_pts = curve.get_baked_points()
	_cached_chevrons.clear()
	var plen: float = curve.get_baked_length()
	var d_cur: float = 48.0
	while d_cur < plen - 36.0:
		var c_pos: Vector2 = curve.sample_baked(d_cur, false)
		var c_next: Vector2 = curve.sample_baked(minf(plen, d_cur + 4.0), false)
		var dir: Vector2 = (c_next - c_pos).normalized()
		if dir.length_squared() > 0.01:
			var perp := Vector2(-dir.y, dir.x)
			_cached_chevrons.append({
				"tip": c_pos + dir * 4.5,
				"w_l": c_pos - dir * 3.5 + perp * 5.0,
				"w_r": c_pos - dir * 3.5 - perp * 5.0,
			})
		d_cur += 92.0


func _reset_pad_occupancy() -> void:
	pad_occupancy.clear()
	var count: int = active_pad_positions.size() if not active_pad_positions.is_empty() else BUILD_PAD_POSITIONS.size()
	for _i in range(count):
		pad_occupancy.append(null)


func _on_mission_reset() -> void:
	if current_level_id != GameState.selected_map_level:
		load_level(GameState.selected_map_level)
	clear_all_enemies()
	clear_all_towers()
	clear_all_projectiles()
	floating_texts.clear()
	apex_shockwaves.clear()
	death_bursts.clear()
	rust_clouds.clear()
	slag_pools.clear()
	aim_picking_tower = null
	citadel_beams.clear()
	rewind_trails.clear()
	leak_flash_timer = 0.0
	hive_beam_timer = 0.0
	surge_explosion_timer = 0.0
	surge_explosion_sparks.clear()
	ability_fx_type = ""
	ability_fx_timer = 0.0
	ability_fx_particles.clear()
	selected_pad_index = -1
	selected_zone_index = -1
	selected_drop_pos = Vector2(-1.0, -1.0)
	selected_tower = null
	preview_tower_type = ""
	pending_build_type = ""
	combine_source_tower = null
	inspected_enemy = null
	_shake_timer = 0.0
	_shake_intensity = 0.0
	_hit_stop_id += 1
	Engine.time_scale = 1.0
	reset_user_zoom()
	next_enemy_id = 1
	next_tower_id = 1
	queue_redraw()


func _on_enemy_leaked(_enemy_type: String, _lives_lost: int, _world_pos: Vector2) -> void:
	leak_flash_timer = 0.35
	trigger_screen_shake(0.22, 3.0)
	if SfxManager != null:
		SfxManager.play("leak")
	queue_redraw()


func _on_enemy_killed(enemy_type: String, money_gained: int, research_gained: int, world_pos: Vector2) -> void:
	if enemy_type == "juggernaut" or enemy_type == "colossus":
		trigger_screen_shake(0.28, 4.2)
		trigger_hit_stop(0.05, 0.08)
	var local_p: Vector2 = to_local(world_pos)
	if floating_texts.size() < MAX_FLOATING_TEXTS:
		floating_texts.append({
			"pos": local_p + Vector2(-18.0, -14.0),
			"money_text": "+%d$" % money_gained,
			"research_text": "+%dR" % research_gained,
			"timer": 0.9,
			"max_timer": 0.9,
		})
	queue_redraw()


func spawn_damage_popup(local_pos: Vector2, dmg_val: int, col: Color, is_crit: bool = false) -> void:
	if floating_texts.size() >= MAX_FLOATING_TEXTS:
		return
	floating_texts.append({
		"pos": local_pos + Vector2(randf_range(-10.0, 10.0), -18.0),
		"custom_text": ("-%d!" % dmg_val) if is_crit else ("-%d" % dmg_val),
		"custom_color": col,
		"timer": 0.65,
		"max_timer": 0.65,
	})
	queue_redraw()


func spawn_floater(local_pos: Vector2, text: String, col: Color) -> void:
	if floating_texts.size() >= MAX_FLOATING_TEXTS:
		floating_texts.remove_at(0)
	floating_texts.append({
		"pos": local_pos,
		"custom_text": text,
		"custom_color": col,
		"timer": 0.9,
		"max_timer": 0.9,
	})
	queue_redraw()


func get_path_length() -> float:
	if enemy_path == null or enemy_path.curve == null:
		return 0.0
	return enemy_path.curve.get_baked_length()


func find_overlapping_bubble(center: Vector2, merge_dist: float = 28.0) -> ProjectileEffect:
	var md2: float = merge_dist * merge_dist
	for b in _active_bubbles:
		if b != null and is_instance_valid(b) and not b._pooled and b.is_bubble:
			if b.position.distance_squared_to(center) <= md2:
				return b
	return null


func register_active_bubble(proj: ProjectileEffect) -> void:
	if proj == null:
		return
	if _active_bubbles.has(proj):
		return
	while _active_bubbles.size() >= MAX_ACTIVE_BUBBLES:
		var oldest: ProjectileEffect = _active_bubbles.pop_front()
		if oldest != null and is_instance_valid(oldest) and not oldest._pooled and oldest != proj:
			oldest._recycle()
	_active_bubbles.append(proj)


func register_active_tracer(proj: ProjectileEffect) -> void:
	if proj == null:
		return
	while _active_tracers.size() >= MAX_ACTIVE_TRACERS:
		var oldest: ProjectileEffect = _active_tracers.pop_front()
		if oldest != null and is_instance_valid(oldest) and not oldest._pooled and oldest != proj:
			oldest._recycle()
	_active_tracers.append(proj)


func get_active_projectile_count() -> int:
	if projectiles_container == null:
		return 0
	var total_children: int = projectiles_container.get_child_count()
	return maxi(0, total_children - _projectile_pool.size())


func spawn_projectile() -> ProjectileEffect:
	while not _projectile_pool.is_empty():
		var recycled: ProjectileEffect = _projectile_pool.pop_back()
		if is_instance_valid(recycled) and not recycled.is_queued_for_deletion():
			if recycled.get_parent() == null and projectiles_container != null:
				projectiles_container.add_child(recycled)
			recycled.reset_for_pool(self)
			return recycled
	var proj: ProjectileEffect = projectile_scene.instantiate()
	if projectiles_container != null:
		projectiles_container.add_child(proj)
	proj.reset_for_pool(self)
	return proj


func release_projectile(proj: ProjectileEffect) -> void:
	if proj == null or not is_instance_valid(proj) or proj.is_queued_for_deletion():
		return
	if proj.is_bubble:
		_active_bubbles.erase(proj)
	elif proj.is_tracer:
		_active_tracers.erase(proj)
	if _projectile_pool.size() < MAX_PROJECTILE_POOL:
		proj.visible = false
		proj.set_process(false)
		_projectile_pool.append(proj)
	else:
		proj.queue_free()


func spawn_enemy(enemy_type: String, wave_num: int) -> EnemyUnit:
	var enemy: EnemyUnit = enemy_scene.instantiate()
	enemies_container.add_child(enemy)
	enemy.setup(next_enemy_id, enemy_type, wave_num, enemy_path.curve, self)
	next_enemy_id += 1
	enemy.leaked.connect(_on_unit_leaked)
	enemy.died.connect(_on_unit_died)
	_enemies_cache_dirty = true
	if enemy.enemy_type == "megala_moth":
		_attach_megala_moth_wings(enemy, wave_num)
	return enemy


func _attach_megala_moth_wings(body: EnemyUnit, wave_num: int) -> void:
	# 2 Front Wings (+28/+26px ahead -> targeted by First) & 2 Rear Wings (-26/-28px behind -> targeted by Last)
	var wing_specs: Array[Dictionary] = [
		{"slot": 0, "path_off": 28.0, "lat_off": -32.0},
		{"slot": 1, "path_off": 26.0, "lat_off": 32.0},
		{"slot": 2, "path_off": -26.0, "lat_off": -28.0},
		{"slot": 3, "path_off": -28.0, "lat_off": 28.0},
	]
	body.boss_wings.clear()
	for ws in wing_specs:
		var wing: EnemyUnit = enemy_scene.instantiate()
		enemies_container.add_child(wing)
		wing.setup(next_enemy_id, "megala_moth_wing", wave_num, enemy_path.curve, self)
		next_enemy_id += 1
		wing.is_split_child = true
		wing.boss_parent_ref = weakref(body)
		wing.wing_slot = int(ws["slot"])
		wing.wing_path_offset = float(ws["path_off"])
		wing.wing_lateral_offset = float(ws["lat_off"])
		wing.refresh_boss_wing_sprite()
		wing.leaked.connect(_on_unit_leaked)
		wing.died.connect(_on_unit_died)
		body.boss_wings.append(wing)
	body.sync_boss_wings()
	_enemies_cache_dirty = true


func spawn_enemy_at_distance(enemy_type: String, wave_num: int, dist: float, bounty_mult: float = 0.5) -> EnemyUnit:
	var e: EnemyUnit = spawn_enemy(enemy_type, wave_num)
	e.is_split_child = true
	e.money_on_kill = maxi(1, int(round(float(e.money_on_kill) * bounty_mult)))
	e.research_on_kill = 0
	e.distance_along_path = clampf(dist, 0.0, maxf(0.0, e.path_length - 6.0))
	e._sync_transform_to_path()
	return e


func sandbox_spawn_enemy(enemy_type: String, wave_num: int, count: int = 1) -> Array[EnemyUnit]:
	var spawned: Array[EnemyUnit] = []
	if enemy_path == null or enemy_path.curve == null:
		return spawned
	var safe_count: int = maxi(1, count)
	for i in range(safe_count):
		var e: EnemyUnit = spawn_enemy(enemy_type, maxi(1, wave_num))
		if i > 0:
			e.advance_along_path(float(i) * 0.22)
		spawned.append(e)
	GameState.event_logged.emit("[SANDBOX] Spawned %dx %s (Wave %d scale)" % [safe_count, Balance.ENEMIES[enemy_type]["name"], maxi(1, wave_num)])
	return spawned


func sandbox_clear_enemies() -> void:
	clear_all_enemies()
	clear_all_projectiles()
	GameState.event_logged.emit("[SANDBOX] Cleared all active enemies & bubbles")
	queue_redraw()


func sandbox_clear_towers() -> void:
	cancel_combine_partner_pick()
	clear_all_towers()
	clear_all_projectiles()
	clear_selection()
	GameState.event_logged.emit("[SANDBOX] Cleared all towers")
	queue_redraw()


func _on_unit_leaked(enemy: EnemyUnit) -> void:
	_enemies_cache_dirty = true
	GameState.lose_lives(enemy.leak_cost, enemy.enemy_type, enemy.global_position)


func spawn_death_burst(world_pos: Vector2, enemy_type: String) -> void:
	var is_boss: bool = (enemy_type == "juggernaut" or enemy_type == "colossus" or enemy_type == "megala_moth" or enemy_type == "megala_moth_wing")
	if death_bursts.size() >= MAX_DEATH_BURSTS:
		if not is_boss:
			return
		death_bursts.remove_at(0)
	var col := Color(0.95, 0.34, 0.28)
	match enemy_type:
		"rusher": col = Color(1.0, 0.68, 0.22)
		"brute": col = Color(0.88, 0.24, 0.42)
		"blitzer": col = Color(0.32, 0.94, 1.0)
		"stalker": col = Color(0.78, 0.42, 1.0)
		"mender": col = Color(0.32, 0.96, 0.54)
		"carrier": col = Color(1.0, 0.56, 0.18)
		"conduit": col = Color(0.38, 0.92, 1.0)
		"juggernaut": col = Color(1.0, 0.58, 0.24)
		"colossus": col = Color(1.0, 0.38, 0.32)
		"stutter_hopper": col = Color(0.25, 0.96, 0.90)
		"rust_belcher": col = Color(0.92, 0.44, 0.16)
		"thermos_hauler": col = Color(0.32, 0.86, 1.0)
		"freezer_moth": col = Color(0.60, 0.96, 1.0)
		"rewind_beetle": col = Color(0.98, 0.78, 0.28)
		"scrap_barge_queen": col = Color(0.86, 0.48, 0.20)
		"megala_moth_wing": col = Color(0.36, 0.96, 1.0)
		"megala_moth": col = Color(1.0, 0.34, 0.48)
	var shard_cnt: int = 12 if is_boss else 5
	var shards: Array[Dictionary] = []
	for si in range(shard_cnt):
		var sa: float = float(si) * TAU / float(shard_cnt) + randf_range(-0.25, 0.25)
		var spd: float = randf_range(70.0, 175.0) if is_boss else randf_range(38.0, 96.0)
		shards.append({
			"pos": world_pos,
			"vel": Vector2(cos(sa), sin(sa)) * spd,
			"size": randf_range(2.8, 5.2) if is_boss else randf_range(1.8, 3.2),
		})
	var dur: float = 0.62 if is_boss else 0.34
	death_bursts.append({
		"pos": world_pos,
		"color": col,
		"max_rad": 58.0 if is_boss else 22.0,
		"timer": dur,
		"max_timer": dur,
		"shards": shards,
	})
	if is_boss:
		spawn_apex_shockwave(world_pos, col, 96.0, 0.55)
		trigger_screen_shake(0.22, 3.2)


func spawn_citadel_beam(from_pos: Vector2, to_pos: Vector2, col: Color, width: float = 3.5) -> void:
	citadel_beams.append({
		"from": from_pos,
		"to": to_pos,
		"color": col,
		"width": width,
		"timer": 0.20,
		"max_timer": 0.20,
	})


func spawn_rewind_trail(old_pos: Vector2, new_pos: Vector2) -> void:
	rewind_trails.append({
		"from": old_pos,
		"to": new_pos,
		"timer": 0.45,
		"max_timer": 0.45,
	})


func spawn_rust_cloud(world_pos: Vector2, radius: float = 85.0, duration: float = 6.0, dr_pct: float = 0.30) -> void:
	if rust_clouds.size() >= 10:
		rust_clouds.remove_at(0)
	rust_clouds.append({
		"pos": world_pos,
		"radius": radius,
		"dr_pct": dr_pct,
		"timer": duration,
		"max_timer": duration,
	})
	spawn_apex_shockwave(world_pos, Color(0.92, 0.46, 0.16), radius * 0.85, 0.45)


func get_rust_cloud_dr_at(world_pos: Vector2) -> float:
	if rust_clouds.is_empty():
		return 0.0
	var best_dr: float = 0.0
	for rc in rust_clouds:
		if float(rc["timer"]) <= 0.0:
			continue
		var r: float = float(rc["radius"])
		if world_pos.distance_squared_to(rc["pos"]) <= r * r:
			best_dr = maxf(best_dr, float(rc["dr_pct"]))
	return best_dr


func spawn_barge_drop_pod(queen: EnemyUnit) -> void:
	if queen == null or enemy_path == null or enemy_path.curve == null:
		return
	var pod_children: Array = Balance.ENEMIES["scrap_barge_queen"].get("drop_pod_children", ["stutter_hopper", "rusher", "crawler", "crawler"])
	for ci in range(pod_children.size()):
		var off_d: float = (float(ci) - float(pod_children.size() - 1) * 0.5) * 7.5
		spawn_enemy_at_distance(str(pod_children[ci]), queen.spawn_wave, queen.distance_along_path + off_d, 0.35)
	spawn_apex_shockwave(queen.position, Color(1.0, 0.72, 0.24), 48.0, 0.35)
	spawn_floater(queen.position + Vector2(-28.0, -28.0), "DROP POD!", Color(1.0, 0.78, 0.28))


func trigger_freezer_moth_pulse(world_pos: Vector2, attacker: Node = null) -> void:
	var cfg: Dictionary = Balance.ENEMIES["freezer_moth"]
	var max_r: float = float(cfg.get("frost_range", 150.0))
	var dur: float = float(cfg.get("frost_duration", 1.6))
	var target_tower: TowerUnit = null
	if attacker != null and is_instance_valid(attacker) and attacker is TowerUnit:
		if world_pos.distance_to((attacker as TowerUnit).position) <= max_r:
			target_tower = attacker as TowerUnit
	if target_tower == null:
		var best_d2: float = max_r * max_r
		for t in get_all_towers():
			if not is_instance_valid(t) or t.is_pure_support_tower() or not t.is_built:
				continue
			var d2: float = world_pos.distance_squared_to(t.position)
			if d2 <= best_d2:
				best_d2 = d2
				target_tower = t
	if target_tower != null and target_tower.has_method("apply_frost_pause"):
		if target_tower.apply_frost_pause(dur):
			spawn_apex_shockwave(world_pos, Color(0.55, 0.94, 1.0), 60.0, 0.35)


func absorb_tower_into_citadel(tower: TowerUnit) -> void:
	if tower == null or not is_instance_valid(tower):
		return
	var tpos: Vector2 = tower.position
	spawn_citadel_beam(tpos, active_player_base_pos, Color(1.0, 0.88, 0.34), 6.5)
	spawn_apex_shockwave(tpos, Color(1.0, 0.86, 0.34), 56.0, 0.48)
	var pad_idx: int = tower.pad_index
	if pad_idx >= 0 and pad_idx < pad_occupancy.size() and pad_occupancy[pad_idx] == tower:
		pad_occupancy[pad_idx] = null
	placed_towers.erase(tower)
	if selected_tower == tower:
		selected_tower = null
		clear_selection()
	tower.queue_free()
	recompute_support_auras()
	queue_redraw()


func _on_unit_died(enemy: EnemyUnit) -> void:
	_enemies_cache_dirty = true
	spawn_death_burst(enemy.position, enemy.enemy_type)
	var prog_pct: float = enemy.get_path_progress_pct()
	if AnalyticsManager != null:
		AnalyticsManager.record_enemy_progress(enemy.enemy_type, prog_pct, false)
	if prog_pct >= 84.0 and not enemy.is_split_child:
		GameState.event_logged.emit("Close call! %s neutralized at %d%% path!" % [str(Balance.ENEMIES.get(enemy.enemy_type, {}).get("name", enemy.enemy_type)), int(round(prog_pct))])
	var is_replay: bool = GameState.mission.replay_count_this_wave > 0
	var payout_money: int = enemy.money_on_kill
	if enemy.last_killer_bounty_bonus > 0.001:
		payout_money = maxi(payout_money + 1, int(round(float(payout_money) * (1.0 + enemy.last_killer_bounty_bonus))))
	GameState.award_kill_earnings(enemy.enemy_type, payout_money, enemy.research_on_kill, enemy.global_position, is_replay)

	# Brood Carrier nested splitter (BTD5 MOAB-style death burst; Endless Matriarchs drop extra Rushers!)
	if enemy.enemy_type == "carrier" and enemy_path != null and enemy_path.curve != null:
		var children: Array = Balance.ENEMIES["carrier"].get("split_children", []).duplicate()
		for _ex in range(enemy.rift_extra_split_rushers):
			children.append("rusher")
		for ci in range(children.size()):
			var offset_d: float = (float(ci) - float(children.size() - 1) * 0.5) * 8.5
			spawn_enemy_at_distance(str(children[ci]), enemy.spawn_wave, enemy.distance_along_path + offset_d, 0.5)
		spawn_apex_shockwave(enemy.position, Color(1.0, 0.58, 0.22), 54.0, 0.38)
		spawn_floater(enemy.position + Vector2(-34.0, -24.0), "BROOD SPLIT!" if enemy.rift_extra_split_rushers <= 0 else "MUTANT SPLIT!", Color(1.0, 0.62, 0.25))

	# Phase 5B: Thermos Hauler (Carrier #2) spills hoppers + spawns a half-HP Time Echo behind it!
	if enemy.enemy_type == "thermos_hauler" and not enemy.is_time_echo and enemy_path != null and enemy_path.curve != null:
		var th_children: Array = Balance.ENEMIES["thermos_hauler"].get("split_children", [])
		for ci in range(th_children.size()):
			var offset_d: float = (float(ci) - float(th_children.size() - 1) * 0.5) * 8.0
			spawn_enemy_at_distance(str(th_children[ci]), enemy.spawn_wave, enemy.distance_along_path + offset_d, 0.45)
		var echo: EnemyUnit = spawn_enemy_at_distance("thermos_hauler", enemy.spawn_wave, maxf(0.0, enemy.distance_along_path - 26.0), 0.35)
		echo.is_time_echo = true
		echo.max_hp = maxf(100.0, enemy.max_hp * 0.50)
		echo.hp = echo.max_hp
		echo.leak_cost = maxi(1, int(ceil(float(enemy.leak_cost) * 0.5)))
		spawn_rewind_trail(enemy.position, echo.position)
		spawn_floater(enemy.position + Vector2(-34.0, -26.0), "TIME ECHO!", Color(0.42, 0.96, 1.0))

	# Phase 5B: Rust-Belcher explodes into a lingering rust cloud that gives nearby termites damage resistance
	if enemy.enemy_type == "rust_belcher":
		var rc_cfg: Dictionary = Balance.ENEMIES["rust_belcher"]
		spawn_rust_cloud(enemy.position, float(rc_cfg.get("rust_cloud_radius", 85.0)), float(rc_cfg.get("rust_cloud_duration", 6.0)), float(rc_cfg.get("rust_cloud_dr", 0.30)))
		spawn_floater(enemy.position + Vector2(-32.0, -24.0), "RUST CLOUD!", Color(0.96, 0.52, 0.20))

	# Phase 5C: Megala-Moth Wing destruction slows boss & strips a +10% Body DR boost!
	if enemy.enemy_type == "megala_moth_wing":
		var tag_txt: String = "FRONT WING CLIPPED!" if enemy.wing_slot < 2 else "REAR WING CLIPPED!"
		spawn_apex_shockwave(enemy.position, Color(0.38, 0.96, 1.0), 62.0, 0.42)
		spawn_floater(enemy.position + Vector2(-46.0, -26.0), "%s -15%% SPD -10%% DR" % tag_txt, Color(0.45, 0.98, 1.0))
		trigger_screen_shake(0.18, 2.8)
		if enemy.boss_parent_ref != null:
			var bp = enemy.boss_parent_ref.get_ref()
			if bp != null and is_instance_valid(bp) and bp.is_alive():
				bp.queue_redraw()
	elif enemy.enemy_type == "megala_moth":
		spawn_apex_shockwave(enemy.position, Color(1.0, 0.84, 0.34), 145.0, 0.72)
		spawn_floater(enemy.position + Vector2(-56.0, -36.0), "MEGALA-MOTH DEFEATED!", Color(1.0, 0.92, 0.36))
		trigger_screen_shake(0.38, 5.2)

	# Tier-5 Apex Slag Nova death detonation (when marked by Solaris / Helios / Slag-Nova Crucible)
	if enemy._slag_nova_dmg > 0.0:
		var nova_r: float = 82.0
		var nova_dmg: float = enemy._slag_nova_dmg
		var src_node: Node = null
		if enemy._slag_nova_source_ref != null:
			var ref_obj = enemy._slag_nova_source_ref.get_ref()
			if ref_obj != null and is_instance_valid(ref_obj):
				src_node = ref_obj
		spawn_apex_shockwave(enemy.position, Color(1.0, 0.48, 0.18), nova_r, 0.42)
		var nova_r2: float = nova_r * nova_r
		for other in get_active_enemies():
			if other == enemy or not is_instance_valid(other) or not other.is_alive():
				continue
			if other.position.distance_squared_to(enemy.position) <= nova_r2:
				other.take_damage(nova_dmg, "Normal", src_node)


func _sync_enemy_caches() -> void:
	var cur_f: int = Engine.get_process_frames()
	if not _enemies_cache_dirty and _enemies_cache_frame == cur_f:
		return
	_active_enemies_cache.clear()
	_live_conduits_cache.clear()
	if enemies_container != null:
		for child in enemies_container.get_children():
			if child is EnemyUnit and not child.is_dead_or_leaked and not child.is_queued_for_deletion():
				_active_enemies_cache.append(child)
				if child.enemy_type == "conduit" and child.shield_aura_radius > 0.0:
					_live_conduits_cache.append(child)
	_enemies_cache_frame = cur_f
	_enemies_cache_dirty = false


func get_active_enemies() -> Array[EnemyUnit]:
	_sync_enemy_caches()
	return _active_enemies_cache


func get_live_conduits() -> Array[EnemyUnit]:
	_sync_enemy_caches()
	return _live_conduits_cache


func has_live_conduits() -> bool:
	_sync_enemy_caches()
	return not _live_conduits_cache.is_empty()


func clear_all_enemies() -> void:
	_enemies_cache_dirty = true
	_active_enemies_cache.clear()
	_live_conduits_cache.clear()
	rust_clouds.clear()
	slag_pools.clear()
	aim_picking_tower = null
	if enemies_container == null:
		return
	for child in enemies_container.get_children():
		if child is EnemyUnit:
			child.is_dead_or_leaked = true
		enemies_container.remove_child(child)
		child.queue_free()


func clear_all_towers() -> void:
	active_relay_links.clear()
	placed_towers.clear()
	if towers_container != null:
		for child in towers_container.get_children():
			towers_container.remove_child(child)
			child.queue_free()
	_reset_pad_occupancy()
	queue_tower_badges_redraw()
	queue_fx_overlay_redraw()


func clear_all_projectiles() -> void:
	_projectile_pool.clear()
	_active_bubbles.clear()
	_active_tracers.clear()
	if projectiles_container == null:
		return
	for child in projectiles_container.get_children():
		projectiles_container.remove_child(child)
		child.queue_free()


func _find_pad_at(local_pos: Vector2) -> int:
	var half: float = PAD_SIZE * 0.5
	for i in range(active_pad_positions.size()):
		var p: Vector2 = active_pad_positions[i]
		var rect := Rect2(p.x - half, p.y - half, PAD_SIZE, PAD_SIZE)
		if rect.has_point(local_pos):
			return i
	var best_idx: int = -1
	var best_dist_sq: float = PAD_TOUCH_RADIUS * PAD_TOUCH_RADIUS
	for i in range(active_pad_positions.size()):
		var d_sq: float = local_pos.distance_squared_to(active_pad_positions[i])
		if d_sq <= best_dist_sq:
			best_dist_sq = d_sq
			best_idx = i
	return best_idx


func _make_regular_poly(center: Vector2, r: float, sides: int, angle_offset: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(sides):
		var a: float = angle_offset + float(i) * TAU / float(sides)
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts


## Continuous 0.0 -> 1.0 growing electrical buildup on the Player Base as the Surge deadline approaches.
func get_player_base_surge_buildup() -> float:
	var m := GameState.mission
	var span: float = float(Balance.MANIPULATOR_UPGRADES[4]["surge_wave_span"]) if m.manipulator_level >= 4 else float(Balance.SURGE_WAVE_SPAN)
	var waves_left: float = clampf(float(m.surge_deadline_wave - m.wave_number), 0.0, span)
	var wave_prog: float = clampf((span - waves_left) / maxf(1.0, span - 1.0), 0.0, 1.0)

	var win: float = float(Balance.MANIPULATOR_UPGRADES[4]["surge_window"]) if m.manipulator_level >= 4 else Balance.SURGE_BASE_WINDOW
	var rem_surge: float = m.surge_timer_seconds
	var timer_used: float = clampf(1.0 - (rem_surge / maxf(1.0, win)), 0.0, 1.0)
	var timer_prog: float = timer_used
	if rem_surge <= Balance.SURGE_WARNING_RED:
		timer_prog = 1.0
	elif rem_surge <= Balance.SURGE_WARNING_AMBER:
		timer_prog = maxf(timer_used, lerpf(0.82, 0.98, 1.0 - (rem_surge - Balance.SURGE_WARNING_RED) / maxf(0.1, Balance.SURGE_WARNING_AMBER - Balance.SURGE_WARNING_RED)))
	elif rem_surge <= 45.0:
		timer_prog = maxf(timer_used, lerpf(0.45, 0.82, 1.0 - (rem_surge - Balance.SURGE_WARNING_AMBER) / 30.0))

	return clampf(maxf(wave_prog, timer_prog), 0.0, 1.0)


## Visual state query for Player Base: distinctly separates "almost_dead" (low lives) from growing "surge_buildup" (0.0 -> 1.0) and "surge_exploding".
func get_player_base_visual_state() -> Dictionary:
	var m := GameState.mission
	var lives_ratio: float = clampf(float(m.lives) / float(Balance.PLAYER_STARTING_LIVES), 0.0, 1.0)
	var almost_dead: bool = m.lives <= 7
	var damaged: bool = m.lives <= 13

	var buildup: float = get_player_base_surge_buildup()
	var surge_stage: int = 0
	if buildup >= 0.80:
		surge_stage = 4
	elif buildup >= 0.60:
		surge_stage = 3
	elif buildup >= 0.38:
		surge_stage = 2
	elif buildup >= 0.15:
		surge_stage = 1

	var rem_surge: float = m.surge_timer_seconds
	var wave_near_deadline: bool = (m.wave_number + 1 >= m.surge_deadline_wave)
	var surge_imminent: bool = (rem_surge <= Balance.SURGE_WARNING_AMBER) or wave_near_deadline or (surge_stage >= 4)
	var surge_urgency: float = buildup
	var is_exploding: bool = (surge_explosion_timer > 0.0)

	var v_style: String = "nominal_citadel"
	if is_exploding:
		v_style = "electrical_surge_explosion"
	elif almost_dead and surge_imminent:
		v_style = "critical_hull_and_surge"
	elif almost_dead:
		v_style = "critical_hull_fire_smoke"
	elif surge_imminent:
		v_style = "temporal_overload_lightning"
	elif surge_stage >= 1:
		v_style = "surge_buildup_stage_%d" % surge_stage

	return {
		"lives": m.lives,
		"lives_ratio": lives_ratio,
		"damaged": damaged,
		"almost_dead": almost_dead,
		"surge_buildup": buildup,
		"surge_stage": surge_stage,
		"surge_imminent": surge_imminent,
		"surge_urgency": surge_urgency,
		"surge_exploding": is_exploding,
		"visual_style": v_style,
	}


## Visual state query for Alien Base (Enemy Hive): tracks damage stages (healthy/damaged/critical), spawn portal, and Hive Destroyer target lock.
func get_enemy_base_visual_state() -> Dictionary:
	var m := GameState.mission
	var hp_ratio: float = clampf(float(m.enemy_base_hp) / float(Balance.ENEMY_BASE_MAX_HP), 0.0, 1.0)
	var damage_stage: String = "healthy"
	if hp_ratio <= 0.34:
		damage_stage = "critical"
	elif hp_ratio <= 0.67:
		damage_stage = "damaged"
	return {
		"hp": m.enemy_base_hp,
		"hp_ratio": hp_ratio,
		"damage_stage": damage_stage,
		"almost_dead": hp_ratio <= 0.34,
		"target_locked": GameState.is_base_charging(),
		"spawning_active": GameState.is_wave_active,
	}


func _draw_static_layer() -> void:
	if _static_layer == null:
		return
	var sl: Node2D = _static_layer
	var font: Font = ThemeDB.fallback_font
	var full_w: float = MAP_WIDTH + extra_left_margin + extra_right_margin
	var full_h: float = MAP_HEIGHT + extra_top_margin + extra_bottom_margin
	var left_x: float = -extra_left_margin
	var right_x: float = MAP_WIDTH + extra_right_margin
	var top_y: float = -extra_top_margin
	var bot_y: float = MAP_HEIGHT + extra_bottom_margin
	var arena_rect := Rect2(Vector2(left_x, top_y), Vector2(full_w, full_h))
	var lvl_cfg: Dictionary = get_level_config(current_level_id)
	var lvl_accent: Color = lvl_cfg["accent"]
	var bg_base: Color = lvl_cfg.get("bg_base", Color(0.06, 0.08, 0.13))
	var planet_id: String = str(lvl_cfg.get("planet_id", ""))
	var planet_tex: Texture2D = SpriteLibrary.get_planet_background(planet_id)

	# 1) Planet Battlefield Terrain (painted high-DPI world map when available, rich biome fallback otherwise)
	sl.draw_rect(arena_rect, bg_base)
	if planet_tex != null:
		# Cover-fit seamlessly across the full arena including horizontal & vertical bleed margins
		sl.draw_texture_rect(planet_tex, arena_rect, false, Color(0.95, 0.97, 1.0, 1.0))
		# Light tactical vignette wash so bright turrets, glowing tethers & aliens maintain crisp contrast
		sl.draw_rect(arena_rect, Color(bg_base.r * 0.5, bg_base.g * 0.5, bg_base.b * 0.5, 0.16))
		# Ultra-subtle tactical range reference lines (barely visible over painted terrain)
		var gx_p: float = -floorf(extra_left_margin / 80.0) * 80.0
		while gx_p <= right_x:
			sl.draw_line(Vector2(gx_p, top_y), Vector2(gx_p, bot_y), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.06), 1.0)
			gx_p += 80.0
		var gy_p: float = -floorf(extra_top_margin / 80.0) * 80.0
		while gy_p <= bot_y:
			sl.draw_line(Vector2(left_x, gy_p), Vector2(right_x, gy_p), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.06), 1.0)
			gy_p += 80.0
	else:
		sl.draw_rect(Rect2(Vector2(left_x + 12.0, top_y + 12.0), Vector2(full_w - 24.0, full_h - 24.0)), bg_base.lightened(0.05))
		# Biome-specific subtle procedural surface features (craters / canopy rings / crystal shards / magma cracks / hive nodes)
		for bi in range(14):
			var bx: float = fmod(float(bi * 173 + current_level_id * 89), MAP_WIDTH - 60.0) + 30.0
			var by: float = fmod(float(bi * 97 + current_level_id * 53), MAP_HEIGHT - 50.0) + 25.0
			var br: float = 16.0 + float((bi * 13) % 24)
			sl.draw_circle(Vector2(bx, by), br, Color(bg_base.r * 0.65, bg_base.g * 0.65, bg_base.b * 0.65, 0.42))
			sl.draw_arc(Vector2(bx, by), br, 0.0, TAU, 20, Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.14), 1.4)
		var gx_minor: float = -floorf(extra_left_margin / 40.0) * 40.0
		while gx_minor <= right_x:
			sl.draw_line(Vector2(gx_minor, top_y), Vector2(gx_minor, bot_y), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.08), 1.0)
			gx_minor += 40.0
		var gy_minor: float = -floorf(extra_top_margin / 40.0) * 40.0
		while gy_minor <= bot_y:
			sl.draw_line(Vector2(left_x, gy_minor), Vector2(right_x, gy_minor), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.08), 1.0)
			gy_minor += 40.0
		var gx: float = -floorf(extra_left_margin / 80.0) * 80.0
		while gx <= right_x:
			sl.draw_line(Vector2(gx, top_y), Vector2(gx, bot_y), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.16), 1.0)
			var cy: float = -floorf(extra_top_margin / 80.0) * 80.0
			while cy <= bot_y:
				sl.draw_line(Vector2(gx - 3.0, cy), Vector2(gx + 3.0, cy), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.28), 1.0)
				sl.draw_line(Vector2(gx, cy - 3.0), Vector2(gx, cy + 3.0), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.28), 1.0)
				cy += 80.0
			gx += 80.0
		var gy: float = -floorf(extra_top_margin / 80.0) * 80.0
		while gy <= bot_y:
			sl.draw_line(Vector2(left_x, gy), Vector2(right_x, gy), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.16), 1.0)
			gy += 80.0

	# Static sector power conduits + corner rings + planet watermark
	var conduit_col := Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.26)
	var annex_hub := Vector2(REFINERY_ANNEX_RECT.end.x, REFINERY_ANNEX_RECT.get_center().y)
	sl.draw_line(annex_hub, Vector2(annex_hub.x + 28.0, annex_hub.y), conduit_col, 2.2)
	sl.draw_line(Vector2(annex_hub.x + 28.0, annex_hub.y), Vector2(active_player_base_pos.x, annex_hub.y), Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.14), 1.8)
	sl.draw_line(Vector2(active_player_base_pos.x, annex_hub.y), active_player_base_pos, conduit_col, 2.2)
	for corner_p in [Vector2(left_x + 24.0, 24.0), Vector2(right_x - 24.0, 24.0), Vector2(right_x - 24.0, MAP_HEIGHT - 24.0)]:
		sl.draw_arc(corner_p, 9.0, 0.0, TAU, 16, Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.30), 1.2)

	# Static biome-themed 4-pass carved path transit trench (strictly Alien Rift -> Citadel, clean terrain in widescreen margins)
	var road_shadow: Color = lvl_cfg.get("road_shadow", Color(0.04, 0.05, 0.08, 0.80))
	var road_curb: Color = lvl_cfg.get("road_curb", Color(0.22, 0.28, 0.39))
	var road_bed: Color = lvl_cfg.get("road_bed", Color(0.13, 0.17, 0.24))
	var road_center: Color = lvl_cfg.get("road_center", Color(0.17, 0.22, 0.31))
	if _cached_path_pts.size() >= 2:
		sl.draw_polyline(_cached_path_pts, road_shadow, 42.0)
		sl.draw_polyline(_cached_path_pts, road_curb, 34.0)
		sl.draw_polyline(_cached_path_pts, road_bed, 26.0)
		sl.draw_polyline(_cached_path_pts, road_center, 18.0)

	# Freeform off-track placement: rectangular placement rows removed so the entire off-track asteroid surface is buildable.


func _draw_tower_badges_layer() -> void:
	if _tower_badges_layer == null:
		return
	var bl: Node2D = _tower_badges_layer
	var font: Font = ThemeDB.fallback_font
	var towers: Array[TowerUnit] = get_all_towers()

	# PASS 1: ALL STATIC TOWER BADGE PLATES, UPGRADE PIPS & COMBINE PILLS (1 batched draw call, 0 redraws during combat!)
	for t in towers:
		if not is_instance_valid(t) or t.current_job != null:
			continue
		var tp: Vector2 = t.position
		bl.draw_rect(Rect2(tp + Vector2(-13.0, 8.0), Vector2(26.0, 11.0)), Color(0.05, 0.08, 0.13, 0.88))
		var d_lvl: int = int(t.levels["damage"])
		var r_lvl: int = int(t.levels["range"])
		var s_lvl: int = int(t.levels["fire_rate"])
		var total_lvl: int = d_lvl + r_lvl + s_lvl
		if t.apex_tier >= 1:
			bl.draw_rect(Rect2(tp + Vector2(-18.0, -26.0), Vector2(26.0, 12.0)), Color(0.05, 0.08, 0.14, 0.94))
		elif total_lvl > 0:
			bl.draw_rect(Rect2(tp + Vector2(-15.0, -24.0), Vector2(22.0, 11.0)), Color(0.06, 0.09, 0.14, 0.90))
		if total_lvl > 0:
			for i in range(d_lvl):
				bl.draw_rect(Rect2(tp + Vector2(8.5, -14.5 + float(i) * 3.8), Vector2(3.0, 3.0)), Color(1.0, 0.45, 0.38))
			for i in range(r_lvl):
				bl.draw_rect(Rect2(tp + Vector2(12.3, -14.5 + float(i) * 3.8), Vector2(3.0, 3.0)), Color(0.38, 0.92, 1.0))
			for i in range(s_lvl):
				bl.draw_rect(Rect2(tp + Vector2(16.1, -14.5 + float(i) * 3.8), Vector2(3.0, 3.0)), Color(1.0, 0.88, 0.32))
		if r_lvl >= 2:
			bl.draw_rect(Rect2(tp + Vector2(-14.0, -14.0), Vector2(6.0, 6.0)), Color(0.05, 0.14, 0.22, 0.92))
			bl.draw_rect(Rect2(tp + Vector2(-12.5, -12.5), Vector2(3.0, 3.0)), Color(0.38, 0.98, 1.0))
		if t.is_combine_highlighted and t.combine_badge_text != "":
			var pill_bg := Color(0.04, 0.16, 0.11, 0.96) if (t.combine_badge_meets_ranks and t.combine_badge_affordable) else (
				Color(0.20, 0.05, 0.06, 0.96) if t.combine_badge_meets_ranks else Color(0.16, 0.11, 0.04, 0.94)
			)
			var bw: float = maxf(62.0, float(t.combine_badge_text.length()) * 7.2 + 14.0)
			bl.draw_rect(Rect2(tp + Vector2(-bw * 0.5, -45.0), Vector2(bw, 18.0)), pill_bg)

	# PASS 2: ALL STATIC TOWER TEXT LABELS (cached on GPU — ZERO draw_string text-shaping during combat!)
	for t in towers:
		if not is_instance_valid(t) or t.current_job != null:
			continue
		var tp: Vector2 = t.position
		var tgt_tag: String = "HUB" if t.is_pure_support_tower() else ("360" if t.is_radial_time_wave() else str(Balance.TARGETING_SHORT_TAGS.get(t.target_mode, "1ST")))
		bl.draw_string(font, tp + Vector2(-10.0, 17.0), tgt_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.38, 1.0, 0.90) if t.is_pure_support_tower() else Color(0.98, 0.95, 0.68))
		var total_lvl: int = int(t.levels["damage"]) + int(t.levels["range"]) + int(t.levels["fire_rate"])
		if t.apex_tier >= 1:
			var btxt: String = "*T5" if t.apex_tier >= 2 else "T4"
			var bcol := Color(0.45, 0.98, 1.0) if t.apex_tier >= 2 else Color(1.0, 0.88, 0.34)
			bl.draw_string(font, tp + Vector2(-16.0, -16.0), btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, bcol)
		elif total_lvl > 0:
			bl.draw_string(font, tp + Vector2(-13.0, -15.0), "+%d" % total_lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.90, 0.38))
		if t.is_combine_highlighted and t.combine_badge_text != "":
			var pcol := Color(0.32, 1.0, 0.64) if (t.combine_badge_meets_ranks and t.combine_badge_affordable) else (
				Color(1.0, 0.46, 0.40) if t.combine_badge_meets_ranks else Color(1.0, 0.80, 0.36)
			)
			var bw: float = maxf(62.0, float(t.combine_badge_text.length()) * 7.2 + 14.0)
			bl.draw_string(font, tp + Vector2(-bw * 0.5 + 7.0, -31.5), t.combine_badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, pcol)


func _draw_battlefield_fx_overlay() -> void:
	if _battlefield_fx_overlay == null:
		return
	var ov: Node2D = _battlefield_fx_overlay
	var towers: Array[TowerUnit] = get_all_towers()
	var enemies: Array[EnemyUnit] = get_active_enemies()
	var has_active_jobs: bool = false

	# =========================================================================
	# PASS 1: DYNAMIC ENEMY HP BARS (+ constructing tower timer plates)
	#         1 batched OpenGL draw call for ALL 50+ enemies!
	# =========================================================================
	# PASS 1: TOWER CONSTRUCTION JOB BACKDROPS (enemy health bars removed —
	# Method-3 alien rigs show live cracks, smoke, and severed limbs/wings directly!)
	# =========================================================================
	for t in towers:
		if is_instance_valid(t) and t.current_job != null:
			has_active_jobs = true
			ov.draw_rect(Rect2(t.position + Vector2(-16.0, 17.0), Vector2(32.0, 13.0)), Color(0.06, 0.09, 0.14, 0.88))

	# =========================================================================
	# PASS 2: LINES, ARCS & TRANSIENT COMBAT VFX (batched untextured pass)
	# =========================================================================
	var frozen_now: bool = GameState.is_enemies_frozen
	var haste_now: bool = GameState.is_haste_active
	var ultra_swarm: bool = enemies.size() >= 40
	for e in enemies:
		if not is_instance_valid(e) or not e.is_alive():
			continue
		var ep: Vector2 = e.position
		var r: float = e.get_visual_radius()
		if e.enemy_type == "conduit":
			var dome_r: float = e.shield_aura_radius if e.shield_aura_radius > 0.0 else 95.0
			var sw_a: float = e.anim_time * 1.85
			for s_i in range(3):
				var a0: float = sw_a + float(s_i) * (TAU / 3.0)
				ov.draw_arc(ep, dome_r, a0, a0 + TAU * 0.16, 10, Color(0.98, 0.84, 0.34, 0.46), 1.8)
				if not ultra_swarm:
					ov.draw_arc(ep, dome_r - 5.0, a0 + 0.25, a0 + TAU * 0.14 + 0.25, 8, Color(0.38, 0.96, 1.0, 0.34), 1.2)
			if not ultra_swarm:
				var ping_t: float = fmod(e.anim_time * 0.85, 1.0)
				ov.draw_arc(ep, lerpf(16.0, dome_r, ping_t), sw_a - 0.5, sw_a + 0.5, 10, Color(0.38, 0.96, 1.0, (1.0 - ping_t) * 0.52), 1.6)
				ov.draw_line(ep, ep + Vector2(cos(sw_a), sin(sw_a)) * dome_r, Color(0.98, 0.88, 0.42, 0.24), 1.3)
		elif not ultra_swarm and e.regen_pct_per_sec > 0.0 and e.hp < e.max_hp and e.regen_suppressed_timer <= 0.0 and e.decay_ticks_remaining <= 0 and e.armor_shred_stacks <= 0 and not frozen_now:
			var base_r: float = maxf(10.0, r * 0.72)
			for sp_i in range(4):
				var sp_p: float = fmod(e.anim_time * 1.15 + float(sp_i) * 0.25, 1.0)
				var sa: float = float(sp_i) * (TAU * 0.25) + e.anim_time * 0.9
				var mp: Vector2 = ep + Vector2(cos(sa) * (base_r + sp_p * 10.0), sin(sa) * (base_r * 0.7) - sp_p * 12.0)
				var mc := Color(0.34, 1.0, 0.56, sin(sp_p * PI) * 0.92)
				ov.draw_line(mp + Vector2(-3.2, 0.0), mp + Vector2(3.2, 0.0), mc, 1.5)
				ov.draw_line(mp + Vector2(0.0, -3.2), mp + Vector2(0.0, 3.2), mc, 1.5)
		if e.enemy_type == "stalker" and not e.is_effectively_cloaked():
			ov.draw_arc(ep, 15.0, 0.0, TAU, 12 if ultra_swarm else 14, Color(0.35, 0.98, 1.0, 0.92), 1.8)
		if not ultra_swarm:
			if e.is_shielded_by_conduit():
				ov.draw_arc(ep, r + 3.0, 0.0, TAU, 12, Color(1.0, 0.88, 0.38, 0.78), 1.5)
			if e.armor_shred_stacks > 0:
				ov.draw_arc(ep, r + 2.4, 0.0, TAU, 12, Color(1.0, 0.45, 0.22, 0.75), 1.6)
			if e.damage_mark_timer > 0.0 or e.splash_mark_timer > 0.0:
				var m_col := Color(1.0, 0.34, 0.86, 0.92) if e.damage_mark_timer > 0.0 else Color(1.0, 0.72, 0.24, 0.90)
				var mr: float = r + 5.5
				ov.draw_arc(ep, mr, 0.0, TAU, 12, m_col, 1.8)
			if e.slow_remaining > 0.0 or e.decay_ticks_remaining > 0:
				var time_col := Color(0.82, 0.45, 1.0, 0.90) if e.decay_ticks_remaining > 0 else Color(0.35, 0.92, 1.0, 0.85)
				ov.draw_arc(ep, r + 4.2, e.anim_time * 3.0, e.anim_time * 3.0 + PI * 1.4, 12, time_col, 2.0)
			if e.stun_remaining > 0.0:
				ov.draw_arc(ep, r + 5.0, e.anim_time * 7.0, e.anim_time * 7.0 + PI, 10, Color(1.0, 0.94, 0.32), 2.0)
			if e.ability_jam_timer > 0.0:
				var jam_a: float = e.anim_time * 5.2
				ov.draw_arc(ep, r + 6.5, jam_a, jam_a + PI * 0.75, 10, Color(0.74, 0.36, 1.0, 0.92), 2.2)
				ov.draw_arc(ep, r + 6.5, jam_a + PI, jam_a + PI * 1.75, 10, Color(0.32, 0.96, 1.0, 0.88), 2.0)
		if frozen_now:
			ov.draw_line(ep + Vector2(-r, -r), ep + Vector2(r, r), Color(0.75, 0.96, 1.0, 0.72), 1.5)
			ov.draw_line(ep + Vector2(-r, r), ep + Vector2(r, -r), Color(0.75, 0.96, 1.0, 0.72), 1.5)
		if e.is_inspected:
			var ip: float = 0.65 + 0.35 * sin(visual_time * 8.0)
			ov.draw_arc(ep, r + 7.5, 0.0, TAU, 16, Color(0.45, 0.96, 1.0, ip), 2.2)

	for t in towers:
		if not is_instance_valid(t):
			continue
		var tp: Vector2 = t.position
		var is_relay: bool = t.is_relay_tower()
		if is_relay and t.is_built and t.current_job == null and not t.is_selected:
			var r_col := Color(1.0, 0.86, 0.36, 0.24) if t.tower_type == "relay+relay" else Color(0.32, 0.96, 0.88, 0.20)
			ov.draw_arc(tp, t.get_effective_aura_radius(), 0.0, TAU, 26, r_col, 1.3)
		if t.is_selected:
			var eff_r: float = t.get_effective_range()
			var min_r: float = t.get_min_range()
			var sel_fill := Color(0.32, 0.96, 0.88, 0.09) if t.is_pure_support_tower() else Color(0.30, 0.72, 1.0, 0.07)
			var sel_edge := Color(1.0, 0.88, 0.38, 0.85) if t.tower_type == "relay+relay" else (Color(0.35, 0.98, 0.88, 0.82) if t.is_pure_support_tower() else Color(0.45, 0.86, 1.0, 0.75))
			if eff_r < 2000.0:
				ov.draw_circle(tp, eff_r, sel_fill)
				ov.draw_arc(tp, eff_r, 0.0, TAU, 34, sel_edge, 1.8)
				var sweep_a: float = fmod(visual_time * 1.6, TAU)
				ov.draw_line(tp, tp + Vector2(cos(sweep_a), sin(sweep_a)) * eff_r, Color(sel_edge.r, sel_edge.g, sel_edge.b, 0.24), 1.5)
			ov.draw_arc(tp, 21.0, 0.0, TAU, 18, Color(0.98, 0.90, 0.42, 0.92), 2.2)
			if is_relay:
				var aura_r: float = t.get_effective_aura_radius()
				if absf(aura_r - eff_r) > 6.0:
					ov.draw_arc(tp, aura_r, 0.0, TAU, 28, Color(1.0, 0.88, 0.38, 0.78), 1.8)
			if min_r > 0.0:
				ov.draw_arc(tp, min_r, 0.0, TAU, 18, Color(1.0, 0.45, 0.45, 0.75), 1.5)
		if t.uses_aimed_artillery() and t.is_built and t.has_custom_aim:
			var ap: Vector2 = t.aim_target_pos
			var a_col := Color(1.0, 0.56, 0.16, 0.92 if (t.is_selected or aim_picking_tower == t) else 0.55)
			var p_rad: float = 16.0 + 3.0 * sin(visual_time * 5.0)
			ov.draw_arc(ap, p_rad, 0.0, TAU, 18, a_col, 2.2 if t.is_selected else 1.5)
			ov.draw_line(ap + Vector2(-22.0, 0.0), ap + Vector2(-7.0, 0.0), a_col, 2.0)
			ov.draw_line(ap + Vector2(7.0, 0.0), ap + Vector2(22.0, 0.0), a_col, 2.0)
			ov.draw_line(ap + Vector2(0.0, -22.0), ap + Vector2(0.0, -7.0), a_col, 2.0)
			ov.draw_line(ap + Vector2(0.0, 7.0), ap + Vector2(0.0, 22.0), a_col, 2.0)
			if t.is_selected or aim_picking_tower == t:
				ov.draw_line(tp, ap, Color(1.0, 0.62, 0.22, 0.32), 1.4)
		elif t.uses_aimed_beam() and t.is_built and t.has_custom_aim:
			var b_dir: Vector2 = (t.aim_target_pos - tp).normalized() if t.aim_target_pos.distance_squared_to(tp) > 4.0 else Vector2.RIGHT
			var b_len: float = maxf(t.get_effective_range() * (1.85 if t.uses_ray_of_doom() else 1.45), 560.0 if t.uses_ray_of_doom() else 290.0)
			var b_end: Vector2 = tp + b_dir * b_len
			if t.continuous_beam_active and t.uses_ray_of_doom():
				var pulse_w: float = 1.0 + 0.18 * sin(visual_time * 24.0)
				ov.draw_line(tp + b_dir * 16.0, b_end, Color(1.0, 0.16, 0.55, 0.30), 34.0 * pulse_w)
				ov.draw_line(tp + b_dir * 16.0, b_end, Color(1.0, 0.32, 0.72, 0.72), 16.0 * pulse_w)
				ov.draw_line(tp + b_dir * 16.0, b_end, Color(1.0, 0.94, 0.98, 0.96), 6.5 * pulse_w)
				ov.draw_circle(tp + b_dir * 18.0, 12.0 * pulse_w, Color(1.0, 0.68, 0.92, 0.90))
			elif t.is_selected or aim_picking_tower == t:
				ov.draw_line(tp + b_dir * 16.0, b_end, Color(0.95, 0.38, 1.0, 0.45), 3.0)
				ov.draw_arc(t.aim_target_pos, 11.0, 0.0, TAU, 14, Color(0.98, 0.52, 1.0, 0.85), 1.8)
		if t.is_drone_bay() and t.is_built and not t.drones.is_empty():
			var d_cfg: Dictionary = Balance.TOWERS.get(t.tower_type, {})
			var d_col: Color = d_cfg.get("drone_color", Color(1.0, 0.72, 0.24))
			var is_mob_relay: bool = bool(d_cfg.get("drone_mobile_relay", false))
			var mob_r: float = float(d_cfg.get("drone_relay_radius", 82.0))
			if t.is_selected or aim_picking_tower == t:
				var p_ctr: Vector2 = t.aim_target_pos if t.drone_path_mode == "lock_spot" else tp.lerp(get_nearest_track_point(tp), 0.50)
				var p_rad: float = clampf(t.get_effective_range() * 0.46, 44.0, 96.0)
				if t.drone_path_mode == "lock_spot":
					ov.draw_arc(p_ctr, p_rad, 0.0, TAU, 24, Color(d_col.r, d_col.g, d_col.b, 0.38), 1.5)
					ov.draw_arc(p_ctr, 11.0, 0.0, TAU, 14, Color(d_col.r, d_col.g, d_col.b, 0.88), 2.0)
					ov.draw_line(p_ctr + Vector2(-15.0, 0.0), p_ctr + Vector2(15.0, 0.0), d_col, 1.6)
					ov.draw_line(p_ctr + Vector2(0.0, -15.0), p_ctr + Vector2(0.0, 15.0), d_col, 1.6)
				elif t.drone_path_mode == "circle":
					ov.draw_arc(p_ctr, p_rad, 0.0, TAU, 24, Color(d_col.r, d_col.g, d_col.b, 0.32), 1.4)
			var drone_tex: Texture2D = SpriteLibrary.get_drone_sprite(t.tower_type)
			for d in t.drones:
				var dp: Vector2 = d["pos"]
				var da: float = float(d["angle"])
				var fwd := Vector2(cos(da), sin(da))
				var side := Vector2(-fwd.y, fwd.x)
				if is_mob_relay:
					ov.draw_arc(dp, mob_r * 0.45, visual_time * 2.2, visual_time * 2.2 + PI * 1.3, 12, Color(0.32, 1.0, 0.78, 0.30), 1.4)
				# Drop shadow beneath airborne drone
				ov.draw_circle(dp + Vector2(3.5, 6.0), 7.5, Color(0.0, 0.0, 0.0, 0.28))
				if drone_tex != null:
					ov.draw_set_transform(dp, da + PI * 0.5, Vector2.ONE)
					ov.draw_texture_rect(drone_tex, Rect2(-13.0, -13.0, 26.0, 26.0), false)
					ov.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					# Gritty industrial quad-rotor mining drone silhouette
					ov.draw_line(dp - fwd * 9.0, dp - fwd * 14.0, Color(d_col.r, d_col.g, d_col.b, 0.75), 2.4)
					var hull := PackedVector2Array([
						dp + fwd * 9.5,
						dp + side * 6.5 - fwd * 2.0,
						dp - fwd * 7.5 + side * 3.5,
						dp - fwd * 7.5 - side * 3.5,
						dp - side * 6.5 - fwd * 2.0,
					])
					ov.draw_colored_polygon(hull, Color(0.18, 0.23, 0.30, 0.96))
					ov.draw_polyline(hull, d_col, 1.5, true)
					ov.draw_circle(dp + fwd * 2.5, 2.6, d_col)
					for rx in [-1.0, 1.0]:
						for ry in [-1.0, 1.0]:
							var rp: Vector2 = dp + fwd * (ry * 5.2) + side * (rx * 6.8)
							ov.draw_arc(rp, 3.2, visual_time * 16.0, visual_time * 16.0 + PI * 1.4, 6, Color(0.84, 0.94, 1.0, 0.65), 1.2)
				if float(d.get("flash", 0.0)) > 0.0:
					ov.draw_circle(dp + fwd * 10.5, 4.2, Color(1.0, 0.95, 0.72, 0.92))
		if t.mobile_aura_timer > 0.0:
			ov.draw_arc(tp, 19.2, -visual_time * 2.4, -visual_time * 2.4 + PI * 0.85, 10, Color(0.32, 1.0, 0.78, 0.88), 1.8)
		if t.current_job != null:
			var prog: float = t.current_job.get_progress()
			var ring_col := Color(0.35, 1.0, 0.92) if haste_now else Color(0.38, 0.96, 0.65)
			ov.draw_rect(Rect2(tp - Vector2(16.0, 16.0), Vector2(32.0, 32.0)), Color(0.95, 0.82, 0.32, 0.85), false, 2.0)
			ov.draw_arc(tp, 21.0, 0.0, TAU, 18, Color(0.12, 0.18, 0.24, 0.85), 3.6)
			ov.draw_arc(tp, 21.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 20, ring_col, 3.0)
			continue
		if haste_now:
			ov.draw_arc(tp, 20.5, 0.0, TAU, 16, Color(0.35, 1.0, 0.82, 0.72), 2.0)
		if t.is_combine_highlighted:
			var ch_p: float = 0.55 + 0.35 * sin(visual_time * 9.0)
			var hl_col := Color(0.32, 1.0, 0.64, ch_p) if (t.combine_badge_meets_ranks and t.combine_badge_affordable) else (
				Color(1.0, 0.44, 0.38, ch_p) if t.combine_badge_meets_ranks else Color(1.0, 0.78, 0.32, ch_p * 0.85)
			)
			ov.draw_arc(tp, 23.5, 0.0, TAU, 18, hl_col, 2.8)
		if t.apex_tier >= 2:
			ov.draw_arc(tp, 21.5, visual_time * 2.2, visual_time * 2.2 + PI * 1.4, 16, Color(0.45, 0.98, 1.0, 0.92), 2.2)
			ov.draw_arc(tp, 19.0, -visual_time * 2.8, -visual_time * 2.8 + PI * 1.4, 16, Color(1.0, 0.88, 0.32, 0.92), 2.0)
		elif t.apex_tier == 1:
			ov.draw_arc(tp, 19.6, visual_time * 1.6, visual_time * 1.6 + TAU, 14, Color(1.0, 0.86, 0.32, 0.86), 1.8)
		if t.aura_source_count > 0:
			var b_col := Color(1.0, 0.88, 0.38, 0.82) if (t.aura_adaptive_mib or t.aura_discount_pct > 0.0) else Color(0.35, 1.0, 0.90, 0.82)
			ov.draw_arc(tp, 18.4, visual_time * 1.4, visual_time * 1.4 + PI * 0.65, 10, b_col, 1.6)
		if t.muzzle_flash_timer > 0.0 and not t.has_animated_sprite_sheet():
			var mf_a: float = clampf(t.muzzle_flash_timer / 0.14, 0.0, 1.0)
			var fwd := Vector2(cos(t.aim_angle), sin(t.aim_angle))
			var tip_pos: Vector2 = tp + fwd * 18.0
			var acc: Color = TowerVisuals.get_accent_color(t.tower_type)
			if t._turret_is_radial or t.tower_type == "slow" or t.tower_type == "slow+slow":
				ov.draw_arc(tp, 16.0 + (1.0 - mf_a) * 14.0, 0.0, TAU, 16, Color(acc.r, acc.g, acc.b, mf_a * 0.92), 2.6)
			else:
				ov.draw_circle(tip_pos, 6.4 * mf_a + 1.8, Color(acc.r, acc.g, acc.b, mf_a * 0.88))
				ov.draw_circle(tip_pos, 3.0 * mf_a + 0.8, Color(1.0, 0.98, 0.86, mf_a))
		if not ultra_swarm:
			for c in t._shell_casings:
				var ca: float = clampf(float(c["t"]) / maxf(0.01, float(c["max_t"])), 0.0, 1.0)
				var cp: Vector2 = tp + (c["pos"] as Vector2)
				if bool(c["smoke"]):
					ov.draw_circle(cp, 3.0 + (1.0 - ca) * 4.5, Color(0.82, 0.86, 0.88, ca * 0.45))
				else:
					var cr: float = float(c["rot"])
					var dv := Vector2(cos(cr), sin(cr)) * 2.5
					ov.draw_line(cp - dv, cp + dv, Color(1.0, 0.86, 0.36, ca), 1.8)

	# =========================================================================
	# PASS 3: DYNAMIC CONSTRUCTION TIMERS ONLY (0 draw_string calls during combat!)
	# =========================================================================
	if has_active_jobs:
		var font: Font = ThemeDB.fallback_font
		for t in towers:
			if is_instance_valid(t) and t.current_job != null:
				ov.draw_string(font, t.position + Vector2(-13.0, 27.0), "%.1fs" % t.current_job.remaining_time, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.92, 0.45))


func _draw() -> void:
	if _shake_timer > 0.0 and _shake_intensity > 0.0 and not GameState.reduce_screen_shake:
		var trauma: float = clampf(_shake_timer / 0.34, 0.0, 1.0)
		var sq: float = trauma * trauma * _shake_intensity
		var ox: float = (sin(visual_time * 37.0) * 0.72 + sin(visual_time * 61.0) * 0.28) * sq
		var oy: float = (cos(visual_time * 43.0) * 0.72 + sin(visual_time * 73.0) * 0.28) * sq
		_draw_shake_offset = Vector2(ox, oy)
		draw_set_transform(_draw_shake_offset)
	else:
		_draw_shake_offset = Vector2.ZERO
		draw_set_transform(Vector2.ZERO)
	if _static_layer != null and is_instance_valid(_static_layer):
		_static_layer.position = _draw_shake_offset
	if _battlefield_fx_overlay != null and is_instance_valid(_battlefield_fx_overlay):
		_battlefield_fx_overlay.position = _draw_shake_offset
	if _tower_badges_layer != null and is_instance_valid(_tower_badges_layer):
		_tower_badges_layer.position = _draw_shake_offset
	var font: Font = ThemeDB.fallback_font
	var full_w: float = MAP_WIDTH + extra_left_margin + extra_right_margin
	var left_x: float = -extra_left_margin
	var right_x: float = MAP_WIDTH + extra_right_margin
	var arena_rect := Rect2(Vector2(left_x, 0.0), Vector2(full_w, MAP_HEIGHT))
	var lvl_cfg: Dictionary = get_level_config(current_level_id)
	var lvl_accent: Color = lvl_cfg["accent"]

	# 1) Dynamic ambient planetary motes (skipped during hectic 30+ alien swarms to keep FPS locked!)
	if not GameState.reduce_flashes and not _ambient_particles.is_empty() and _active_enemies_cache.size() <= 30:
		var amb_col: Color = lvl_cfg.get("ambient_color", Color(0.72, 0.88, 1.0))
		var amb_mode: String = str(lvl_cfg.get("ambient_fx", "lunar_dust"))
		for ap in _ambient_particles:
			var ph: float = float(ap["phase"])
			var spd: float = float(ap["speed"])
			var px: float = 0.0
			var py: float = 0.0
			if amb_mode == "volcanic_embers" or amb_mode == "jungle_spores":
				px = fposmod(float(ap["x"]) + sin(visual_time * 0.7 + ph) * 18.0, MAP_WIDTH)
				py = fposmod(float(ap["y"]) - visual_time * spd, MAP_HEIGHT)
			elif amb_mode == "ice_snow":
				px = fposmod(float(ap["x"]) + visual_time * (spd * 0.65) + sin(visual_time * 0.9 + ph) * 10.0, MAP_WIDTH)
				py = fposmod(float(ap["y"]) + visual_time * (spd * 0.85), MAP_HEIGHT)
			else:
				px = fposmod(float(ap["x"]) + visual_time * (spd * 0.55), MAP_WIDTH)
				py = fposmod(float(ap["y"]) + sin(visual_time * 0.5 + ph) * 12.0, MAP_HEIGHT)
			var alpha_p: float = 0.14 + 0.16 * (0.5 + 0.5 * sin(visual_time * 1.9 + ph))
			draw_circle(Vector2(px, py), float(ap["size"]), Color(amb_col.r, amb_col.g, amb_col.b, alpha_p))

	var annex_hub := Vector2(REFINERY_ANNEX_RECT.end.x, REFINERY_ANNEX_RECT.get_center().y)
	var c_pulse: float = fmod(visual_time * 0.35, 1.0)
	var sig_x: float = lerpf(annex_hub.x + 28.0, active_player_base_pos.x, c_pulse)
	draw_circle(Vector2(sig_x, annex_hub.y), 2.6, Color(0.45, 0.96, 1.0, 0.55))
	for corner_p in [Vector2(left_x + 24.0, 24.0), Vector2(right_x - 24.0, 24.0), Vector2(right_x - 24.0, MAP_HEIGHT - 24.0)]:
		draw_circle(corner_p, 2.2, Color(lvl_accent.r, lvl_accent.g, lvl_accent.b, 0.45 + 0.30 * sin(visual_time * 3.0)))

	# 2) Refinery Annex industrial zone (bottom-left) + Refinery Tech Tier indicator
	var r_tier: int = GameState.get_refinery_tier()
	var r_tier_col := Color(0.32, 0.62, 0.54) if r_tier == 1 else (Color(0.35, 0.88, 0.72) if r_tier == 2 else (Color(1.0, 0.82, 0.32) if r_tier == 3 else Color(0.55, 0.96, 1.0)))
	draw_rect(Rect2(REFINERY_ANNEX_RECT.position + Vector2(2, 3), REFINERY_ANNEX_RECT.size), Color(0.0, 0.0, 0.0, 0.35))
	draw_rect(REFINERY_ANNEX_RECT, Color(0.09, 0.13, 0.17))
	draw_rect(Rect2(REFINERY_ANNEX_RECT.position, Vector2(REFINERY_ANNEX_RECT.size.x, 24.0)), Color(0.13, 0.22, 0.22))
	draw_rect(REFINERY_ANNEX_RECT, r_tier_col, false, 2.0 if r_tier >= 3 else 1.8)
	draw_string(font, REFINERY_ANNEX_RECT.position + Vector2(6, 16), "REFINERY T%d" % r_tier, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, r_tier_col.lightened(0.35))
	var r_rate_str: String = "$%.2f/s" % GameState.get_refinery_rate_per_sec()
	draw_string(font, REFINERY_ANNEX_RECT.position + Vector2(84, 16), r_rate_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.92, 0.55))

	var ref_count: int = GameState.mission.economy.get("refineries_owned", 0)
	var ref_tex: Texture2D = SpriteLibrary.get_structure_texture("refinery")
	if ref_tex != null:
		# Batch all Refinery backdrops first, then all ref_tex sprites consecutively (1 texture bind instead of 8!)
		var ref_centers: Array[Vector2] = []
		var rw: float = float(ref_tex.get_width())
		var rh: float = float(ref_tex.get_height())
		var rsc: float = minf(42.0 / maxf(1.0, rw), 34.0 / maxf(1.0, rh))
		var rsize := Vector2(rw * rsc, rh * rsc)
		for i in range(ref_count):
			var col: int = i % 2
			var row: int = i / 2
			var rx: float = REFINERY_ANNEX_RECT.position.x + 16.0 + float(col) * 56.0
			var ry: float = REFINERY_ANNEX_RECT.position.y + 32.0 + float(row) * 44.0
			if ry + 32.0 <= REFINERY_ANNEX_RECT.end.y:
				var r_rect := Rect2(Vector2(rx, ry), Vector2(44, 32))
				draw_rect(Rect2(r_rect.position + Vector2(1.5, 2.0), r_rect.size), Color(0.0, 0.0, 0.0, 0.4))
				draw_rect(r_rect, Color(0.07, 0.12, 0.15, 0.85))
				draw_rect(r_rect, r_tier_col, false, 1.4)
				var r_pulse_s: float = 0.72 + 0.28 * sin(visual_time * 3.5 + float(i))
				var rcenter := Vector2(rx + 22.0, ry + 16.0)
				draw_circle(rcenter, 13.0, Color(r_tier_col.r, r_tier_col.g, r_tier_col.b, 0.14 * r_pulse_s))
				ref_centers.append(rcenter)
		for rc in ref_centers:
			SpriteLibrary.draw_sprite_oriented(self, ref_tex, rc, 0.0, rsize, Vector2(0.5, 0.5), Color.WHITE, _draw_shake_offset)
	else:
		for i in range(ref_count):
			var col: int = i % 2
			var row: int = i / 2
			var rx: float = REFINERY_ANNEX_RECT.position.x + 16.0 + float(col) * 56.0
			var ry: float = REFINERY_ANNEX_RECT.position.y + 32.0 + float(row) * 44.0
			if ry + 32.0 <= REFINERY_ANNEX_RECT.end.y:
				var r_rect := Rect2(Vector2(rx, ry), Vector2(44, 32))
				draw_rect(Rect2(r_rect.position + Vector2(1.5, 2.0), r_rect.size), Color(0.0, 0.0, 0.0, 0.4))
				draw_rect(r_rect, Color(0.14, 0.30, 0.26))
				draw_rect(r_rect, Color(0.45, 0.88, 0.72), false, 1.5)
				draw_circle(Vector2(rx + 12.0, ry + 16.0), 7.5, Color(0.20, 0.46, 0.38))
				draw_arc(Vector2(rx + 12.0, ry + 16.0), 7.5, 0.0, TAU, 16, Color(0.58, 0.96, 0.82), 1.2)
				var r_pulse: float = 0.6 + 0.4 * sin(visual_time * 3.5 + float(i))
				draw_circle(Vector2(rx + 12.0, ry + 16.0), 3.5, Color(0.48, 1.0, 0.78, r_pulse))
				draw_string(font, Vector2(rx + 21, ry + 20), "REF", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.92, 1.0, 0.96))

	if economy_ref != null and economy_ref.refinery_job != null:
		var i: int = ref_count
		var col: int = i % 2
		var row: int = i / 2
		var rx: float = REFINERY_ANNEX_RECT.position.x + 16.0 + float(col) * 56.0
		var ry: float = REFINERY_ANNEX_RECT.position.y + 32.0 + float(row) * 44.0
		if ry + 32.0 <= REFINERY_ANNEX_RECT.end.y:
			var center := Vector2(rx + 22.0, ry + 16.0)
			draw_rect(Rect2(Vector2(rx, ry), Vector2(44, 32)), Color(0.22, 0.25, 0.16))
			draw_rect(Rect2(Vector2(rx, ry), Vector2(44, 32)), Color(0.95, 0.82, 0.32), false, 1.5)
			var prog: float = economy_ref.refinery_job.get_progress()
			draw_arc(center, 14.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 24, Color(0.45, 0.95, 0.65), 2.5)
			draw_string(font, Vector2(rx + 6, ry + 21), "%.1fs" % economy_ref.refinery_job.remaining_time, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.92, 0.45))

	# 3) Dynamic Path Center Rail + Precomputed Directional Flow Chevrons (zero sample_baked per frame!)
	if _cached_path_pts.size() >= 2:
		var rail_col := Color(0.45, 0.88, 1.0, 0.55) if GameState.is_enemies_frozen else Color(0.36, 0.48, 0.66, 0.50)
		draw_polyline(_cached_path_pts, rail_col, 2.0)
		var pulse_idx: int = int(floor(visual_time * 3.5)) % maxi(1, _cached_chevrons.size())
		for ci in range(_cached_chevrons.size()):
			var ch: Dictionary = _cached_chevrons[ci]
			var is_lit: bool = (not GameState.is_enemies_frozen) and ((ci % 4) == (pulse_idx % 4))
			var chev_col := Color(0.58, 0.88, 1.0, 0.52) if is_lit else Color(0.45, 0.72, 0.96, 0.26)
			draw_line(ch["w_l"], ch["tip"], chev_col, 1.5)
			draw_line(ch["w_r"], ch["tip"], chev_col, 1.5)
		# Pre-Wave-1 bright animated route preview beacons so players immediately read the sector path
		if not GameState.is_wave_active and GameState.mission.wave_number == 1 and enemy_path != null and enemy_path.curve != null:
			var plen: float = enemy_path.curve.get_baked_length()
			if plen > 40.0:
				for b_i in range(4):
					var frac: float = fmod(visual_time * 0.18 + float(b_i) * 0.25, 1.0)
					var bp: Vector2 = enemy_path.curve.sample_baked(plen * frac, false)
					draw_circle(bp, 7.0, Color(0.35, 0.92, 1.0, 0.28))
					draw_circle(bp, 3.2, Color(0.75, 0.98, 1.0, 0.85))

	# 4) Freeform Placement Guide: when dragging/staging a tower, softly highlight the no-build track lane so players see off-track freedom clearly!
	var active_preview_type: String = drag_tower_type if drag_tower_type != "" else (staged_tower_type if staged_tower_type != "" else (pending_build_type if pending_build_type != "" else preview_tower_type))
	var is_placing_any: bool = (drag_tower_type != "" or staged_tower_type != "" or pending_build_type != "")
	if is_placing_any and _cached_path_pts.size() >= 2:
		var track_pulse: float = 0.16 + 0.08 * sin(visual_time * 5.0)
		draw_polyline(_cached_path_pts, Color(1.0, 0.30, 0.26, track_pulse), MIN_PATH_CLEARANCE * 1.45)

	# 5) Range Ring & Drag-and-Drop Ghost Preview
	if active_preview_type != "":
		var show_preview: bool = false
		var center: Vector2 = Vector2.ZERO
		var valid_drop: bool = true
		var status_txt: String = ""

		if drag_tower_type != "":
			show_preview = true
			center = drag_drop_pos if drag_valid_drop else drag_local_pos
			valid_drop = drag_valid_drop
			status_txt = drag_status_reason
		elif staged_tower_type != "":
			show_preview = true
			center = staged_drop_pos
			valid_drop = staged_valid
			if not staged_valid:
				status_txt = "%s • DRAG ANYWHERE TO MOVE" % staged_status_reason
			else:
				status_txt = staged_status_reason if staged_merge_target != null else "RELEASE TO PLACE"
		elif pending_build_type != "" and hovered_pad_index >= 0 and hovered_pad_index < active_pad_positions.size() and pad_occupancy[hovered_pad_index] == null:
			show_preview = true
			center = active_pad_positions[hovered_pad_index]
			status_txt = "CLICK TO BUILD"
		elif selected_drop_pos.x >= 0.0:
			show_preview = true
			center = selected_drop_pos
		elif selected_pad_index >= 0 and selected_pad_index < active_pad_positions.size():
			show_preview = true
			center = active_pad_positions[selected_pad_index]

		if show_preview:
			var is_ghost_active: bool = (drag_tower_type != "" or staged_tower_type != "")
			var active_merge_target: TowerUnit = drag_merge_target if drag_tower_type != "" else staged_merge_target
			var active_merge_combo: String = drag_merge_combo_type if drag_tower_type != "" else staged_merge_combo_type
			var preview_key: String = active_merge_combo if (active_merge_combo != "" and Balance.TOWERS.has(active_merge_combo)) else active_preview_type
			var cfg: Dictionary = Balance.TOWERS[preview_key]
			var r: float = float(cfg["range"]) * GameState.get_tower_range_research_multiplier()
			var min_r: float = float(cfg.get("min_range", 0.0))
			var is_combine_hover: bool = (active_merge_target != null and is_ghost_active)
			var ring_fill := Color(1.0, 0.85, 0.28, 0.14) if (is_combine_hover and valid_drop) else (Color(0.35, 0.95, 0.72, 0.11) if valid_drop else Color(1.0, 0.32, 0.32, 0.11))
			var ring_stroke := Color(1.0, 0.88, 0.35, 0.95) if (is_combine_hover and valid_drop) else (Color(0.42, 1.0, 0.75, 0.88) if valid_drop else Color(1.0, 0.42, 0.38, 0.88))
			draw_circle(center, r, ring_fill)
			draw_arc(center, r, 0.0, TAU, 56, ring_stroke, 1.8)
			if min_r > 0.0:
				draw_circle(center, min_r, Color(1.0, 0.35, 0.35, 0.08))
				draw_arc(center, min_r, 0.0, TAU, 32, Color(1.0, 0.45, 0.45, 0.75), 1.5)
			if is_ghost_active:
				# Live Relay Tether Preview when dragging or staging a Command Relay or Relay combo!
				var is_prev_relay: bool = bool(cfg.get("is_relay", false))
				if is_prev_relay:
					var p_aura_r: float = float(cfg.get("aura_radius", cfg.get("range", 95.0))) * GameState.get_tower_range_research_multiplier()
					var p_r2: float = p_aura_r * p_aura_r
					var link_col := Color(1.0, 0.88, 0.36, 0.85) if preview_key == "relay+relay" else Color(0.32, 0.98, 0.88, 0.85)
					for cand_t in get_all_towers():
						if cand_t == active_merge_target or cand_t.is_pure_support_tower():
							continue
						if center.distance_squared_to(cand_t.position) <= p_r2:
							draw_line(center, cand_t.position, Color(link_col.r, link_col.g, link_col.b, 0.25), 5.0)
							draw_line(center, cand_t.position, link_col, 1.8)
							draw_arc(cand_t.position, 21.0, 0.0, TAU, 20, link_col, 2.0)
				var ghost_tex: Texture2D = SpriteLibrary.get_tower_texture(preview_key)
				if ghost_tex != null:
					var g_meta: Dictionary = SpriteLibrary.get_tower_meta(preview_key)
					var g_size: Vector2 = SpriteLibrary.compute_tower_draw_size(ghost_tex, g_meta, 49.0 if Balance.is_combo_tower(preview_key) else 43.0, 82.0)
					var g_piv := Vector2(float(g_meta.get("pivot_x", 0.5)), float(g_meta.get("pivot_y", 0.5)))
					var g_tint := Color(1.0, 0.92, 0.55, 0.84) if (is_combine_hover and valid_drop) else (Color(0.62, 1.0, 0.85, 0.80) if valid_drop else Color(1.0, 0.45, 0.42, 0.68))
					SpriteLibrary.draw_sprite_oriented(self, ghost_tex, center, -PI * 0.5, g_size, g_piv, g_tint, _draw_shake_offset)
				else:
					draw_circle(center, 18.0 if is_combine_hover else 15.0, Color(1.0, 0.86, 0.28, 0.45) if (is_combine_hover and valid_drop) else (Color(0.35, 0.95, 0.82, 0.42) if valid_drop else Color(1.0, 0.38, 0.32, 0.38)))
				draw_arc(center, 19.0 if is_combine_hover else 16.0, 0.0, TAU, 24, ring_stroke, 2.4)
				# When parked/staged (finger lifted), draw pulsing 4-way move arrows so players immediately know they can drag to adjust!
				if drag_tower_type == "" and staged_tower_type != "":
					var m_off: float = 23.0 + 2.5 * sin(visual_time * 6.0)
					for dir_v in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
						var perp := Vector2(-dir_v.y, dir_v.x)
						var tip: Vector2 = center + dir_v * (m_off + 5.0)
						var base_l: Vector2 = center + dir_v * m_off + perp * 4.0
						var base_r: Vector2 = center + dir_v * m_off - perp * 4.0
						draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), ring_stroke)
				var box_w: float = maxf(130.0, float(status_txt.length()) * 6.5 + 16.0)
				draw_rect(Rect2(center + Vector2(-box_w * 0.5, -38.0), Vector2(box_w, 16.0)), Color(0.05, 0.08, 0.14, 0.94))
				draw_rect(Rect2(center + Vector2(-box_w * 0.5, -38.0), Vector2(box_w, 16.0)), ring_stroke, false, 1.2)
				draw_string(font, center + Vector2(-box_w * 0.5 + 6.0, -26.0), status_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.92, 0.48) if (is_combine_hover and valid_drop) else (Color(0.55, 1.0, 0.82) if valid_drop else Color(1.0, 0.65, 0.55)))

	# 5b) Command Relay Support Network Tethers (ambient subtle links + bright pulsing links for selected Relay/buffed tower!)
	if not active_relay_links.is_empty():
		var pulse_t: float = fmod(visual_time * 1.15, 1.0)
		for lnk in active_relay_links:
			var src_t: TowerUnit = lnk["source"]
			var dst_t: TowerUnit = lnk["target"]
			if not is_instance_valid(src_t) or not is_instance_valid(dst_t):
				continue
			var is_focus: bool = (selected_tower == src_t or selected_tower == dst_t)
			var base_col := Color(1.0, 0.86, 0.34) if bool(lnk["is_nexus"]) else Color(0.30, 0.96, 0.88)
			if is_focus:
				draw_line(src_t.position, dst_t.position, Color(base_col.r, base_col.g, base_col.b, 0.22), 6.0)
				draw_line(src_t.position, dst_t.position, Color(base_col.r, base_col.g, base_col.b, 0.88), 2.0)
				var orb_p: Vector2 = src_t.position.lerp(dst_t.position, pulse_t)
				draw_circle(orb_p, 3.6, Color(base_col.r, base_col.g, base_col.b, 0.95))
				draw_circle(orb_p, 1.8, Color.WHITE)
				draw_arc(dst_t.position, 20.5, 0.0, TAU, 22, Color(base_col.r, base_col.g, base_col.b, 0.65), 1.6)
			else:
				draw_line(src_t.position, dst_t.position, Color(base_col.r, base_col.g, base_col.b, 0.16), 1.3)

	# 6) Alien Base (Enemy Hive Bio-Spire) with Animated Tendrils, Progressive Damage States, Spawn Vortex & Target Lock
	_draw_enemy_base(font)

	# 7) Hive Destroyer Orbital Beam Effect
	if hive_beam_timer > 0.0:
		var b_alpha: float = clampf(hive_beam_timer / 0.85, 0.0, 1.0)
		draw_line(active_player_base_pos, active_enemy_base_pos, Color(0.25, 0.78, 1.0, b_alpha * 0.35), 24.0)
		draw_line(active_player_base_pos, active_enemy_base_pos, Color(0.38, 0.92, 1.0, b_alpha * 0.85), 11.0)
		draw_line(active_player_base_pos, active_enemy_base_pos, Color(1.0, 0.98, 0.82, b_alpha), 4.2)
		draw_circle(active_enemy_base_pos, 42.0 * (1.25 - b_alpha * 0.4), Color(1.0, 0.75, 0.25, b_alpha * 0.45))
		draw_arc(active_enemy_base_pos, 48.0 * (1.0 - b_alpha * 0.5), 0.0, TAU, 36, Color(0.55, 0.96, 1.0, b_alpha * 0.9), 3.0)

	# 8) Player Base Citadel with Distinct Animations for "Almost Dead" (Critical Hull) and "About to Have a Surge" (Temporal Overload)
	_draw_player_base(font)

	# 8b) Time Ability Explosion / Detonation Animations (Pause Stasis Blast, Haste Overdrive Surge, Rewind Vortex)
	if ability_fx_timer > 0.0:
		_draw_ability_fx()

	# 8b.5) Phase 5B: Rust-Belcher lingering oxide clouds (+30% DR to enemies inside) — billowing dust plumes + oxide flakes!
	for rc in rust_clouds:
		var rc_a: float = clampf(float(rc["timer"]) / maxf(0.1, float(rc["max_timer"])), 0.0, 1.0)
		var rc_r: float = float(rc["radius"])
		var rc_p: Vector2 = rc["pos"]
		for lobe_i in range(6):
			var la: float = float(lobe_i) * (TAU / 6.0) + visual_time * 0.42
			var ld: float = rc_r * (0.34 + 0.14 * sin(visual_time * 1.9 + float(lobe_i) * 1.7))
			var lp: Vector2 = rc_p + Vector2(cos(la), sin(la)) * ld
			var lr: float = rc_r * (0.44 + 0.08 * cos(visual_time * 2.3 + float(lobe_i)))
			draw_circle(lp, lr, Color(0.74, 0.30, 0.10, 0.13 * rc_a))
			draw_circle(lp + Vector2(-4.0, -3.0), lr * 0.52, Color(0.94, 0.48, 0.18, 0.10 * rc_a))
		for s_arc in range(3):
			var a0: float = visual_time * 0.75 + float(s_arc) * (TAU / 3.0)
			draw_arc(rc_p, rc_r * 0.96, a0, a0 + TAU * 0.21, 14, Color(0.96, 0.54, 0.22, 0.56 * rc_a), 2.0)
		for fl_i in range(6):
			var fa: float = float(fl_i) * 1.08 - visual_time * 0.85
			var fr: float = rc_r * (0.25 + 0.55 * fmod(float(fl_i) * 0.37 + visual_time * 0.18, 1.0))
			var fp: Vector2 = rc_p + Vector2(cos(fa), sin(fa)) * fr
			var fd := Vector2(cos(fa + 0.8), sin(fa + 0.8)) * 3.8
			var fperp := Vector2(-fd.y, fd.x) * 0.65
			draw_colored_polygon(PackedVector2Array([fp + fd, fp + fperp, fp - fd * 0.7, fp - fperp]), Color(1.0, 0.62, 0.24, 0.78 * rc_a))

	# 8b.6) Part 2: Solar Plasma Artillery (mortar+laser) lingering molten slag pools
	for sp in slag_pools:
		var sp_a: float = clampf(float(sp["timer"]) / maxf(0.1, float(sp["max_timer"])), 0.0, 1.0)
		var sp_r: float = float(sp["radius"])
		var sp_p: Vector2 = sp["pos"]
		draw_circle(sp_p, sp_r, Color(0.96, 0.28, 0.08, 0.24 * sp_a))
		draw_circle(sp_p, sp_r * 0.68, Color(1.0, 0.52, 0.14, 0.32 * sp_a))
		draw_circle(sp_p, sp_r * (0.34 + 0.06 * sin(visual_time * 7.0)), Color(1.0, 0.86, 0.32, 0.42 * sp_a))
		draw_arc(sp_p, sp_r, 0.0, TAU, 22, Color(1.0, 0.46, 0.16, 0.78 * sp_a), 2.2)

	# 8c) Combine / Tier-4 / Tier-5 Apex Overdrive, Death Bursts, Citadel Beams & Rewind Trails
	for sw in apex_shockwaves:
		var prog: float = clampf(1.0 - (float(sw["timer"]) / maxf(0.01, float(sw["max_timer"]))), 0.0, 1.0)
		var alpha: float = clampf(1.0 - prog, 0.0, 1.0)
		var rad: float = lerpf(14.0, float(sw["max_rad"]), prog)
		var col: Color = sw["color"]
		var oct_poly := _make_regular_poly(sw["pos"], rad * 0.84, 8, prog * 0.9)
		for oi in range(8):
			draw_line(oct_poly[oi], oct_poly[(oi + 1) % 8], Color(1.0, 0.96, 0.78, alpha * 0.78), 2.0)
		for si in range(4):
			var sa0: float = prog * 1.4 + float(si) * (TAU * 0.25)
			draw_arc(sw["pos"], rad, sa0, sa0 + TAU * 0.17, 12, Color(col.r, col.g, col.b, alpha * 0.90), 3.0 * alpha + 1.0)

	for db in death_bursts:
		var d_prog: float = clampf(1.0 - (float(db["timer"]) / maxf(0.01, float(db["max_timer"]))), 0.0, 1.0)
		var d_a: float = clampf(1.0 - d_prog, 0.0, 1.0)
		var d_col: Color = db["color"]
		var br_r: float = lerpf(5.0, float(db["max_rad"]), d_prog)
		for bi in range(3):
			var ba: float = float(bi) * (TAU / 3.0) + d_prog * 1.1
			draw_arc(db["pos"], br_r, ba, ba + TAU * 0.18, 8, Color(d_col.r, d_col.g, d_col.b, d_a * 0.72), 1.8 * d_a + 0.6)
		for sh in db["shards"]:
			var sp: Vector2 = sh["pos"]
			var sv: Vector2 = sh.get("vel", Vector2.RIGHT)
			var sdir: Vector2 = sv.normalized() if sv.length_squared() > 0.01 else Vector2.RIGHT
			var sperp := Vector2(-sdir.y, sdir.x)
			var s_len: float = (float(sh["size"]) * 2.4 + 2.5) * d_a
			var s_w: float = (float(sh["size"]) * 0.85 + 0.8) * d_a
			draw_colored_polygon(PackedVector2Array([
				sp + sdir * s_len, sp - sdir * (s_len * 0.5) + sperp * s_w, sp - sdir * (s_len * 0.5) - sperp * s_w
			]), Color(d_col.r, d_col.g, d_col.b, d_a * 0.95))
			draw_line(sp - sdir * (s_len * 1.1), sp + sdir * (s_len * 0.7), Color(1.0, 0.96, 0.82, d_a * 0.85), maxf(1.0, s_w * 0.65))

	for rt in rewind_trails:
		var r_a: float = clampf(float(rt["timer"]) / maxf(0.01, float(rt["max_timer"])), 0.0, 1.0)
		var r_from: Vector2 = rt["from"]
		var r_to: Vector2 = rt["to"]
		draw_line(r_from, r_to, Color(0.84, 0.46, 1.0, r_a * 0.72), 2.6 * r_a + 0.8)
		var r_dir: Vector2 = (r_to - r_from)
		if r_dir.length_squared() > 4.0:
			var rf: Vector2 = r_dir.normalized()
			var rp := Vector2(-rf.y, rf.x)
			for ci in [0.45, 0.85]:
				var cp: Vector2 = r_from.lerp(r_to, ci)
				draw_line(cp - rf * 6.0 + rp * 5.0, cp, Color(0.56, 0.96, 1.0, r_a * 0.92), 1.8)
				draw_line(cp - rf * 6.0 - rp * 5.0, cp, Color(0.56, 0.96, 1.0, r_a * 0.92), 1.8)

	for cb in citadel_beams:
		var c_a: float = clampf(float(cb["timer"]) / maxf(0.01, float(cb["max_timer"])), 0.0, 1.0)
		var c_col: Color = cb["color"]
		var cw: float = float(cb["width"])
		draw_line(cb["from"], cb["to"], Color(c_col.r, c_col.g, c_col.b, c_a * 0.35), cw * 2.4)
		draw_line(cb["from"], cb["to"], Color(c_col.r, c_col.g, c_col.b, c_a * 0.92), cw)
		draw_line(cb["from"], cb["to"], Color(1.0, 0.98, 0.88, c_a), maxf(1.2, cw * 0.42))
		draw_circle(cb["to"], 8.0 * c_a + 2.0, Color(c_col.r, c_col.g, c_col.b, c_a * 0.85))

	# 9) Global Time Power Battlefield Border FX (Pause Stasis Frost / Haste Overclock)
	var fx_alpha_scale: float = 0.45 if GameState.reduce_flashes else 1.0
	if GameState.is_enemies_frozen:
		draw_rect(arena_rect.grow(-2.0), Color(0.42, 0.88, 1.0, 0.45 * fx_alpha_scale), false, 3.5)
	elif GameState.is_haste_active:
		draw_rect(arena_rect.grow(-2.0), Color(0.35, 1.0, 0.78, 0.40 * fx_alpha_scale), false, 3.0)
	if leak_flash_timer > 0.0:
		var lf_a: float = clampf(leak_flash_timer / 0.35, 0.0, 1.0) * (0.10 if GameState.reduce_flashes else 0.22)
		draw_rect(arena_rect.grow(-3.0), Color(1.0, 0.22, 0.24, lf_a), false, 6.0)
	draw_rect(arena_rect, Color(0.24, 0.34, 0.48), false, 2.0)

	# 10) Floating earnings texts
	for ft in floating_texts:
		var alpha: float = clampf(float(ft["timer"]) / float(ft["max_timer"]), 0.0, 1.0)
		var pos: Vector2 = ft["pos"]
		if ft.has("custom_text"):
			var c: Color = ft["custom_color"]
			c.a = alpha
			draw_string(font, pos + Vector2(1, 1), ft["custom_text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0, 0, 0, alpha * 0.75))
			draw_string(font, pos, ft["custom_text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, c)
		else:
			draw_string(font, pos + Vector2(1, 1), ft["money_text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0, 0, 0, alpha * 0.75))
			draw_string(font, pos, ft["money_text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.86, 0.28, alpha))
			draw_string(font, pos + Vector2(29, 1), ft["research_text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0, 0, 0, alpha * 0.75))
			draw_string(font, pos + Vector2(28, 0), ft["research_text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.48, 0.92, 1.0, alpha))


func _draw_lightning_bolt(p_start: Vector2, p_end: Vector2, col: Color, width: float, seed_offset: float, branched: bool = false) -> void:
	var dir: Vector2 = p_end - p_start
	var len: float = dir.length()
	if len < 2.0:
		return
	var jitter: float = clampf(len * 0.16, 3.0, 14.0)
	var perp := Vector2(-dir.y, dir.x).normalized()
	var p1: Vector2 = p_start + dir * 0.28 + perp * (sin(visual_time * 26.0 + seed_offset) * jitter)
	var p2: Vector2 = p_start + dir * 0.56 - perp * (cos(visual_time * 31.0 + seed_offset * 1.7) * jitter)
	var p3: Vector2 = p_start + dir * 0.82 + perp * (sin(visual_time * 35.0 + seed_offset * 2.3) * jitter * 0.75)
	draw_line(p_start, p1, col, width)
	draw_line(p1, p2, col, width)
	draw_line(p2, p3, col, width * 0.9)
	draw_line(p3, p_end, col, width * 0.8)
	if branched:
		var fork_dir: Vector2 = (dir.normalized() + perp * (0.55 if int(seed_offset * 10.0) % 2 == 0 else -0.55)).normalized()
		var fork_end: Vector2 = p2 + fork_dir * (len * 0.36)
		var fork_mid: Vector2 = p2 + fork_dir * (len * 0.18) + perp * (cos(visual_time * 28.0 + seed_offset) * jitter * 0.45)
		var f_col := Color(col.r, col.g, col.b, col.a * 0.78)
		draw_line(p2, fork_mid, f_col, width * 0.7)
		draw_line(fork_mid, fork_end, f_col, width * 0.55)


func _draw_enemy_base(font: Font) -> void:
	var eb_pos: Vector2 = active_enemy_base_pos
	var eb_state: Dictionary = get_enemy_base_visual_state()
	var hp_ratio: float = float(eb_state["hp_ratio"])
	var stage: String = str(eb_state["damage_stage"])
	var is_crit: bool = (stage == "critical")
	var is_dmg: bool = (stage == "damaged" or is_crit)

	var pulse_spd: float = 10.5 if is_crit else (6.5 if is_dmg else 3.8)
	var hive_pulse: float = 0.65 + 0.35 * sin(visual_time * pulse_spd)

	# Active wave-spawning bio-portal vortex projecting toward the first waypoint
	if bool(eb_state["spawning_active"]) and not active_path_waypoints.is_empty():
		var spawn_dir: Vector2 = (active_path_waypoints[0] - eb_pos).normalized()
		var portal_pos: Vector2 = eb_pos + spawn_dir * 26.0
		var p_r1: float = 6.0 + fmod(visual_time * 18.0, 14.0)
		var p_r2: float = 6.0 + fmod(visual_time * 18.0 + 7.0, 14.0)
		draw_arc(portal_pos, p_r1, 0.0, TAU, 20, Color(1.0, 0.25, 0.45, 1.0 - (p_r1 / 20.0)), 2.0)
		draw_arc(portal_pos, p_r2, 0.0, TAU, 20, Color(0.85, 0.35, 1.0, 1.0 - (p_r2 / 20.0)), 1.6)

	# Base ground shadow & bio-creep aura
	draw_circle(eb_pos + Vector2(2, 3), 36.0, Color(0.0, 0.0, 0.0, 0.48))
	draw_arc(eb_pos, 38.0 + 2.5 * sin(visual_time * 2.5), 0.0, TAU, 32, Color(0.62, 0.12, 0.28, 0.38), 2.0)

	# 8 animated writhing organic bio-tendrils radiating from the Alien Hive
	for t_i in range(8):
		var base_ang: float = float(t_i) * TAU / 8.0 + visual_time * 0.22
		var wave_a: float = sin(visual_time * 4.2 + float(t_i) * 0.9) * 0.24
		var mid_pt: Vector2 = eb_pos + Vector2(cos(base_ang + wave_a), sin(base_ang + wave_a)) * 27.0
		var tip_len: float = 36.0 if (not is_crit or t_i % 2 == 0) else 29.0 # Severed tendrils when critical!
		var tip_pt: Vector2 = eb_pos + Vector2(cos(base_ang - wave_a * 1.2), sin(base_ang - wave_a * 1.2)) * tip_len
		var tendril_col := Color(0.78, 0.16, 0.30) if not is_crit else Color(0.96, 0.35, 0.22)
		draw_line(eb_pos, mid_pt, Color(0.45, 0.08, 0.18), 4.2)
		draw_line(mid_pt, tip_pt, tendril_col, 2.6)
		draw_circle(tip_pt, 2.8, Color(1.0, 0.48, 0.32, hive_pulse))

	# Alien Hive custom sprite (or procedural chitin carapace fallback)
	var ab_tex: Texture2D = SpriteLibrary.get_structure_texture("alien_base")
	if ab_tex != null:
		var ab_w: float = maxf(1.0, float(ab_tex.get_width()))
		var ab_h: float = maxf(1.0, float(ab_tex.get_height()))
		var breath_s: float = 1.0 + 0.03 * sin(visual_time * pulse_spd)
		var ab_sc: float = (90.0 / maxf(ab_w, ab_h)) * breath_s
		var ab_mod := Color.WHITE
		if hive_beam_timer > 0.0:
			ab_mod = Color(1.55, 1.28, 0.72, 1.0)
		elif is_crit:
			ab_mod = Color(1.18, 0.78, 0.75, 1.0)
		SpriteLibrary.draw_sprite_oriented(self, ab_tex, eb_pos, 0.0, Vector2(ab_w * ab_sc, ab_h * ab_sc), Vector2(0.5, 0.5), ab_mod, _draw_shake_offset)
	else:
		# Outer & inner rotating organic chitin carapace
		var hive_outer := _make_regular_poly(eb_pos, 30.0, 8, visual_time * 0.25)
		var hive_inner := _make_regular_poly(eb_pos, 21.0, 8, -visual_time * 0.38)
		var eb_fill := Color(1.0, 0.82, 0.28) if hive_beam_timer > 0.0 else (Color(0.42, 0.08, 0.12) if is_crit else Color(0.32, 0.09, 0.14))
		draw_colored_polygon(hive_outer, eb_fill)
		for s_i in range(8):
			if is_crit and s_i % 3 == 0:
				continue # Shattered outer carapace gaps when critical
			draw_line(hive_outer[s_i], hive_outer[(s_i + 1) % 8], Color(1.0, 0.32, 0.36), 2.5)
		draw_colored_polygon(hive_inner, Color(0.52, 0.12, 0.22))

	# Progressive Damage Fissures & Bio-Plasma Venting when Damaged or Critical
	if is_dmg:
		var crack_count: int = 6 if is_crit else 3
		for c_i in range(crack_count):
			var c_ang: float = float(c_i) * TAU / float(crack_count) + 0.4
			var c_end: Vector2 = eb_pos + Vector2(cos(c_ang), sin(c_ang)) * 25.0
			_draw_lightning_bolt(eb_pos, c_end, Color(1.0, 0.62, 0.18, 0.92), 2.0, float(c_i) * 2.1)
	if is_crit:
		# Rising bio-smoke & unstable plasma spores on critical Alien Hive
		for sp_i in range(5):
			var phase: float = fmod(visual_time * 0.85 + float(sp_i) * 0.2, 1.0)
			var sx: float = eb_pos.x + sin(visual_time * 3.0 + float(sp_i) * 1.4) * 16.0
			var sy: float = eb_pos.y - 6.0 - phase * 28.0
			draw_circle(Vector2(sx, sy), 3.5 + phase * 4.0, Color(0.25, 0.08, 0.14, (1.0 - phase) * 0.65))
			draw_circle(Vector2(sx + 3.0, sy + 2.0), 2.2, Color(1.0, 0.45, 0.20, (1.0 - phase) * 0.9))

	if ab_tex == null:
		# Throbbing Alien Hive Core + 4 Bio-Eye Nodes
		var core_r: float = 11.0 + 2.5 * sin(visual_time * pulse_spd)
		draw_circle(eb_pos, core_r, Color(0.95, 0.18, 0.32, hive_pulse))
		draw_circle(eb_pos, core_r * 0.52, Color(1.0, 0.72, 0.42))
		for e_i in range(4):
			var ea: float = float(e_i) * PI * 0.5 - visual_time * 0.8
			var ep: Vector2 = eb_pos + Vector2(cos(ea), sin(ea)) * 15.5
			draw_circle(ep, 2.6, Color(1.0, 0.85, 0.32, hive_pulse))

	# Swirling Rift Halo + Alien Rift Banner (v3.3.3: Mutates into Overdrive Rift Surge on Wave 41+!)
	var cur_w_eb: int = GameState.mission.wave_number if GameState.mission != null else 1
	var rift_tier: int = Balance.get_rift_surge_tier(cur_w_eb)
	if rift_tier > 0:
		var r_pulse: float = 0.65 + 0.35 * sin(visual_time * 6.5)
		draw_circle(eb_pos, 46.0 + 3.0 * r_pulse, Color(0.88, 0.16, 0.72, 0.14 * r_pulse))
		draw_arc(eb_pos, 42.0, visual_time * 2.2, visual_time * 2.2 + PI * 1.6, 28, Color(1.0, 0.30, 0.82, 0.90), 2.8)
		draw_arc(eb_pos, 35.5, -visual_time * 2.8, -visual_time * 2.8 + PI * 1.5, 24, Color(0.72, 0.34, 1.0, 0.88), 2.4)
		for arc_i in range(4):
			var aa: float = float(arc_i) * PI * 0.5 + visual_time * 1.5
			_draw_lightning_bolt(eb_pos, eb_pos + Vector2(cos(aa), sin(aa)) * 42.0, Color(1.0, 0.38, 0.86, 0.82), 1.8, float(arc_i) * 1.7)
		var rs_lbl: String = "RIFT SURGE T%d" % rift_tier
		var rs_w: float = 86.0
		draw_rect(Rect2(eb_pos + Vector2(-rs_w * 0.5, -51.0), Vector2(rs_w, 15.0)), Color(0.14, 0.03, 0.14, 0.94))
		draw_rect(Rect2(eb_pos + Vector2(-rs_w * 0.5, -51.0), Vector2(rs_w, 15.0)), Color(1.0, 0.34, 0.84), false, 1.4)
		draw_string(font, eb_pos + Vector2(-rs_w * 0.5 + 5.0, -39.5), rs_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.78, 0.96))
	else:
		draw_arc(eb_pos, 34.5, visual_time * 1.3, visual_time * 1.3 + PI * 1.5, 32, Color(0.95, 0.32, 0.56, 0.78), 2.2)


func _draw_player_base(font: Font) -> void:
	var pb_pos: Vector2 = active_player_base_pos
	var pb_state: Dictionary = get_player_base_visual_state()
	var lives_ratio: float = float(pb_state["lives_ratio"])
	var is_damaged: bool = bool(pb_state["damaged"])
	var is_almost_dead: bool = bool(pb_state["almost_dead"])
	var buildup: float = float(pb_state["surge_buildup"])
	var surge_stage: int = int(pb_state["surge_stage"])
	var is_surge_imminent: bool = bool(pb_state["surge_imminent"])
	var is_exploding: bool = bool(pb_state["surge_exploding"])

	# --- A) GROWING SURGE BUILDUP (Stages 1..4: progressively growing electrical field, ripples & orbiting nodes) ---
	if buildup >= 0.15:
		# Growing electrical corona aura around the base (radius grows from 20px at 15% up to 48px at 100%)
		var aura_r: float = lerpf(20.0, 48.0, buildup) + 2.5 * sin(visual_time * lerpf(3.0, 12.0, buildup))
		var aura_alpha: float = lerpf(0.08, 0.30, buildup)
		draw_circle(pb_pos, aura_r, Color(0.68, 0.32, 1.0, aura_alpha))

		# Concentric expanding electrical ripples: 1 ripple at Stage 2, 2 ripples at Stage 3, 3 fast ripples at Stage 4
		var ripple_count: int = 3 if surge_stage >= 4 else (2 if surge_stage == 3 else (1 if surge_stage == 2 else 0))
		var ripple_span: float = lerpf(24.0, 48.0, buildup)
		var ripple_spd: float = lerpf(12.0, 34.0, buildup)
		for r_i in range(ripple_count):
			var r_phase: float = fmod(visual_time * ripple_spd + float(r_i) * (ripple_span / float(maxi(1, ripple_count))), ripple_span)
			var r_rad: float = 20.0 + r_phase
			var r_alpha: float = clampf(1.0 - (r_phase / ripple_span), 0.0, 1.0) * lerpf(0.35, 0.85, buildup)
			var r_col := Color(0.78, 0.38, 1.0, r_alpha) if r_i % 2 == 0 else Color(0.45, 0.94, 1.0, r_alpha)
			if surge_stage >= 4 and r_i == 1:
				r_col = Color(1.0, 0.82, 0.28, r_alpha)
			draw_arc(pb_pos, r_rad, 0.0, TAU, 36, r_col, lerpf(1.5, 2.8, buildup))

	# --- B) "ALMOST DEAD" (Rotating Emergency Red Siren Cones behind the Citadel) ---
	if is_almost_dead:
		var siren_ang: float = visual_time * 4.8
		for s_cone in range(2):
			var a_mid: float = siren_ang + float(s_cone) * PI
			var cone_pts := PackedVector2Array([
				pb_pos,
				pb_pos + Vector2(cos(a_mid - 0.38), sin(a_mid - 0.38)) * 54.0,
				pb_pos + Vector2(cos(a_mid + 0.38), sin(a_mid + 0.38)) * 54.0,
			])
			draw_colored_polygon(cone_pts, Color(1.0, 0.15, 0.18, 0.26))

	# Base shadow & Player Citadel custom sprite (with procedural octagonal hull fallback)
	if selected_citadel:
		var sel_pulse: float = 0.65 + 0.35 * sin(visual_time * 5.5)
		var c_stage_sel: int = GameState.mission.citadel_stage if GameState.mission != null else 0
		if c_stage_sel >= 1:
			draw_circle(pb_pos, 250.0, Color(0.38, 0.92, 1.0, 0.055))
			draw_arc(pb_pos, 250.0, 0.0, TAU, 72, Color(0.42, 0.94, 1.0, 0.42), 1.6)
		draw_circle(pb_pos, 50.0, Color(1.0, 0.86, 0.32, 0.14 * sel_pulse))
		draw_arc(pb_pos, 48.0, 0.0, TAU, 48, Color(1.0, 0.90, 0.38, 0.88), 2.8)
	draw_circle(pb_pos + Vector2(2, 3), 42.0, Color(0.0, 0.0, 0.0, 0.48))
	var pb_tex: Texture2D = SpriteLibrary.get_structure_texture("player_base")
	if pb_tex != null:
		var pb_w: float = maxf(1.0, float(pb_tex.get_width()))
		var pb_h: float = maxf(1.0, float(pb_tex.get_height()))
		var pb_sc: float = 92.0 / maxf(pb_w, pb_h)
		var pb_mod := Color.WHITE
		if leak_flash_timer > 0.0:
			pb_mod = Color(1.45, 0.55, 0.55, 1.0)
		elif is_almost_dead:
			var cp: float = 0.5 + 0.5 * sin(visual_time * 11.0)
			pb_mod = Color(1.18, 0.76 - 0.16 * cp, 0.76 - 0.16 * cp, 1.0)
		SpriteLibrary.draw_sprite_oriented(self, pb_tex, pb_pos, 0.0, Vector2(pb_w * pb_sc, pb_h * pb_sc), Vector2(0.5, 0.5), pb_mod, _draw_shake_offset)
	else:
		var pb_outer := _make_regular_poly(pb_pos, 34.0, 8, PI * 0.125)
		var pb_inner := _make_regular_poly(pb_pos, 25.0, 8, PI * 0.125)
		var pb_fill := Color(0.11, 0.24, 0.40)
		var pb_border := Color(0.38, 0.82, 1.0)
		if leak_flash_timer > 0.0:
			pb_fill = Color(0.88, 0.18, 0.20)
			pb_border = Color(1.0, 0.85, 0.85)
		elif is_almost_dead:
			var crit_pulse: float = 0.55 + 0.45 * sin(visual_time * 11.0)
			pb_fill = Color(0.34 + 0.18 * crit_pulse, 0.10, 0.14)
			pb_border = Color(1.0, 0.28, 0.28, 0.70 + 0.30 * crit_pulse)
		elif is_damaged:
			pb_fill = Color(0.20, 0.20, 0.30)
			pb_border = Color(1.0, 0.72, 0.28)

		draw_colored_polygon(pb_outer, Color(0.08, 0.14, 0.24))
		draw_colored_polygon(pb_inner, pb_fill)

		# Outer shield walls: intact when healthy, flickering broken segments when Almost Dead!
		for s_i in range(8):
			if is_almost_dead and int(floor(visual_time * 10.0) + s_i) % 3 == 0:
				continue
			draw_line(pb_outer[s_i], pb_outer[(s_i + 1) % 8], pb_border, 2.8)

	# --- C) Structural Hull Cracks, Smoke Plumes & Flying Sparks when Damaged / Almost Dead ---
	if is_damaged:
		var num_cracks: int = 6 if is_almost_dead else 3
		for c_i in range(num_cracks):
			var ca: float = float(c_i) * TAU / float(num_cracks) + 0.25
			var c_mid: Vector2 = pb_pos + Vector2(cos(ca + 0.18), sin(ca + 0.18)) * 14.0
			var c_tip: Vector2 = pb_pos + Vector2(cos(ca - 0.12), sin(ca - 0.12)) * 27.0
			var crack_col := Color(1.0, 0.24, 0.15, 0.95) if is_almost_dead else Color(1.0, 0.62, 0.22, 0.80)
			draw_line(pb_pos + Vector2(cos(ca), sin(ca)) * 5.0, c_mid, crack_col, 2.2)
			draw_line(c_mid, c_tip, crack_col, 1.8)

	if is_almost_dead:
		for sm_i in range(6):
			var phase: float = fmod(visual_time * 0.95 + float(sm_i) * 0.17, 1.0)
			var smoke_x: float = pb_pos.x + cos(float(sm_i) * 1.1) * 15.0 + sin(visual_time * 3.0 + float(sm_i)) * 5.0
			var smoke_y: float = pb_pos.y - 4.0 - phase * 32.0
			draw_circle(Vector2(smoke_x, smoke_y), 3.8 + phase * 4.5, Color(0.14, 0.12, 0.15, (1.0 - phase) * 0.72))
		for sp_i in range(4):
			var sp_phase: float = fmod(visual_time * 3.4 + float(sp_i) * 0.25, 1.0)
			var sp_ang: float = float(sp_i) * PI * 0.5 + sin(visual_time * 9.0 + float(sp_i))
			var sp_p1: Vector2 = pb_pos + Vector2(cos(sp_ang), sin(sp_ang)) * (14.0 + sp_phase * 18.0)
			var sp_p2: Vector2 = sp_p1 + Vector2(cos(sp_ang), sin(sp_ang)) * 5.5
			draw_line(sp_p1, sp_p2, Color(1.0, 0.85, 0.28, 1.0 - sp_phase), 2.0)

	# --- D) v3.0 3-Stage Chrono-Citadel Ascension ("Sun God" Transformation!) ---
	var c_stage: int = GameState.mission.citadel_stage if GameState.mission != null else 0
	var sacs: Dictionary = GameState.mission.citadel_sacrifices if GameState.mission != null else {}
	var spin_mult: float = 1.0 + float(c_stage) * 0.85
	var manip_col := Color(0.42, 0.94, 1.0) if c_stage <= 1 else (Color(1.0, 0.86, 0.32) if c_stage >= 3 else Color(0.52, 0.98, 0.88))

	# Stage 2 & Stage 3 Radiant Event-Horizon Aura + Counter-Rotating Temporal Rings!
	if c_stage >= 2:
		var god_pulse: float = 0.65 + 0.35 * sin(visual_time * (6.5 if c_stage >= 3 else 4.0))
		var aura_rad: float = (58.0 if c_stage >= 3 else 46.0) + 3.5 * god_pulse
		draw_circle(pb_pos, aura_rad, Color(1.0, 0.86, 0.32, (0.16 if c_stage >= 3 else 0.09) * god_pulse))
		draw_arc(pb_pos, aura_rad, visual_time * 1.4, visual_time * 1.4 + PI * 1.65, 42, Color(1.0, 0.88, 0.34, 0.90), 3.0 if c_stage >= 3 else 2.2)
		draw_arc(pb_pos, aura_rad - 6.0, -visual_time * 2.1, -visual_time * 2.1 + PI * 1.5, 36, Color(0.42, 0.96, 1.0, 0.86), 2.4)
		# Stage 3 * True Chrono-Singularity crackling golden lightning arcs!
		if c_stage >= 3:
			for b_i in range(6):
				var b_ang: float = float(b_i) * TAU / 6.0 + visual_time * 1.6
				var b_end: Vector2 = pb_pos + Vector2(cos(b_ang), sin(b_ang)) * 52.0
				_draw_lightning_bolt(pb_pos, b_end, Color(1.0, 0.90, 0.38, 0.85) if b_i % 2 == 0 else Color(0.45, 0.98, 1.0, 0.85), 2.0, float(b_i) * 2.1, true)

	# Purchased Citadel Weapon Module Orbital Pylons (visible from Stage 1+ as soon as bought!)
	if c_stage >= 1:
		var sac_cols := {
			"kinetic": Color(1.0, 0.72, 0.28),
			"explosive": Color(1.0, 0.48, 0.24),
			"energy": Color(1.0, 0.42, 0.94),
			"chrono": Color(0.36, 0.96, 1.0),
			"economy": Color(0.42, 1.0, 0.64),
		}
		var active_sacs: Array[String] = []
		for sk in ["kinetic", "explosive", "energy", "chrono", "economy"]:
			if int(sacs.get(sk, 0)) > 0:
				active_sacs.append(sk)
		for si in range(active_sacs.size()):
			var sk: String = active_sacs[si]
			var mlvl: int = int(sacs.get(sk, 1))
			var sa: float = visual_time * 1.9 + float(si) * TAU / float(maxi(1, active_sacs.size()))
			var sp: Vector2 = pb_pos + Vector2(cos(sa), sin(sa)) * (44.0 if c_stage >= 3 else 38.0)
			var scol: Color = sac_cols[sk]
			draw_circle(sp, 5.4 if mlvl >= 2 else 4.0, scol)
			draw_circle(sp, 2.2, Color.WHITE)

	draw_arc(pb_pos, 16.5, visual_time * 1.8 * spin_mult, visual_time * 1.8 * spin_mult + PI * 1.35, 24, manip_col, 2.2)
	draw_arc(pb_pos, 11.5, -visual_time * 2.5 * spin_mult, -visual_time * 2.5 * spin_mult + PI * 1.35, 20, Color(0.75, 0.55, 1.0, 0.90), 2.0)

	# Chrono-Manipulator Core Dome (grows brighter & golden as Citadel ascends!)
	var cm_tex: Texture2D = SpriteLibrary.get_structure_texture("chrono_manipulator")
	if cm_tex != null:
		var cm_sz: float = 38.0 + float(c_stage) * 4.5
		var cm_mod := Color(1.25, 1.15, 0.72, 1.0) if c_stage >= 3 else (Color(1.05, 1.08, 1.15, 1.0) if c_stage >= 1 else Color.WHITE)
		SpriteLibrary.draw_sprite_oriented(self, cm_tex, pb_pos, visual_time * 0.55 * spin_mult, Vector2(cm_sz, cm_sz), Vector2(0.5, 0.5), cm_mod, _draw_shake_offset)

	# Stage 1+: Unfolded Rotating Twin Point-Defense Cannons & Stage 2+ Orbital Lance!
	if c_stage >= 1:
		var aim_a: float = PI + sin(visual_time * 1.4) * 0.55
		var c_fwd: Vector2 = Vector2.RIGHT.rotated(aim_a)
		var c_side: Vector2 = Vector2(-c_fwd.y, c_fwd.x)
		var barrel_len: float = 28.0 if c_stage >= 2 else 22.0
		var barrel_col := Color(1.0, 0.88, 0.34) if c_stage >= 3 else Color(0.42, 0.96, 1.0)
		draw_line(pb_pos + c_side * 9.0, pb_pos + c_side * 9.0 + c_fwd * barrel_len, barrel_col, 3.4)
		draw_line(pb_pos - c_side * 9.0, pb_pos - c_side * 9.0 + c_fwd * barrel_len, barrel_col, 3.4)
		if c_stage >= 2:
			draw_line(pb_pos, pb_pos + c_fwd * (barrel_len + 8.0), Color(1.0, 0.94, 0.55), 4.6)

	# Circular Lives Integrity Arc around the Player Base
	var life_arc_col := Color(1.0, 0.88, 0.34) if c_stage >= 3 else (Color(0.35, 0.95, 0.75) if not is_damaged else (Color(1.0, 0.25, 0.25) if is_almost_dead else Color(1.0, 0.78, 0.28)))
	draw_arc(pb_pos, 37.5, -PI * 0.5, -PI * 0.5 + TAU * lives_ratio, 32, life_arc_col, 2.4)

	# Emergency critical hull badge (nominal CITADEL label removed; permanent Lives pill below stays!)
	if is_almost_dead:
		var c_box := Rect2(pb_pos + Vector2(-42.0, -52.0), Vector2(84.0, 14.0))
		draw_rect(c_box, Color(0.22, 0.04, 0.06, 0.94))
		draw_rect(c_box, Color(1.0, 0.28, 0.28), false, 1.2)
		draw_string(font, c_box.position + Vector2(5.0, 11.0), "CRITICAL %d HP" % int(pb_state["lives"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.75, 0.75))

	# Permanent high-contrast Lives pill right beside the Player Citadel (replaces TopBar Lives counter)
	var cur_lives: int = int(pb_state["lives"])
	var max_lives: int = Balance.PLAYER_STARTING_LIVES
	var pill_w: float = 78.0
	var pill_h: float = 19.0
	var pill_x: float = clampf(pb_pos.x - pill_w * 0.5, 6.0, MAP_WIDTH - pill_w - 6.0)
	var pill_y: float = clampf(pb_pos.y + 37.0, 6.0, 442.0)
	var pill_rect := Rect2(Vector2(pill_x, pill_y), Vector2(pill_w, pill_h))
	var heart_col := Color(0.32, 0.95, 0.62)
	var pill_bg := Color(0.05, 0.12, 0.14, 0.94)
	if is_almost_dead:
		var pulse_c: float = 0.55 + 0.45 * sin(visual_time * 9.0)
		heart_col = Color(1.0, 0.26, 0.28, 0.78 + 0.22 * pulse_c)
		pill_bg = Color(0.24, 0.04, 0.07, 0.96)
	elif lives_ratio <= 0.55:
		heart_col = Color(1.0, 0.76, 0.24)
		pill_bg = Color(0.18, 0.12, 0.04, 0.95)
	draw_rect(pill_rect, pill_bg)
	draw_rect(pill_rect, heart_col, false, 1.5)
	# Crisp vector heart on the left side of the pill
	var hc := Vector2(pill_x + 12.0, pill_y + 9.5)
	draw_circle(hc + Vector2(-3.0, -1.8), 3.1, heart_col)
	draw_circle(hc + Vector2(3.0, -1.8), 3.1, heart_col)
	draw_colored_polygon(PackedVector2Array([
		hc + Vector2(-5.8, -0.6),
		hc + Vector2(5.8, -0.6),
		hc + Vector2(0.0, 5.8),
	]), heart_col)
	var lives_txt: String = "%d / %d" % [cur_lives, max_lives]
	draw_string(font, Vector2(pill_x + 23.0, pill_y + 13.5), lives_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.96, 0.99, 1.0) if not is_almost_dead else Color(1.0, 0.84, 0.84))


func _draw_ability_fx() -> void:
	var pb_pos: Vector2 = active_player_base_pos
	var prog: float = clampf(1.0 - (ability_fx_timer / maxf(0.01, ability_fx_max_timer)), 0.0, 1.0)
	var alpha: float = clampf(1.0 - prog, 0.0, 1.0)

	if ability_fx_type == "pause":
		# 1) Crystalline Stasis Core Burst (8-point frost star, not flat circles!)
		if prog < 0.45:
			var fa: float = clampf(1.0 - (prog / 0.45), 0.0, 1.0)
			var core_star := PackedVector2Array()
			for ki in range(12):
				var ka: float = float(ki) * (TAU / 12.0) + prog * 0.4
				var kr: float = (42.0 + prog * 92.0) if (ki % 2 == 0) else (18.0 + prog * 38.0)
				core_star.append(pb_pos + Vector2(cos(ka), sin(ka)) * kr)
			draw_colored_polygon(core_star, Color(0.36, 0.90, 1.0, fa * 0.46))
			var inner_hex := _make_regular_poly(pb_pos, 16.0 + prog * 32.0, 6, -prog * 0.8)
			draw_colored_polygon(inner_hex, Color(0.92, 0.99, 1.0, fa * 0.78))

		# 2) Sweeping Hexagonal Cryo Shockwave Lattice + Segmented Frost Fronts
		for w_i in range(2):
			var delay: float = float(w_i) * 0.16
			var wp: float = clampf((prog - delay) / (1.0 - delay), 0.0, 1.0)
			if wp > 0.0 and wp < 1.0:
				var rad: float = 28.0 + wp * 820.0
				var wa: float = (1.0 - wp) * 0.86
				var w_col := Color(0.45, 0.95, 1.0, wa) if w_i == 0 else Color(0.88, 0.98, 1.0, wa)
				for si in range(6):
					var a0: float = float(si) * (TAU / 6.0) + wp * 0.4
					draw_arc(pb_pos, rad, a0, a0 + TAU * 0.12, 10, w_col, 3.2 * (1.0 - wp * 0.45))
		var hex_r: float = 34.0 + prog * 460.0
		var hex_poly := _make_regular_poly(pb_pos, hex_r, 6, visual_time * 0.35)
		for hi in range(6):
			draw_line(hex_poly[hi], hex_poly[(hi + 1) % 6], Color(0.55, 0.96, 1.0, alpha * 0.72), 2.4)

		# 3) Radial Ice-Crystal Fracture Spires (pointed ice needles, no circle dots!)
		for ray_i in range(12):
			var r_ang: float = float(ray_i) * (TAU / 12.0)
			var r_dir := Vector2(cos(r_ang), sin(r_ang))
			var r_perp := Vector2(-r_dir.y, r_dir.x)
			var r_len: float = (58.0 + float((ray_i * 23) % 72)) * sin(minf(1.0, prog * 1.9) * PI * 0.5)
			var r_tip: Vector2 = pb_pos + r_dir * r_len
			var r_mid: Vector2 = pb_pos + r_dir * (r_len * 0.65)
			draw_colored_polygon(PackedVector2Array([
				pb_pos + r_dir * 16.0, r_mid + r_perp * 3.8, r_tip, r_mid - r_perp * 3.8
			]), Color(0.68, 0.98, 1.0, alpha * 0.72))

		# 4) Crystalline Hexagonal Stasis Locks on every frozen Enemy
		for e_unit in get_active_enemies():
			var e_pos: Vector2 = e_unit.position
			var e_r: float = 13.0 + 14.0 * (1.0 - alpha)
			var e_hex := _make_regular_poly(e_pos, e_r, 6, visual_time * 0.8)
			for eh in range(6):
				draw_line(e_hex[eh], e_hex[(eh + 1) % 6], Color(0.45, 0.96, 1.0, alpha * 0.88), 1.8)
			draw_line(e_pos + Vector2(-7, -7), e_pos + Vector2(7, 7), Color(0.90, 0.98, 1.0, alpha * 0.65), 1.3)
			draw_line(e_pos + Vector2(7, -7), e_pos + Vector2(-7, 7), Color(0.90, 0.98, 1.0, alpha * 0.65), 1.3)

		# 5) Flying Faceted Ice-Diamond Shards
		for p in ability_fx_particles:
			var p_pos: Vector2 = p["pos"]
			var p_col: Color = p["color"]
			p_col.a = alpha
			var dir: Vector2 = Vector2(cos(float(p["angle"])), sin(float(p["angle"])))
			var perp := Vector2(-dir.y, dir.x)
			draw_colored_polygon(PackedVector2Array([
				p_pos + dir * 7.0, p_pos + perp * 2.8, p_pos - dir * 6.0, p_pos - perp * 2.8
			]), p_col)

	elif ability_fx_type == "haste":
		# 1) Chrono Overdrive Core Starburst
		if prog < 0.42:
			var fa: float = clampf(1.0 - (prog / 0.42), 0.0, 1.0)
			var h_star := PackedVector2Array()
			for ki in range(10):
				var ka: float = float(ki) * (TAU / 10.0) + prog * 1.4
				var kr: float = (46.0 + prog * 88.0) if (ki % 2 == 0) else (20.0 + prog * 34.0)
				h_star.append(pb_pos + Vector2(cos(ka), sin(ka)) * kr)
			draw_colored_polygon(h_star, Color(0.30, 1.0, 0.72, fa * 0.45))

		# 2) Segmented Hyper-Velocity Acceleration Arcs
		for w_i in range(3):
			var delay: float = float(w_i) * 0.12
			var wp: float = clampf((prog - delay) / (1.0 - delay), 0.0, 1.0)
			if wp > 0.0 and wp < 1.0:
				var rad: float = 24.0 + wp * 760.0
				var wa: float = (1.0 - wp) * 0.86
				var w_col := Color(0.32, 1.0, 0.74, wa) if w_i % 2 == 0 else Color(1.0, 0.86, 0.28, wa)
				for si in range(6):
					var a0: float = float(si) * (TAU / 6.0) + wp * 1.1
					draw_arc(pb_pos, rad, a0, a0 + TAU * 0.11, 10, w_col, 3.2 * (1.0 - wp * 0.45))

		# 3) Radial Kinetic Overdrive Lightning Bolts
		for b_i in range(10):
			var ang: float = float(b_i) * (TAU / 10.0) + prog * 1.4
			var blen: float = 65.0 + float((b_i * 31) % 80) * sin(minf(1.0, prog * 2.0) * PI * 0.5)
			var bend: Vector2 = pb_pos + Vector2(cos(ang), sin(ang)) * blen
			var b_col := Color(0.35, 1.0, 0.78, alpha) if b_i % 2 == 0 else Color(1.0, 0.88, 0.34, alpha)
			_draw_lightning_bolt(pb_pos, bend, b_col, 2.4 * alpha + 0.8, float(b_i) * 2.3, true)

		# 4) Electric Overclock Conduits + Upward Double-Chevron Boost Arrows on every Tower!
		for t_unit in get_all_towers():
			var t_pos: Vector2 = t_unit.position
			_draw_lightning_bolt(pb_pos, t_pos, Color(0.35, 1.0, 0.76, alpha * 0.82), 2.0 * alpha, float(t_unit.tower_id) * 1.9, false)
			var lift_y: float = -12.0 - prog * 18.0
			for ch_i in range(2):
				var cy: float = lift_y - float(ch_i) * 7.0
				var c_col := Color(1.0, 0.90, 0.35, alpha * 0.95) if ch_i == 0 else Color(0.35, 1.0, 0.78, alpha * 0.88)
				draw_line(t_pos + Vector2(-8.0, cy + 5.0), t_pos + Vector2(0.0, cy), c_col, 2.2)
				draw_line(t_pos + Vector2(8.0, cy + 5.0), t_pos + Vector2(0.0, cy), c_col, 2.2)

		# 5) Flying Emerald/Gold Velocity Streaks
		for p in ability_fx_particles:
			var p_pos: Vector2 = p["pos"]
			var p_vel: Vector2 = p["vel"]
			var p_col: Color = p["color"]
			p_col.a = alpha
			var tail: Vector2 = p_pos - p_vel.normalized() * 13.0
			draw_line(tail, p_pos, p_col, 2.4)
			draw_line(p_pos - p_vel.normalized() * 4.0, p_pos, Color(1.0, 1.0, 0.85, alpha), 1.6)

	else: # "rewind"
		# 1) Segmented Counter-Clockwise Clockwork Dial + 12 Hour Ticks around Player Base
		var dial_r: float = 46.0 + sin(minf(1.0, prog * 1.6) * PI) * 26.0
		for si in range(4):
			var da0: float = -prog * 2.2 + float(si) * (TAU * 0.25)
			draw_arc(pb_pos, dial_r, da0, da0 + TAU * 0.19, 12, Color(0.86, 0.48, 1.0, alpha * 0.92), 2.6)
		for ti in range(12):
			var ta: float = float(ti) * (TAU / 12.0)
			var td := Vector2(cos(ta), sin(ta))
			var tl: float = 8.0 if (ti % 3 == 0) else 4.0
			draw_line(pb_pos + td * (dial_r - tl), pb_pos + td * dial_r, Color(1.0, 0.86, 0.42, alpha * 0.82), 1.8 if ti % 3 == 0 else 1.2)
		var ccw_fast := Vector2.RIGHT.rotated(-prog * TAU * 3.5) * (dial_r * 0.86)
		var ccw_slow := Vector2.RIGHT.rotated(-prog * TAU * 1.25 - 1.1) * (dial_r * 0.58)
		draw_line(pb_pos, pb_pos + ccw_fast, Color(1.0, 0.90, 0.42, alpha), 2.8)
		draw_line(pb_pos, pb_pos + ccw_slow, Color(0.95, 0.85, 1.0, alpha), 2.2)

		# 2) Segmented Reverse-Time Ripple Waves sweeping across the Arena
		for w_i in range(3):
			var delay: float = float(w_i) * 0.14
			var wp: float = clampf((prog - delay) / (1.0 - delay), 0.0, 1.0)
			if wp > 0.0 and wp < 1.0:
				var rad: float = lerpf(880.0, 20.0, wp) if w_i == 2 else (26.0 + wp * 860.0)
				var wa: float = (1.0 - wp) * 0.82
				var w_col := Color(0.84, 0.44, 1.0, wa) if w_i % 2 == 0 else Color(1.0, 0.78, 0.32, wa)
				for si in range(6):
					var a0: float = -wp * 1.2 + float(si) * (TAU / 6.0)
					draw_arc(pb_pos, rad, a0, a0 + TAU * 0.11, 10, w_col, 3.0 * (1.0 - wp * 0.4))

		# 3) Backward Double-Chevron Rewind Pulses (<<) racing along the Enemy Path!
		if enemy_path != null and enemy_path.curve != null:
			var plen: float = enemy_path.curve.get_baked_length()
			if plen > 10.0:
				for e_i in range(7):
					var path_frac: float = clampf(1.0 - fmod(prog * 1.3 + float(e_i) * 0.14, 1.0), 0.02, 0.98)
					var p_pt: Vector2 = enemy_path.curve.sample_baked(plen * path_frac, false)
					var p_back: Vector2 = enemy_path.curve.sample_baked(maxf(0.0, plen * path_frac - 14.0), false)
					var bdir: Vector2 = (p_back - p_pt).normalized()
					if bdir.length_squared() < 0.01:
						bdir = Vector2.LEFT
					var bperp := Vector2(-bdir.y, bdir.x)
					for ch_k in [0.0, -9.0]:
						var cp: Vector2 = p_pt + bdir * ch_k
						var cc := Color(0.88, 0.50, 1.0, alpha * 0.90) if ch_k == 0.0 else Color(1.0, 0.82, 0.36, alpha * 0.78)
						draw_line(cp - bdir * 8.0 + bperp * 9.0, cp, cc, 2.4)
						draw_line(cp - bdir * 8.0 - bperp * 9.0, cp, cc, 2.4)

		# 4) Swirling Violet/Gold Diamond Chronon Shards
		for p in ability_fx_particles:
			var p_pos: Vector2 = p["pos"]
			var p_col: Color = p["color"]
			p_col.a = alpha
			var sz: float = 4.2 * alpha + 1.4
			draw_colored_polygon(PackedVector2Array([
				p_pos + Vector2(sz, 0), p_pos + Vector2(0, sz * 0.65), p_pos + Vector2(-sz, 0), p_pos + Vector2(0, -sz * 0.65)
			]), p_col)
