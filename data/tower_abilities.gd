extends RefCounted

const FusionAbilitiesScript = preload("res://data/fusion_abilities.gd")

## Bloons-inspired Named Ability Tracks for all 7 Base Towers (105 abilities)
## + all 28 Bespoke Fusion Towers (420 tailored fusion abilities via FusionAbilitiesData).
## Every tower uses BTD6 5-2-0 crosspathing with zero parent-kit double-dipping.

const TRACK_META: Dictionary = {
	"blaster": {
		"lore": "Started as an asteroid rock-chipper bolted to the hull.",
		"tracks": {"damage": "Heavy Slug", "fire_rate": "Rapid Loader", "range": "Spotter Rig"},
	},
	"mortar": {
		"lore": "Repurposed pneumatic parcel launcher built to lob crates across mining shafts.",
		"tracks": {"damage": "Heavy Ordnance", "fire_rate": "Pneumatic Loader", "range": "Signal Flares"},
	},
	"laser": {
		"lore": "Industrial ore-cutting mining beam cranked past OSHA limits.",
		"tracks": {"damage": "Thermal Cutter", "fire_rate": "Split Prism", "range": "Optical Alignment"},
	},
	"slow": {
		"lore": "Reverse-engineered from Earl's Stasis Lunchbox coil. Emits a 360-degree Time Wave.",
		"tracks": {"damage": "Entropy Decay", "fire_rate": "Perma-Lag Coil", "range": "Wide Field"},
	},
	"railgun": {
		"lore": "Lunchbox stasis coil wired straight into a linear accelerator.",
		"tracks": {"damage": "Paradox Slug", "fire_rate": "Capacitor Bank", "range": "Long-Shaft Scope"},
	},
	"annihilator": {
		"lore": "Automated rock-hauler drone pad launching 3 armed mining drones along customizable patrol routes.",
		"tracks": {"damage": "Drone Ordnance", "fire_rate": "Thruster Bay", "range": "Flight Nav"},
	},
	"relay": {
		"lore": "Automated site intercom and fab-drone hub boosting nearby turrets.",
		"tracks": {"damage": "Fire Control", "fire_rate": "Logistics Hub", "range": "Radar Network"},
	},
}

