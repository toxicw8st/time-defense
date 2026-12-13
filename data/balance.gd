class_name Balance
extends RefCounted

## All balance numbers using exact notation:
## s$ = spawn cost (threat cost to spawn an enemy unit)
## b$ = bounty (player $ earned for killing an enemy unit)
## $  = player money (starting $, tower $, refinery $, base-attack $)
## s$ and b$ are strictly separate numbers.

# --- Viewport & Map ---
const BALANCE_VERSION: String = "v3.3.3-rift-surge-endless"
const DEV_TOOLS_ENABLED: bool = false # Set true locally to expose Dbg panel & raw JSON/CSV exports (anonymous telemetry always runs)
const CAMPAIGN_LOCK_ENFORCED: bool = false # Campaign progression hook (ready to flip on once Campaign pacing is finalized)
const DEFAULT_GAME_SPEED: float = 3.0 # Old 3x is now the crisp 1x default; options: 0.5x (1.5), 1x (3.0), 1.5x (4.5)
const SPEED_OPTION_SLOW: float = 1.5  # 0.5x of default
const SPEED_OPTION_NORMAL: float = 3.0 # 1.0x default
const SPEED_OPTION_FAST: float = 4.5  # 1.5x of default
const VIEWPORT_WIDTH: int = 1280
const VIEWPORT_HEIGHT: int = 720
const TARGET_PATH_LENGTH_PX: float = 1891.0
const TARGET_BUILD_PADS: int = 20

# --- Player Base & Starting State ---
const PLAYER_STARTING_LIVES: int = 20
const STARTING_MONEY: int = 200 # $200 starting money
const STARTING_RESEARCH: int = 0
const STARTING_REFINERIES: int = 0 # 0 pre-built; player chooses whether to invest $250

# --- Wave Length & Engagement Model ---
## Wave 1 = 180s (3 min), +10s per wave: 180 + 10 * (wave - 1)
const WAVE_BASE_LENGTH_SECONDS: float = 180.0
const WAVE_LENGTH_ADD_PER_WAVE: float = 10.0
const ENGAGEMENT_FRACTION: float = 0.30 # 0.3 engagement window along path
const BASE_UNIT_SPEED_PX: float = 12.0  # 1.0x speed (~158s path traversal + ~22s stream = ~180s W1 length)

# --- Money / Difficulty Algorithm Constants ---
const THREAT_START_S_DOLLARS: float = 20.0 # Wave 1 = s$20
const THREAT_GROWTH_RATE: float = 1.07     # ~7% s$ growth per wave (Wave 45 ~ s$393)
const MODEL_DPS_PER_DOLLAR: float = 0.153  # Calibrates $180 W1 spend -> ~27.5 DPS (ratio 1.02 vs 27 needed)

# --- 4x4 Damage Matrix (Normal, Piercing, Laser, Time vs Standard, Armored, Reflective, Mutated) ---
const TIME_DECAY_MAX_TICK_PCT: float = 0.30 # Cap effective per-tick Time damage at 30% of current HP

const DAMAGE_MATRIX: Dictionary = {
	"Normal": {
		"Standard": 1.00,
		"Armored": 0.50,
		"Reflective": 1.10,
		"Mutated": 1.50,
	},
	"Piercing": {
		"Standard": 0.75,
		"Armored": 1.50,
		"Reflective": 1.20,
		"Mutated": 0.85,
	},
	"Laser": {
		"Standard": 1.50,
		"Armored": 0.85,
		"Reflective": 0.10,
		"Mutated": 1.35,
	},
	"Time": {
		"Standard": 1.00,
		"Armored": 1.20,
		"Reflective": 1.50,
		"Mutated": 0.30,
	},
	"Shock": {
		"Standard": 0.75,
		"Armored": 1.15,
		"Reflective": 1.60,
		"Mutated": 1.25,
	},
}

const TARGETING_MODES: Array[String] = ["first", "last", "strongest", "weakest", "fastest", "slowest"]
const TARGETING_LABELS: Dictionary = {
	"first": "First",
	"last": "Last",
	"strongest": "Strongest",
	"weakest": "Weakest",
	"fastest": "Fastest",
	"slowest": "Slowest",
}
const TARGETING_SHORT_TAGS: Dictionary = {
	"first": "1ST",
	"last": "LST",
	"strongest": "STR",
	"weakest": "WK",
	"fastest": "FST",
	"slowest": "SLW",
}

# --- Towers ($ costs, 7 Base Towers + 28 Combined Towers = 35 Total) ---
const BASE_TOWER_KEYS: Array[String] = ["blaster", "mortar", "laser", "slow", "railgun", "annihilator", "relay"]
const MERGE_SURCHARGE_RATIO: float = 0.35
const MERGE_FEE_MULTIPLIER: float = 1.25 # Raised fusion surcharge (+25%) alongside honest 1:1 upgrade dollar carryover (no 3-rank gate)
const MERGE_BUILD_TIME_RATIO: float = 0.65
const COMBINE_MIN_TOTAL_RANKS: int = 0 # No rank gate: fuse whenever you can afford the fusion fee; prior upgrade dollars carry over as credit

const TOWERS: Dictionary = {
	"blaster": {
		"name": "Blaster Turret",
		"role": "Armor-piercing Juggernaut counter",
		"cost": 90, # $90 (2 Blasters = $180 = 90% of $200 W1 spend)
		"build_time": 4.0,
		"damage": 11.5,
		"fire_rate": 0.90, # Deliberate Lv 0 starter cadence (10.35 base DPS); Fire Rate abilities ramp it fast
		"range": 108.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Piercing",
		"damage_type_label": "Piercing (180% vs Juggernaut)",
		"damage_rating": "Medium",
		"speed_rating": "High",
		"targeting": "first",
	},
	"mortar": {
		"name": "Cluster Mortar",
		"role": "Heavy 5s-reload splash shells vs bunched ground units",
		"cost": 110, # $110
		"build_time": 7.0,
		"damage": 25.0,
		"fire_rate": 0.20, # Slowed 60% (from 0.50 -> 0.20/s, 1 shell per 5.0s) so 1 Mortar cannot solo Waves 1-3
		"range": 135.0,
		"min_range": 60.0,
		"splash_radius": 70.0,
		"splash_edge_ratio": 0.55,
		"damage_type": "Normal",
		"damage_type_label": "Normal (Splash)",
		"damage_rating": "High",
		"speed_rating": "Very Low (1/5s)",
		"targeting": "first",
		"projectile_flight_time": 0.55,
	},
	"laser": {
		"name": "Laser Spire",
		"role": "Continuous thermal beam; melts Standard, weak vs Reflective",
		"cost": 100, # $100
		"build_time": 5.0,
		"damage": 6.2,
		"fire_rate": 1.85, # Deliberate Lv 0 mining beam cadence (11.5 base DPS / 17.2 vs Standard); upgrades ramp fast
		"range": 112.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Laser",
		"damage_type_label": "Laser",
		"damage_rating": "High vs Std",
		"speed_rating": "Very High",
		"targeting": "first",
	},
	"slow": {
		"name": "Chrono Slow Tower",
		"role": "Pulses a 360-degree radial Time Wave sphere around itself (30% slow, reveals Cloaked + Decay DoT)",
		"cost": 100, # $100
		"build_time": 5.0,
		"damage": 0.0, # Base: 0 decay - radial Time Wave slow sphere around tower
		"fire_rate": 0.40, # 1 radial wave pulse every 2.5s
		"range": 115.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Time",
		"damage_type_label": "Radial Time Wave (25% Slow + Flat Decay DoT)",
		"damage_rating": "0..38/s Radial Wave",
		"speed_rating": "Slow (0.40/s)",
		"targeting": "first",
		"slow_pct": 0.25,
		"slow_duration": 2.80,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 5.0, 11.0, 18.0, 27.0, 38.0],
		"radial_time_wave": true,
		"wave_duration": 1.35,
		"spawns_bubble": false,
		"bubble_duration": 3.5,
		"bubble_radius_by_level": [42.0, 48.0, 54.0, 60.0, 66.0, 74.0],
		"bubble_color": Color(0.28, 0.90, 1.0),
	},
	"railgun": {
		"name": "EMP Rail Gun",
		"role": "Long-range Shock rail sniper: 140 Shock line-piercing (2 targets), breaks Conduit Shields, +60% vs Reflective",
		"cost": 375, # $375 (~$350-400)
		"build_time": 8.0,
		"damage": 140.0, # Heavy direct Shock rail-slug impact + EMP arc discharge
		"fire_rate": 0.20, # 1 shot every 5 seconds
		"range": 230.0, # 2.0x Slow tower range (strong sector sniper without covering entire map)
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Shock",
		"damage_type_label": "Shock EMP Rail (Line-Pierce + Shield Buster)",
		"damage_rating": "Very High + Pierce",
		"speed_rating": "Slow (1/5s)",
		"targeting": "first",
		"pierce_count": 2,
		"strip_shield_aura_base": true,
		"slow_pct": 0.20,
		"slow_duration": 2.5,
		"decay_ticks": 3,
		"decay_flat_by_level": [25.0, 50.0, 82.0, 120.0, 170.0, 235.0],
	},
	"annihilator": {
		"name": "Mining Drone Bay",
		"role": "Launches 3 autonomous Normal mining drones! Lv0 cycles Circle/Fig-8/Line; Range Lv2 unlocks Lock Spot; Lv3 unlocks Target Tracking",
		"cost": 240, # $240
		"build_time": 6.5,
		"damage": 15.5, # 3 drones x 15.5 x 0.90/s = 41.8 base DPS across patrol route
		"fire_rate": 0.90,
		"range": 155.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Normal",
		"damage_type_label": "Normal 3x Mining Drones (Flexible Pathing)",
		"damage_rating": "High 3-Drone DPS",
		"speed_rating": "Fast 3x Drones",
		"targeting": "strongest",
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 148.0,
		"drone_attack_range": 96.0,
		"drone_color": Color(1.0, 0.72, 0.24),
	},
	"relay": {
		"name": "Command Relay",
		"role": "Support hub & Wave Intel uplink: unlocks Next Wave Briefing and boosts nearby towers (Range Lv 2 shares Cloak detection)",
		"cost": 220, # $220
		"build_time": 6.0,
		"damage": 0.0,
		"fire_rate": 0.0,
		"range": 95.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Support",
		"damage_type_label": "Support Aura + Wave Intel Uplink",
		"damage_rating": "Support Hub",
		"speed_rating": "Passive Aura",
		"targeting": "first",
		"is_support_only": true,
		"is_relay": true,
		"aura_rate_by_level": [0.05, 0.10, 0.15, 0.20, 0.25, 0.30],
		"aura_dmg_by_level": [0.04, 0.08, 0.13, 0.18, 0.23, 0.28],
		"aura_range_by_level": [0.04, 0.07, 0.11, 0.14, 0.17, 0.20],
		"aura_camo_min_range_lv": 2,
	},

	# =========================================================================
	# === 28 COMBINED TOWERS (7 Same-Type Merges + 21 Cross-Type Hybrids) ===
	# =========================================================================

	# 1. blaster + blaster
	"blaster+blaster": {
		"name": "Twin-Linked Vulcan Battery",
		"is_combo": true,
		"recipe": ["blaster", "blaster"],
		"merge_fee": 150,
		"role": "Spin-up quad Piercing minigun (ramps up to +85% fire rate while firing); every 4th hit Armor-Cracks +25%",
		"cost": 245,
		"build_time": 5.0,
		"damage": 11.5,
		"fire_rate": 2.25,
		"range": 125.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Piercing",
		"damage_type_label": "Piercing Spin-Up Vulcan (180% vs Jugg)",
		"damage_rating": "High Spin-Up DPS",
		"speed_rating": "Ramps +85%",
		"targeting": "first",
		"armor_crack_every": 4,
		"armor_crack_mult": 1.25,
		"spin_up_max_bonus": 0.85,
	},
	# 2. mortar + mortar
	"mortar+mortar": {
		"name": "MIRV Siege Howitzer",
		"is_combo": true,
		"recipe": ["mortar", "mortar"],
		"merge_fee": 145,
		"role": "Map-wide Aimed Artillery! Tap Set Target to bombard any track spot with triple-shell MIRV explosions",
		"cost": 285,
		"build_time": 9.0,
		"damage": 28.0,
		"fire_rate": 0.32,
		"range": 9999.0,
		"min_range": 0.0,
		"splash_radius": 84.0,
		"splash_edge_ratio": 0.64,
		"damage_type": "Normal",
		"damage_type_label": "Normal Map-Wide Aimed MIRV Artillery",
		"damage_rating": "Very High Global AoE",
		"speed_rating": "Low (0.32/s)",
		"targeting": "first",
		"projectile_flight_time": 0.52,
		"mirv_subshells": 3,
		"mirv_damage_ratio": 0.52,
		"aimed_artillery_mode": true,
		"infinite_range": true,
	},
	# 3. laser + laser
	"laser+laser": {
		"name": "Prismatic Focus Obelisk",
		"is_combo": true,
		"recipe": ["laser", "laser"],
		"merge_fee": 160,
		"role": "Aimed Laser Corridor (Set Aim): fires 5-pierce plasma beams straight down the line; Tier 5 unleashes a continuous Ray of Doom!",
		"cost": 265,
		"build_time": 6.5,
		"damage": 8.4,
		"fire_rate": 2.8,
		"range": 175.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Laser",
		"damage_type_label": "Laser Aimed Corridor -> Ray of Doom",
		"damage_rating": "Very High Corridor",
		"speed_rating": "Ultra (2.8/s -> Beam)",
		"targeting": "first",
		"ramps_damage": true,
		"ramp_max_stacks": 7,
		"ramp_per_stack": 0.12,
		"refract_radius": 70.0,
		"refract_ratio": 0.35,
		"aimed_beam_mode": true,
		"beam_pierce": 5,
		"ray_of_doom_at_t5": true,
	},
	# 4. slow + slow
	"slow+slow": {
		"name": "Stasis Singularity Pylon",
		"is_combo": true,
		"recipe": ["slow", "slow"],
		"merge_fee": 150,
		"role": "Massive 40% AoE Slow Status Bubble (Jugg 20%) + boosted flat Time Decay; upg grows radius",
		"cost": 260,
		"build_time": 6.5,
		"damage": 0.0,
		"fire_rate": 0.36,
		"range": 135.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Time",
		"damage_type_label": "Time Singularity Bubble (40% Slow)",
		"damage_rating": "0..52/s Wide DoT",
		"speed_rating": "Slow (0.36/s)",
		"targeting": "first",
		"slow_pct": 0.32,
		"slow_duration": 0.65,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 6.0, 14.0, 24.0, 36.0, 52.0],
		"spawns_bubble": true,
		"bubble_duration": 4.2,
		"bubble_radius_by_level": [54.0, 60.0, 68.0, 76.0, 84.0, 92.0],
		"bubble_color": Color(0.45, 0.72, 1.0),
	},
	# 5. railgun + railgun
	"railgun+railgun": {
		"name": "EMP Rail Supercollider",
		"is_combo": true,
		"recipe": ["railgun", "railgun"],
		"merge_fee": 480,
		"role": "Full-map straight-line piercing Shock rail punching through every bug in line + breaks Shields",
		"cost": 985,
		"build_time": 10.5,
		"damage": 210.0,
		"fire_rate": 0.20,
		"range": 265.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Shock",
		"damage_type_label": "Shock Collider (Full-Map Line Pierce)",
		"damage_rating": "Extreme + Line Pierce",
		"speed_rating": "Slow (0.20/s)",
		"targeting": "strongest",
		"strip_shield_aura_base": true,
		"full_map_rail_pierce": true,
		"slow_pct": 0.25,
		"slow_duration": 3.0,
		"decay_ticks": 3,
		"decay_flat_by_level": [30.0, 60.0, 96.0, 140.0, 190.0, 250.0],
		"pierce_count": 8,
	},
	# 6. annihilator + annihilator
	"annihilator+annihilator": {
		"name": "Carrier Drone Wing",
		"is_combo": true,
		"recipe": ["annihilator", "annihilator"],
		"merge_fee": 360,
		"role": "Heavy 6-Drone Carrier Wing (12 drones during Scramble Swarm ability!) with +15% opener bursts",
		"cost": 640,
		"build_time": 8.5,
		"damage": 14.5,
		"fire_rate": 0.88,
		"range": 175.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Normal",
		"damage_type_label": "Normal 6x Carrier Wing (12x Swarm)",
		"damage_rating": "Apex 6-Drone Wing",
		"speed_rating": "6x Drones (0.88/s)",
		"targeting": "strongest",
		"opener_bonus_pct": 0.15,
		"is_drone_bay": true,
		"drone_count": 6,
		"drone_speed": 162.0,
		"drone_attack_range": 104.0,
		"drone_color": Color(1.0, 0.82, 0.30),
	},
	# 7. blaster + mortar
	"blaster+mortar": {
		"name": "Flak Barrage Battery",
		"is_combo": true,
		"recipe": ["blaster", "mortar"],
		"merge_fee": 150,
		"role": "Balanced airburst flak (no blind spot): 14 Piercing center + 13 Normal 55px shrapnel splash",
		"cost": 260,
		"build_time": 7.0,
		"damage": 14.0,
		"fire_rate": 0.90,
		"range": 135.0,
		"min_range": 0.0,
		"splash_radius": 55.0,
		"splash_edge_ratio": 0.65,
		"damage_type": "Piercing",
		"secondary_damage": 13.0,
		"secondary_damage_type": "Normal",
		"direct_primary_only": true,
		"damage_type_label": "Piercing Direct + Normal Flak",
		"damage_rating": "Medium + AoE",
		"speed_rating": "Medium (0.90/s)",
		"targeting": "first",
	},
	# 8. blaster + laser
	"blaster+laser": {
		"name": "Pulse-Plasma Carbine",
		"is_combo": true,
		"recipe": ["blaster", "laser"],
		"merge_fee": 160,
		"role": "Smart Matrix ricochet bolts bounce 2-5x between nearby bugs, picking the strongest Piercing/Laser hit",
		"cost": 255,
		"build_time": 6.0,
		"damage": 8.6,
		"fire_rate": 2.05,
		"range": 122.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Piercing",
		"damage_type_label": "Smart Ricochet (Piercing/Laser)",
		"damage_rating": "Versatile Ricochet",
		"speed_rating": "Very High (2.05/s)",
		"targeting": "first",
		"smart_matrix": true,
		"ricochet_count": 2,
		"ricochet_ratio": 0.72,
	},
	# 9. blaster + slow
	"blaster+slow": {
		"name": "Chrono-Kinetic Suppressor",
		"is_combo": true,
		"recipe": ["blaster", "slow"],
		"merge_fee": 145,
		"role": "Piercing bursts spawn a Stasis Bubble (30% slow + flat Time Decay; grows w/ Dmg)",
		"cost": 245,
		"build_time": 6.0,
		"damage": 12.0,
		"fire_rate": 1.05,
		"range": 124.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Piercing",
		"damage_type_label": "Piercing + Chrono Stasis Bubble",
		"damage_rating": "Med + Bubble DoT",
		"speed_rating": "Medium (1.05/s)",
		"targeting": "fastest",
		"slow_pct": 0.25,
		"slow_duration": 0.50,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 5.0, 11.0, 18.0, 26.0, 36.0],
		"spawns_bubble": true,
		"bubble_duration": 3.0,
		"bubble_radius_by_level": [40.0, 45.0, 50.0, 56.0, 62.0, 68.0],
		"bubble_color": Color(0.35, 0.78, 1.0),
	},
	# 10. blaster + railgun
	"blaster+railgun": {
		"name": "Hyper-Cycle Rail Rifle",
		"is_combo": true,
		"recipe": ["blaster", "railgun"],
		"merge_fee": 310,
		"role": "2.1x faster Time Rail Rifle (260px): 78 Time + 18 Piercing + 34% slow + Decay",
		"cost": 605,
		"build_time": 8.0,
		"damage": 78.0,
		"fire_rate": 0.42,
		"range": 215.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Shock",
		"secondary_damage": 18.0,
		"secondary_damage_type": "Piercing",
		"damage_type_label": "Shock + Piercing Fast Rail",
		"strip_shield_aura_base": true,
		"damage_rating": "High + Slow/DoT",
		"speed_rating": "Medium-Low (0.42/s)",
		"targeting": "strongest",
		"slow_pct": 0.34,
		"slow_duration": 3.2,
		"decay_ticks": 3,
		"decay_flat_by_level": [16.0, 34.0, 56.0, 82.0, 114.0, 150.0],
	},
	# 11. blaster + annihilator
	"blaster+annihilator": {
		"name": "Gunship Drone Bay",
		"is_combo": true,
		"recipe": ["blaster", "annihilator"],
		"merge_fee": 240,
		"role": "Launches 3 rapid Piercing gunship drones that strafe armored packs and bosses (180% vs Juggernaut)",
		"cost": 430,
		"build_time": 7.0,
		"damage": 14.5,
		"fire_rate": 1.12,
		"range": 152.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Piercing",
		"damage_type_label": "Piercing 3x Gunship Drones",
		"damage_rating": "Very High Armored",
		"speed_rating": "3x Rapid (1.12/s)",
		"targeting": "strongest",
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 168.0,
		"drone_attack_range": 98.0,
		"drone_color": Color(0.42, 0.78, 1.0),
	},
	# 12. mortar + laser
	"mortar+laser": {
		"name": "Solar Plasma Artillery",
		"is_combo": true,
		"recipe": ["mortar", "laser"],
		"merge_fee": 145,
		"role": "Searing plasma shells explode for 25 Normal + 22 Laser and leave a 4.5s burning molten slag pool on the track",
		"cost": 275,
		"build_time": 8.0,
		"damage": 25.0,
		"fire_rate": 0.46,
		"range": 148.0,
		"min_range": 30.0,
		"splash_radius": 74.0,
		"splash_edge_ratio": 0.65,
		"damage_type": "Normal",
		"secondary_damage": 22.0,
		"secondary_damage_type": "Laser",
		"damage_type_label": "Normal + Laser Molten Slag AoE",
		"damage_rating": "Very High Burn AoE",
		"speed_rating": "Medium-Low (0.46/s)",
		"targeting": "first",
		"projectile_flight_time": 0.42,
		"spawns_slag_pool": true,
		"slag_duration": 4.5,
		"slag_radius": 58.0,
		"slag_dps_ratio": 0.42,
	},
	# 13. mortar + slow
	"mortar+slow": {
		"name": "Cryo-Cluster Bombard",
		"is_combo": true,
		"recipe": ["mortar", "slow"],
		"merge_fee": 155,
		"role": "Lobs shells exploding for 20 Normal splash + leaving a large 34% Slow Status Bubble",
		"cost": 275,
		"build_time": 8.0,
		"damage": 20.0,
		"fire_rate": 0.26,
		"range": 145.0,
		"min_range": 50.0,
		"splash_radius": 70.0,
		"splash_edge_ratio": 0.58,
		"damage_type": "Normal",
		"damage_type_label": "Normal Splash + Time Slow Bubble",
		"damage_rating": "Med AoE + DoT",
		"speed_rating": "Slow (0.26/s)",
		"targeting": "first",
		"projectile_flight_time": 0.52,
		"slow_pct": 0.28,
		"slow_duration": 0.60,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 5.0, 12.0, 20.0, 29.0, 40.0],
		"spawns_bubble": true,
		"bubble_duration": 4.0,
		"bubble_radius_by_level": [54.0, 60.0, 66.0, 73.0, 80.0, 88.0],
		"bubble_color": Color(0.28, 0.94, 0.78),
	},
	# 14. mortar + railgun
	"mortar+railgun": {
		"name": "Orbital Temporal Howitzer",
		"is_combo": true,
		"recipe": ["mortar", "railgun"],
		"merge_fee": 295,
		"role": "285px cross-map orbital strike (no blind spot): 135 Time center + 52 Normal splash (84px) + 36% slow + Decay",
		"cost": 630,
		"build_time": 10.0,
		"damage": 135.0,
		"fire_rate": 0.27,
		"range": 230.0,
		"min_range": 0.0,
		"splash_radius": 84.0,
		"splash_edge_ratio": 0.58,
		"damage_type": "Shock",
		"secondary_damage": 52.0,
		"secondary_damage_type": "Normal",
		"direct_primary_only": true,
		"damage_type_label": "Shock Center + Normal Splash",
		"strip_shield_aura_base": true,
		"damage_rating": "Very High + AoE Slow",
		"speed_rating": "Low (0.27/s)",
		"targeting": "strongest",
		"projectile_flight_time": 0.56,
		"slow_pct": 0.36,
		"slow_duration": 4.0,
		"decay_ticks": 3,
		"decay_flat_by_level": [20.0, 40.0, 66.0, 96.0, 134.0, 180.0],
	},
	# 15. mortar + annihilator
	"mortar+annihilator": {
		"name": "Bomber Drone Bay",
		"is_combo": true,
		"recipe": ["mortar", "annihilator"],
		"merge_fee": 250,
		"role": "Launches 3 heavy Normal bomber drones dropping 58px explosive canisters straight onto bug packs",
		"cost": 455,
		"build_time": 9.0,
		"damage": 24.0,
		"fire_rate": 0.56,
		"range": 162.0,
		"min_range": 0.0,
		"splash_radius": 58.0,
		"splash_edge_ratio": 0.64,
		"damage_type": "Normal",
		"damage_type_label": "Normal 3x Bomber Drones (58px AoE)",
		"damage_rating": "Very High Bomb AoE",
		"speed_rating": "3x Bombers (0.56/s)",
		"targeting": "first",
		"projectile_flight_time": 0.28,
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 138.0,
		"drone_attack_range": 86.0,
		"drone_color": Color(1.0, 0.52, 0.18),
	},
	# 16. laser + slow
	"laser+slow": {
		"name": "Stasis Bubble Projector",
		"is_combo": true,
		"recipe": ["laser", "slow"],
		"merge_fee": 155,
		"role": "Fires ionized Laser pulse spawning an AoE Slow Status Bubble w/ burning thermal ticks",
		"cost": 260,
		"build_time": 6.5,
		"damage": 14.0,
		"fire_rate": 0.85,
		"range": 125.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Laser",
		"damage_type_label": "Laser + Ionized Slow Bubble",
		"damage_rating": "Med + Burn Bubble",
		"speed_rating": "Medium (0.85/s)",
		"targeting": "first",
		"slow_pct": 0.25,
		"slow_duration": 0.50,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 5.0, 10.0, 17.0, 25.0, 35.0],
		"spawns_bubble": true,
		"bubble_duration": 3.2,
		"bubble_radius_by_level": [45.0, 50.0, 55.0, 61.0, 67.0, 73.0],
		"bubble_burn_dps": 5.0,
		"bubble_color": Color(0.75, 0.55, 1.0),
	},
	# 17. laser + railgun
	"laser+railgun": {
		"name": "Chrono-Lance Thermal Beam",
		"is_combo": true,
		"recipe": ["laser", "railgun"],
		"merge_fee": 320,
		"role": "290px dual-spectrum lance: 50 Laser + 34 Time impact + 35% slow + Decay (punishes Mutated & Reflective!)",
		"cost": 620,
		"build_time": 8.5,
		"damage": 50.0,
		"fire_rate": 0.46,
		"range": 235.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Laser",
		"secondary_damage": 34.0,
		"secondary_damage_type": "Shock",
		"damage_type_label": "Laser + Shock Long Lance",
		"strip_shield_aura_base": true,
		"damage_rating": "High Dual-Spectrum",
		"speed_rating": "Medium-Low (0.46/s)",
		"targeting": "first",
		"slow_pct": 0.35,
		"slow_duration": 3.5,
		"decay_ticks": 3,
		"decay_flat_by_level": [16.0, 34.0, 56.0, 84.0, 118.0, 155.0],
	},
	# 18. laser + annihilator
	"laser+annihilator": {
		"name": "Laser Sweeper Bay",
		"is_combo": true,
		"recipe": ["laser", "annihilator"],
		"merge_fee": 250,
		"role": "Launches 3 Laser cutting drones that sweep lanes and shred armor (+10%/stack, max 3 stacks)",
		"cost": 440,
		"build_time": 7.5,
		"damage": 11.0,
		"fire_rate": 1.05,
		"range": 156.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Laser",
		"secondary_damage": 6.5,
		"secondary_damage_type": "Piercing",
		"damage_type_label": "Laser 3x Sweeper Drones + Armor Melt",
		"damage_rating": "High Boss & Colossus",
		"speed_rating": "3x Sweepers (1.05/s)",
		"targeting": "strongest",
		"armor_shred_pct": 0.10,
		"armor_shred_max_stacks": 3,
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 158.0,
		"drone_attack_range": 98.0,
		"drone_color": Color(0.95, 0.34, 0.92),
	},
	# 19. slow + railgun
	"slow+railgun": {
		"name": "Absolute Zero Chrono-Cannon",
		"is_combo": true,
		"recipe": ["slow", "railgun"],
		"merge_fee": 330,
		"role": "330px Temporal Rail: heavy single-target Decay + wide 40% Slow Bubble w/ ambient AoE Decay",
		"cost": 620,
		"build_time": 8.5,
		"damage": 105.0,
		"fire_rate": 0.22,
		"range": 245.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Shock",
		"damage_type_label": "Shock Sniper + Stasis Bubble",
		"strip_shield_aura_base": true,
		"damage_rating": "High + Wide Bubble",
		"speed_rating": "Slow (0.22/s)",
		"targeting": "strongest",
		"slow_pct": 0.40,
		"slow_duration": 0.80,
		"decay_ticks": 3,
		"decay_flat_by_level": [18.0, 34.0, 56.0, 82.0, 114.0, 155.0],
		"bubble_decay_flat_by_level": [0.0, 8.0, 16.0, 26.0, 38.0, 54.0],
		"spawns_bubble": true,
		"bubble_duration": 4.5,
		"bubble_radius_by_level": [60.0, 66.0, 73.0, 80.0, 88.0, 96.0],
		"bubble_color": Color(0.55, 0.72, 1.0),
	},
	# 20. slow + annihilator
	"slow+annihilator": {
		"name": "Stasis Patrol Bay",
		"is_combo": true,
		"recipe": ["slow", "annihilator"],
		"merge_fee": 215,
		"role": "Launches 3 Time stasis drones that drop localized Stasis Lock Bubbles (30% slow + Time Decay) onto packs",
		"cost": 440,
		"build_time": 7.5,
		"damage": 16.0,
		"fire_rate": 0.72,
		"range": 160.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Time",
		"damage_type_label": "Time 3x Stasis Patrol Drones",
		"damage_rating": "High Control + Decay",
		"speed_rating": "3x Patrol (0.72/s)",
		"targeting": "strongest",
		"slow_pct": 0.30,
		"slow_duration": 0.65,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 6.0, 13.0, 21.0, 30.0, 42.0],
		"spawns_bubble": true,
		"bubble_duration": 3.6,
		"bubble_radius_by_level": [44.0, 49.0, 54.0, 60.0, 66.0, 72.0],
		"bubble_color": Color(0.45, 0.85, 1.0),
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 146.0,
		"drone_attack_range": 96.0,
		"drone_color": Color(0.38, 0.92, 1.0),
	},
	# 21. railgun + annihilator
	"railgun+annihilator": {
		"name": "EMP Spotter Drone Bay",
		"is_combo": true,
		"recipe": ["railgun", "annihilator"],
		"merge_fee": 450,
		"role": "Launches 3 high-voltage Shock EMP interceptor drones that pierce Conduit Shields and fry Reflective shells",
		"cost": 820,
		"build_time": 9.5,
		"damage": 26.0,
		"fire_rate": 0.58,
		"range": 225.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Shock",
		"secondary_damage": 10.0,
		"secondary_damage_type": "Piercing",
		"damage_type_label": "Shock 3x EMP Spotter Drones",
		"strip_shield_aura_base": true,
		"pierce_count": 2,
		"damage_rating": "Apex Shield-Buster Wing",
		"speed_rating": "3x EMP (0.58/s)",
		"targeting": "strongest",
		"slow_pct": 0.34,
		"slow_duration": 3.5,
		"decay_ticks": 3,
		"decay_flat_by_level": [14.0, 28.0, 46.0, 68.0, 96.0, 130.0],
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 168.0,
		"drone_attack_range": 112.0,
		"drone_color": Color(0.34, 0.96, 1.0),
	},

	# =========================================================================
	# === 7 COMMAND RELAY COMBINATIONS (v3.2 Tactical Support Ecosystem) ===
	# =========================================================================

	# 22. relay + relay
	"relay+relay": {
		"name": "Chrono-Command Nexus",
		"is_combo": true,
		"recipe": ["relay", "relay"],
		"merge_fee": 150,
		"role": "Master support hub: strong rate, damage, and range auras, shared Cloak detection, and cheaper nearby upgrades",
		"cost": 590,
		"build_time": 8.0,
		"damage": 0.0,
		"fire_rate": 0.0,
		"range": 135.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Support",
		"damage_type_label": "Master Aura (+40% Rate / +38% Dmg / -10% Cost)",
		"damage_rating": "Apex Support",
		"speed_rating": "Passive Aura",
		"targeting": "first",
		"is_support_only": true,
		"is_relay": true,
		"aura_rate_by_level": [0.12, 0.17, 0.22, 0.28, 0.34, 0.40],
		"aura_dmg_by_level": [0.10, 0.15, 0.20, 0.26, 0.32, 0.38],
		"aura_range_by_level": [0.10, 0.13, 0.17, 0.21, 0.24, 0.28],
		"aura_camo_grant": true,
		"aura_discount_pct": 0.10,
	},
	# 23. blaster + relay
	"blaster+relay": {
		"name": "Fire-Control Turret",
		"is_combo": true,
		"recipe": ["blaster", "relay"],
		"merge_fee": 155,
		"role": "Rapid 14 Piercing gun + Fire-Rate aura (+12..34% attack speed to all linked allies!)",
		"cost": 465,
		"build_time": 7.0,
		"damage": 14.0,
		"fire_rate": 1.85,
		"range": 132.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Piercing",
		"damage_type_label": "Piercing + Fire-Rate Aura",
		"damage_rating": "High + Speed Hub",
		"speed_rating": "Very High (1.85/s)",
		"targeting": "first",
		"is_relay": true,
		"aura_rate_by_level": [0.12, 0.16, 0.20, 0.24, 0.29, 0.34],
		"aura_camo_min_range_lv": 2,
	},
	# 24. mortar + relay
	"mortar+relay": {
		"name": "Artillery Spotter Hub",
		"is_combo": true,
		"recipe": ["mortar", "relay"],
		"merge_fee": 155,
		"role": "Fires 28 Normal spotter shells that paint hit targets (+25..35% damage taken from ALL towers!) + boosts linked Splash & Range",
		"cost": 485,
		"build_time": 8.0,
		"damage": 28.0,
		"fire_rate": 0.44,
		"range": 162.0,
		"min_range": 30.0,
		"splash_radius": 74.0,
		"splash_edge_ratio": 0.64,
		"damage_type": "Normal",
		"damage_type_label": "Normal Target-Paint + Splash/Range Aura",
		"damage_rating": "High AoE + Target Mark",
		"speed_rating": "Low (0.44/s)",
		"targeting": "first",
		"projectile_flight_time": 0.48,
		"is_relay": true,
		"target_mark_pct": 0.25,
		"target_mark_dur": 5.5,
		"aura_splash_by_level": [0.15, 0.17, 0.19, 0.21, 0.23, 0.25],
		"aura_range_by_level": [0.10, 0.12, 0.14, 0.16, 0.18, 0.20],
		"aura_camo_min_range_lv": 2,
	},
	# 25. laser + relay
	"laser+relay": {
		"name": "Prismatic Holo-Beacon",
		"is_combo": true,
		"recipe": ["laser", "relay"],
		"merge_fee": 160,
		"role": "Shield-stripping Laser beam with shared Cloak detection and ally damage aura",
		"cost": 480,
		"build_time": 7.0,
		"damage": 9.2,
		"fire_rate": 2.35,
		"range": 135.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Laser",
		"damage_type_label": "Laser + Shared Camo & Dmg Aura",
		"damage_rating": "High + Camo Hub",
		"speed_rating": "Very High (2.35/s)",
		"targeting": "first",
		"is_relay": true,
		"strip_shield_aura_base": true,
		"reveals_cloaked_on_hit": true,
		"aura_camo_grant": true,
		"aura_dmg_by_level": [0.10, 0.14, 0.18, 0.22, 0.27, 0.32],
	},
	# 26. slow + relay
	"slow+relay": {
		"name": "Temporal Lock Array",
		"is_combo": true,
		"recipe": ["slow", "relay"],
		"merge_fee": 160,
		"role": "360-degree Ability-Jamming Chrono Field silencing alien blinks, rewinds, regen & frost while boosting linked fire speed +15..32%!",
		"cost": 480,
		"build_time": 7.5,
		"damage": 0.0,
		"fire_rate": 0.44,
		"range": 140.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Time",
		"damage_type_label": "Radial Ability-Jammer + Ally Haste Aura",
		"damage_rating": "0..46/s Ability Lock",
		"speed_rating": "Slow (0.44/s)",
		"targeting": "first",
		"is_relay": true,
		"slow_pct": 0.28,
		"slow_duration": 3.00,
		"decay_ticks": 3,
		"decay_flat_by_level": [0.0, 6.0, 13.0, 22.0, 32.0, 46.0],
		"radial_time_wave": true,
		"wave_duration": 1.40,
		"jams_enemy_abilities": true,
		"jam_duration": 4.0,
		"spawns_bubble": false,
		"bubble_duration": 3.8,
		"bubble_radius_by_level": [50.0, 56.0, 62.0, 68.0, 75.0, 82.0],
		"bubble_anti_regen_base": true,
		"bubble_color": Color(0.32, 0.96, 0.88),
		"aura_rate_by_level": [0.15, 0.18, 0.21, 0.24, 0.28, 0.32],
		"aura_camo_min_range_lv": 2,
	},
	# 27. railgun + relay
	"railgun+relay": {
		"name": "Orbital Uplink Array",
		"is_combo": true,
		"recipe": ["railgun", "relay"],
		"merge_fee": 300,
		"role": "310px Time Rail tagging bosses (+20% dmg taken from ALL towers!) + huge Range aura (+20..35%)!",
		"cost": 895,
		"build_time": 9.0,
		"damage": 115.0,
		"fire_rate": 0.28,
		"range": 240.0,
		"aura_radius": 175.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Shock",
		"damage_type_label": "Shock Sniper + Boss Mark & Range Aura",
		"strip_shield_aura_base": true,
		"damage_rating": "Very High + Boss Mark",
		"speed_rating": "Slow (0.28/s)",
		"targeting": "strongest",
		"is_relay": true,
		"slow_pct": 0.36,
		"slow_duration": 4.0,
		"decay_ticks": 3,
		"decay_flat_by_level": [18.0, 38.0, 62.0, 92.0, 128.0, 170.0],
		"boss_mark_pct": 0.20,
		"boss_mark_dur": 5.5,
		"aura_range_by_level": [0.20, 0.23, 0.26, 0.29, 0.32, 0.35],
		"aura_camo_min_range_lv": 2,
	},
	# 28. annihilator + relay
	"annihilator+relay": {
		"name": "Mobile Command Bay",
		"is_combo": true,
		"recipe": ["annihilator", "relay"],
		"merge_fee": 240,
		"role": "Launches 3 Mobile Relay drones that boost nearby towers' speed & damage as they fly, thaw frozen turrets, and salvage extra cash from kills!",
		"cost": 700,
		"build_time": 8.5,
		"damage": 16.5,
		"fire_rate": 0.86,
		"range": 170.0,
		"min_range": 0.0,
		"splash_radius": 0.0,
		"splash_edge_ratio": 1.0,
		"damage_type": "Normal",
		"damage_type_label": "Normal 3x Mobile Relay + Salvage Drones",
		"damage_rating": "Support + Mobile Buff",
		"speed_rating": "3x Relays (0.86/s)",
		"targeting": "strongest",
		"is_relay": true,
		"is_drone_bay": true,
		"drone_count": 3,
		"drone_speed": 152.0,
		"drone_attack_range": 100.0,
		"drone_color": Color(0.32, 1.0, 0.78),
		"drone_mobile_relay": true,
		"drone_relay_radius": 82.0,
		"drone_salvage_cash": 5,
		"aura_dmg_by_level": [0.12, 0.16, 0.20, 0.24, 0.28, 0.34],
		"aura_rate_by_level": [0.10, 0.13, 0.16, 0.20, 0.24, 0.28],
		"aura_armor_pen_pct": 0.20,
		"aura_camo_min_range_lv": 2,
	},
}