const ABILITIES: Dictionary = {
	"blaster": {
		"damage": [
			{"name": "Hollow-Point Slugs", "desc": "Harder slugs that chip off 1 stack of bug armor on hit.", "mods": {"armor_shred_stacks": 1}},
			{"name": "Chitin Shredder", "desc": "Strips up to 2 stacks of armor per target.", "mods": {"armor_shred_stacks": 2}},
			{"name": "Depleted Ore Core", "desc": "Every 5th shot cracks armor for 1.35x burst damage.", "mods": {"armor_shred_stacks": 2, "armor_crack_every": 5, "armor_crack_mult": 1.35}},
			{"name": "Tungsten Sabot", "desc": "Shots punch through 2 lined-up bugs and shred 3 armor stacks.", "mods": {"armor_shred_stacks": 3, "armor_crack_every": 5, "armor_crack_mult": 1.40, "bonus_pierce": 1}},
			{"name": "Quarry-Buster Rounds", "desc": "Pierces 3 bugs, cracks every 4th shot (1.6x), executes below 10% HP.", "mods": {"armor_shred_stacks": 3, "armor_crack_every": 4, "armor_crack_mult": 1.60, "bonus_pierce": 2, "execute_hp_pct": 0.10}},
		],
		"fire_rate": [
			{"name": "Oiled Belt Feed", "desc": "Faster reload cycle for steady swarm clearing.", "mods": {}},
			{"name": "Twin-Link Receiver", "desc": "Faster fire plus every 4th shot ricochets to 1 nearby bug.", "mods": {"ricochet_every": 4, "ricochet_bounces": 1}},
			{"name": "Over-Gassed Bolt", "desc": "High fire speed; every 3rd shot ricochets to 1 nearby bug.", "mods": {"ricochet_every": 3, "ricochet_bounces": 1}},
			{"name": "Rotary Drum", "desc": "Every 2nd shot ricochets across 2 nearby bugs.", "mods": {"ricochet_every": 2, "ricochet_bounces": 2}},
			{"name": "Bullet Hose", "desc": "Every shot ricochets across 2 bugs and stops bug healing.", "mods": {"ricochet_every": 1, "ricochet_bounces": 2, "anti_regen": true}},
		],
		"range": [
			{"name": "Long Bore Barrel", "desc": "Extended barrel reach across nearby lanes.", "mods": {}},
			{"name": "IR Dust Scope", "desc": "Detects Cloaked bugs and deals +25% bonus damage to them.", "mods": {}},
			{"name": "Tracer Paint", "desc": "Strips Cloak off hit bugs for 4.5s so every tower can shoot them.", "mods": {"reveals_cloaked": true}},
			{"name": "Spotter Mark", "desc": "Strips Cloak and marks targets to take +12% more damage from all towers.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.12}},
			{"name": "Kill-Box Beacon", "desc": "Marks targets for +22% team damage and +15% bonus vs Bosses.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.22, "boss_dmg_bonus": 0.15}},
		],
	},
	"mortar": {
		"damage": [
			{"name": "Packed Crates", "desc": "Heavier payload with +10% wider blast radius.", "mods": {"splash_mult": 1.10}},
			{"name": "Shrapnel Frags", "desc": "Shells burst into 2 mini-bomblets around impact.", "mods": {"splash_mult": 1.12, "bonus_mirv": 2}},
			{"name": "Napalm Grease", "desc": "Leaves burning slag bursts (24 AoE) that stop bug healing.", "mods": {"splash_mult": 1.16, "bonus_mirv": 2, "slag_nova_dmg": 24.0, "anti_regen": true}},
			{"name": "Recursive Cluster", "desc": "Splits into 4 cluster sub-shells, melts 2 armor, 40 slag AoE.", "mods": {"splash_mult": 1.22, "bonus_mirv": 4, "armor_shred_stacks": 2, "slag_nova_dmg": 40.0, "anti_regen": true}},
			{"name": "Bunker-Cracker Crate", "desc": "5 cluster shells, 0.55s blast stun, 3 armor shred, 60 slag AoE.", "mods": {"splash_mult": 1.28, "bonus_mirv": 5, "stun_duration": 0.55, "armor_shred_stacks": 3, "slag_nova_dmg": 60.0, "anti_regen": true}},
		],
		"fire_rate": [
			{"name": "Greased Chute", "desc": "Quicker shell loading between blasts.", "mods": {}},
			{"name": "Twin-Piston Ram", "desc": "Faster lob plus 0.22s concussive shock stun on blast.", "mods": {"stun_duration": 0.22}},
			{"name": "Pressure Valve", "desc": "Rapid shells with 0.35s splash stun.", "mods": {"stun_duration": 0.35}},
			{"name": "Auto-Hopper", "desc": "Fast volley; stunned bugs take +12% extra damage.", "mods": {"stun_duration": 0.42, "flare_mark_pct": 0.12}},
			{"name": "Express Freight Barrage", "desc": "Relentless barrage with 0.50s stun and +22% blast vulnerability.", "mods": {"stun_duration": 0.50, "flare_mark_pct": 0.22}},
		],
		"range": [
			{"name": "Elevated Tube", "desc": "Longer parcel delivery arc.", "mods": {}},
			{"name": "Signal Flare", "desc": "Detects Cloaked bugs and strips Cloak from everyone in the blast.", "mods": {"reveals_cloaked": true}},
			{"name": "Phosphor Marking", "desc": "Strips Cloak and marks splashed bugs to take +10% team damage.", "mods": {"reveals_cloaked": true, "flare_mark_pct": 0.10}},
			{"name": "Wide Canopy Shell", "desc": "+20% blast radius, strips Cloak, stops healing, +16% team mark.", "mods": {"reveals_cloaked": true, "flare_mark_pct": 0.16, "anti_regen": true, "splash_mult": 1.20}},
			{"name": "Orbital Parcel Drop", "desc": "Every 5th shell drops a heavy orbital beam (+24% mark, +26% blast).", "mods": {"reveals_cloaked": true, "flare_mark_pct": 0.24, "anti_regen": true, "splash_mult": 1.26, "orbital_every": 5, "orbital_dmg_mult": 1.60}},
		],
	},
	"laser": {
		"damage": [
			{"name": "Focused Lens", "desc": "Beam locks on and heats up +6% per hit (up to 4 stacks).", "mods": {"ramps_damage": true, "ramp_per_stack": 0.06, "ramp_max_stacks": 4}},
			{"name": "Plasma Bore", "desc": "Ramps up to 6 stacks (+8%/hit) and stops target healing.", "mods": {"ramps_damage": true, "ramp_per_stack": 0.08, "ramp_max_stacks": 6, "anti_regen": true}},
			{"name": "Slag Melter", "desc": "Shreds 2 armor stacks and pops 28 AoE slag bursts on death.", "mods": {"ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 7, "armor_shred_stacks": 2, "slag_nova_dmg": 28.0, "anti_regen": true}},
			{"name": "Overheated Core", "desc": "9-stack heat ramp and burns straight through Reflective mirrors.", "mods": {"ramps_damage": true, "ramp_per_stack": 0.10, "ramp_max_stacks": 9, "armor_shred_stacks": 3, "slag_nova_dmg": 45.0, "anti_regen": true, "ignore_reflective": true}},
			{"name": "Core-Drill Meltdown", "desc": "12-stack meltdown beam, ignores Reflective armor, 75 slag AoE.", "mods": {"ramps_damage": true, "ramp_per_stack": 0.11, "ramp_max_stacks": 12, "armor_shred_stacks": 4, "slag_nova_dmg": 75.0, "anti_regen": true, "ignore_reflective": true}},
		],
		"fire_rate": [
			{"name": "Pulse Capacitor", "desc": "Faster laser beam ticks.", "mods": {}},
			{"name": "Split Prism", "desc": "Every 3rd beam forks to 1 nearby bug for 65% damage.", "mods": {"ricochet_every": 3, "ricochet_bounces": 1}},
			{"name": "Twin Refractors", "desc": "Every 2nd beam forks across 2 nearby bugs.", "mods": {"ricochet_every": 2, "ricochet_bounces": 2}},
			{"name": "Mirror Array", "desc": "Every beam chains across 2 bugs and cuts through 2 in a line.", "mods": {"ricochet_every": 1, "ricochet_bounces": 2, "bonus_pierce": 1}},
			{"name": "Disco Furnace", "desc": "Every beam chains across 3 bugs and pierces 3 in a line.", "mods": {"ricochet_every": 1, "ricochet_bounces": 3, "bonus_pierce": 2}},
		],
		"range": [
			{"name": "Collimator Tube", "desc": "Longer beam reach down mining corridors.", "mods": {}},
			{"name": "UV Dust Sensor", "desc": "Detects Cloaked bugs and burns them for +25% bonus damage.", "mods": {}},
			{"name": "Glare Stripper", "desc": "Strips Cloak for 4.5s and marks targets for +10% team damage.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.10}},
			{"name": "Target Lock Optics", "desc": "First beam on a fresh bug hits +35% harder (+16% team mark).", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.16, "opener_bonus_pct": 0.35}},
			{"name": "Deep-Shaft Laser", "desc": "+60% opener lock, +22% team mark, executes below 10% HP.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.22, "opener_bonus_pct": 0.60, "execute_hp_pct": 0.10}},
		],
	},
	"slow": {
		"damage": [
			{"name": "Stale-Air Field", "desc": "Time Wave deals flat Entropy Decay damage over time.", "mods": {}},
			{"name": "Brittle Frost", "desc": "Slowed bugs become Brittle and take +12% more damage from all towers.", "mods": {"paint_mark_pct": 0.12}},
			{"name": "Rust Rot", "desc": "Stronger Decay plus stops all bug healing and regeneration.", "mods": {"paint_mark_pct": 0.16, "anti_regen": true}},
			{"name": "Age-Shift Wave", "desc": "Shreds 2 armor stacks and makes bugs +22% brittle.", "mods": {"paint_mark_pct": 0.22, "armor_shred_stacks": 2, "anti_regen": true}},
			{"name": "Absolute Stale", "desc": "Heavy Decay, +30% Brittle debuff, executes bugs under 12% HP.", "mods": {"paint_mark_pct": 0.30, "armor_shred_stacks": 3, "anti_regen": true, "execute_hp_pct": 0.12}},
		],
		"fire_rate": [
			{"name": "Warm-Up Coil", "desc": "Faster 360-degree Time Wave pulses.", "mods": {}},
			{"name": "Perma-Lag", "desc": "Slow lasts +1.2s longer and slows bugs +5% deeper.", "mods": {"slow_add": 0.05, "slow_dur_add": 1.2}},
			{"name": "Chrono Stutter", "desc": "Pulses briefly stagger bugs for 0.20s (+8% deeper slow).", "mods": {"slow_add": 0.08, "slow_dur_add": 1.8, "stun_duration": 0.20}},
			{"name": "Deep Stasis", "desc": "+12% deeper slow (up to 40% cap) and 0.28s stagger on every wave.", "mods": {"slow_add": 0.12, "slow_dur_add": 2.4, "stun_duration": 0.28}},
			{"name": "Lunchbox Overdrive", "desc": "Hits the 40% slow cap with +3.0s slow duration and 0.35s stagger.", "mods": {"slow_add": 0.15, "slow_dur_add": 3.0, "stun_duration": 0.35}},
		],
		"range": [
			{"name": "Extended Coil", "desc": "Wider 360-degree Time Wave sphere.", "mods": {}},
			{"name": "Phase Sensor", "desc": "Detects Cloaked bugs and strips Cloak inside the Time Wave.", "mods": {"reveals_cloaked": true}},
			{"name": "Leakage Dome", "desc": "Wider sphere that strips Cloak and stops healing inside the wave.", "mods": {"reveals_cloaked": true, "anti_regen": true}},
			{"name": "Gravity Well", "desc": "Dense Chrono wave strips Cloak, stops healing, and shreds 2 armor.", "mods": {"reveals_cloaked": true, "anti_regen": true, "armor_shred_stacks": 2}},
			{"name": "Breakroom Singularity", "desc": "Huge Time Wave sphere with 2 armor shred and +18% Brittle mark.", "mods": {"reveals_cloaked": true, "anti_regen": true, "armor_shred_stacks": 2, "paint_mark_pct": 0.18}},
		],
	},
	"railgun": {
		"damage": [
			{"name": "Heavy Decay Core", "desc": "Stronger Time Decay ticks that stop target healing.", "mods": {"anti_regen": true}},
			{"name": "Maim Shot", "desc": "Rail slugs stagger hit bugs for 0.55s stun.", "mods": {"stun_duration": 0.55, "anti_regen": true}},
			{"name": "Temporal Penetrator", "desc": "Pierces 2 bugs in a line, 0.75s Maim stun, shreds 2 armor.", "mods": {"bonus_pierce": 1, "stun_duration": 0.75, "armor_shred_stacks": 2, "anti_regen": true}},
			{"name": "Chrono-Cripple", "desc": "Pierces 3 bugs, 0.95s stun, marks Bosses for +20% team damage.", "mods": {"bonus_pierce": 2, "stun_duration": 0.95, "armor_shred_stacks": 3, "boss_mark_pct": 0.20, "anti_regen": true}},
			{"name": "Tomorrow's Impact", "desc": "Pierces 4 bugs, 1.2s stun, +30% Boss mark, executes under 15% HP.", "mods": {"bonus_pierce": 3, "stun_duration": 1.20, "armor_shred_stacks": 4, "boss_mark_pct": 0.30, "execute_hp_pct": 0.15, "anti_regen": true}},
		],
		"fire_rate": [
			{"name": "Fast Charge", "desc": "Faster capacitor recharge between sniper shots.", "mods": {}},
			{"name": "First-Strike Capacitor", "desc": "+30% bonus damage on the first shot against each fresh bug.", "mods": {"opener_bonus_pct": 0.30}},
			{"name": "Chain Feedback", "desc": "Every 3rd shot arcs to 1 nearby bug (+45% ambush opener).", "mods": {"opener_bonus_pct": 0.45, "ricochet_every": 3, "ricochet_bounces": 1}},
			{"name": "Overclocked Rails", "desc": "Every 2nd shot arcs across 2 bugs and slows +5% deeper (40% cap).", "mods": {"opener_bonus_pct": 0.60, "ricochet_every": 2, "ricochet_bounces": 2, "slow_add": 0.05}},
			{"name": "Paradox Repeater", "desc": "Every shot arcs across 2 bugs with +80% ambush opener (40% slow cap).", "mods": {"opener_bonus_pct": 0.80, "ricochet_every": 1, "ricochet_bounces": 2, "slow_add": 0.08}},
		],
		"range": [
			{"name": "Bore-Sight Rail", "desc": "Longer railgun sightline down asteroid lanes.", "mods": {}},
			{"name": "Thermal Tracker", "desc": "Detects Cloaked bugs and strips their Cloak for 4.5s on hit.", "mods": {"reveals_cloaked": true}},
			{"name": "Spotter Telemetry", "desc": "Strips Cloak and paints targets for +12% team damage.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.12}},
			{"name": "Weakpoint Scanner", "desc": "+20% bonus Boss damage and +18% team target paint.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.18, "boss_dmg_bonus": 0.20}},
			{"name": "Deep-Space Overwatch", "desc": "+35% Boss damage, +25% team paint, and +1.5s longer slow.", "mods": {"reveals_cloaked": true, "paint_mark_pct": 0.25, "boss_dmg_bonus": 0.35, "slow_dur_add": 1.5}},
		],
	},
	"annihilator": {
		"damage": [
			{"name": "Carbide Rivet Pods", "desc": "Drones deal +25% opener damage to fresh targets.", "mods": {"opener_bonus_pct": 0.25}},
			{"name": "Armor-Shred Cutters", "desc": "Drones shred 2 armor stacks and deal +20% Boss damage.", "mods": {"opener_bonus_pct": 0.35, "armor_shred_stacks": 2, "boss_dmg_bonus": 0.20}},
			{"name": "Concussion Charges", "desc": "Drone kills pop a 50-dmg shockwave burst and stun 0.35s.", "mods": {"opener_bonus_pct": 0.45, "armor_shred_stacks": 3, "boss_dmg_bonus": 0.30, "slag_nova_dmg": 50.0, "stun_duration": 0.35}},
			{"name": "Heavy Assault Wing", "desc": "+1 extra drone, pierces 2 bugs, 80 blast AoE, +40% Boss damage.", "mods": {"bonus_drones": 1, "bonus_pierce": 1, "opener_bonus_pct": 0.60, "armor_shred_stacks": 4, "boss_dmg_bonus": 0.40, "slag_nova_dmg": 80.0, "stun_duration": 0.50}},
			{"name": "Apex Dread-Drones", "desc": "+2 extra drones, pierces 3 bugs, 120 AoE, executes under 14% HP.", "mods": {"bonus_drones": 2, "bonus_pierce": 2, "opener_bonus_pct": 0.85, "armor_shred_stacks": 5, "boss_dmg_bonus": 0.55, "slag_nova_dmg": 120.0, "stun_duration": 0.70, "execute_hp_pct": 0.14}},
		],
		"fire_rate": [
			{"name": "Turbo Rotors", "desc": "Faster drone flight speed and quicker bursts.", "mods": {}},
			{"name": "Twin-Pod Volley", "desc": "Every 4th drone burst crits for 1.45x damage.", "mods": {"armor_crack_every": 4, "armor_crack_mult": 1.45}},
			{"name": "Rapid Hangar Cycling", "desc": "Every 3rd burst crits 1.55x and stops bug healing.", "mods": {"armor_crack_every": 3, "armor_crack_mult": 1.55, "anti_regen": true}},
			{"name": "Crossfire Formation", "desc": "+1 extra drone; every 3rd burst crits 1.70x and ricochets.", "mods": {"bonus_drones": 1, "armor_crack_every": 3, "armor_crack_mult": 1.70, "ricochet_every": 3, "ricochet_bounces": 1, "anti_regen": true}},
			{"name": "Swarm Overclock", "desc": "+2 extra drones; every 2nd burst crits 1.85x and bounces twice.", "mods": {"bonus_drones": 2, "armor_crack_every": 2, "armor_crack_mult": 1.85, "ricochet_every": 2, "ricochet_bounces": 2, "anti_regen": true}},
		],
		"range": [
			{"name": "Wide Patrol Loop", "desc": "Expands drone patrol radius and weapon reach.", "mods": {}},
			{"name": "Lock-Spot Beacon", "desc": "Unlocks LOCK SPOT flight pathing (tap any map spot!) + Cloak sight.", "mods": {"unlock_lock_spot": true}},
			{"name": "Hunter-Seeker AI", "desc": "Unlocks TARGET TRACKING pursuit mode across the map + +15% Boss mark.", "mods": {"unlock_lock_spot": true, "unlock_pursuit": true, "reveals_cloaked": true, "boss_mark_pct": 0.15}},
			{"name": "Shield-Jammer Optics", "desc": "Drones bypass Conduit Shields and paint Bosses +22% vulnerable.", "mods": {"unlock_lock_spot": true, "unlock_pursuit": true, "reveals_cloaked": true, "boss_mark_pct": 0.22, "strip_shield": true}},
			{"name": "Sector Air Superiority", "desc": "+1 extra drone, full map pursuit, +30% Boss mark, +20% team paint.", "mods": {"bonus_drones": 1, "unlock_lock_spot": true, "unlock_pursuit": true, "reveals_cloaked": true, "boss_mark_pct": 0.30, "paint_mark_pct": 0.20, "strip_shield": true}},
		],
	},
	"relay": {
		"damage": [
			{"name": "Calibrated Sights", "desc": "Boosts linked towers' damage and adds +8% armor penetration.", "mods": {"aura_armor_pen_add": 0.08}},
			{"name": "Boss Telemetry", "desc": "Linked towers gain +14% armor pen and +12% Boss damage.", "mods": {"aura_armor_pen_add": 0.14, "aura_boss_dmg_add": 0.12}},
			{"name": "Shield-Breaker Feed", "desc": "Linked towers bypass shields, +20% armor pen, +20% Boss damage.", "mods": {"aura_armor_pen_add": 0.20, "aura_boss_dmg_add": 0.20, "aura_strip_shield": true}},
			{"name": "Adaptive MIB Link", "desc": "Linked towers ignore bad resistances (MIB) and crack every 5th shot.", "mods": {"aura_armor_pen_add": 0.25, "aura_boss_dmg_add": 0.25, "aura_strip_shield": true, "aura_adaptive_mib": true, "aura_armor_crack": true}},
			{"name": "Kill-Switch Network", "desc": "Full MIB, +35% Boss damage, linked towers execute below 10% HP.", "mods": {"aura_armor_pen_add": 0.30, "aura_boss_dmg_add": 0.35, "aura_strip_shield": true, "aura_adaptive_mib": true, "aura_armor_crack": true, "aura_execute_hp_pct": 0.10}},
		],
		"fire_rate": [
			{"name": "Fab-Drone Sync", "desc": "Boosts linked towers' fire speed.", "mods": {}},
			{"name": "Discount Depot", "desc": "Cuts upgrade costs by 8% for all linked towers in radius.", "mods": {"aura_discount_add": 0.08}},
			{"name": "Salvage Ops", "desc": "Linked towers earn +12% extra cash on kills and 12% cheaper upgrades.", "mods": {"aura_discount_add": 0.12, "aura_bounty_bonus_add": 0.12}},
			{"name": "Bulk Parts Supply", "desc": "16% upgrade discount, +18% kill bounty, ignores Reflective mirrors.", "mods": {"aura_discount_add": 0.16, "aura_bounty_bonus_add": 0.18, "aura_ignore_reflective": true}},
			{"name": "Chief Engineer Hub", "desc": "22% upgrade discount, +25% kill bounty, +12% echo pulse on laser hits.", "mods": {"aura_discount_add": 0.22, "aura_bounty_bonus_add": 0.25, "aura_ignore_reflective": true, "aura_laser_echo_add": 0.12}},
		],
		"range": [
			{"name": "Booster Mast", "desc": "Expands aura radius and linked allies' firing range.", "mods": {}},
			{"name": "Radar Scanner", "desc": "Shares Cloak detection with every tower in radius.", "mods": {"aura_camo_grant": true}},
			{"name": "Wide-Band Mesh", "desc": "Wider aura plus +10% larger blast radius for linked explosive towers.", "mods": {"aura_camo_grant": true, "aura_splash_add": 0.10}},
			{"name": "Deep-Tunnel Relay", "desc": "Huge aura reach, +18% ally splash radius, and 8% upgrade discount.", "mods": {"aura_camo_grant": true, "aura_splash_add": 0.18, "aura_discount_add": 0.08}},
			{"name": "Asteroid-Wide Uplink", "desc": "Max aura reach, +25% ally splash radius, +10% discount and bounty.", "mods": {"aura_camo_grant": true, "aura_splash_add": 0.25, "aura_discount_add": 0.10, "aura_bounty_bonus_add": 0.10}},
		],
	},
}

const MIN_INTERVAL_KEYS: Array[String] = ["armor_crack_every", "ricochet_every", "orbital_every"]


static func get_parent_base_keys(tower_type: String) -> Array[String]:
	if ABILITIES.has(tower_type):
		return [tower_type]
	if tower_type.contains("+"):
		var parts: PackedStringArray = tower_type.split("+")
		var out: Array[String] = []
		for p in parts:
			if ABILITIES.has(p) and not out.has(p):
				out.append(p)
		return out
	return []


static func _get_fusion_tree(tower_type: String) -> Dictionary:
	var all_f: Dictionary = FusionAbilitiesScript.get_all()
	return all_f.get(tower_type, {})


static func get_tower_lore(tower_type: String) -> String:
	var ft: Dictionary = _get_fusion_tree(tower_type)
	if not ft.is_empty() and ft.has("lore"):
		return str(ft["lore"])
	var parents: Array[String] = get_parent_base_keys(tower_type)
	if not parents.is_empty():
		return str(TRACK_META.get(parents[0], {}).get("lore", ""))
	return ""


static func get_track_name(tower_type: String, stat_key: String) -> String:
	var ft: Dictionary = _get_fusion_tree(tower_type)
	if not ft.is_empty():
		var ft_tracks: Dictionary = ft.get("tracks", {})
		if ft_tracks.has(stat_key):
			return str(ft_tracks[stat_key])
	var parents: Array[String] = get_parent_base_keys(tower_type)
	if parents.is_empty():
		return stat_key.capitalize()
	var primary: String = parents[0]
	var tmap: Dictionary = TRACK_META.get(primary, {}).get("tracks", {})
	return str(tmap.get(stat_key, stat_key.capitalize()))


static func get_tier_info(tower_type: String, stat_key: String, tier_1_based: int) -> Dictionary:
	var idx: int = clampi(tier_1_based - 1, 0, 4)
	var ft: Dictionary = _get_fusion_tree(tower_type)
	if not ft.is_empty():
		var farr: Array = ft.get(stat_key, [])
		if idx < farr.size():
			return farr[idx]
	var parents: Array[String] = get_parent_base_keys(tower_type)
	if parents.is_empty():
		return {}
	var p0: String = parents[0]
	var arr0: Array = ABILITIES.get(p0, {}).get(stat_key, [])
	if arr0.is_empty() or idx >= arr0.size():
		return {}
	return arr0[idx]


static func get_tier_icon_key(tower_type: String, stat_key: String, tier_1_based: int) -> String:
	var tier_clamped: int = clampi(tier_1_based, 1, 5)
	var info: Dictionary = get_tier_info(tower_type, stat_key, tier_clamped)
	var custom_ic: String = str(info.get("icon", ""))
	if custom_ic != "":
		return custom_ic.replace("_dmg_", "_damage_").replace("_spd_", "_fire_rate_").replace("_rng_", "_range_")
	var base_key: String = tower_type.split("+")[0] if tower_type.contains("+") else tower_type
	return "%s_%s_%d" % [base_key, stat_key, tier_clamped]


static func get_tier_icon_path(tower_type: String, stat_key: String, tier_1_based: int) -> String:
	return "res://assets/sprites/icons/upgrades/%s.png" % get_tier_icon_key(tower_type, stat_key, tier_1_based)


static func get_active_mods(tower_type: String, levels: Dictionary) -> Dictionary:
	var ft: Dictionary = _get_fusion_tree(tower_type)
	if not ft.is_empty():
		var combined_f: Dictionary = {}
		for sk in ["damage", "fire_rate", "range"]:
			var lv: int = clampi(int(levels.get(sk, 0)), 0, 5)
			if lv <= 0:
				continue
			var arr: Array = ft.get(sk, [])
			if lv - 1 < arr.size():
				var m: Dictionary = arr[lv - 1].get("mods", {})
				combined_f = _merge_mod_dicts(combined_f, m)
		return combined_f
	var parents: Array[String] = get_parent_base_keys(tower_type)
	if parents.is_empty():
		return {}
	var combined: Dictionary = {}
	var t_tracks: Dictionary = ABILITIES.get(parents[0], {})
	for sk in ["damage", "fire_rate", "range"]:
		var lv: int = clampi(int(levels.get(sk, 0)), 0, 5)
		if lv <= 0:
			continue
		var arr: Array = t_tracks.get(sk, [])
		if lv - 1 < arr.size():
			var m: Dictionary = arr[lv - 1].get("mods", {})
			combined = _merge_mod_dicts(combined, m)
	return combined


static func _merge_mod_dicts(a: Dictionary, b: Dictionary) -> Dictionary:
	var out: Dictionary = a.duplicate()
	for k in b.keys():
		var bv = b[k]
		if not out.has(k):
			out[k] = bv
		elif bv is bool:
			out[k] = bool(out[k]) or bool(bv)
		elif MIN_INTERVAL_KEYS.has(k):
			var av_i: int = int(out[k])
			var bv_i: int = int(bv)
			if av_i <= 0:
				out[k] = bv_i
			elif bv_i > 0:
				out[k] = mini(av_i, bv_i)
		elif bv is int:
			out[k] = maxi(int(out[k]), int(bv))
		elif bv is float:
			out[k] = maxf(float(out[k]), float(bv))
		else:
			out[k] = bv
	return out


const ENEMY_CODEX_ORDER: Array[String] = [
	"crawler", "rusher", "brute", "blitzer", "juggernaut",
	"stalker", "mender", "stutter_hopper", "carrier", "colossus",
	"rust_belcher", "thermos_hauler", "freezer_moth", "conduit",
	"rewind_beetle", "scrap_barge_queen", "megala_moth",
]

const ENEMY_CODEX_INFO: Dictionary = {
	"crawler": {
		"species": "Space Termite",
		"abilities": "None — travels in tight swarms that overwhelm single slow-firing towers.",
		"counter": "Two Blasters or any Laser / Mortar clears early packs fast.",
	},
	"rusher": {
		"species": "Space Termite",
		"abilities": "High-speed runner (2.0x) that slips past slow-reloading cannons.",
		"counter": "Lasers, rapid Blasters, or a Chrono Slow sphere at the bends.",
	},
	"brute": {
		"species": "Space Termite",
		"abilities": "Heavy armored shell resists explosives and Lasers.",
		"counter": "Piercing Blasters (150%), MAC slugs, or armor-shredding upgrades.",
	},
	"blitzer": {
		"species": "Space Ant (Saharan Silver Ant)",
		"abilities": "Extreme 3.0x sprint speed plus mirror-silver Reflective shell (90% Laser resistance).",
		"counter": "Chrono Slow spheres, Piercing Blasters, and Railguns.",
	},
	"juggernaut": {
		"species": "Space Termite Boss",
		"abilities": "Massive Armored + Reflective mini-boss (5,000 HP, 5 lives on leak).",
		"counter": "Blasters deal 180% bonus; pair with Chrono Slow or Railgun Maim Shot.",
	},
	"stalker": {
		"species": "Space Termite",
		"abilities": "Cloaked (invisible to towers without Range Lv 2 or Relay Radar) plus Reflective shell.",
		"counter": "Upgrade Range to Lv 2, link a Relay Radar Scanner, or strip Cloak with Mortar Signal Flares.",
	},
	"mender": {
		"species": "Space Termite",
		"abilities": "Regenerates 6% max HP every second unless suppressed; Mutated shell resists Time damage.",
		"counter": "Suppress healing with Laser Plasma Bore, Mortar Napalm Grease, or Time Decay.",
	},
	"stutter_hopper": {
		"species": "Space Ant (Trap-Jaw Ant)",
		"abilities": "Time-Skipper — periodically blinks forward down the track, then stutters back and surges ahead.",
		"counter": "Stuns, 360-degree Chrono Slow spheres, and wide splash catch its jumps.",
	},
	"carrier": {
		"species": "Space Termite Carrier",
		"abilities": "Armored brood carrier — bursts into 2 Silver-Dashes and 4 Zip-Wings on death.",
		"counter": "Keep splash (Mortar) or Ricochet/Split Prism towers covering its pop spot.",
	},
	"colossus": {
		"species": "Space Termite Bio-Titan",
		"abilities": "14,000 HP Armored + Mutated titan that heals 2.5% HP/sec (350 HP/s) unless suppressed.",
		"counter": "Combine Anti-Regen + Armor Shred + Boss Marks (MAC / Blaster / Laser ramps).",
	},
	"rust_belcher": {
		"species": "Space Ant (Exploding Ant)",
		"abilities": "Detonates on death into a 6s toxic Rust Cloud (85px) giving nearby bugs 30% damage resistance.",
		"counter": "Snipe them early away from bosses, or punch through with Armor Pen / Brittle debuffs.",
	},
	"thermos_hauler": {
		"species": "Space Ant (Honeypot Ant)",
		"abilities": "Echo Carrier — bursts into 2 Trap-Skippers, 4 Zip-Wings, AND a ghostly Time-Echo copy on death.",
		"counter": "Strong AoE + Slow killboxes clean up the brood and echo simultaneously.",
	},
	"freezer_moth": {
		"species": "Space Termite",
		"abilities": "Fires chilling Frost Pulses (150px) that temporarily freeze nearby towers for 1.6s (Overclock clears frost).",
		"counter": "Spread towers out, use long-range Railguns/MACs, or pop Overclock to thaw instantly.",
	},
	"conduit": {
		"species": "Space Termite",
		"abilities": "Projects a 95px Shield Aura giving all nearby bugs 35% damage reduction until sniped.",
		"counter": "Target Strongest/First with Shield-Breaker Relays, MAC Shatter-Shield, or focused snipers.",
	},
	"rewind_beetle": {
		"species": "Space Termite Boss",
		"abilities": "Every 5.5s rewinds its own clock, restoring 50% of recently lost health (Armored + Reflective).",
		"counter": "Burst it down with stun locks, Boss Marks, and Execute finishers under 10-15% HP.",
	},
	"scrap_barge_queen": {
		"species": "Space Ant (Weaver Ant)",
		"abilities": "Heavy 11,500 HP armored hauler that periodically drops stitched silk pods spawning Trap-Skippers & swarms.",
		"counter": "Focus heavy Piercing/MAC fire on the Weaver while splash handles dropped pods.",
	},
	"megala_moth": {
		"species": "Wave 40 Final Boss (5 Hit Zones)",
		"abilities": "5 independent hit zones: Central Body (135k HP) + 4 Mutated Wings (22k HP each). Each intact wing adds +15% speed and +10% Body DR. Front wings take First targeting; rear wings take Last; body takes Strongest.",
		"counter": "Mix First, Last, and Strongest targeting to shred all 4 wings first—slowing it to a 40% crawl and stripping all 40% Body DR!",
	},
}


static func get_enemy_codex_entry(enemy_type: String) -> Dictionary:
	return ENEMY_CODEX_INFO.get(enemy_type, {
		"species": "Rock 42 Pest",
		"abilities": "Standard industrial pest.",
		"counter": "Focus fire.",
	})