const TOWER_UPGRADE_MAX_LEVEL: int = 5

# Part 4: BTD6-style Active Tower Abilities (clicked from the bottom Active Ability Bar!)
const ACTIVE_TOWER_ABILITIES: Dictionary = {
	"annihilator+annihilator": {
		"name": "Scramble Swarm",
		"short": "SWARM",
		"cooldown": 35.0,
		"duration": 10.0,
		"color": Color(1.0, 0.78, 0.24),
		"desc": "Launches +6 extra Carrier Drones (6 -> 12 drones!) for 10s.",
	},
	"slow+relay": {
		"name": "System Jammer",
		"short": "JAMMER",
		"cooldown": 30.0,
		"duration": 8.0,
		"color": Color(0.72, 0.40, 1.0),
		"desc": "Map-wide 8s EMP silence jamming all alien blinks, rewinds, regen, frost, and Conduit Shields!",
	},
	"relay+relay": {
		"name": "Emergency Overdrive",
		"short": "SURGE",
		"cooldown": 32.0,
		"duration": 8.0,
		"color": Color(0.32, 0.98, 0.88),
		"desc": "Surges all towers within link range (+40% fire speed, +15% damage) for 8s!",
	},
	"annihilator+relay": {
		"name": "Salvage Sweep",
		"short": "SALVAGE",
		"cooldown": 30.0,
		"duration": 0.0,
		"color": Color(0.36, 1.0, 0.64),
		"desc": "Drones haul instant bonus salvage cash (+$250..$450) and thaw every frozen tower!",
	},
	"mortar+relay": {
		"name": "Target Paint Barrage",
		"short": "PAINT",
		"cooldown": 28.0,
		"duration": 6.0,
		"color": Color(1.0, 0.48, 0.22),
		"desc": "Drops an explosive carpet strike on the densest pack, marking hit bugs +35% damage taken for 6s!",
	},
}
const TOWER_UPGRADE_COSTS: Array[int] = [60, 95, 145, 220, 330] # Baseline fallback ($90 Blaster)
const TOWER_UPGRADE_BASE_COSTS: Array[int] = [30, 50, 80, 120, 175]
const TOWER_UPGRADE_COST_RATIOS: Array[float] = [0.35, 0.55, 0.85, 1.25, 1.80]
const TOWER_RANGE_UPGRADE_COSTS: Array[int] = [75, 160, 320, 440, 580] # Range Lv 1..5 baseline
const TOWER_RANGE_EXTRA_RATIOS: Array[float] = [0.15, 0.25, 0.40, 0.55, 0.70]
const TOWER_UPGRADE_BUILD_TIMES: Array[float] = [3.0, 4.0, 5.0, 6.0, 7.0]
const TOWER_DAMAGE_TOTAL_BONUSES: Array[float] = [0.0, 0.20, 0.45, 0.78, 1.15, 1.60] # Trimmed stat-stick curve (2.60x at Lv5) so named tower abilities carry the real power spike
const TOWER_DAMAGE_PER_LEVEL: float = 0.25 # Legacy fallback constant
const TOWER_RANGE_TOTAL_BONUSES: Array[float] = [0.0, 0.25, 0.55, 0.90, 1.10, 1.25] # Snappy Lv1-3 for short-range towers, capped late-game so ranges don't exceed map
const TOWER_RANGE_PER_LEVEL: float = 0.25 # Legacy fallback constant
const MAX_TOWER_EFFECTIVE_RANGE: float = 340.0 # Hard cap so no sniper/relay stack covers more than the whole battlefield
const MAX_TOWER_SLOW_PCT: float = 0.40 # Hard cap so tower slows never drop enemy speed below 60% (no perma-stall!)
const TOWER_FIRE_RATE_TOTAL_BONUSES: Array[float] = [0.0, 0.14, 0.30, 0.48, 0.68, 0.90] # Trimmed stat-stick curve (1.90x at Lv5) so named rapid/ricochet abilities carry tempo
const TOWER_FIRE_RATE_PER_LEVEL: float = 0.15
const TOWER_SELL_REFUND_RATIO: float = 0.5 # LOCKED 50% refund

# =========================================================================
# === BTD5-STYLE TIER-4 MILESTONE PERKS & TIER-5 APEX OVERDRIVE (ALL 28) ==
# =========================================================================
# Unlocked directly on any Combined Tower (apex_tier 0 -> 1 -> 2).
# Massive aspirational save-up targets that transform combat mechanics & visuals!
const COMBO_EVOLUTIONS: Dictionary = {
	"blaster+blaster": {
		"t4": {
			"name": "Hyper-Rotary Shred",
			"cost": 1250,
			"build_time": 5.0,
			"desc": "Faster fire rate, heavier hits, and shots ricochet to a nearby target.",
			"mods": {"rate_mult": 1.30, "dmg_mult": 1.25, "ricochet_count": 1, "ricochet_ratio": 0.55},
		},
		"t5": {
			"name": "Storm-Wall Gatling",
			"cost": 3800,
			"build_time": 7.5,
			"desc": "Apex: Blazing fire rate, double ricochets, heavy Armor-Crack, and pierces Shield Auras.",
			"mods": {"rate_mult": 1.65, "dmg_mult": 1.70, "ricochet_count": 2, "ricochet_ratio": 0.70, "armor_crack_mult_add": 0.30, "strip_shield_aura": true},
		},
	},
	"mortar+mortar": {
		"t4": {
			"name": "Cluster Saturation",
			"cost": 1400,
			"build_time": 5.5,
			"desc": "Drops 5 MIRV sub-shells with wider blasts, higher damage, and a short stun.",
			"mods": {"dmg_mult": 1.35, "bonus_mirv_subshells": 2, "splash_mult": 1.20, "stun_duration": 0.45},
		},
		"t5": {
			"name": "Carpet-Bomb Citadel",
			"cost": 4200,
			"build_time": 8.0,
			"desc": "Apex: Drops 7 MIRV sub-shells with huge splash, faster shells, and a shockwave stun.",
			"mods": {"dmg_mult": 1.95, "rate_mult": 1.30, "bonus_mirv_subshells": 4, "splash_mult": 1.35, "stun_duration": 0.85},
		},
	},
	"laser+laser": {
		"t4": {
			"name": "Tri-Prism Refraction",
			"cost": 1350,
			"build_time": 5.0,
			"desc": "Beam chains to 3 nearby targets, ramps higher, and reveals Cloaked aliens.",
			"mods": {"dmg_mult": 1.30, "bonus_refract_targets": 2, "refract_radius_add": 28.0, "refract_ratio_add": 0.15, "ramp_max_add": 3, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Solaris Hyper-Prism",
			"cost": 4100,
			"build_time": 7.5,
			"desc": "Apex: Chains to 5 targets, burns much hotter, and triggers a Slag Nova burst on kill.",
			"mods": {"dmg_mult": 1.95, "rate_mult": 1.30, "bonus_refract_targets": 4, "refract_radius_add": 48.0, "refract_ratio_add": 0.35, "ramp_max_add": 5, "reveals_cloaked": true, "slag_nova_dmg": 120.0},
		},
	},
	"slow+slow": {
		"t4": {
			"name": "Event-Horizon Field",
			"cost": 1300,
			"build_time": 5.0,
			"desc": "Wider, longer bubbles with stronger Slow (up to 40% cap) and Decay that stop healing.",
			"mods": {"bubble_radius_mult": 1.25, "bubble_duration_add": 1.5, "bubble_slow_add": 0.05, "decay_mult": 1.50, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Temporal Vortex Engine",
			"cost": 4000,
			"build_time": 7.5,
			"desc": "Apex: Massive Chrono Bubbles hit the 40% slow cap with heavy Entropy Decay and regen block.",
			"mods": {"bubble_radius_mult": 1.40, "bubble_duration_add": 2.6, "bubble_slow_add": 0.08, "decay_mult": 2.65, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
	},
	"railgun+railgun": {
		"t4": {
			"name": "Sub-Atomic Accelerator",
			"cost": 2400,
			"build_time": 6.0,
			"desc": "Pierces 5 lined-up enemies with stronger Decay and ignores Conduit Shield Auras.",
			"mods": {"dmg_mult": 1.40, "decay_mult": 1.45, "range_mult": 1.12, "bonus_pierce": 2, "strip_shield_aura": true},
		},
		"t5": {
			"name": "Rift-Tear Supercollider",
			"cost": 7400,
			"build_time": 8.5,
			"desc": "Apex: Pierces 8 enemies with massive damage, heavy Decay, and a temporal stun.",
			"mods": {"dmg_mult": 2.20, "rate_mult": 1.45, "decay_mult": 2.20, "range_mult": 1.22, "bonus_pierce": 5, "stun_duration": 0.60, "strip_shield_aura": true},
		},
	},
	"annihilator+annihilator": {
		"t4": {
			"name": "Tungsten Hyper-Sabot",
			"cost": 2100,
			"build_time": 5.5,
			"desc": "Much stronger hits, brutal opening shot, faster reload, and ignores Shield Auras.",
			"mods": {"dmg_mult": 1.40, "rate_mult": 1.15, "opener_bonus_add": 0.35, "strip_shield_aura": true},
		},
		"t5": {
			"name": "Dreadnought Obliterator",
			"cost": 6600,
			"build_time": 8.0,
			"desc": "Apex: Massive damage, pierces 2 bosses, and executes critically wounded targets.",
			"mods": {"dmg_mult": 2.25, "rate_mult": 1.35, "opener_bonus_add": 0.60, "bonus_pierce": 1, "execute_hp_pct": 0.08, "strip_shield_aura": true},
		},
	},
	"blaster+mortar": {
		"t4": {
			"name": "Proximity Shrapnel Storm",
			"cost": 1300,
			"build_time": 5.0,
			"desc": "Harder hits, wider shrapnel blasts, faster fire, and reveals Cloaked Stalkers.",
			"mods": {"dmg_mult": 1.35, "rate_mult": 1.20, "splash_mult": 1.25, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Sky-Shredder Flak Fortress",
			"cost": 3900,
			"build_time": 7.5,
			"desc": "Apex: Huge flak blasts with 3 extra sub-bursts, high fire rate, and shockwave stun.",
			"mods": {"dmg_mult": 2.00, "rate_mult": 1.50, "splash_mult": 1.40, "bonus_mirv_subshells": 3, "stun_duration": 0.55, "reveals_cloaked": true},
		},
	},
	"blaster+laser": {
		"t4": {
			"name": "Phase-Adaptive Repeater",
			"cost": 1350,
			"build_time": 5.0,
			"desc": "Stronger, faster adaptive fire that bounces to an extra target and reveals Cloaked.",
			"mods": {"dmg_mult": 1.35, "rate_mult": 1.22, "ricochet_count": 1, "ricochet_ratio": 0.60, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Omni-Matrix Annihilator",
			"cost": 4300,
			"build_time": 7.5,
			"desc": "Apex: Rapid adaptive fire with 3 smart ricochets that ignores Conduit Shield Auras.",
			"mods": {"dmg_mult": 2.05, "rate_mult": 1.55, "ricochet_count": 3, "ricochet_ratio": 0.75, "reveals_cloaked": true, "strip_shield_aura": true},
		},
	},
	"blaster+slow": {
		"t4": {
			"name": "Cryo-Lock Interceptor",
			"cost": 1250,
			"build_time": 5.0,
			"desc": "Heavier rounds, wider Stasis Bubbles, stops healing, and reveals Cloaked.",
			"mods": {"dmg_mult": 1.35, "bubble_radius_mult": 1.20, "bubble_slow_add": 0.05, "decay_mult": 1.40, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Zero-Vector Lockdown",
			"cost": 3800,
			"build_time": 7.5,
			"desc": "Apex: Fast twin ricochets paired with max-cap Chrono Bubbles that shut down healing.",
			"mods": {"dmg_mult": 2.00, "rate_mult": 1.45, "ricochet_count": 2, "ricochet_ratio": 0.65, "bubble_radius_mult": 1.35, "bubble_slow_add": 0.10, "decay_mult": 2.25, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
	},
	"blaster+railgun": {
		"t4": {
			"name": "Overclocked Rail Carbine",
			"cost": 1850,
			"build_time": 5.5,
			"desc": "Faster rail volleys that pierce 2 targets and strip Conduit Shield Auras.",
			"mods": {"dmg_mult": 1.30, "rate_mult": 1.35, "bonus_pierce": 1, "decay_mult": 1.35, "strip_shield_aura": true},
		},
		"t5": {
			"name": "Chrono-Valkyrie Autocannon",
			"cost": 5800,
			"build_time": 8.0,
			"desc": "Apex: Blistering rail autocannon that pierces 4 targets with doubled Decay and extra reach.",
			"mods": {"dmg_mult": 1.95, "rate_mult": 1.85, "range_mult": 1.20, "bonus_pierce": 3, "decay_mult": 2.00, "strip_shield_aura": true},
		},
	},
	"blaster+annihilator": {
		"t4": {
			"name": "Depleted-Core Vulcan",
			"cost": 1700,
			"build_time": 5.5,
			"desc": "Harder, faster autocannon shots that bounce heavy shrapnel to a second target.",
			"mods": {"dmg_mult": 1.40, "rate_mult": 1.25, "ricochet_count": 1, "ricochet_ratio": 0.55},
		},
		"t5": {
			"name": "Titan-Reaper Autocannon",
			"cost": 5400,
			"build_time": 8.0,
			"desc": "Apex: High-speed heavy cannon with 2 ricochets that shreds armor and pierces shields.",
			"mods": {"dmg_mult": 1.80, "rate_mult": 1.38, "ricochet_count": 2, "ricochet_ratio": 0.50, "bonus_shred_stacks": 2, "strip_shield_aura": true},
		},
	},
	"mortar+laser": {
		"t4": {
			"name": "Supernova Shelling",
			"cost": 1400,
			"build_time": 5.0,
			"desc": "Hotter, wider plasma blasts that stop Bio-Mender healing and reveal Cloaked.",
			"mods": {"dmg_mult": 1.40, "splash_mult": 1.22, "reveals_cloaked": true, "bubble_anti_regen": true},
		},
		"t5": {
			"name": "Helios Orbital Barrage",
			"cost": 4300,
			"build_time": 7.5,
			"desc": "Apex: Rapid solar shells with 3 sub-blasts that detonate a Slag Nova on kill.",
			"mods": {"dmg_mult": 2.10, "rate_mult": 1.45, "splash_mult": 1.35, "bonus_mirv_subshells": 3, "slag_nova_dmg": 160.0, "reveals_cloaked": true},
		},
	},
	"mortar+slow": {
		"t4": {
			"name": "Glacial Quake Shells",
			"cost": 1350,
			"build_time": 5.0,
			"desc": "Bigger Cryo Bubbles with heavier blasts, a brief stagger, and healing block.",
			"mods": {"dmg_mult": 1.35, "bubble_radius_mult": 1.25, "bubble_duration_add": 1.2, "bubble_slow_add": 0.06, "stun_duration": 0.45, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Permafrost Cataclysm",
			"cost": 4200,
			"build_time": 7.5,
			"desc": "Apex: Massive freezing quakes with a 0.75s stagger, 40% cap bubbles, and heavy Decay.",
			"mods": {"dmg_mult": 2.05, "rate_mult": 1.30, "bubble_radius_mult": 1.40, "bubble_duration_add": 2.5, "bubble_slow_add": 0.12, "decay_mult": 2.35, "stun_duration": 0.75, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
	},
	"mortar+railgun": {
		"t4": {
			"name": "Stratospheric Gravity Bomb",
			"cost": 1950,
			"build_time": 6.0,
			"desc": "Bigger gravity blasts with stronger Decay and a heavy shockwave stun.",
			"mods": {"dmg_mult": 1.40, "splash_mult": 1.25, "decay_mult": 1.40, "stun_duration": 0.65, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Orbital Singularity Strike",
			"cost": 6200,
			"build_time": 8.0,
			"desc": "Apex: Faster gravity bombardment with 4 MIRV sub-bombs, long stun, and shield bypass.",
			"mods": {"dmg_mult": 2.20, "rate_mult": 1.40, "splash_mult": 1.40, "bonus_mirv_subshells": 4, "decay_mult": 2.10, "stun_duration": 1.10, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"mortar+annihilator": {
		"t4": {
			"name": "Bunker-Buster Tandem Warhead",
			"cost": 1750,
			"build_time": 5.5,
			"desc": "Heavier direct and splash blasts with a short stun and armor shred.",
			"mods": {"dmg_mult": 1.45, "splash_mult": 1.25, "stun_duration": 0.50, "bonus_shred_stacks": 2, "strip_shield_aura": true},
		},
		"t5": {
			"name": "Siegebreaker Doomsday Cannon",
			"cost": 5600,
			"build_time": 8.0,
			"desc": "Apex: Huge armor-piercing barrage with 3 sub-shells, heavy stun, and Slag Nova bursts.",
			"mods": {"dmg_mult": 2.25, "rate_mult": 1.40, "splash_mult": 1.40, "bonus_mirv_subshells": 3, "stun_duration": 0.90, "bonus_shred_stacks": 3, "slag_nova_dmg": 220.0, "strip_shield_aura": true},
		},
	},
	"laser+slow": {
		"t4": {
			"name": "Ionized Inferno Dome",
			"cost": 1350,
			"build_time": 5.0,
			"desc": "Wider, hotter thermal bubbles that stop Bio-Mender regen and reveal Cloaked.",
			"mods": {"dmg_mult": 1.35, "bubble_burn_mult": 2.20, "bubble_radius_mult": 1.25, "bubble_duration_add": 1.4, "decay_mult": 1.40, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Chromatic Nova Projector",
			"cost": 4100,
			"build_time": 7.5,
			"desc": "Apex: Blistering thermal Chrono bubbles, chained beams, and Slag Nova bursts on kill.",
			"mods": {"dmg_mult": 1.95, "rate_mult": 1.35, "bubble_burn_mult": 4.20, "bubble_radius_mult": 1.40, "bubble_duration_add": 2.4, "decay_mult": 2.30, "bonus_refract_targets": 2, "refract_radius_add": 80.0, "refract_ratio_add": 0.55, "slag_nova_dmg": 160.0, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
	},
	"laser+railgun": {
		"t4": {
			"name": "Focused Ion Rail-Lance",
			"cost": 1900,
			"build_time": 5.5,
			"desc": "Pierces 3 enemies along the lance with stronger Decay and reveals Cloaked.",
			"mods": {"dmg_mult": 1.40, "range_mult": 1.12, "bonus_pierce": 2, "decay_mult": 1.45, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Starfire Chrono-Lance",
			"cost": 6000,
			"build_time": 8.0,
			"desc": "Apex: Pierces 5 enemies, chains 2 prism arcs, and ignores Conduit Shield Auras.",
			"mods": {"dmg_mult": 2.15, "rate_mult": 1.50, "range_mult": 1.22, "bonus_pierce": 4, "decay_mult": 2.15, "bonus_refract_targets": 2, "refract_radius_add": 85.0, "refract_ratio_add": 0.60, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"laser+annihilator": {
		"t4": {
			"name": "Core-Meltdown Shredder",
			"cost": 1750,
			"build_time": 5.5,
			"desc": "Stacks Armor Shred up to 5 times for huge team damage and slows Bio-Mender regen.",
			"mods": {"dmg_mult": 1.35, "rate_mult": 1.18, "bonus_shred_stacks": 2, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Slag-Nova Crucible",
			"cost": 5600,
			"build_time": 8.0,
			"desc": "Apex: Stacks 7 Armor Shreds and makes shredded targets explode in a massive Slag Nova.",
			"mods": {"dmg_mult": 2.05, "rate_mult": 1.40, "bonus_shred_stacks": 4, "slag_nova_dmg": 340.0, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"slow+railgun": {
		"t4": {
			"name": "Deep-Freeze Chrono Sniper",
			"cost": 1950,
			"build_time": 6.0,
			"desc": "Wider Absolute Bubbles that hit the 40% slow cap, pierce 2 targets, and stop healing.",
			"mods": {"dmg_mult": 1.40, "bubble_radius_mult": 1.25, "bubble_duration_add": 1.6, "bubble_slow_add": 0.05, "decay_mult": 1.45, "bonus_pierce": 1, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Zero-Kelvin Singularity Rail",
			"cost": 6300,
			"build_time": 8.0,
			"desc": "Apex: Pierces 3 targets, spawns giant max-cap Decay Bubbles, and adds a 0.6s stagger.",
			"mods": {"dmg_mult": 2.15, "rate_mult": 1.45, "bubble_radius_mult": 1.42, "bubble_duration_add": 2.8, "bubble_slow_add": 0.08, "decay_mult": 2.40, "bonus_pierce": 2, "stun_duration": 0.60, "bubble_anti_regen": true, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"slow+annihilator": {
		"t4": {
			"name": "Graviton Anchor Breaker",
			"cost": 1700,
			"build_time": 5.5,
			"desc": "Harder boss hits, wider Lock Bubbles, stops healing, and ignores Shield Auras.",
			"mods": {"dmg_mult": 1.40, "rate_mult": 1.18, "bubble_radius_mult": 1.25, "bubble_slow_add": 0.06, "decay_mult": 1.45, "bubble_anti_regen": true, "strip_shield_aura": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Chrono-Guillotine Rail",
			"cost": 5500,
			"build_time": 8.0,
			"desc": "Apex: Heavy boss hits, max-cap Lock Bubbles, stagger, and executes low-health targets.",
			"mods": {"dmg_mult": 2.15, "rate_mult": 1.45, "bubble_radius_mult": 1.38, "bubble_duration_add": 2.0, "bubble_slow_add": 0.10, "decay_mult": 2.25, "stun_duration": 0.60, "execute_hp_pct": 0.10, "bubble_anti_regen": true, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"railgun+annihilator": {
		"t4": {
			"name": "Event-Horizon Boss Lance",
			"cost": 2500,
			"build_time": 6.0,
			"desc": "Pierces 2 bosses with heavier hits, stronger Decay, and ignores Shield Auras.",
			"mods": {"dmg_mult": 1.45, "rate_mult": 1.20, "bonus_pierce": 1, "decay_mult": 1.45, "strip_shield_aura": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Omega Singularity Sovereign",
			"cost": 8200,
			"build_time": 8.5,
			"desc": "Apex: Pierces 3 bosses with crushing damage, heavy Decay, and executes low-health foes.",
			"mods": {"dmg_mult": 2.35, "rate_mult": 1.50, "range_mult": 1.18, "bonus_pierce": 2, "decay_mult": 2.30, "execute_hp_pct": 0.12, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"relay+relay": {
		"t4": {
			"name": "Aegis Breaker Grid",
			"cost": 1800,
			"build_time": 6.0,
			"desc": "Linked towers ignore Shield Auras, earn extra kill cash, and pay less for upgrades.",
			"mods": {"aura_strip_shield": true, "aura_bounty_bonus": 0.10, "aura_discount_add": 0.05, "aura_rate_add": 0.05, "aura_dmg_add": 0.05},
		},
		"t5": {
			"name": "Omniscience Core",
			"cost": 5400,
			"build_time": 8.5,
			"desc": "Apex: Takes command of ALL towers map-wide so each shoots the target most vulnerable to its damage type (ties follow each tower's targeting), plus +20% boss dmg, +25% aura radius, and Shield bypass.",
			"mods": {"global_smart_targeting": true, "aura_boss_dmg_bonus": 0.20, "range_mult": 1.25, "aura_strip_shield": true, "aura_bounty_bonus": 0.15, "aura_discount_add": 0.05, "aura_rate_add": 0.08, "aura_dmg_add": 0.08},
		},
	},
	"blaster+relay": {
		"t4": {
			"name": "Synchronized Volley",
			"cost": 1550,
			"build_time": 5.5,
			"desc": "Stronger hits, faster ally fire aura, and linked towers crack armor every 5th shot.",
			"mods": {"dmg_mult": 1.35, "aura_rate_add": 0.10, "aura_armor_crack": true},
		},
		"t5": {
			"name": "Hyper-Link Firestorm",
			"cost": 4800,
			"build_time": 8.0,
			"desc": "Apex: Twin ricochets, stronger ally speed aura, and paints targets to take bonus team damage.",
			"mods": {"dmg_mult": 1.95, "rate_mult": 1.25, "ricochet_count": 2, "ricochet_ratio": 0.65, "paint_mark_pct": 0.25, "paint_mark_dur": 4.5, "aura_rate_add": 0.14, "aura_armor_crack": true},
		},
	},
	"mortar+relay": {
		"t4": {
			"name": "Target-Lock Flares",
			"cost": 1500,
			"build_time": 5.5,
			"desc": "Heavier flares with a short stun, bigger ally splash aura, and shared Cloak detection.",
			"mods": {"dmg_mult": 1.35, "stun_duration": 0.50, "aura_splash_add": 0.10, "aura_camo_grant": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Orbital Designator",
			"cost": 4600,
			"build_time": 8.0,
			"desc": "Apex: Every 4th shot calls an Orbital Strike while flare-marked targets take heavy splash damage.",
			"mods": {"dmg_mult": 2.00, "rate_mult": 1.25, "stun_duration": 0.70, "orbital_strike_every": 4, "orbital_strike_dmg": 280.0, "aura_splash_add": 0.15, "flare_splash_mark_add": 0.12, "aura_camo_grant": true, "reveals_cloaked": true},
		},
	},
	"laser+relay": {
		"t4": {
			"name": "Phase-Lock Array",
			"cost": 1600,
			"build_time": 5.5,
			"desc": "Beam chains to 3 targets while linked towers pierce Shield Auras and detect Cloaked.",
			"mods": {"dmg_mult": 1.35, "bonus_refract_targets": 2, "refract_radius_add": 78.0, "refract_ratio_add": 0.45, "aura_strip_shield": true, "aura_camo_grant": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Solaris Prism Matrix",
			"cost": 5000,
			"build_time": 8.0,
			"desc": "Apex: Chains 5 targets while linked towers add a Laser echo and ignore Reflective armor.",
			"mods": {"dmg_mult": 2.00, "rate_mult": 1.25, "bonus_refract_targets": 4, "refract_radius_add": 96.0, "refract_ratio_add": 0.60, "aura_strip_shield": true, "aura_laser_echo_pct": 0.20, "aura_ignore_reflective": true, "aura_camo_grant": true, "reveals_cloaked": true},
		},
	},
	"slow+relay": {
		"t4": {
			"name": "Paradox Field",
			"cost": 1650,
			"build_time": 5.5,
			"desc": "Wider Stasis Bubbles with stronger Decay, faster ally speed aura, and shared Cloak detection.",
			"mods": {"bubble_radius_mult": 1.25, "bubble_slow_add": 0.06, "decay_mult": 1.50, "aura_rate_add": 0.10, "aura_camo_grant": true, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
		"t5": {
			"name": "Chronosphere Sovereign",
			"cost": 5100,
			"build_time": 8.0,
			"desc": "Apex: Giant max-cap Chrono Bubbles paired with strong ally fire-speed and range auras.",
			"mods": {"bubble_radius_mult": 1.40, "bubble_duration_add": 2.0, "bubble_slow_add": 0.12, "decay_mult": 2.35, "aura_rate_add": 0.15, "aura_range_add": 0.20, "aura_camo_grant": true, "bubble_anti_regen": true, "reveals_cloaked": true},
		},
	},
	"railgun+relay": {
		"t4": {
			"name": "Satellite Telemetry",
			"cost": 2100,
			"build_time": 6.0,
			"desc": "Pierces 2 targets, boosts linked kill cash, and lets linked towers pierce Shield Auras.",
			"mods": {"dmg_mult": 1.35, "bonus_pierce": 1, "decay_mult": 1.40, "aura_bounty_bonus": 0.15, "aura_strip_shield": true, "strip_shield_aura": true},
		},
		"t5": {
			"name": "Panopticon Rail-Link",
			"cost": 6500,
			"build_time": 8.5,
			"desc": "Apex: Pierces 4 targets, shares Cloak detection and range, and marks bosses for heavy team damage.",
			"mods": {"dmg_mult": 2.05, "rate_mult": 1.30, "bonus_pierce": 3, "decay_mult": 2.10, "aura_range_add": 0.15, "aura_camo_grant": true, "boss_mark_add": 0.15, "aura_bounty_bonus": 0.20, "aura_strip_shield": true, "strip_shield_aura": true, "reveals_cloaked": true},
		},
	},
	"annihilator+relay": {
		"t4": {
			"name": "Heavy Ordnance Hub",
			"cost": 1950,
			"build_time": 6.0,
			"desc": "Heavier shots while linked towers deal bonus boss damage and pierce Shield Auras.",
			"mods": {"dmg_mult": 1.40, "aura_boss_dmg_bonus": 0.20, "aura_strip_shield": true, "strip_shield_aura": true},
		},
		"t5": {
			"name": "Dreadnought War-Core",
			"cost": 6100,
			"build_time": 8.5,
			"desc": "Apex: Massive damage, stronger ally damage and boss auras, and linked towers execute low-health foes.",
			"mods": {"dmg_mult": 2.10, "rate_mult": 1.25, "aura_dmg_add": 0.12, "aura_boss_dmg_bonus": 0.25, "aura_execute_hp_pct": 0.08, "aura_strip_shield": true, "strip_shield_aura": true},
		},
	},
}

# --- Enemies (Fixed HP — NEVER scaled by wave number; separate s$ and b$) ---
const ENEMIES: Dictionary = {
	"crawler": {
		"name": "Gnawer",
		"spawn_cost_s": 1, # s$1
		"bounty_b": 2,     # b$2 ($1 on kill + $1 in wave clear award)
		"base_hp": 6.0,    # Weak swarm pest: 1 base Blaster hit (8.625 Piercing vs Std) is clean overkill
		"speed_mult": 0.90, # Brisk tight-pack skitterer (10.8 px/s sim / 32.4 px/s at default 3x)
		"speed": BASE_UNIT_SPEED_PX * 0.90,
		"armour_label": "Standard",
		"armour_tags": ["Standard"],
		"money_on_kill": 2, # b$2
		"research_on_kill": 1,
		"leak_cost": 1,
		"first_wave": 1,
	},
	"rusher": {
		"name": "Zip-Wing",
		"spawn_cost_s": 2, # s$2
		"bounty_b": 6,     # b$6
		"base_hp": 50.0,
		"speed_mult": 2.0,
		"speed": BASE_UNIT_SPEED_PX * 2.0,
		"armour_label": "Standard",
		"armour_tags": ["Standard"],
		"money_on_kill": 6, # b$6
		"research_on_kill": 1,
		"leak_cost": 1,
		"first_wave": 2,
	},
	"brute": {
		"name": "Plug-Head",
		"spawn_cost_s": 8, # s$8
		"bounty_b": 20,    # b$20
		"base_hp": 600.0,
		"speed_mult": 0.9,
		"speed": BASE_UNIT_SPEED_PX * 0.9,
		"armour_label": "Armored",
		"armour_tags": ["Armored"],
		"money_on_kill": 20, # b$20
		"research_on_kill": 2,
		"leak_cost": 3,
		"first_wave": 5,
	},
	"blitzer": {
		"name": "Silver-Dash",
		"spawn_cost_s": 26, # s$26
		"bounty_b": 30,     # b$30
		"base_hp": 250.0,
		"speed_mult": 3.0,
		"speed": BASE_UNIT_SPEED_PX * 3.0,
		"armour_label": "Reflective",
		"armour_tags": ["Reflective"],
		"money_on_kill": 30, # b$30
		"research_on_kill": 3,
		"leak_cost": 2,
		"first_wave": 8,
	},
	"juggernaut": {
		"name": "Bore-Major",
		"spawn_cost_s": 40, # s$40 (cut from s$120; joins regular wave pool after Wave 10)
		"bounty_b": 50,     # b$50
		"base_hp": 5000.0,
		"speed_mult": 1.15,
		"speed": BASE_UNIT_SPEED_PX * 1.15,
		"armour_label": "Armored + Reflective",
		"armour_tags": ["Armored", "Reflective"],
		"money_on_kill": 50, # b$50
		"research_on_kill": 5,
		"leak_cost": 5,
		"first_wave": 10,
	},
	"colossus": {
		"name": "Mound-Titan",
		"spawn_cost_s": 95, # s$95 Wave 16+ Tier-2 Bio-Titan Boss (Armored + Mutated + 2.5%/s Regen!)
		"bounty_b": 75,     # b$75
		"base_hp": 14000.0,
		"speed_mult": 1.05,
		"speed": BASE_UNIT_SPEED_PX * 1.05,
		"armour_label": "Armored + Mutated + Regen",
		"armour_tags": ["Armored", "Mutated"],
		"regen_pct_per_sec": 0.025, # Heals 2.5% max HP/sec (350 HP/s) unless suppressed by Shred/Burn/Decay/Freeze!
		"money_on_kill": 75,
		"research_on_kill": 8,
		"leak_cost": 8,
		"first_wave": 16,
	},
	# --- v2.0 BTD5-Inspired Mechanic Enemies (Waves 11+ ONLY; Waves 1-10 remain 100% locked!) ---
	"stalker": {
		"name": "Ghost-Nymph",
		"spawn_cost_s": 14, # s$14
		"bounty_b": 22,     # b$22
		"base_hp": 420.0,
		"speed_mult": 1.75,
		"speed": BASE_UNIT_SPEED_PX * 1.75,
		"armour_label": "Reflective + Cloaked",
		"armour_tags": ["Reflective"],
		"is_cloaked": true,
		"money_on_kill": 22,
		"research_on_kill": 2,
		"leak_cost": 2,
		"first_wave": 11,
	},
	"mender": {
		"name": "Mold-Nurse",
		"spawn_cost_s": 16, # s$16
		"bounty_b": 26,     # b$26
		"base_hp": 1100.0,
		"speed_mult": 1.05,
		"speed": BASE_UNIT_SPEED_PX * 1.05,
		"armour_label": "Mutated + Regen",
		"armour_tags": ["Mutated"],
		"regen_pct_per_sec": 0.06, # Heals 6% max HP/sec unless suppressed by Decay/Burn/Shred
		"money_on_kill": 26,
		"research_on_kill": 2,
		"leak_cost": 2,
		"first_wave": 13,
	},
	"carrier": {
		"name": "Grub-Sack",
		"spawn_cost_s": 55, # s$55
		"bounty_b": 58,     # b$58
		"base_hp": 3400.0,
		"speed_mult": 0.88,
		"speed": BASE_UNIT_SPEED_PX * 0.88,
		"armour_label": "Armored + Splitter",
		"armour_tags": ["Armored"],
		"split_children": ["blitzer", "blitzer", "rusher", "rusher", "rusher", "rusher"],
		"money_on_kill": 58,
		"research_on_kill": 4,
		"leak_cost": 4,
		"first_wave": 15,
	},
	"conduit": {
		"name": "Dish-Drummer",
		"spawn_cost_s": 48, # s$48
		"bounty_b": 52,     # b$52
		"base_hp": 2600.0,
		"speed_mult": 1.00,
		"speed": BASE_UNIT_SPEED_PX * 1.00,
		"armour_label": "Reflective + Shield Aura",
		"armour_tags": ["Reflective"],
		"shield_aura_radius": 95.0,
		"shield_aura_reduction": 0.35, # Nearby allies take -35% dmg until Conduit is sniped!
		"money_on_kill": 52,
		"research_on_kill": 4,
		"leak_cost": 3,
		"first_wave": 22,
	},
	# --- Phase 5B: 6 Mutated Space Termites (Waves 14-39 Variety Overhaul) ---
	"stutter_hopper": {
		"name": "Trap-Skipper",
		"spawn_cost_s": 18,
		"bounty_b": 26,
		"base_hp": 520.0,
		"speed_mult": 1.40,
		"speed": BASE_UNIT_SPEED_PX * 1.40,
		"armour_label": "Mutated • Time-Skip",
		"armour_tags": ["Standard", "Mutated"],
		"money_on_kill": 26,
		"research_on_kill": 2,
		"leak_cost": 2,
		"first_wave": 14,
	},
	"rust_belcher": {
		"name": "Rust-Popper",
		"spawn_cost_s": 30,
		"bounty_b": 38,
		"base_hp": 1650.0,
		"speed_mult": 0.85,
		"speed": BASE_UNIT_SPEED_PX * 0.85,
		"armour_label": "Armored • Rust Cloud",
		"armour_tags": ["Armored"],
		"rust_cloud_radius": 85.0,
		"rust_cloud_duration": 6.0,
		"rust_cloud_dr": 0.30,
		"money_on_kill": 38,
		"research_on_kill": 3,
		"leak_cost": 2,
		"first_wave": 17,
	},
	"thermos_hauler": {
		"name": "Thermos-Pot",
		"spawn_cost_s": 68,
		"bounty_b": 68,
		"base_hp": 4600.0,
		"speed_mult": 0.84,
		"speed": BASE_UNIT_SPEED_PX * 0.84,
		"armour_label": "Armored + Mutated • Echo Carrier",
		"armour_tags": ["Armored", "Mutated"],
		"split_children": ["stutter_hopper", "stutter_hopper", "rusher", "rusher", "rusher", "rusher"],
		"spawns_time_echo": true,
		"money_on_kill": 68,
		"research_on_kill": 5,
		"leak_cost": 5,
		"first_wave": 18,
	},
	"freezer_moth": {
		"name": "Freezer-Moth",
		"spawn_cost_s": 38,
		"bounty_b": 46,
		"base_hp": 780.0,
		"speed_mult": 1.55,
		"speed": BASE_UNIT_SPEED_PX * 1.55,
		"armour_label": "Reflective • Frost Pulse",
		"armour_tags": ["Reflective"],
		"frost_range": 150.0,
		"frost_duration": 1.6,
		"money_on_kill": 46,
		"research_on_kill": 4,
		"leak_cost": 2,
		"first_wave": 21,
	},
	"rewind_beetle": {
		"name": "Rewind-Beetle",
		"spawn_cost_s": 82,
		"bounty_b": 72,
		"base_hp": 8200.0,
		"speed_mult": 0.96,
		"speed": BASE_UNIT_SPEED_PX * 0.96,
		"armour_label": "Armored + Reflective • Rewind",
		"armour_tags": ["Armored", "Reflective"],
		"rewind_interval": 5.5,
		"rewind_restore_ratio": 0.50,
		"money_on_kill": 72,
		"research_on_kill": 6,
		"leak_cost": 6,
		"first_wave": 24,
	},
	"scrap_barge_queen": {
		"name": "Pod-Weaver",
		"spawn_cost_s": 92,
		"bounty_b": 82,
		"base_hp": 11500.0,
		"speed_mult": 0.78,
		"speed": BASE_UNIT_SPEED_PX * 0.78,
		"armour_label": "Armored • Drop Pods",
		"armour_tags": ["Armored"],
		"drop_pod_children": ["stutter_hopper", "rusher", "crawler", "crawler"],
		"money_on_kill": 82,
		"research_on_kill": 7,
		"leak_cost": 7,
		"first_wave": 27,
	},
	# --- Phase 5C: Wave 40 Final Boss — The Megala-Moth (5 Independent Hit Zones!) ---
	"megala_moth": {
		"name": "Megala-Moth",
		"spawn_cost_s": 420,
		"bounty_b": 1000,
		"base_hp": 185000.0, # Armored central body (Strongest); each intact wing adds +15% speed & +10% Body DR!
		"speed_mult": 0.90,
		"speed": BASE_UNIT_SPEED_PX * 0.90,
		"armour_label": "FINAL BOSS • 5 Hit Zones",
		"armour_tags": ["Armored", "Reflective"],
		"wing_speed_bonus_per_wing": 0.15, # 4 wings = 1.00x, 3 = 0.85x, 2 = 0.70x, 1 = 0.55x, 0 = 0.40x crawl!
		"wing_dr_bonus_per_wing": 0.10,    # 4 wings = 40% DR on central body -> 0% DR when all 4 wings broken!
		"money_on_kill": 1000,
		"research_on_kill": 25,
		"leak_cost": 20,
		"first_wave": 40,
	},
	"megala_moth_wing": {
		"name": "Megala-Moth Wing",
		"spawn_cost_s": 0,
		"bounty_b": 250,
		"base_hp": 30000.0, # Mutated wing hit-zone (First = Front Wings, Last = Rear Wings)
		"speed_mult": 0.90,
		"speed": BASE_UNIT_SPEED_PX * 0.90,
		"armour_label": "Mutated • Boss Wing",
		"armour_tags": ["Mutated"],
		"money_on_kill": 250,
		"research_on_kill": 3,
		"leak_cost": 0, # Linked to Megala-Moth body; never leaks independently
		"first_wave": 40,
	},
}

const DIFFICULTY_ORDER: Array[String] = ["standard", "hard", "nightmare"]
const DIFFICULTY_PRESETS: Dictionary = {
	"standard": {
		"name": "Standard",
		"hp_mult": 1.0,
		"speed_mult": 1.0,
		"bounty_mult": 1.0,
		"has_construction_timers": false,
		"desc": "Standard Rock 42 shift. Lunchbox core prints towers right away.",
	},
	"hard": {
		"name": "Hard",
		"hp_mult": 1.22,
		"speed_mult": 1.08,
		"bounty_mult": 0.92,
		"has_construction_timers": false,
		"desc": "Tougher, faster space termites with tighter salvage. Rapid printing stays on.",
	},
	"nightmare": {
		"name": "Chrono Nightmare",
		"hp_mult": 1.55,
		"speed_mult": 1.16,
		"bounty_mult": 0.84,
		"has_construction_timers": true,
		"desc": "Brutal pests, lean cash, and the overheated printer needs a few seconds per build.",
	},
}

# --- Economies: Refineries ($ exponential ramp) & Rogue-like Meta-Research ---
## Cost = $200 * 1.8^(owned) -> $200, $360, $650, $1,165, $2,100
## Income = $0.25/sec per refinery (+$1 every 4.0s tick).
const REFINERY_RATE_PER_SEC: float = 0.25
const REFINERY_TICK_INTERVAL: float = 4.0
const REFINERY_INCOME_PER_TICK: int = 1 # $1 per 4.0s = $0.25/sec
const REFINERY_BASE_COST: float = 250.0 # Too expensive for Wave 1 ($200 start) so new players invest in towers first
const REFINERY_COST_GROWTH: float = 1.80
const REFINERY_COST_ROUND_TO: int = 5
const REFINERY_BUILD_TIME: float = 8.0
const REFINERY_MAX_OWNED: int = 8 # Matches all 8 industrial bays in the Refinery Annex

# --- Wave 41+ Alien Rift Overdrive: Infinite 10-Wave Species-Specific Mutation Surges ---
# Waves 1-40 remain 100% unchanged! Starting at Wave 41 and surging again every 10 waves forever
# (W41 T1 -> W51 T2 -> W61 T3 -> W71 T4 -> W81 T5...), the Alien Rift undergoes a major mutation surge:
# - Every non-HP stat hits a strict TOTAL MAXIMUM (so Blitzers never rush the map in half a second!).
# - HP scales without cap + takes a +35% surge jump on every 10-wave Tier so Endless is ultimately unbeatable!
const ENDLESS_RIFT_START_WAVE: int = 41
const ENDLESS_RIFT_SURGE_INTERVAL: int = 10 # New major Rift Surge Tier every 10 waves forever (W41, W51, W61, W71...)
const ENDLESS_RIFT_TIER_HP_JUMP: float = 1.35 # Extra +35% HP spike each time a new 10-wave Surge Tier erupts
const MAX_ENDLESS_ENEMY_SPEED_PX: float = 105.0 # Hard global ceiling (~18s sim / ~4.0s real @ 1.5x across 1891px map)
const ENDLESS_SPECIES_MUTATIONS: Dictionary = {
	"blitzer": {
		"title": "Hyper-Velocity Surge",
		"short_tag": "HYPER-SPD",
		"hp_init": 1.18, "hp_rate": 0.085,
		"spd_init": 1.14, "spd_per_wave": 0.048, "spd_cap": 2.35,
		"dr_init": 0.03, "dr_per_wave": 0.008, "dr_cap": 0.20,
		"slow_resist_add": 0.20,
	},
	"rusher": {
		"title": "Adrenal Sprint",
		"short_tag": "ADRENAL-SPD",
		"hp_init": 1.20, "hp_rate": 0.090,
		"spd_init": 1.12, "spd_per_wave": 0.044, "spd_cap": 2.25,
		"dr_init": 0.02, "dr_per_wave": 0.007, "dr_cap": 0.18,
		"slow_resist_add": 0.20,
	},
	"brute": {
		"title": "Titanium Carapace",
		"short_tag": "TITAN-DR",
		"hp_init": 1.40, "hp_rate": 0.135,
		"spd_init": 1.04, "spd_per_wave": 0.015, "spd_cap": 1.48,
		"dr_init": 0.14, "dr_per_wave": 0.018, "dr_cap": 0.48,
	},
	"juggernaut": {
		"title": "Chrome Dreadnought",
		"short_tag": "ARMOR-DR",
		"hp_init": 1.32, "hp_rate": 0.125,
		"spd_init": 1.05, "spd_per_wave": 0.016, "spd_cap": 1.52,
		"dr_init": 0.12, "dr_per_wave": 0.016, "dr_cap": 0.44,
		"slow_resist_add": 0.15, "stun_resist_mult": 0.70,
	},
	"colossus": {
		"title": "Apex Bio-Titan",
		"short_tag": "BIO-REGEN+DR",
		"hp_init": 1.35, "hp_rate": 0.130,
		"spd_init": 1.04, "spd_per_wave": 0.015, "spd_cap": 1.45,
		"dr_init": 0.10, "dr_per_wave": 0.014, "dr_cap": 0.38,
		"regen_init": 0.008, "regen_per_wave": 0.0022, "regen_cap": 0.045,
		"stun_resist_mult": 0.70,
	},
	"mender": {
		"title": "Hyper-Cellular Regen",
		"short_tag": "HYPER-REGEN",
		"hp_init": 1.25, "hp_rate": 0.110,
		"spd_init": 1.05, "spd_per_wave": 0.018, "spd_cap": 1.55,
		"dr_init": 0.04, "dr_per_wave": 0.009, "dr_cap": 0.24,
		"regen_init": 0.015, "regen_per_wave": 0.0040, "regen_cap": 0.090,
	},
	"stalker": {
		"title": "Phantom Phase",
		"short_tag": "FAST-CLOAK",
		"hp_init": 1.20, "hp_rate": 0.095,
		"spd_init": 1.10, "spd_per_wave": 0.036, "spd_cap": 2.05,
		"dr_init": 0.03, "dr_per_wave": 0.008, "dr_cap": 0.20,
		"reveal_dur_init": 0.85, "reveal_dur_decay": 0.025, "reveal_dur_min": 0.35,
	},
	"conduit": {
		"title": "Overcharged Aegis",
		"short_tag": "MEGA-SHIELD",
		"hp_init": 1.30, "hp_rate": 0.115,
		"spd_init": 1.05, "spd_per_wave": 0.016, "spd_cap": 1.50,
		"dr_init": 0.06, "dr_per_wave": 0.010, "dr_cap": 0.28,
		"shield_red_init": 0.04, "shield_red_per_wave": 0.009, "shield_red_cap": 0.20,
		"shield_rad_init": 8.0, "shield_rad_per_wave": 2.0, "shield_rad_cap": 42.0,
	},
	"carrier": {
		"title": "Matriarch Hive",
		"short_tag": "EXTRA-BROOD",
		"hp_init": 1.32, "hp_rate": 0.120,
		"spd_init": 1.04, "spd_per_wave": 0.015, "spd_cap": 1.45,
		"dr_init": 0.10, "dr_per_wave": 0.013, "dr_cap": 0.36,
	},
	"crawler": {
		"title": "Swarm Hardening",
		"short_tag": "ALL-SURGE",
		"hp_init": 1.25, "hp_rate": 0.105,
		"spd_init": 1.07, "spd_per_wave": 0.024, "spd_cap": 1.85,
		"dr_init": 0.06, "dr_per_wave": 0.010, "dr_cap": 0.26,
	},
	"stutter_hopper": {
		"title": "Glitch Locust",
		"short_tag": "HYPER-SKIP",
		"hp_init": 1.26, "hp_rate": 0.108,
		"spd_init": 1.12, "spd_per_wave": 0.028, "spd_cap": 1.95,
		"dr_init": 0.06, "dr_per_wave": 0.010, "dr_cap": 0.24,
	},
	"rust_belcher": {
		"title": "Oxide Hazard",
		"short_tag": "THICK-RUST",
		"hp_init": 1.32, "hp_rate": 0.118,
		"spd_init": 1.04, "spd_per_wave": 0.014, "spd_cap": 1.40,
		"dr_init": 0.12, "dr_per_wave": 0.016, "dr_cap": 0.42,
	},
	"thermos_hauler": {
		"title": "Paradox Brood",
		"short_tag": "ECHO-HIVE",
		"hp_init": 1.34, "hp_rate": 0.122,
		"spd_init": 1.04, "spd_per_wave": 0.014, "spd_cap": 1.42,
		"dr_init": 0.10, "dr_per_wave": 0.014, "dr_cap": 0.36,
	},
	"freezer_moth": {
		"title": "Cryo Glare",
		"short_tag": "FROST-MOTH",
		"hp_init": 1.24, "hp_rate": 0.105,
		"spd_init": 1.10, "spd_per_wave": 0.024, "spd_cap": 1.85,
		"dr_init": 0.06, "dr_per_wave": 0.010, "dr_cap": 0.25,
	},
	"rewind_beetle": {
		"title": "Chrono Shell",
		"short_tag": "TIME-UNDO",
		"hp_init": 1.38, "hp_rate": 0.126,
		"spd_init": 1.05, "spd_per_wave": 0.015, "spd_cap": 1.45,
		"dr_init": 0.14, "dr_per_wave": 0.016, "dr_cap": 0.44,
	},
	"scrap_barge_queen": {
		"title": "Dreadnought Barge",
		"short_tag": "HEAVY-PODS",
		"hp_init": 1.38, "hp_rate": 0.128,
		"spd_init": 1.03, "spd_per_wave": 0.012, "spd_cap": 1.35,
		"dr_init": 0.14, "dr_per_wave": 0.016, "dr_cap": 0.45,
	},
	"megala_moth": {
		"title": "Apex Matriarch",
		"short_tag": "5-ZONE BOSS",
		"hp_init": 1.40, "hp_rate": 0.130,
		"spd_init": 1.02, "spd_per_wave": 0.010, "spd_cap": 1.30,
		"dr_init": 0.10, "dr_per_wave": 0.012, "dr_cap": 0.35,
	},
	"megala_moth_wing": {
		"title": "Chrono Wing",
		"short_tag": "BOSS-WING",
		"hp_init": 1.35, "hp_rate": 0.120,
		"spd_init": 1.02, "spd_per_wave": 0.010, "spd_cap": 1.30,
		"dr_init": 0.05, "dr_per_wave": 0.010, "dr_cap": 0.25,
	},
}


static func get_rift_surge_tier(wave_number: int) -> int:
	if wave_number < ENDLESS_RIFT_START_WAVE:
		return 0
	# Infinite 10-wave major Rift Surges: T1 @ W41, T2 @ W51, T3 @ W61, T4 @ W71, T5 @ W81...
	return 1 + int((wave_number - ENDLESS_RIFT_START_WAVE) / ENDLESS_RIFT_SURGE_INTERVAL)


static func get_endless_mutation_profile(enemy_type: String, wave_number: int) -> Dictionary:
	if wave_number < ENDLESS_RIFT_START_WAVE:
		return {
			"active": false,
			"tier": 0,
			"title": "",
			"short_tag": "",
			"hp_mult": 1.0,
			"speed_mult": 1.0,
			"dr_pct": 0.0,
			"slow_resist_add": 0.0,
			"stun_resist_mult": 1.0,
			"regen_add": 0.0,
			"reveal_dur_mult": 1.0,
			"shield_reduction_add": 0.0,
			"shield_radius_add": 0.0,
			"extra_split_rushers": 0,
		}
	var n: int = maxi(1, wave_number - (ENDLESS_RIFT_START_WAVE - 1)) # W41 -> 1, W51 -> 11, W61 -> 21...
	var tier: int = get_rift_surge_tier(wave_number)
	var spec: Dictionary = ENDLESS_SPECIES_MUTATIONS.get(enemy_type, ENDLESS_SPECIES_MUTATIONS["crawler"])
	# Uncapped exponential HP + dramatic 1.35x jump on each 10-wave Rift Surge Tier -> truly unbeatable eventually!
	var tier_hp_surge: float = pow(ENDLESS_RIFT_TIER_HP_JUMP, float(maxi(0, tier - 1)))
	var hp_mult: float = float(spec["hp_init"]) * pow(1.0 + float(spec["hp_rate"]), float(n - 1)) * tier_hp_surge
	var spd_mult: float = minf(float(spec["spd_cap"]), float(spec["spd_init"]) + float(spec["spd_per_wave"]) * float(n - 1))
	var dr_pct: float = minf(float(spec["dr_cap"]), float(spec["dr_init"]) + float(spec["dr_per_wave"]) * float(n - 1))
	var slow_res: float = float(spec.get("slow_resist_add", 0.0))
	if slow_res > 0.0:
		slow_res = minf(0.45, slow_res + 0.01 * float(n - 1))
	var stun_mult: float = float(spec.get("stun_resist_mult", 1.0))
	var regen_add: float = 0.0
	if spec.has("regen_init"):
		regen_add = minf(float(spec["regen_cap"]), float(spec["regen_init"]) + float(spec["regen_per_wave"]) * float(n - 1))
	var rev_mult: float = 1.0
	if spec.has("reveal_dur_init"):
		rev_mult = maxf(float(spec["reveal_dur_min"]), float(spec["reveal_dur_init"]) - float(spec["reveal_dur_decay"]) * float(n - 1))
	var sh_red: float = 0.0
	var sh_rad: float = 0.0
	if spec.has("shield_red_init"):
		sh_red = minf(float(spec["shield_red_cap"]), float(spec["shield_red_init"]) + float(spec["shield_red_per_wave"]) * float(n - 1))
		sh_rad = minf(float(spec["shield_rad_cap"]), float(spec["shield_rad_init"]) + float(spec["shield_rad_per_wave"]) * float(n - 1))
	var extra_brood: int = mini(4, tier) if enemy_type == "carrier" else 0
	return {
		"active": true,
		"tier": tier,
		"title": str(spec["title"]),
		"short_tag": str(spec["short_tag"]),
		"hp_mult": hp_mult,
		"speed_mult": spd_mult,
		"dr_pct": dr_pct,
		"slow_resist_add": slow_res,
		"stun_resist_mult": stun_mult,
		"regen_add": regen_add,
		"reveal_dur_mult": rev_mult,
		"shield_reduction_add": sh_red,
		"shield_radius_add": sh_rad,
		"extra_split_rushers": extra_brood,
	}

## BTD5 Banana Farm / Bank Tech Ladder (Tier 1 default preserves exact W1-10 tests!)
const REFINERY_MAX_TIER: int = 4
const REFINERY_TIERS: Dictionary = {
	1: {
		"name": "Rift Extractor",
		"cost": 0,
		"build_time": 0.0,
		"income_per_tick": 1,   # $0.25/s per refinery (exact baseline)
		"rate_per_sec": 0.25,
		"clean_wave_bonus_pct": 0.0,
		"bank_interest_pct": 0.0,
		"bank_interest_cap": 0,
		"desc": "Base extraction: +$0.25/s per Refinery.",
	},
	2: {
		"name": "Chrono-Plant",
		"cost": 400,
		"build_time": 7.5,
		"income_per_tick": 3,   # $0.75/s per refinery (3x!)
		"rate_per_sec": 0.75,
		"clean_wave_bonus_pct": 0.10,
		"bank_interest_pct": 0.0,
		"bank_interest_cap": 0,
		"desc": "Triples Refinery income ($0.75/s each) and pays a clean-wave bonus.",
	},
	3: {
		"name": "Temporal Bank",
		"cost": 1150,
		"build_time": 10.0,
		"income_per_tick": 5,   # $1.25/s per refinery (5x)
		"rate_per_sec": 1.25,
		"clean_wave_bonus_pct": 0.12,
		"bank_interest_pct": 0.08,
		"bank_interest_cap": 450,
		"desc": "5x Refinery income ($1.25/s) plus wave-end Bank interest (up to +$450/wave).",
	},
	4: {
		"name": "Singularity Mint",
		"cost": 2900,
		"build_time": 13.0,
		"income_per_tick": 7,   # $1.75/s per refinery (7x)
		"rate_per_sec": 1.75,
		"clean_wave_bonus_pct": 0.12,
		"bank_interest_pct": 0.10,
		"bank_interest_cap": 700,
		"desc": "7x Refinery income ($1.75/s) plus strong Bank interest (up to +$700/wave) to fund Apex towers.",
	},
}

const WAVE_CLEAR_BONUS_BASE: int = 0 # Flat base bonus (W1-10 use 20% bounty completion award below)
const WAVE_CLEAR_BONUS_PER_WAVE: int = 0
const KILL_BOUNTY_SHARE: float = 0.80 # 80% of wave bounty drops per alien kill (-20% from base)
const WAVE_CLEAR_BOUNTY_SHARE: float = 0.20 # Remaining 20% paid as a lump-sum Wave Completion Award
const EARLY_CALL_INCOME_PCT: float = 0.10 # Starting next wave early awards +10% of that wave's income
const POST_W10_WAVE_STIPEND_BASE: int = 40 # First-clear stipend for Waves 11+: $40 + wave * $6
const POST_W10_WAVE_STIPEND_PER_WAVE: int = 6

## Rogue-like meta-progression: spent ONLY on Between-Levels / Level Picker screen, persists across missions.
## Doubling+ rank costs: 100, 250, 600, 1400, 3200 Research.
const RESEARCH_RANK_COSTS: Array[int] = [100, 250, 600, 1400, 3200]
const MAX_RESEARCH_PER_MISSION: int = 60 # Hard cap per mission so 1 mission (<60 R) cannot buy Rank 1 (100 R)
const REWIND_RESEARCH_MULT: float = 0.25 # Diminishing research on Rewind replays

const RESEARCH_NODES: Dictionary = {
	"rapid_cycling": {
		"name": "Rapid Cycling",
		"cost": 100,
		"rank_costs": RESEARCH_RANK_COSTS,
		"description": "Faster fire rate for all towers",
		"fire_rate_bonus": 0.05,
	},
	"reinforced_shots": {
		"name": "Reinforced Shots",
		"cost": 100,
		"rank_costs": RESEARCH_RANK_COSTS,
		"description": "Higher damage for all towers",
		"damage_bonus": 0.05,
	},
	"extended_optics": {
		"name": "Extended Optics",
		"cost": 100,
		"rank_costs": RESEARCH_RANK_COSTS,
		"description": "Longer range for all towers",
		"range_bonus": 0.05,
	},
	"efficient_manipulator": {
		"name": "Efficient Manipulator",
		"cost": 100,
		"rank_costs": RESEARCH_RANK_COSTS,
		"description": "Shorter Time Ability cooldowns",
		"cooldown_reduction": 0.10,
	},
	"hive_breaker": {
		"name": "Citadel Core",
		"cost": 100,
		"rank_costs": RESEARCH_RANK_COSTS,
		"description": "Stronger Chrono-Citadel weapons and Time Abilities",
		"base_attack_bonus": 0.10,
	},
}

# --- v3.0 Paid, Upgradable Time Abilities (T1..T5 — Zero Surge, Zero Permanent Mutations!) ---
const TIME_ABILITY_MAX_TIER: int = 5
const TIME_ABILITIES: Dictionary = {
	"pause": {
		"name": "Time Freeze",
		"cast_cost": 75,
		"cooldown": 45.0,
		"short_effect": "Freeze all aliens; turrets keep firing",
		"tiers": {
			1: {"upgrade_cost": 0, "title": "Stasis Lock", "duration": 6.0, "brittle_pct": 0.0, "cd_mult": 1.0, "reveals_cloaked": false, "shatter_pct": 0.0, "desc": "Freezes all aliens for 6s while turrets keep firing."},
			2: {"upgrade_cost": 280, "title": "Cryo Optics", "duration": 7.5, "brittle_pct": 0.0, "cd_mult": 1.0, "reveals_cloaked": true, "shatter_pct": 0.0, "desc": "7.5s freeze that reveals all Cloaked aliens."},
			3: {"upgrade_cost": 480, "title": "Brittle Lattice", "duration": 8.0, "brittle_pct": 0.20, "cd_mult": 1.0, "reveals_cloaked": true, "shatter_pct": 0.0, "desc": "8s freeze and makes frozen aliens brittle to extra damage."},
			4: {"upgrade_cost": 950, "title": "Zero-Kelvin Field", "duration": 9.5, "brittle_pct": 0.30, "cd_mult": 0.85, "reveals_cloaked": true, "shatter_pct": 0.0, "desc": "9.5s freeze, heavy brittle bonus, and shorter cooldown."},
			5: {"upgrade_cost": 2200, "title": "Absolute Zero", "duration": 12.0, "brittle_pct": 0.40, "cd_mult": 0.80, "reveals_cloaked": true, "shatter_pct": 0.15, "desc": "12s freeze, massive brittle damage, and shatters low-health non-bosses."},
		},
	},
	"haste": {
		"name": "Overclock",
		"cast_cost": 60,
		"cooldown": 40.0,
		"short_effect": "Supercharge all tower fire & build speed",
		"tiers": {
			1: {"upgrade_cost": 0, "title": "Turbo Feed", "duration": 16.0, "speed_bonus": 0.50, "build_mult": 1.50, "crit_bonus": 0.0, "cd_mult": 1.0, "instant_builds": false, "desc": "Boosts tower fire and build speed for 16s."},
			2: {"upgrade_cost": 260, "title": "Twin Capacitors", "duration": 18.0, "speed_bonus": 0.65, "build_mult": 1.75, "crit_bonus": 0.0, "cd_mult": 1.0, "instant_builds": false, "desc": "Stronger fire and build speed boost for 18s."},
			3: {"upgrade_cost": 450, "title": "Overcharged Slugs", "duration": 20.0, "speed_bonus": 0.80, "build_mult": 2.00, "crit_bonus": 0.15, "cd_mult": 1.0, "instant_builds": false, "desc": "High fire speed and bonus damage for 20s."},
			4: {"upgrade_cost": 900, "title": "Chrono-Dynamo", "duration": 22.0, "speed_bonus": 1.00, "build_mult": 2.25, "crit_bonus": 0.20, "cd_mult": 0.85, "instant_builds": false, "desc": "Doubled fire speed, bonus damage, and shorter cooldown for 22s."},
			5: {"upgrade_cost": 2000, "title": "Hyper-Dilation", "duration": 26.0, "speed_bonus": 1.25, "build_mult": 3.00, "crit_bonus": 0.30, "cd_mult": 0.80, "instant_builds": true, "desc": "Extreme fire speed, heavy bonus damage, and finishes active builds right away."},
		},
	},
	"rewind": {
		"name": "Temporal Rewind",
		"cast_cost": 100,
		"cooldown": 55.0,
		"short_effect": "Yank ALL aliens backward along path!",
		"tiers": {
			1: {"upgrade_cost": 0, "title": "Slipstream Yank", "pushback_pct": 0.18, "paradox_dmg_pct": 0.0, "strip_buffs": false, "stun_sec": 0.0, "cd_mult": 1.0, "desc": "Pulls all active aliens backward along the track."},
			2: {"upgrade_cost": 320, "title": "Disruption Pull", "pushback_pct": 0.24, "paradox_dmg_pct": 0.0, "strip_buffs": true, "stun_sec": 0.0, "cd_mult": 1.0, "desc": "Longer pushback that strips Bio-Mender regen and shields."},
			3: {"upgrade_cost": 550, "title": "Paradox Whiplash", "pushback_pct": 0.30, "paradox_dmg_pct": 0.12, "strip_buffs": true, "stun_sec": 0.0, "cd_mult": 1.0, "desc": "Deep pushback plus heavy Paradox damage on impact."},
			4: {"upgrade_cost": 1100, "title": "Temporal Snap", "pushback_pct": 0.38, "paradox_dmg_pct": 0.15, "strip_buffs": true, "stun_sec": 2.0, "cd_mult": 0.88, "desc": "Far pushback, Paradox damage, and a 2s landing stun."},
			5: {"upgrade_cost": 2600, "title": "Chrono-Snapback", "pushback_pct": 0.48, "paradox_dmg_pct": 0.22, "strip_buffs": true, "stun_sec": 3.0, "cd_mult": 0.80, "desc": "Huge pushback, massive Paradox damage, 3s stun, and buff strip."},
		},
	},
}

# Legacy alias retained for backward-safe reads in older tooling/tests
const TIME_POWERS: Dictionary = {
	"rewind": {
		"name": "Temporal Rewind",
		"short_effect": "Yank aliens backward",
		"cost_label": "Cast: $100",
		"cooldown": 55.0,
		"post_wave_window": 9999.0,
		"mutation": "armoured",
		"mutation_label": "Armoured",
		"hp_bonus_per_stack": 0.0,
	},
	"pause": {
		"name": "Time Freeze",
		"short_effect": "Freeze aliens; towers fire",
		"cost_label": "Cast: $75",
		"duration": 6.0,
		"cooldown": 45.0,
		"mutation": "thaw_hardened",
		"mutation_label": "Thaw-hardened",
		"eff_hp_bonus_per_stack": 0.0,
		"frozen_damage_reduction_per_stack": 0.0,
		"frozen_damage_reduction_cap": 0.0,
	},
	"haste": {
		"name": "Overclock",
		"short_effect": "Towers +50% fire & build",
		"cost_label": "Cast: $60",
		"duration": 16.0,
		"cooldown": 40.0,
		"tower_attack_speed_bonus": 0.50,
		"construction_speed_multiplier": 1.50,
		"mutation": "swift",
		"mutation_label": "Swift",
		"speed_bonus_per_stack": 0.0,
	},
}

# --- v3.2 Tower-Style Chrono-Citadel Upgrades (Base Defense Turret + Paid Weapon Modules, No Sacrifices) ---
const CITADEL_MAX_STAGE: int = 3
const CITADEL_MODULE_MAX_LEVEL: int = 2
const CITADEL_SACRIFICE_THRESHOLD: int = 1200 # Legacy constant kept for compatibility
const CITADEL_STAGES: Dictionary = {
	1: {
		"name": "Defense Turret",
		"cost": 1500,
		"heal_lives": 3,
		"global_speed_bonus": 0.0,
		"supports_sacrifice": false,
		"desc": "Adds twin point-defense turrets to your Citadel (250px range) and restores 3 lives.",
	},
	2: {
		"name": "Chrono-Dreadnought",
		"cost": 6500,
		"heal_lives": 5,
		"global_speed_bonus": 0.15,
		"supports_sacrifice": false,
		"desc": "Adds a map-wide Chrono-Lance, speeds up all towers, and restores 5 lives.",
	},
	3: {
		"name": "Chrono-Singularity",
		"cost": 18000,
		"heal_lives": 20,
		"global_speed_bonus": 0.30,
		"supports_sacrifice": false,
		"desc": "Upgrades all Citadel weapons, speeds up all towers, restores full lives, and pushes aliens back every 10s.",
	},
}

const CITADEL_MODULES_ORDER: Array[String] = ["kinetic", "explosive", "energy", "chrono", "economy"]
const CITADEL_MODULES: Dictionary = {
	"kinetic": {
		"name": "Sabot Cannons",
		"short_name": "Sabot",
		"costs": [1600, 3800],
		"icon": "dmg_piercing",
		"accent": Color(1.0, 0.72, 0.28),
		"desc": "Fires armor-shredding sabot rounds at the strongest alien anywhere on the map.",
	},
	"explosive": {
		"name": "Cluster Barrage",
		"short_name": "Cluster",
		"costs": [1700, 4000],
		"icon": "dmg_normal",
		"accent": Color(1.0, 0.48, 0.24),
		"desc": "Drops explosive shells across the path to clear grouped swarms.",
	},
	"energy": {
		"name": "Sunbeam Array",
		"short_name": "Sunbeam",
		"costs": [1800, 4200],
		"icon": "dmg_laser",
		"accent": Color(1.0, 0.44, 0.92),
		"desc": "Chains laser beams across targets and reveals Cloaked enemies map-wide.",
	},
	"chrono": {
		"name": "Time Field",
		"short_name": "Time Field",
		"costs": [1500, 3600],
		"icon": "dmg_time",
		"accent": Color(0.36, 0.94, 1.0),
		"desc": "Slows all aliens on the map and deals steady Time Decay damage.",
	},
	"economy": {
		"name": "Chrono-Mint",
		"short_name": "Mint",
		"costs": [1600, 3400],
		"icon": "sell",
		"accent": Color(0.38, 0.96, 0.64),
		"desc": "Pays bonus cash every time you clear a wave (+$350 at Lv 1, +$700 at Lv 2).",
	},
}

const ENDLESS_MILESTONES: Dictionary = {
	45: {"title": "Omega Breaker", "research": 15, "cash": 1000},
	50: {"title": "Chrono-Sovereign", "research": 25, "cash": 2000},
	60: {"title": "Singularity Legend", "research": 40, "cash": 4000},
	75: {"title": "Eternal Time God", "research": 60, "cash": 6000},
}

const CITADEL_SACRIFICES: Dictionary = {
	"kinetic": {
		"name": "Quad Sabot Autocannons",
		"source_hint": "Blaster / Annihilator ($1,200+)",
		"desc": "Global anti-boss sabot barrage (180% vs Boss, shreds armor, ignores Shield Auras).",
	},
	"explosive": {
		"name": "Orbital Cluster Barrage",
		"source_hint": "Mortar ($1,200+)",
		"desc": "Map-wide 3-shell heavy AoE bombardment every 2.8s.",
	},
	"energy": {
		"name": "Triple Prismatic Sunbeams",
		"source_hint": "Laser ($1,200+)",
		"desc": "Chaining sunbeams hitting 3 foes + GLOBAL Camo Reveal across entire map!",
	},
	"chrono": {
		"name": "Global Time-Dilation Field",
		"source_hint": "Chrono Slow / Railgun / Relay ($1,200+)",
		"desc": "All enemies on map slowed -20% + constant flat Time Decay!",
	},
	"economy": {
		"name": "Chrono-Mint Core",
		"source_hint": "Sacrifice 1 Refinery",
		"desc": "Generates +$350/wave (+$700 at Stage 3) bonus cash on every wave clear!",
	},
}

# Surge disabled in v3.0 (constants retained cleanly for zero-break compatibility)
const SURGE_ENABLED: bool = false
const SURGE_WAVE_SPAN: int = 5
const SURGE_BASE_WINDOW: float = 950.0
const SURGE_WARNING_AMBER: float = 15.0
const SURGE_WARNING_RED: float = 7.0
const SURGE_ATTACK_SPEED_FACTOR: float = 1.0

# --- Manipulator Upgrades (legacy constants retained for compatibility) ---
const MANIPULATOR_MAX_LEVEL: int = 5
const MANIPULATOR_UPGRADES: Dictionary = {
	2: {"cost": 260, "build_time": 10.0, "benefit_text": "Faster power cooldowns", "cooldown_multiplier": 0.85},
	3: {"cost": 250, "build_time": 15.0, "benefit_text": "Extended ability durations", "pause_duration": 10.0, "haste_duration": 36.0},
	4: {"cost": 400, "build_time": 20.0, "benefit_text": "Enhanced Chrono Core", "surge_window": 1140.0, "surge_wave_span": 6},
	5: {"cost": 600, "build_time": 25.0, "benefit_text": "Citadel Overdrive", "base_attack_charge_multiplier": 0.80},
}

# --- Enemy Rift & Mission Levels (Wave 40 Milestone -> Endless Freeplay!) ---
const ENEMY_BASE_MAX_HP: int = 500
const MAX_MISSION_LEVELS: int = 5
const BASE_ATTACK_DEFAULT_LEVEL: int = 3
const BASE_ATTACK_TEST_DAMAGE_OVERRIDE: int = 167
const BASE_ATTACK_COST: int = 450
const BASE_ATTACK_CHARGE_TIME: float = 30.0
const BASE_ATTACK_FIRE_WARNING_TIME: float = 1.0

const LEVELS: Dictionary = {
	1: {
		"planet_id": "aegis_prime",
		"planet_name": "Outer Surface",
		"biome": "Rock 42 Mining Pads",
		"campaign_chapter": 1,
		"ambient_fx": "lunar_dust",
		"name": "Rock 42: Outer Surface",
		"short_name": "1. Outer Surface",
		"zone_type": "4 Horizontal Row Decks",
		"shots_required": 3,
		"modifier_label": "Standard Mining Rules",
		"enemy_hp_bonus": 0.0,
		"tower_range_bonus": 0.0,
		"blitzer_speed_bonus": 0.0,
		"bounty_bonus": 0.0,
		"starting_money_bonus": 0,
		"description": "Dusty outer surface pads on Rock 42 with 4 wide deck rows. Clear 40 waves of space termites to lock down the surface and open Endless.",
		"campaign_briefing_title": "SECTOR 1: ROCK 42 OUTER SURFACE",
		"campaign_briefing_body": "Space termites chewed past the surface airlock and took Earl's Stasis Lunchbox. I bolted Earl inside the workshop for his own safety and wired his spare lunchbox coil into the printer. Hold all 40 waves!",
		"campaign_victory_title": "OUTER SURFACE CLEAR - SECTOR 1 DONE!",
		"campaign_victory_body": "Surface pads are pest-free! Bad news: sensors show termites swarming inside the Breakroom & Utility Decks downstairs. Push Endless here or head to Sector 2.",
	},
	2: {
		"planet_id": "verdant_9",
		"planet_name": "Utility Decks",
		"biome": "Breakroom & Utility Shafts",
		"campaign_chapter": 2,
		"ambient_fx": "jungle_spores",
		"name": "Rock 42: Utility Decks",
		"short_name": "2. Utility Decks",
		"zone_type": "3 Vertical Corridor Decks",
		"shots_required": 3,
		"modifier_label": "Sector Mod: Blitzers +12% faster",
		"enemy_hp_bonus": 0.0,
		"tower_range_bonus": 0.0,
		"blitzer_speed_bonus": 0.12,
		"bounty_bonus": 0.0,
		"starting_money_bonus": 0,
		"description": "Fluorescent maintenance halls and breakroom vents on Rock 42. Slick floors make Blitzers zip +12% faster down the vertical lanes.",
		"campaign_briefing_title": "SECTOR 2: BREAKROOM & UTILITY DECKS",
		"campaign_briefing_body": "The bugs raided the breakroom and found the coffee grounds. Watch the long vertical service shafts: shiny Blitzers sprint +12% faster on waxed linoleum.",
		"campaign_victory_title": "UTILITY DECKS CLEAR - SECTOR 2 DONE!",
		"campaign_victory_body": "Breakroom stabilized (tuna melt still unaccounted for). Termite heat signatures just dropped down into the Cryo-Coolant Shafts in Sector 3.",
	},
	3: {
		"planet_id": "cryo_vesper",
		"planet_name": "Cryo-Coolant",
		"biome": "Sub-Zero Condenser Shafts",
		"campaign_chapter": 3,
		"ambient_fx": "ice_snow",
		"name": "Rock 42: Cryo-Coolant",
		"short_name": "3. Cryo-Coolant",
		"zone_type": "4 Central Condenser Islands",
		"shots_required": 4,
		"modifier_label": "Sector Mod: All towers +8% range",
		"enemy_hp_bonus": 0.0,
		"tower_range_bonus": 0.08,
		"blitzer_speed_bonus": 0.0,
		"bounty_bonus": 0.0,
		"starting_money_bonus": 0,
		"description": "Chilly nitrogen shafts below the utility deck. Clear sub-zero air gives every turret +8% range across 4 central condenser pads.",
		"campaign_briefing_title": "SECTOR 3: CRYO-COOLANT SHAFTS",
		"campaign_briefing_body": "Cold air down here keeps every sensor lens crystal clear (+8% tower range). Earl says his toes are numb, so I rerouted workshop heat to the turrets.",
		"campaign_victory_title": "CRYO SHAFTS CLEAR - SECTOR 3 DONE!",
		"campaign_victory_body": "Coolant pumps saved! Unfortunately, the pests chewed straight through the bulkhead into the Smelting Tunnels. On to Sector 4.",
	},
	4: {
		"planet_id": "pyro_forge",
		"planet_name": "Smelting Tunnels",
		"biome": "Molten Slag Foundry",
		"campaign_chapter": 4,
		"ambient_fx": "volcanic_embers",
		"name": "Rock 42: Smelting Tunnels",
		"short_name": "4. Smelting Tunnels",
		"zone_type": "4 Spiral Foundry Pockets",
		"shots_required": 4,
		"modifier_label": "Sector Mod: +$40 start | Pests +8% HP",
		"enemy_hp_bonus": 0.08,
		"tower_range_bonus": 0.0,
		"blitzer_speed_bonus": 0.0,
		"bounty_bonus": 0.0,
		"starting_money_bonus": 40,
		"description": "Tight foundry spiral around the central main core. Termites ate hardened slag (+8% HP), so H.E.L.P.E.R. released +$40 in extra scrap funds.",
		"campaign_briefing_title": "SECTOR 4: SMELTING TUNNELS",
		"campaign_briefing_body": "The bugs have been chewing furnace lining (+8% HP), so I unlocked +$40 from the petty-cash hopper. Guard the central core while they loop the smelter.",
		"campaign_victory_title": "SMELTING TUNNELS CLEAR - SECTOR 4 DONE!",
		"campaign_victory_body": "Foundry cleared! One problem left: the bugs that swallowed Earl's lunchbox coil nested right beneath the main building in Sector 5.",
	},
	5: {
		"planet_id": "xeno_singularity",
		"planet_name": "Paradox Core",
		"biome": "Main Core & Lower Hive",
		"campaign_chapter": 5,
		"ambient_fx": "void_ash",
		"name": "Rock 42: Paradox Core",
		"short_name": "5. Paradox Core",
		"zone_type": "5 Switchback Core Tunnels",
		"shots_required": 5,
		"modifier_label": "Sector Mod: Pests +15% HP | +10% Salvage",
		"enemy_hp_bonus": 0.15,
		"tower_range_bonus": 0.0,
		"blitzer_speed_bonus": 0.0,
		"bounty_bonus": 0.10,
		"starting_money_bonus": 0,
		"description": "The flooded chronal basement of Rock 42. Centuries of lunchbox runoff boosted every bug (+15% HP, +10% salvage). Bring Apex fusions.",
		"campaign_briefing_title": "SECTOR 5: THE PARADOX CORE",
		"campaign_briefing_body": "Good news: we found your tuna melt! Bad news: it is inside the basement hive, and core runoff gave these termites +15% HP (+10% salvage). Do not let me erase the asteroid, Earl.",
		"campaign_victory_title": "ROCK 42 PEST-FREE - SHIFT COMPLETE!",
		"campaign_victory_body": "Basement purged! Earl unplugged the timeline and plugged it back in, and Rock 42 is mostly still in this century. Keep pushing Endless or chase all 15 Stars!",
	},
}


static func compute_campaign_stars(cleared: bool, lives_left: int, diff_key: String) -> int:
	if not cleared:
		return 0
	var is_hard_plus: bool = (diff_key == "hard" or diff_key == "nightmare")
	if lives_left >= PLAYER_STARTING_LIVES or (is_hard_plus and lives_left >= 15):
		return 3
	if lives_left >= 15 or is_hard_plus:
		return 2
	return 1


static func format_star_badge(stars: int) -> String:
	var s: int = clampi(stars, 0, 3)
	if s == 3:
		return "[***]"
	if s == 2:
		return "[** ]"
	if s == 1:
		return "[*  ]"
	return "[   ]"


static func get_wave_length(wave_number: int) -> float:
	return WAVE_BASE_LENGTH_SECONDS + WAVE_LENGTH_ADD_PER_WAVE * float(maxi(0, wave_number - 1))


static func get_spend_pct(wave_number: int) -> float:
	if wave_number <= 1:
		return 0.90
	if wave_number % 10 == 0:
		return 0.90 # Boss wave 10, 20, 30... 90% reset
	if wave_number < 10:
		return 0.90 - 0.01 * float(wave_number - 1) # W1=90%..W9=82%
	return 0.90 - 0.01 * float(wave_number % 10)    # W11=89%..W19=81%


static func get_tower_upgrade_cost(stat_key: String, current_level: int, tower_type: String = "") -> int:
	var idx: int = clampi(current_level, 0, TOWER_UPGRADE_MAX_LEVEL - 1)
	if tower_type == "" or not TOWERS.has(tower_type):
		if stat_key == "range":
			return TOWER_RANGE_UPGRADE_COSTS[idx]
		return TOWER_UPGRADE_COSTS[idx]
	var base_cost: float = float(TOWERS[tower_type]["cost"])
	if stat_key == "range":
		var extra: float = maxf(0.0, base_cost - 110.0) * TOWER_RANGE_EXTRA_RATIOS[idx]
		return int(round((float(TOWER_RANGE_UPGRADE_COSTS[idx]) + extra) / 5.0)) * 5
	var scaled: float = float(TOWER_UPGRADE_BASE_COSTS[idx]) + base_cost * TOWER_UPGRADE_COST_RATIOS[idx]
	return int(round(scaled / 5.0)) * 5


static func get_stat_upgrade_investment_value(
	tower_type: String,
	stat_key: String,
	lvl: int,
	extra_credit: int = 0
) -> int:
	var clamped_lvl: int = clampi(lvl, 0, TOWER_UPGRADE_MAX_LEVEL)
	var total: int = maxi(0, extra_credit)
	for i in range(clamped_lvl):
		total += get_tower_upgrade_cost(stat_key, i, tower_type)
	return total


static func get_upgrade_investment_value(tower_type: String, lvls: Dictionary, credits: Dictionary = {}) -> int:
	var total: int = 0
	for k in ["damage", "range", "fire_rate"]:
		total += get_stat_upgrade_investment_value(
			tower_type,
			k,
			int(lvls.get(k, 0)),
			int(credits.get(k, 0))
		)
	return total


const CROSSPATH_SECONDARY_MAX_LEVEL: int = 2
const CROSSPATH_PRIMARY_LOCK_THRESHOLD: int = 3
const UPGRADE_TRACK_KEYS: Array[String] = ["damage", "fire_rate", "range"]


static func get_crosspath_max_level(levels: Dictionary, stat_key: String) -> int:
	var cur: int = clampi(int(levels.get(stat_key, 0)), 0, TOWER_UPGRADE_MAX_LEVEL)
	var other_active: int = 0
	var other_has_primary: bool = false
	for k in UPGRADE_TRACK_KEYS:
		if k == stat_key:
			continue
		var lv: int = int(levels.get(k, 0))
		if lv > 0:
			other_active += 1
		if lv >= CROSSPATH_PRIMARY_LOCK_THRESHOLD:
			other_has_primary = true
	if cur == 0 and other_active >= 2:
		return 0
	if other_has_primary:
		return CROSSPATH_SECONDARY_MAX_LEVEL
	return TOWER_UPGRADE_MAX_LEVEL


static func get_crosspath_block_reason(levels: Dictionary, stat_key: String) -> String:
	var cur: int = clampi(int(levels.get(stat_key, 0)), 0, TOWER_UPGRADE_MAX_LEVEL)
	var max_lv: int = get_crosspath_max_level(levels, stat_key)
	if max_lv == 0 and cur == 0:
		return "PATH CLOSED"
	if cur >= TOWER_UPGRADE_MAX_LEVEL:
		return "MAX"
	if cur >= max_lv:
		return "PATH CLOSED"
	return ""


static func get_tower_buy_cost(tower_type: String) -> int:
	if not TOWERS.has(tower_type):
		return 0
	var cfg: Dictionary = TOWERS[tower_type]
	if bool(cfg.get("is_combo", false)):
		var rec: Array = cfg.get("recipe", [])
		if rec.size() == 2 and TOWERS.has(str(rec[0])) and TOWERS.has(str(rec[1])):
			return int(TOWERS[str(rec[0])]["cost"]) + int(TOWERS[str(rec[1])]["cost"]) + get_merge_surcharge(str(rec[0]), str(rec[1]))
	return int(cfg.get("cost", 0))


static func convert_upgrade_dollars_to_track(
	combo_type: String,
	stat_key: String,
	dollar_budget: int,
	max_level_cap: int = TOWER_UPGRADE_MAX_LEVEL
) -> Dictionary:
	var cap: int = clampi(max_level_cap, 0, TOWER_UPGRADE_MAX_LEVEL)
	var remaining: int = maxi(0, dollar_budget)
	var unlocked: int = 0
	while unlocked < cap:
		var step_cost: int = get_tower_upgrade_cost(stat_key, unlocked, combo_type)
		if step_cost <= 0 or remaining < step_cost:
			break
		remaining -= step_cost
		unlocked += 1
	if unlocked >= cap:
		remaining = 0
	return {"level": unlocked, "credit": remaining}


static func compute_merged_upgrade_tracks(
	type_a: String,
	levels_a: Dictionary,
	credit_a: Dictionary,
	type_b: String,
	levels_b: Dictionary,
	credit_b: Dictionary,
	combo_type: String
) -> Dictionary:
	var out_levels: Dictionary = {"damage": 0, "range": 0, "fire_rate": 0}
	var out_credits: Dictionary = {"damage": 0, "range": 0, "fire_rate": 0}
	var budgets: Dictionary = {}
	var total_dollars: int = 0
	for k in UPGRADE_TRACK_KEYS:
		var budget: int = get_stat_upgrade_investment_value(type_a, k, int(levels_a.get(k, 0)), int(credit_a.get(k, 0)))
		budget += get_stat_upgrade_investment_value(type_b, k, int(levels_b.get(k, 0)), int(credit_b.get(k, 0)))
		budgets[k] = budget
		total_dollars += budget
	# Rank tracks by invested dollars descending so BTD6 5-2-0 crosspathing keeps the 2 highest paths
	# and rolls any 3rd-track investment into the primary track without losing player dollars.
	var ranked: Array[String] = ["damage", "fire_rate", "range"]
	ranked.sort_custom(func(x: String, y: String) -> bool: return int(budgets[x]) > int(budgets[y]))
	var primary_k: String = ranked[0]
	var secondary_k: String = ranked[1]
	var dropped_k: String = ranked[2]
	var primary_budget: int = int(budgets[primary_k]) + int(budgets[dropped_k])
	var conv_p: Dictionary = convert_upgrade_dollars_to_track(combo_type, primary_k, primary_budget, TOWER_UPGRADE_MAX_LEVEL)
	out_levels[primary_k] = int(conv_p["level"])
	out_credits[primary_k] = int(conv_p["credit"])
	var sec_cap: int = CROSSPATH_SECONDARY_MAX_LEVEL if int(out_levels[primary_k]) >= CROSSPATH_PRIMARY_LOCK_THRESHOLD else TOWER_UPGRADE_MAX_LEVEL
	var conv_s: Dictionary = convert_upgrade_dollars_to_track(combo_type, secondary_k, int(budgets[secondary_k]), sec_cap)
	out_levels[secondary_k] = int(conv_s["level"])
	out_credits[secondary_k] = int(conv_s["credit"])
	return {
		"levels": out_levels,
		"credits": out_credits,
		"total_dollar_credit": total_dollars,
	}


const MERGE_UPGRADE_SYNC_RATIO: float = 0.0

static func get_merge_upgrade_transfer_fee(
	_type_a: String,
	_levels_a: Dictionary,
	_type_b: String,
	_levels_b: Dictionary,
	_combo_type: String
) -> int:
	# Dollars spent on parent upgrades now carry over 1:1 into the fused tower's upgrade tracks,
	# so there is no separate upgrade-sync tax.
	return 0


static func get_damage_multiplier(damage_type: String, armour_tags: Array) -> float:
	if not DAMAGE_MATRIX.has(damage_type):
		return 1.0
	var row: Dictionary = DAMAGE_MATRIX[damage_type]
	var mult: float = 1.0
	for tag in armour_tags:
		mult *= float(row.get(tag, 1.0))
	if damage_type == "Time":
		# Time caps upside at 1.50x (so Armored+Reflective Juggernaut stays 1.50x)
		# while honoring Mutated's 0.30x resistance (Armored+Mutated Colossus = 0.36x!).
		return minf(1.50, mult)
	return mult


static func is_combo_tower(tower_type: String) -> bool:
	return TOWERS.has(tower_type) and bool(TOWERS[tower_type].get("is_combo", false))


static func get_combo_key(type_a: String, type_b: String) -> String:
	var ia: int = BASE_TOWER_KEYS.find(type_a)
	var ib: int = BASE_TOWER_KEYS.find(type_b)
	if ia < 0 or ib < 0:
		return ""
	var k: String = "%s+%s" % [type_a, type_b] if ia <= ib else "%s+%s" % [type_b, type_a]
	return k if TOWERS.has(k) else ""


static func get_merge_surcharge(type_a: String, type_b: String) -> int:
	var ck: String = get_combo_key(type_a, type_b)
	if ck != "" and TOWERS[ck].has("merge_fee"):
		var scaled_fee: float = float(int(TOWERS[ck]["merge_fee"])) * MERGE_FEE_MULTIPLIER
		return int(round(scaled_fee / 5.0)) * 5
	var raw: float = float(int(TOWERS[type_a]["cost"]) + int(TOWERS[type_b]["cost"])) * MERGE_SURCHARGE_RATIO * MERGE_FEE_MULTIPLIER
	return int(round(raw / 5.0)) * 5


static func get_merge_build_time(type_a: String, type_b: String) -> float:
	var ck: String = get_combo_key(type_a, type_b)
	if ck != "":
		return float(TOWERS[ck]["build_time"])
	return roundf((float(TOWERS[type_a]["build_time"]) + float(TOWERS[type_b]["build_time"])) * MERGE_BUILD_TIME_RATIO * 2.0) * 0.5


static func get_combo_evolution_cfg(combo_type: String, target_apex_tier: int) -> Dictionary:
	if not COMBO_EVOLUTIONS.has(combo_type):
		return {}
	var key: String = "t4" if target_apex_tier == 1 else ("t5" if target_apex_tier == 2 else "")
	if key == "":
		return {}
	return COMBO_EVOLUTIONS[combo_type].get(key, {})


static func get_refinery_tier_cfg(tier: int) -> Dictionary:
	return REFINERY_TIERS.get(clampi(tier, 1, REFINERY_MAX_TIER), REFINERY_TIERS[1])


static func get_time_ability_tier_cfg(ability_key: String, tier: int) -> Dictionary:
	var ab: Dictionary = TIME_ABILITIES.get(ability_key, {})
	if ab.is_empty():
		return {}
	var tiers: Dictionary = ab.get("tiers", {})
	var t: int = clampi(tier, 1, TIME_ABILITY_MAX_TIER)
	return tiers.get(t, {})


static func get_tower_sacrifice_categories(tower_type: String) -> Array[String]:
	var cats: Array[String] = []
	var parts: PackedStringArray = tower_type.split("+")
	for p in parts:
		var c: String = ""
		if p == "blaster" or p == "annihilator":
			c = "kinetic"
		elif p == "mortar":
			c = "explosive"
		elif p == "laser":
			c = "energy"
		elif p == "slow" or p == "railgun" or p == "relay":
			c = "chrono"
		if c != "" and not cats.has(c):
			cats.append(c)
	return cats
