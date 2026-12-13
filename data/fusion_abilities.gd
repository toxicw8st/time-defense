extends RefCounted
class_name FusionAbilitiesData

## Bespoke BTD6-style 3-Path x 5-Tier Upgrade Trees for all 28 Combined Fusion Towers (420 upgrades).
## Each fusion has its own dedicated mechanics (zero parent-kit double-dipping) designed for 5-2-0 crosspathing,
## paired with matched icons from res://assets/sprites/icons/upgrades/<icon>.png.

static func _u(n: String, d: String, ic: String, m: Dictionary = {}) -> Dictionary:
	return {"name": n, "desc": d, "icon": ic, "mods": m}

static var _cache: Dictionary = {}

static func get_all() -> Dictionary:
	if _cache.is_empty():
		_build_batch_1(_cache)
		_build_batch_2(_cache)
		_build_batch_3(_cache)
		_build_batch_4(_cache)
		_build_batch_5(_cache)
	return _cache

static func _build_batch_1(out: Dictionary) -> void:
	out["blaster+blaster"] = {
		"lore": "Quad-barrel mining gatling that shreds armor with relentless rotary bursts.",
		"tracks": {"damage": "Armor-Crack Core", "fire_rate": "Quad Rotary Feed", "range": "Target Designator"},
		"damage": [
			_u("Hardened Slugs", "Chipped ore rounds strip 1 armor stack on hit.", "blaster_dmg_1", {"armor_shred_stacks": 1}),
			_u("Rivet Breakers", "Strips 2 armor stacks and hits harder every 5th shot.", "blaster_dmg_2", {"armor_shred_stacks": 2, "armor_crack_every": 5, "armor_crack_mult": 1.30}),
			_u("Quad Armor-Crack", "Every 4th burst cracks armor for 1.45x damage.", "blaster_dmg_3", {"armor_shred_stacks": 3, "armor_crack_every": 4, "armor_crack_mult": 1.45}),
			_u("Sabot Twin-Line", "Punches through 2 lined-up bugs with 3-stack shred.", "blaster_dmg_4", {"armor_shred_stacks": 3, "armor_crack_every": 4, "armor_crack_mult": 1.55, "bonus_pierce": 1}),
			_u("Vulcan Executioner", "Pierces 3 bugs, 1.75x crack bursts, executes below 11% HP.", "blaster_dmg_5", {"armor_shred_stacks": 4, "armor_crack_every": 3, "armor_crack_mult": 1.75, "bonus_pierce": 2, "execute_hp_pct": 0.11}),
		],
		"fire_rate": [
			_u("Synced Barrels", "Faster twin-linked spin-up across all four barrels.", "blaster_spd_1"),
			_u("Cross-Bolt Ricochet", "Every 4th shot bounces to 1 nearby bug.", "blaster_spd_2", {"ricochet_every": 4, "ricochet_bounces": 1}),
			_u("Over-Driven Rotor", "Every 3rd shot ricochets to 2 nearby bugs.", "blaster_spd_3", {"ricochet_every": 3, "ricochet_bounces": 2}),
			_u("Lead Curtain", "Every 2nd shot bounces to 2 bugs and blocks healing.", "blaster_spd_4", {"ricochet_every": 2, "ricochet_bounces": 2, "anti_regen": true}),
			_u("Lead Monsoon", "Every shot ricochets across 3 bugs and shuts down regen.", "blaster_spd_5", {"ricochet_every": 1, "ricochet_bounces": 3, "anti_regen": true}),
		],
		"range": [
			_u("Stabilized Mount", "Extended rotary barrels cover wider shaft lanes.", "blaster_rng_1"),
			_u("Thermal Dust Optic", "Spots Cloaked bugs with +25% bonus damage.", "blaster_rng_2"),
			_u("Phosphor Tracers", "Strips Cloak off hit targets for 4.5s.", "blaster_rng_3", {"reveals_cloaked": true}),
			_u("Suppressor Paint", "Marks targets for +14% team damage and +12% vs Bosses.", "blaster_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.14, "boss_dmg_bonus": 0.12}),
			_u("Killzone Telemetry", "Marks for +24% team damage, +22% vs Bosses, ignores Shields.", "blaster_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.24, "boss_dmg_bonus": 0.22, "strip_shield": true}),
		],
	}
	out["mortar+mortar"] = {
		"lore": "Map-wide aimed artillery battery. Tap Set Target to drop triple MIRV shells on any bend.",
		"tracks": {"damage": "Cluster Warheads", "fire_rate": "Twin Pneumatic Ram", "range": "Artillery Grid"},
		"damage": [
			_u("Heavy Crates", "Bigger canister loads widen splash by +12%.", "mortar_dmg_1", {"splash_mult": 1.12}),
			_u("Extra Sub-Shell", "Adds +1 MIRV bomblet to every cluster volley.", "mortar_dmg_2", {"splash_mult": 1.15, "bonus_mirv": 1}),
			_u("Thermite Packing", "Sub-shells burn for 34 AoE slag and block healing.", "mortar_dmg_3", {"splash_mult": 1.20, "bonus_mirv": 2, "slag_nova_dmg": 34.0, "anti_regen": true}),
			_u("Shredder Canister", "+3 MIRV bomblets, shreds 2 armor, 52 slag AoE.", "mortar_dmg_4", {"splash_mult": 1.26, "bonus_mirv": 3, "armor_shred_stacks": 2, "slag_nova_dmg": 52.0, "anti_regen": true}),
			_u("Cataclysm MIRV", "+4 MIRV sub-shells, 0.50s quake stun, 75 slag AoE.", "mortar_dmg_5", {"splash_mult": 1.32, "bonus_mirv": 4, "stun_duration": 0.50, "armor_shred_stacks": 3, "slag_nova_dmg": 75.0, "anti_regen": true}),
		],
		"fire_rate": [
			_u("Dual Feed Hoppers", "Shortens reload between cluster salvos.", "mortar_spd_1"),
			_u("Shockwave Fuse", "Explosions concuss bugs for 0.25s.", "mortar_spd_2", {"stun_duration": 0.25}),
			_u("Rapid Piston Cycle", "Faster shells with a 0.38s shockwave stun.", "mortar_spd_3", {"stun_duration": 0.38}),
			_u("Crater Saturation", "Blasts stun 0.45s and mark bugs for +14% AoE damage.", "mortar_spd_4", {"stun_duration": 0.45, "flare_mark_pct": 0.14}),
			_u("Rolling Thunder", "Nonstop 0.58s stun barrage with +24% blast vulnerability.", "mortar_spd_5", {"stun_duration": 0.58, "flare_mark_pct": 0.24}),
		],
		"range": [
			_u("High-Arc Barrels", "Extends shell reach across distant bends.", "mortar_rng_1"),
			_u("Flare Spotter", "Detects Cloaked bugs and reveals everyone in the blast.", "mortar_rng_2", {"reveals_cloaked": true}),
			_u("Target Flares", "Strips Cloak and marks splashed bugs +12% vulnerable.", "mortar_rng_3", {"reveals_cloaked": true, "flare_mark_pct": 0.12}),
			_u("Wide Drop Zone", "+22% blast radius, strips Cloak, +18% team mark.", "mortar_rng_4", {"reveals_cloaked": true, "flare_mark_pct": 0.18, "splash_mult": 1.22, "anti_regen": true}),
			_u("Orbital Carpet Strike", "Every 4th volley drops an orbital strike (+26% mark).", "mortar_rng_5", {"reveals_cloaked": true, "flare_mark_pct": 0.26, "splash_mult": 1.28, "anti_regen": true, "orbital_every": 4, "orbital_dmg_mult": 1.65}),
		],
	}
	out["laser+laser"] = {
		"lore": "Aimed laser corridor tower. Tap Set Aim Line to sear bugs in a row; any Tier 5 unlocks a nonstop Ray of Doom.",
		"tracks": {"damage": "Meltdown Focus", "fire_rate": "Prism Array", "range": "Crystal Optics"},
		"damage": [
			_u("Twin Beam Lock", "Continuous lock ramps +7% damage per hit (5 stacks).", "laser_dmg_1", {"ramps_damage": true, "ramp_per_stack": 0.07, "ramp_max_stacks": 5}),
			_u("Cauterize Beam", "Ramps to 7 stacks (+9%/hit) and shuts off healing.", "laser_dmg_2", {"ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 7, "anti_regen": true}),
			_u("Slag Ignition", "Shreds 2 armor and pops a 38 AoE slag nova on kill.", "laser_dmg_3", {"ramps_damage": true, "ramp_per_stack": 0.10, "ramp_max_stacks": 8, "armor_shred_stacks": 2, "slag_nova_dmg": 38.0, "anti_regen": true}),
			_u("Mirror Piercer", "10-stack heat ramp that burns straight through Reflective shells.", "laser_dmg_4", {"ramps_damage": true, "ramp_per_stack": 0.11, "ramp_max_stacks": 10, "armor_shred_stacks": 3, "slag_nova_dmg": 58.0, "anti_regen": true, "ignore_reflective": true}),
			_u("Ray of Doom", "Unleashes a nonstop plasma beam straight down the aimed corridor, burning every bug in line.", "laser_dmg_5", {"ramps_damage": true, "ramp_per_stack": 0.12, "ramp_max_stacks": 14, "armor_shred_stacks": 4, "slag_nova_dmg": 95.0, "anti_regen": true, "ignore_reflective": true}),
		],
		"fire_rate": [
			_u("Crystal Harmonics", "Faster beam pulse cycling.", "laser_spd_1"),
			_u("Refractor Split", "Every 3rd pulse forks to 1 nearby bug.", "laser_spd_2", {"ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Prism Lattice", "Every 2nd pulse chains across 2 bugs.", "laser_spd_3", {"ricochet_every": 2, "ricochet_bounces": 2}),
			_u("Beam Web", "Every pulse chains to 3 bugs and pierces 2 in line.", "laser_spd_4", {"ricochet_every": 1, "ricochet_bounces": 3, "bonus_pierce": 1}),
			_u("Kaleidoscope Burn", "Every pulse chains 4 targets and pierces 3 in line.", "laser_spd_5", {"ricochet_every": 1, "ricochet_bounces": 4, "bonus_pierce": 2}),
		],
		"range": [
			_u("Long Focus Tube", "Pushes obelisk reach across distant corridors.", "laser_rng_1"),
			_u("UV Spectrum Scan", "Detects Cloaked bugs and burns them for +25% damage.", "laser_rng_2"),
			_u("Flash Reveal", "Strips Cloak and marks targets +12% team damage.", "laser_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.12}),
			_u("First-Light Burn", "+45% opener hit on fresh targets and +18% team mark.", "laser_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.18, "opener_bonus_pct": 0.45}),
			_u("Obelisk Annihilator", "+75% opener, +24% team mark, executes below 12% HP.", "laser_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.24, "opener_bonus_pct": 0.75, "execute_hp_pct": 0.12}),
		],
	}
	out["slow+slow"] = {
		"lore": "Two stasis lunchbox coils wired back-to-back into an unstable time pylon.",
		"tracks": {"damage": "Entropy Rot", "fire_rate": "Time-Lock Pulse", "range": "Event Horizon"},
		"damage": [
			_u("Rotten Air", "Time Bubbles deal steady flat Decay damage.", "slow_dmg_1"),
			_u("Brittle Shell", "Slowed bugs take +14% extra damage from all towers.", "slow_dmg_2", {"paint_mark_pct": 0.14}),
			_u("No-Heal Stasis", "Shuts down bug regen and strips 2 armor stacks.", "slow_dmg_3", {"paint_mark_pct": 0.18, "anti_regen": true, "armor_shred_stacks": 2}),
			_u("Chrono Corrosion", "Shreds 3 armor, +24% brittle, strips Conduit shields.", "slow_dmg_4", {"paint_mark_pct": 0.24, "anti_regen": true, "armor_shred_stacks": 3, "strip_shield": true}),
			_u("Entropy Collapse", "+32% brittle, 4 armor shred, executes bugs below 13% HP.", "slow_dmg_5", {"paint_mark_pct": 0.32, "anti_regen": true, "armor_shred_stacks": 4, "strip_shield": true, "execute_hp_pct": 0.13}),
		],
		"fire_rate": [
			_u("Fast Capacitor", "Shorter cooldown between stasis bubbles.", "slow_spd_1"),
			_u("Sticky Time", "Bubbles last +1.4s longer with +4% deeper slow.", "slow_spd_2", {"slow_add": 0.04, "slow_dur_add": 1.4}),
			_u("Stutter Shock", "Bubble bursts stagger bugs for 0.25s.", "slow_spd_3", {"slow_add": 0.06, "slow_dur_add": 2.0, "stun_duration": 0.25}),
			_u("Deep Freeze Cap", "Hits the 40% slow cap with 0.35s stagger.", "slow_spd_4", {"slow_add": 0.10, "slow_dur_add": 2.6, "stun_duration": 0.35}),
			_u("Zero-Second Lock", "40% cap bubbles with +3.4s hold and 0.45s micro-stun.", "slow_spd_5", {"slow_add": 0.12, "slow_dur_add": 3.4, "stun_duration": 0.45}),
		],
		"range": [
			_u("Wider Field Coil", "Extends bubble projection reach.", "slow_rng_1"),
			_u("Cloak Scanner", "Bubbles strip Cloak off every bug inside.", "slow_rng_2", {"reveals_cloaked": true}),
			_u("Shield Nullifier", "Strips Cloak and breaks Conduit Shield Auras.", "slow_rng_3", {"reveals_cloaked": true, "strip_shield": true}),
			_u("Boss Anchor", "Marks bosses for +22% team damage inside bubbles.", "slow_rng_4", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.22}),
			_u("Singularity Horizon", "Massive reach, strips shields, +32% Boss vulnerability.", "slow_rng_5", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.32, "boss_dmg_bonus": 0.20}),
		],
	}
	out["railgun+railgun"] = {
		"lore": "Twin-stage linear accelerator that turns hallway corners into piercing kill lines.",
		"tracks": {"damage": "Paradox Lance", "fire_rate": "Twin Capacitor", "range": "Corridor Scope"},
		"damage": [
			_u("Dense Slug", "Shreds 2 armor stacks along the rail line.", "railgun_dmg_1", {"armor_shred_stacks": 2}),
			_u("Line Punch", "Pierces +1 extra lined-up bug and blocks regen.", "railgun_dmg_2", {"armor_shred_stacks": 2, "bonus_pierce": 1, "anti_regen": true}),
			_u("Shield Piercer", "+2 line pierce, strips Conduit shields, +25% vs Bosses.", "railgun_dmg_3", {"armor_shred_stacks": 3, "bonus_pierce": 2, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.25}),
			_u("Temporal Shatter", "+3 line pierce, +40% vs Bosses, executes below 10% HP.", "railgun_dmg_4", {"armor_shred_stacks": 4, "bonus_pierce": 3, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.40, "execute_hp_pct": 0.10}),
			_u("Timeline Eraser", "+5 line pierce, +60% vs Bosses, executes below 16% HP.", "railgun_dmg_5", {"armor_shred_stacks": 5, "bonus_pierce": 5, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.60, "execute_hp_pct": 0.16}),
		],
		"fire_rate": [
			_u("Quick Charge", "Faster rail capacitor recovery.", "railgun_spd_1"),
			_u("Maim Impulse", "Rail hits stagger targets for 0.30s.", "railgun_spd_2", {"stun_duration": 0.30}),
			_u("Stutter Rail", "0.45s stagger and +1.5s longer slow hold.", "railgun_spd_3", {"stun_duration": 0.45, "slow_dur_add": 1.5}),
			_u("Rapid Cycle", "0.60s stun and every 3rd shot forks to 1 nearby bug.", "railgun_spd_4", {"stun_duration": 0.60, "slow_dur_add": 2.0, "ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Overcharged Volley", "0.75s stun and every 2nd shot forks to 2 nearby bugs.", "railgun_spd_5", {"stun_duration": 0.75, "slow_dur_add": 2.5, "ricochet_every": 2, "ricochet_bounces": 2}),
		],
		"range": [
			_u("Hallway Sightline", "Pushes sniper lock down the next bend.", "railgun_rng_1"),
			_u("Phase Optics", "Strips Cloak on hit and spots hidden bugs.", "railgun_rng_2", {"reveals_cloaked": true}),
			_u("Weakpoint Tag", "Marks targets for +16% team damage.", "railgun_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.16}),
			_u("Boss Spotlight", "Marks bosses for +26% damage from all towers.", "railgun_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.20, "boss_mark_pct": 0.26, "opener_bonus_pct": 0.35}),
			_u("Sector Overwatch", "+65% opener strike, +34% Boss mark, strips Shields.", "railgun_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.26, "boss_mark_pct": 0.34, "opener_bonus_pct": 0.65, "strip_shield": true}),
		],
	}

static func _build_batch_2(out: Dictionary) -> void:
	out["annihilator+annihilator"] = {
		"lore": "Heavy 6-drone carrier wing (12 drones during Scramble Swarm) patrolling any lane.",
		"tracks": {"damage": "Wing Ordnance", "fire_rate": "Carrier Launchers", "range": "Flight Command"},
		"damage": [
			_u("Heavy Core Slug", "Shreds 2 armor stacks and hits fresh targets +20% harder.", "annihilator_dmg_1", {"armor_shred_stacks": 2, "opener_bonus_pct": 0.20}),
			_u("Shield-Cracker MAC", "Breaks Conduit Shield Auras with +30% opener punch.", "annihilator_dmg_2", {"armor_shred_stacks": 3, "opener_bonus_pct": 0.30, "strip_shield": true}),
			_u("Titan Piercer", "Punches through 2 bosses with +28% Boss damage.", "annihilator_dmg_3", {"armor_shred_stacks": 4, "opener_bonus_pct": 0.45, "strip_shield": true, "bonus_pierce": 1, "boss_dmg_bonus": 0.28}),
			_u("Doomsday Sabot", "+50% Boss bonus, +65% opener, executes below 10% HP.", "annihilator_dmg_4", {"armor_shred_stacks": 5, "opener_bonus_pct": 0.65, "strip_shield": true, "bonus_pierce": 2, "boss_dmg_bonus": 0.50, "execute_hp_pct": 0.10}),
			_u("World-Splitter MAC", "Pierces 3 bosses, +75% Boss bonus, executes below 15% HP.", "annihilator_dmg_5", {"armor_shred_stacks": 6, "opener_bonus_pct": 0.90, "strip_shield": true, "bonus_pierce": 2, "boss_dmg_bonus": 0.75, "execute_hp_pct": 0.15}),
		],
		"fire_rate": [
			_u("Synced Rail Coils", "Faster dual-capacitor reload.", "annihilator_spd_1"),
			_u("Concussion Slug", "Heavy impacts stagger targets for 0.28s.", "annihilator_spd_2", {"stun_duration": 0.28}),
			_u("Armor-Crack Cycle", "Every 3rd shot deals 1.45x armor-crack damage.", "annihilator_spd_3", {"stun_duration": 0.36, "armor_crack_every": 3, "armor_crack_mult": 1.45}),
			_u("Shockwave Recoil", "0.48s stun and 55 AoE slag burst on kill.", "annihilator_spd_4", {"stun_duration": 0.48, "armor_crack_every": 3, "armor_crack_mult": 1.55, "slag_nova_dmg": 55.0, "anti_regen": true}),
			_u("Hyper-Cycle MAC", "Every 2nd shot cracks armor (1.70x) with 0.60s stun.", "annihilator_spd_5", {"stun_duration": 0.60, "armor_crack_every": 2, "armor_crack_mult": 1.70, "slag_nova_dmg": 85.0, "anti_regen": true}),
		],
		"range": [
			_u("Long Rail Barrel", "Extended firing range along main bends.", "annihilator_rng_1"),
			_u("Infrared Lock", "Detects and strips Cloak from hit targets.", "annihilator_rng_2", {"reveals_cloaked": true}),
			_u("Bounty Spotter", "Marks hit bugs for +15% team damage.", "annihilator_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.15}),
			_u("Boss Kill-Tag", "Marks bosses for +25% team damage and blocks regen.", "annihilator_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.18, "boss_mark_pct": 0.25, "anti_regen": true}),
			_u("Orbital Targeting Grid", "+35% Boss team mark, strips Shields, +25% Boss bonus.", "annihilator_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.24, "boss_mark_pct": 0.35, "strip_shield": true, "anti_regen": true, "boss_dmg_bonus": 0.25}),
		],
	}
	out["blaster+mortar"] = {
		"lore": "Rapid-fire flak cannon firing airburst shrapnel across crowded tunnels.",
		"tracks": {"damage": "Flak Payload", "fire_rate": "Autocannon Feed", "range": "Spotter Battery"},
		"damage": [
			_u("Flak Pellets", "Wider shrapnel burst (+10% splash) that strips 1 armor.", "mortar_dmg_1", {"splash_mult": 1.10, "armor_shred_stacks": 1}),
			_u("Brimstone Flak", "Splits into +1 sub-burst and strips 2 armor stacks.", "mortar_dmg_2", {"splash_mult": 1.14, "bonus_mirv": 1, "armor_shred_stacks": 2}),
			_u("Airburst Canisters", "+2 sub-bursts with 28 AoE slag burn that stops healing.", "mortar_dmg_3", {"splash_mult": 1.18, "bonus_mirv": 2, "armor_shred_stacks": 2, "slag_nova_dmg": 28.0, "anti_regen": true}),
			_u("Tungsten Frag Storm", "+3 sub-bursts, 3 armor shred, 45 AoE slag burst.", "mortar_dmg_4", {"splash_mult": 1.24, "bonus_mirv": 3, "armor_shred_stacks": 3, "slag_nova_dmg": 45.0, "anti_regen": true}),
			_u("Apocalypse Flak", "+4 sub-bursts, 0.45s blast stun, 68 slag AoE, shreds 4 armor.", "mortar_dmg_5", {"splash_mult": 1.30, "bonus_mirv": 4, "stun_duration": 0.45, "armor_shred_stacks": 4, "slag_nova_dmg": 68.0, "anti_regen": true}),
		],
		"fire_rate": [
			_u("Twin Hopper", "Quicker flak shell loading between bursts.", "blaster_spd_1"),
			_u("Recoil Damper", "Faster volleys with a 0.20s concussion stagger.", "mortar_spd_2", {"stun_duration": 0.20}),
			_u("Belt-Fed Flak", "High cadence shells with 0.30s splash stun.", "blaster_spd_3", {"stun_duration": 0.30}),
			_u("Rotary Flak Drum", "0.38s splash stun and +12% splash vulnerability mark.", "blaster_spd_4", {"stun_duration": 0.38, "flare_mark_pct": 0.12}),
			_u("Sky-Sweeper Gatling", "Relentless flak hail with 0.48s stun and +22% blast mark.", "blaster_spd_5", {"stun_duration": 0.48, "flare_mark_pct": 0.22}),
		],
		"range": [
			_u("Rifled Chute", "Longer flak arc reaching back corridors.", "mortar_rng_1"),
			_u("Flare Optics", "Detects Cloaked bugs and exposes them in every blast.", "mortar_rng_2", {"reveals_cloaked": true}),
			_u("Radar Airburst", "Strips Cloak and marks splashed bugs +12% team damage.", "blaster_rng_3", {"reveals_cloaked": true, "flare_mark_pct": 0.12}),
			_u("Artillery Paint", "+20% blast radius, stops healing, +18% team mark.", "mortar_rng_4", {"reveals_cloaked": true, "flare_mark_pct": 0.18, "splash_mult": 1.20, "anti_regen": true}),
			_u("Sector Flak Grid", "Every 5th burst drops an orbital shell (+25% mark).", "mortar_rng_5", {"reveals_cloaked": true, "flare_mark_pct": 0.25, "splash_mult": 1.25, "anti_regen": true, "orbital_every": 5, "orbital_dmg_mult": 1.45}),
		],
	}
	out["blaster+laser"] = {
		"lore": "Adaptive pulse-plasma carbine that switches damage mode to melt any shell.",
		"tracks": {"damage": "Plasma Bolts", "fire_rate": "Pulse Repeater", "range": "Smart Optics"},
		"damage": [
			_u("Hot Plasma Tip", "Heats up +5% per consecutive hit (5 stacks) and strips 1 armor.", "laser_dmg_1", {"ramps_damage": true, "ramp_per_stack": 0.05, "ramp_max_stacks": 5, "armor_shred_stacks": 1}),
			_u("Adaptive Melter", "Stops target healing and strips 2 armor stacks.", "laser_dmg_2", {"ramps_damage": true, "ramp_per_stack": 0.07, "ramp_max_stacks": 6, "armor_shred_stacks": 2, "anti_regen": true}),
			_u("Armor-Crack Plasma", "Every 4th bolt cracks armor (1.40x) and burns 30 slag AoE.", "blaster_dmg_3", {"ramps_damage": true, "ramp_per_stack": 0.08, "ramp_max_stacks": 7, "armor_shred_stacks": 3, "armor_crack_every": 4, "armor_crack_mult": 1.40, "slag_nova_dmg": 30.0, "anti_regen": true}),
			_u("Mirror-Breaker Pulse", "Ignores Reflective armor, pierces 2 bugs, 48 slag AoE.", "laser_dmg_4", {"ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 9, "armor_shred_stacks": 3, "bonus_pierce": 1, "slag_nova_dmg": 48.0, "anti_regen": true, "ignore_reflective": true}),
			_u("Superheated Carbine", "11-stack plasma ramp, pierces 3 bugs, executes under 11% HP.", "laser_dmg_5", {"ramps_damage": true, "ramp_per_stack": 0.10, "ramp_max_stacks": 11, "armor_shred_stacks": 4, "bonus_pierce": 2, "slag_nova_dmg": 72.0, "anti_regen": true, "ignore_reflective": true, "execute_hp_pct": 0.11}),
		],
		"fire_rate": [
			_u("Pulse Accelerator", "Faster plasma bolt cadence.", "laser_spd_1"),
			_u("Bounce Prism", "Every 3rd bolt ricochets to 1 nearby bug.", "laser_spd_2", {"ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Twin Pulse Coils", "Every 2nd bolt ricochets to 2 nearby bugs.", "laser_spd_3", {"ricochet_every": 2, "ricochet_bounces": 2}),
			_u("Plasma Chain", "Every bolt bounces across 2 bugs and pierces 2 in line.", "blaster_spd_4", {"ricochet_every": 1, "ricochet_bounces": 2, "bonus_pierce": 1}),
			_u("Omni-Pulse Storm", "Every bolt bounces across 3 bugs and pierces 3 in line.", "laser_spd_5", {"ricochet_every": 1, "ricochet_bounces": 3, "bonus_pierce": 2}),
		],
		"range": [
			_u("Stabilized Emitter", "Extends pulse carbine reach.", "blaster_rng_1"),
			_u("Dual-Band Scope", "Detects and strips Cloak from hit bugs.", "laser_rng_2", {"reveals_cloaked": true}),
			_u("Holo-Tagging", "Marks hit bugs for +12% team damage.", "blaster_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.12}),
			_u("Shield Disrupter", "Ignores Conduit Shield Auras and deals +35% opener hit.", "laser_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.18, "opener_bonus_pct": 0.35, "strip_shield": true}),
			_u("Tactical Matrix", "+60% opener, +24% team mark, +20% Boss bonus, strips Shields.", "laser_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.24, "opener_bonus_pct": 0.60, "strip_shield": true, "boss_dmg_bonus": 0.20}),
		],
	}
	out["blaster+slow"] = {
		"lore": "Kinetic burst rifle whose slugs pop into localized Chrono Stasis bubbles.",
		"tracks": {"damage": "Cryo Slugs", "fire_rate": "Stasis Burst", "range": "Containment Optics"},
		"damage": [
			_u("Chilled Rounds", "Slugs shred 1 armor stack and add steady Decay ticks.", "slow_dmg_1", {"armor_shred_stacks": 1}),
			_u("Brittle Bullets", "Bubbled bugs take +12% extra damage from all towers.", "slow_dmg_2", {"armor_shred_stacks": 2, "paint_mark_pct": 0.12}),
			_u("Frost-Crack Core", "Every 4th burst cracks armor (1.40x) and blocks regen.", "blaster_dmg_3", {"armor_shred_stacks": 2, "paint_mark_pct": 0.16, "armor_crack_every": 4, "armor_crack_mult": 1.40, "anti_regen": true}),
			_u("Shatter-Ice Slugs", "Pierces 2 bugs, +22% brittle, shreds 3 armor.", "slow_dmg_4", {"armor_shred_stacks": 3, "paint_mark_pct": 0.22, "bonus_pierce": 1, "anti_regen": true}),
			_u("Chrono-Shatter", "+28% brittle, pierces 3 bugs, executes under 12% HP.", "slow_dmg_5", {"armor_shred_stacks": 4, "paint_mark_pct": 0.28, "bonus_pierce": 2, "anti_regen": true, "execute_hp_pct": 0.12}),
		],
		"fire_rate": [
			_u("Fast Valve Feed", "Higher burst rate and fresher stasis bubbles.", "slow_spd_1"),
			_u("Lingering Field", "Slow bubbles last +1.2s longer (+5% deeper slow).", "slow_spd_2", {"slow_add": 0.05, "slow_dur_add": 1.2}),
			_u("Ricochet Freeze", "Every 3rd burst bounces to 1 bug with 0.20s stagger.", "blaster_spd_3", {"slow_add": 0.08, "slow_dur_add": 1.6, "ricochet_every": 3, "ricochet_bounces": 1, "stun_duration": 0.20}),
			_u("Perma-Suppressor", "Hits 40% slow cap, 0.28s stagger, every 2nd bounces.", "slow_spd_4", {"slow_add": 0.10, "slow_dur_add": 2.2, "ricochet_every": 2, "ricochet_bounces": 2, "stun_duration": 0.28}),
			_u("Time-Lock Barrage", "Every burst bounces across 2 bugs at 40% slow cap + 0.35s stun.", "slow_spd_5", {"slow_add": 0.12, "slow_dur_add": 2.8, "ricochet_every": 1, "ricochet_bounces": 2, "stun_duration": 0.35}),
		],
		"range": [
			_u("Extended Suppressor", "Longer barrel reach across bends.", "slow_rng_1"),
			_u("Stasis Detector", "Detects and strips Cloak from slowed bugs.", "slow_rng_2", {"reveals_cloaked": true}),
			_u("Shield Dampener", "Strips Cloak and disrupts Conduit Shield Auras.", "slow_rng_3", {"reveals_cloaked": true, "strip_shield": true}),
			_u("Boss Pinpoint", "Marks bosses for +20% team damage inside bubbles.", "blaster_rng_4", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.20}),
			_u("Lockdown Horizon", "+30% Boss team mark, strips Shields, +20% Boss bonus.", "slow_rng_5", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.30, "boss_dmg_bonus": 0.20}),
		],
	}
	out["blaster+railgun"] = {
		"lore": "High-cycle light rail rifle firing rapid piercing time-decay bolts.",
		"tracks": {"damage": "Rail Slugs", "fire_rate": "Hyper-Cycle Feed", "range": "Recon Rail"},
		"damage": [
			_u("Tungsten Rail Tip", "Shreds 1 armor stack and boosts flat Decay ticks.", "railgun_dmg_1", {"armor_shred_stacks": 1}),
			_u("Line Punch", "Pierces +1 extra lined-up bug and strips 2 armor.", "railgun_dmg_2", {"armor_shred_stacks": 2, "bonus_pierce": 1}),
			_u("Hyper Armor-Crack", "Every 4th bolt cracks armor (1.45x) and stops regen.", "blaster_dmg_3", {"armor_shred_stacks": 3, "bonus_pierce": 2, "armor_crack_every": 4, "armor_crack_mult": 1.45, "anti_regen": true}),
			_u("Shield-Piercing Bolt", "+3 line pierce, strips Conduit shields, +25% vs Bosses.", "railgun_dmg_4", {"armor_shred_stacks": 3, "bonus_pierce": 3, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.25}),
			_u("Chrono Sabot Storm", "+4 line pierce, +40% vs Bosses, executes below 12% HP.", "railgun_dmg_5", {"armor_shred_stacks": 4, "bonus_pierce": 4, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.40, "execute_hp_pct": 0.12}),
		],
		"fire_rate": [
			_u("Quick-Charge Rails", "Faster bolt cycling between shots.", "railgun_spd_1"),
			_u("Twin Capacitor", "Every 4th bolt ricochets to 1 nearby bug.", "blaster_spd_2", {"ricochet_every": 4, "ricochet_bounces": 1}),
			_u("Maim Burst", "Bolts stagger targets 0.25s; every 3rd bounces.", "railgun_spd_3", {"stun_duration": 0.25, "ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Full-Auto Rails", "0.35s stagger and every 2nd bolt bounces across 2 bugs.", "railgun_spd_4", {"stun_duration": 0.35, "ricochet_every": 2, "ricochet_bounces": 2}),
			_u("Hyper-Cycle Overdrive", "Every bolt bounces across 2 bugs with 0.45s stagger.", "railgun_spd_5", {"stun_duration": 0.45, "ricochet_every": 1, "ricochet_bounces": 2, "slow_dur_add": 1.5}),
		],
		"range": [
			_u("Extended Rail Guide", "Longer sniper corridor reach.", "railgun_rng_1"),
			_u("Cloak Tracer", "Detects and strips Cloak off pierced targets.", "railgun_rng_2", {"reveals_cloaked": true}),
			_u("Spotter Rail", "Marks pierced targets for +14% team damage.", "blaster_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.14}),
			_u("First-Strike Rail", "+40% opener hit and +22% Boss team mark.", "railgun_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.18, "boss_mark_pct": 0.22, "opener_bonus_pct": 0.40}),
			_u("Long-Range Killbox", "+65% opener, +30% Boss mark, ignores Conduit Shields.", "railgun_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.24, "boss_mark_pct": 0.30, "opener_bonus_pct": 0.65, "strip_shield": true}),
		],
	}
	out["blaster+annihilator"] = {
		"lore": "3 rapid Piercing gunship drones that strafe armored swarms and chew boss plating.",
		"tracks": {"damage": "Gunship Cannons", "fire_rate": "Rotary Pods", "range": "Hunter Flight"},
		"damage": [
			_u("Depleted Slugs", "Shreds 2 armor stacks on impact.", "annihilator_dmg_1", {"armor_shred_stacks": 2}),
			_u("Armor-Crack Burst", "Every 4th shot deals 1.35x armor-crack damage.", "blaster_dmg_2", {"armor_shred_stacks": 2, "armor_crack_every": 4, "armor_crack_mult": 1.35}),
			_u("Shield-Cracker Rounds", "Breaks Conduit Shields and pierces 2 bugs.", "annihilator_dmg_3", {"armor_shred_stacks": 3, "armor_crack_every": 4, "armor_crack_mult": 1.45, "bonus_pierce": 1, "strip_shield": true}),
			_u("Titan Shredder", "+30% Boss damage, 4 armor shred, stops healing.", "annihilator_dmg_4", {"armor_shred_stacks": 4, "armor_crack_every": 3, "armor_crack_mult": 1.55, "bonus_pierce": 2, "strip_shield": true, "boss_dmg_bonus": 0.30, "anti_regen": true}),
			_u("Siege Executioner", "+50% Boss damage, 5 armor shred, executes under 13% HP.", "annihilator_dmg_5", {"armor_shred_stacks": 5, "armor_crack_every": 3, "armor_crack_mult": 1.70, "bonus_pierce": 2, "strip_shield": true, "boss_dmg_bonus": 0.50, "anti_regen": true, "execute_hp_pct": 0.13}),
		],
		"fire_rate": [
			_u("Heavy Belt Feed", "Speeds up autocannon cycle rate.", "annihilator_spd_1"),
			_u("Shrapnel Bounce", "Every 4th slug ricochets to 1 nearby bug.", "blaster_spd_2", {"ricochet_every": 4, "ricochet_bounces": 1}),
			_u("Impact Stagger", "Heavy rounds stagger bugs 0.22s; every 3rd bounces.", "annihilator_spd_3", {"stun_duration": 0.22, "ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Rotary Siege Drum", "0.32s stagger and every 2nd slug bounces across 2 bugs.", "blaster_spd_4", {"stun_duration": 0.32, "ricochet_every": 2, "ricochet_bounces": 2}),
			_u("Vulcan MAC Stream", "Every slug bounces across 2 bugs with 0.42s stagger.", "annihilator_spd_5", {"stun_duration": 0.42, "ricochet_every": 1, "ricochet_bounces": 2}),
		],
		"range": [
			_u("Long-Chamber Barrel", "Extended autocannon range.", "annihilator_rng_1"),
			_u("Thermal Scope", "Detects and strips Cloak on hit.", "annihilator_rng_2", {"reveals_cloaked": true}),
			_u("Heavy Target Paint", "Marks targets for +14% team damage.", "blaster_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.14}),
			_u("Opener Volley", "+40% first-hit damage and +22% Boss team mark.", "annihilator_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.18, "boss_mark_pct": 0.22, "opener_bonus_pct": 0.40}),
			_u("Kill-Box Autocannon", "+65% opener, +32% Boss mark, strips Conduit Shields.", "annihilator_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.24, "boss_mark_pct": 0.32, "opener_bonus_pct": 0.65, "strip_shield": true}),
		],
	}

static func _build_batch_3(out: Dictionary) -> void:
	out["mortar+laser"] = {
		"lore": "Lobbed solar plasma canisters that detonate into burning thermal craters.",
		"tracks": {"damage": "Solar Payload", "fire_rate": "Plasma Cyclers", "range": "Flare Optics"},
		"damage": [
			_u("Superheated Shells", "+12% blast radius with burning craters that block healing.", "mortar_dmg_1", {"splash_mult": 1.12, "anti_regen": true}),
			_u("Plasma Sub-Orbs", "Splits into +1 plasma orb and pops 30 AoE slag on kill.", "laser_dmg_2", {"splash_mult": 1.16, "bonus_mirv": 1, "slag_nova_dmg": 30.0, "anti_regen": true}),
			_u("Slag Furnace", "+2 plasma sub-orbs, shreds 2 armor, 48 slag AoE.", "mortar_dmg_3", {"splash_mult": 1.20, "bonus_mirv": 2, "armor_shred_stacks": 2, "slag_nova_dmg": 48.0, "anti_regen": true}),
			_u("Mirror-Melt Core", "Burns straight through Reflective shells with 70 slag AoE.", "laser_dmg_4", {"splash_mult": 1.25, "bonus_mirv": 2, "armor_shred_stacks": 3, "slag_nova_dmg": 70.0, "anti_regen": true, "ignore_reflective": true}),
			_u("Supernova Bombard", "+3 sub-orbs, ignores Reflective, 105 slag nova, 0.45s stun.", "laser_dmg_5", {"splash_mult": 1.32, "bonus_mirv": 3, "armor_shred_stacks": 4, "slag_nova_dmg": 105.0, "anti_regen": true, "ignore_reflective": true, "stun_duration": 0.45}),
		],
		"fire_rate": [
			_u("Capacitor Chute", "Faster plasma shell charging.", "mortar_spd_1"),
			_u("Flash Concussion", "Plasma blasts stagger bugs for 0.24s.", "mortar_spd_2", {"stun_duration": 0.24}),
			_u("Rapid Solar Feed", "Higher fire cadence with 0.35s flash stun.", "laser_spd_3", {"stun_duration": 0.35}),
			_u("Ionized Volley", "0.44s flash stun and +14% splash vulnerability mark.", "mortar_spd_4", {"stun_duration": 0.44, "flare_mark_pct": 0.14}),
			_u("Solar Storm", "Relentless plasma hail with 0.55s stun and +24% blast mark.", "mortar_spd_5", {"stun_duration": 0.55, "flare_mark_pct": 0.24}),
		],
		"range": [
			_u("High-Arc Focusing", "Extends solar shell range across lanes.", "mortar_rng_1"),
			_u("UV Flare Burst", "Detects Cloaked bugs and reveals everyone in the blast.", "laser_rng_2", {"reveals_cloaked": true}),
			_u("Thermal Tagging", "Strips Cloak and marks splashed bugs +12% team damage.", "mortar_rng_3", {"reveals_cloaked": true, "flare_mark_pct": 0.12}),
			_u("Wide Corona", "+22% blast radius, +18% mark, strips Conduit Shields.", "mortar_rng_4", {"reveals_cloaked": true, "flare_mark_pct": 0.18, "splash_mult": 1.22, "strip_shield": true}),
			_u("Orbital Solar Lance", "Every 4th shot calls an Orbital Beam (+26% mark).", "mortar_rng_5", {"reveals_cloaked": true, "flare_mark_pct": 0.26, "splash_mult": 1.28, "strip_shield": true, "orbital_every": 4, "orbital_dmg_mult": 1.60}),
		],
	}
	out["mortar+slow"] = {
		"lore": "Cryo-freight bombard dropping frost clusters that freeze crowded bends.",
		"tracks": {"damage": "Cryo Shrapnel", "fire_rate": "Glacier Barrage", "range": "Permafrost Grid"},
		"damage": [
			_u("Frost Canisters", "+10% wider cryo blast with +10% brittle mark.", "slow_dmg_1", {"splash_mult": 1.10, "flare_mark_pct": 0.10}),
			_u("Ice Clusters", "Splits into +1 frost bomblet and blocks target healing.", "mortar_dmg_2", {"splash_mult": 1.15, "bonus_mirv": 1, "flare_mark_pct": 0.14, "anti_regen": true}),
			_u("Permafrost Shatter", "+2 cryo bomblets and shreds 2 armor stacks.", "slow_dmg_3", {"splash_mult": 1.20, "bonus_mirv": 2, "flare_mark_pct": 0.18, "armor_shred_stacks": 2, "anti_regen": true}),
			_u("Flash-Freeze Frags", "+3 cryo bomblets, 42 slag AoE, +24% brittle.", "slow_dmg_4", {"splash_mult": 1.24, "bonus_mirv": 3, "flare_mark_pct": 0.24, "armor_shred_stacks": 3, "slag_nova_dmg": 42.0, "anti_regen": true}),
			_u("Absolute Glacier", "+4 bomblets, +30% brittle, executes frozen bugs under 12% HP.", "slow_dmg_5", {"splash_mult": 1.30, "bonus_mirv": 4, "flare_mark_pct": 0.30, "armor_shred_stacks": 4, "slag_nova_dmg": 65.0, "anti_regen": true, "execute_hp_pct": 0.12}),
		],
		"fire_rate": [
			_u("Cold-Press Chute", "Faster cryo canister reloading.", "slow_spd_1"),
			_u("Deep Chill", "Slows +5% deeper and holds +1.2s longer.", "slow_spd_2", {"slow_add": 0.05, "slow_dur_add": 1.2}),
			_u("Frost Quake", "Cryo blasts stun bugs for 0.32s.", "mortar_spd_3", {"slow_add": 0.08, "slow_dur_add": 1.8, "stun_duration": 0.32}),
			_u("Blizzard Loader", "Hits 40% slow cap with 0.45s quake stagger.", "slow_spd_4", {"slow_add": 0.10, "slow_dur_add": 2.4, "stun_duration": 0.45}),
			_u("Avalanche Bombard", "40% cap bubbles, +3.2s hold, and 0.60s freeze stun.", "slow_spd_5", {"slow_add": 0.12, "slow_dur_add": 3.2, "stun_duration": 0.60}),
		],
		"range": [
			_u("Long Cryo Arc", "Wider map coverage for frost shells.", "slow_rng_1"),
			_u("Thermal Reveal", "Detects and strips Cloak from all chilled bugs.", "mortar_rng_2", {"reveals_cloaked": true}),
			_u("Shield Frostbite", "Strips Cloak and disrupts Conduit Shield Auras.", "slow_rng_3", {"reveals_cloaked": true, "strip_shield": true}),
			_u("Wide Ice Field", "+24% blast radius and +20% Boss vulnerability mark.", "slow_rng_4", {"reveals_cloaked": true, "strip_shield": true, "splash_mult": 1.24, "boss_mark_pct": 0.20}),
			_u("Orbital Cryo Drop", "Every 5th shot drops an orbital freeze strike (+30% Boss mark).", "mortar_rng_5", {"reveals_cloaked": true, "strip_shield": true, "splash_mult": 1.30, "boss_mark_pct": 0.30, "orbital_every": 5, "orbital_dmg_mult": 1.50}),
		],
	}
	out["mortar+railgun"] = {
		"lore": "Zero-blindspot orbital temporal howitzer shelling anywhere in sector range.",
		"tracks": {"damage": "Gravity Warhead", "fire_rate": "Rail-Arc Loader", "range": "Orbital Uplink"},
		"damage": [
			_u("Heavy Time Core", "+12% crater radius and strips 2 armor stacks.", "railgun_dmg_1", {"splash_mult": 1.12, "armor_shred_stacks": 2}),
			_u("Paradox Bomblets", "Splits into +1 temporal sub-bomb and blocks healing.", "mortar_dmg_2", {"splash_mult": 1.16, "bonus_mirv": 1, "armor_shred_stacks": 2, "anti_regen": true}),
			_u("Shield-Breaker Shell", "+2 sub-bombs, strips Conduit Shields, +25% vs Bosses.", "railgun_dmg_3", {"splash_mult": 1.20, "bonus_mirv": 2, "armor_shred_stacks": 3, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.25}),
			_u("Gravity Well", "+3 sub-bombs, 55 slag AoE, +40% vs Bosses.", "mortar_dmg_4", {"splash_mult": 1.25, "bonus_mirv": 3, "armor_shred_stacks": 4, "slag_nova_dmg": 55.0, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.40}),
			_u("Event-Horizon Shell", "+4 sub-bombs, +55% Boss damage, executes below 13% HP.", "railgun_dmg_5", {"splash_mult": 1.32, "bonus_mirv": 4, "armor_shred_stacks": 5, "slag_nova_dmg": 80.0, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.55, "execute_hp_pct": 0.13}),
		],
		"fire_rate": [
			_u("Magnetic Breech", "Faster orbital shell ejection.", "railgun_spd_1"),
			_u("Gravity Slam", "Impacts stun all caught bugs for 0.32s.", "mortar_spd_2", {"stun_duration": 0.32}),
			_u("Stutter Crater", "0.48s slam stun and +1.5s longer slow hold.", "railgun_spd_3", {"stun_duration": 0.48, "slow_dur_add": 1.5}),
			_u("Rapid Bombardment", "0.62s stun and +16% blast vulnerability mark.", "railgun_spd_4", {"stun_duration": 0.62, "slow_dur_add": 2.0, "flare_mark_pct": 0.16}),
			_u("Chrono Siege Volley", "0.78s shock stun, +26% blast mark, 40% slow cap.", "railgun_spd_5", {"stun_duration": 0.78, "slow_add": 0.06, "slow_dur_add": 2.6, "flare_mark_pct": 0.26}),
		],
		"range": [
			_u("Long Trajectory", "Stretches cross-map howitzer sightline.", "railgun_rng_1"),
			_u("Phase Radar", "Strips Cloak from every bug caught in the blast.", "railgun_rng_2", {"reveals_cloaked": true}),
			_u("Artillery Tag", "Marks splashed bugs for +15% team damage.", "mortar_rng_3", {"reveals_cloaked": true, "flare_mark_pct": 0.15}),
			_u("Boss Bombard Mark", "+25% Boss team mark and +35% opener strike.", "railgun_rng_4", {"reveals_cloaked": true, "flare_mark_pct": 0.20, "boss_mark_pct": 0.25, "opener_bonus_pct": 0.35}),
			_u("Sky-Fall Designator", "Every 4th volley drops an Orbital Strike (+32% Boss mark).", "mortar_rng_5", {"reveals_cloaked": true, "flare_mark_pct": 0.25, "boss_mark_pct": 0.32, "opener_bonus_pct": 0.55, "orbital_every": 4, "orbital_dmg_mult": 1.70}),
		],
	}
	out["mortar+annihilator"] = {
		"lore": "3 heavy Normal bomber drones dropping explosive canisters across bug packs.",
		"tracks": {"damage": "Bomb Bay", "fire_rate": "Rapid Dropper", "range": "Bomber Nav"},
		"damage": [
			_u("AP Sabot Shell", "Shreds 2 armor stacks with +10% wider splash.", "annihilator_dmg_1", {"splash_mult": 1.10, "armor_shred_stacks": 2}),
			_u("Breach Bomblets", "Adds +1 Piercing sub-shell and +25% opener punch.", "mortar_dmg_2", {"splash_mult": 1.14, "bonus_mirv": 1, "armor_shred_stacks": 3, "opener_bonus_pct": 0.25}),
			_u("Fortress Cracker", "+2 sub-shells, breaks Conduit Shields, +25% vs Bosses.", "annihilator_dmg_3", {"splash_mult": 1.18, "bonus_mirv": 2, "armor_shred_stacks": 4, "strip_shield": true, "boss_dmg_bonus": 0.25, "anti_regen": true}),
			_u("Slag-Core Mortar", "+3 sub-shells, 60 slag AoE, +45% vs Bosses.", "mortar_dmg_4", {"splash_mult": 1.24, "bonus_mirv": 3, "armor_shred_stacks": 4, "slag_nova_dmg": 60.0, "strip_shield": true, "boss_dmg_bonus": 0.45, "anti_regen": true}),
			_u("Bunker-Buster Apex", "+4 sub-shells, +65% Boss damage, executes below 14% HP.", "annihilator_dmg_5", {"splash_mult": 1.30, "bonus_mirv": 4, "armor_shred_stacks": 5, "slag_nova_dmg": 90.0, "strip_shield": true, "boss_dmg_bonus": 0.65, "anti_regen": true, "execute_hp_pct": 0.14}),
		],
		"fire_rate": [
			_u("Heavy Hydraulic Ram", "Shorter cooldown between siege shells.", "annihilator_spd_1"),
			_u("Tremor Blast", "Shells knock bugs off-balance for 0.28s.", "mortar_spd_2", {"stun_duration": 0.28}),
			_u("Crater Stun", "0.42s stun plus every 3rd shell cracks armor (1.40x).", "annihilator_spd_3", {"stun_duration": 0.42, "armor_crack_every": 3, "armor_crack_mult": 1.40}),
			_u("Siege Rhythm", "0.54s stun and +16% blast vulnerability mark.", "mortar_spd_4", {"stun_duration": 0.54, "armor_crack_every": 3, "armor_crack_mult": 1.50, "flare_mark_pct": 0.16}),
			_u("Shockwave Artillery", "0.68s stun, 1.65x crack shells, +25% blast mark.", "annihilator_spd_5", {"stun_duration": 0.68, "armor_crack_every": 2, "armor_crack_mult": 1.65, "flare_mark_pct": 0.25}),
		],
		"range": [
			_u("Siege Elevation", "Longer mortar-MAC arc across lanes.", "annihilator_rng_1"),
			_u("Radar Flare", "Detects and strips Cloak from splashed targets.", "mortar_rng_2", {"reveals_cloaked": true}),
			_u("Siege Spotter", "Marks hit targets for +14% team damage.", "annihilator_rng_3", {"reveals_cloaked": true, "flare_mark_pct": 0.14}),
			_u("Titan Designator", "+22% blast radius and +24% Boss team vulnerability.", "mortar_rng_4", {"reveals_cloaked": true, "flare_mark_pct": 0.20, "boss_mark_pct": 0.24, "splash_mult": 1.22}),
			_u("Orbital Siege Grid", "Every 4th shot drops an Orbital Strike (+34% Boss mark).", "annihilator_rng_5", {"reveals_cloaked": true, "flare_mark_pct": 0.26, "boss_mark_pct": 0.34, "splash_mult": 1.28, "orbital_every": 4, "orbital_dmg_mult": 1.65}),
		],
	}
	out["laser+slow"] = {
		"lore": "Ionized stasis projector trapping packs inside boiling thermal slow bubbles.",
		"tracks": {"damage": "Thermal Boil", "fire_rate": "Prism Stasis", "range": "Ion Horizon"},
		"damage": [
			_u("Heated Field", "Ramps +6% beam heat (5 stacks) and stops target healing.", "laser_dmg_1", {"ramps_damage": true, "ramp_per_stack": 0.06, "ramp_max_stacks": 5, "anti_regen": true}),
			_u("Brittle Boil", "Trapped bugs take +14% extra team damage.", "slow_dmg_2", {"ramps_damage": true, "ramp_per_stack": 0.07, "ramp_max_stacks": 6, "paint_mark_pct": 0.14, "anti_regen": true}),
			_u("Thermal Slag", "Shreds 2 armor and pops 36 AoE slag on kill.", "laser_dmg_3", {"ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 8, "paint_mark_pct": 0.18, "armor_shred_stacks": 2, "slag_nova_dmg": 36.0, "anti_regen": true}),
			_u("Anti-Mirror Boil", "Burns straight through Reflective shells with 55 slag AoE.", "laser_dmg_4", {"ramps_damage": true, "ramp_per_stack": 0.10, "ramp_max_stacks": 9, "paint_mark_pct": 0.24, "armor_shred_stacks": 3, "slag_nova_dmg": 55.0, "anti_regen": true, "ignore_reflective": true}),
			_u("Plasma Singularity", "12-stack boil, +30% brittle, 85 slag AoE, executes under 12%.", "slow_dmg_5", {"ramps_damage": true, "ramp_per_stack": 0.11, "ramp_max_stacks": 12, "paint_mark_pct": 0.30, "armor_shred_stacks": 4, "slag_nova_dmg": 85.0, "anti_regen": true, "ignore_reflective": true, "execute_hp_pct": 0.12}),
		],
		"fire_rate": [
			_u("Quick Ion Pulse", "Faster bubble projection cycles.", "slow_spd_1"),
			_u("Arcing Chill", "Every 3rd beam forks to 1 bug (+1.2s slow hold).", "laser_spd_2", {"ricochet_every": 3, "ricochet_bounces": 1, "slow_dur_add": 1.2, "slow_add": 0.04}),
			_u("Stutter Prism", "Every 2nd beam forks to 2 bugs with 0.22s stagger.", "slow_spd_3", {"ricochet_every": 2, "ricochet_bounces": 2, "slow_dur_add": 1.8, "slow_add": 0.07, "stun_duration": 0.22}),
			_u("Cryo-Prism Web", "Every pulse chains to 2 bugs at 40% slow cap + 0.32s stun.", "laser_spd_4", {"ricochet_every": 1, "ricochet_bounces": 2, "slow_dur_add": 2.4, "slow_add": 0.10, "stun_duration": 0.32}),
			_u("Flash-Boil Storm", "Every pulse chains 3 bugs, 40% cap, +3.2s hold, 0.42s stun.", "laser_spd_5", {"ricochet_every": 1, "ricochet_bounces": 3, "slow_dur_add": 3.2, "slow_add": 0.12, "stun_duration": 0.42}),
		],
		"range": [
			_u("Wide Ion Lens", "Extends stasis beam projection distance.", "laser_rng_1"),
			_u("UV Cloak Strip", "Strips Cloak off every bubbled bug.", "slow_rng_2", {"reveals_cloaked": true}),
			_u("Shield Melt", "Breaks Conduit Shield Auras inside bubbles.", "slow_rng_3", {"reveals_cloaked": true, "strip_shield": true}),
			_u("Boss Thermal Lock", "+35% opener hit and +22% Boss team mark.", "laser_rng_4", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.22, "opener_bonus_pct": 0.35}),
			_u("Corona Containment", "+60% opener, +32% Boss mark, strips Shields.", "slow_rng_5", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.32, "opener_bonus_pct": 0.60, "boss_dmg_bonus": 0.20}),
		],
	}
	out["laser+railgun"] = {
		"lore": "Dual-spectrum thermal chrono-lance punishing both Mutated and Reflective pests.",
		"tracks": {"damage": "Chrono-Melt Lance", "fire_rate": "Prism Accelerator", "range": "Lance Optics"},
		"damage": [
			_u("Dual-Phase Core", "Pierces +1 bug and ramps +6% heat per hit (5 stacks).", "railgun_dmg_1", {"bonus_pierce": 1, "ramps_damage": true, "ramp_per_stack": 0.06, "ramp_max_stacks": 5}),
			_u("Cauterize Rail", "Stops healing, shreds 2 armor, +2 line pierce.", "laser_dmg_2", {"bonus_pierce": 2, "armor_shred_stacks": 2, "ramps_damage": true, "ramp_per_stack": 0.07, "ramp_max_stacks": 6, "anti_regen": true}),
			_u("Mirror-Break Lance", "Ignores Reflective armor and pops 40 slag AoE on kill.", "laser_dmg_4", {"bonus_pierce": 2, "armor_shred_stacks": 3, "ramps_damage": true, "ramp_per_stack": 0.08, "ramp_max_stacks": 8, "slag_nova_dmg": 40.0, "anti_regen": true, "ignore_reflective": true}),
			_u("Shield-Slayer Beam", "+3 line pierce, strips Conduit Shields, +30% vs Bosses.", "railgun_dmg_4", {"bonus_pierce": 3, "armor_shred_stacks": 4, "ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 9, "slag_nova_dmg": 62.0, "anti_regen": true, "ignore_reflective": true, "strip_shield": true, "boss_dmg_bonus": 0.30}),
			_u("Star-Lance Obliterator", "+5 line pierce, +50% vs Bosses, executes below 14% HP.", "railgun_dmg_5", {"bonus_pierce": 5, "armor_shred_stacks": 5, "ramps_damage": true, "ramp_per_stack": 0.11, "ramp_max_stacks": 11, "slag_nova_dmg": 90.0, "anti_regen": true, "ignore_reflective": true, "strip_shield": true, "boss_dmg_bonus": 0.50, "execute_hp_pct": 0.14}),
		],
		"fire_rate": [
			_u("Fast Focusing Coils", "Shortens recharge between lance shots.", "railgun_spd_1"),
			_u("Prism Fork", "Every 3rd lance forks to 1 nearby bug.", "laser_spd_2", {"ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Shock Lance", "0.32s stagger and every 2nd lance forks to 2 bugs.", "railgun_spd_3", {"stun_duration": 0.32, "ricochet_every": 2, "ricochet_bounces": 2}),
			_u("Refractor Barrage", "Every lance forks to 2 bugs with 0.45s stagger.", "laser_spd_4", {"stun_duration": 0.45, "ricochet_every": 1, "ricochet_bounces": 2, "slow_dur_add": 1.6}),
			_u("Hyper-Prism Lance", "Every lance chains 3 bugs with 0.58s stun + longer slow.", "laser_spd_5", {"stun_duration": 0.58, "ricochet_every": 1, "ricochet_bounces": 3, "slow_dur_add": 2.4}),
		],
		"range": [
			_u("Long Collimator", "Extends lance targeting down distant corridors.", "railgun_rng_1"),
			_u("Phase Reveal", "Strips Cloak off every bug pierced by the lance.", "laser_rng_2", {"reveals_cloaked": true}),
			_u("Spectrum Mark", "Marks pierced bugs for +15% team damage.", "railgun_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.15}),
			_u("First-Flash Strike", "+45% opener hit and +24% Boss team mark.", "laser_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.20, "boss_mark_pct": 0.24, "opener_bonus_pct": 0.45}),
			_u("Horizon Lance", "+75% opener, +34% Boss mark, strips Conduit Shields.", "railgun_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.26, "boss_mark_pct": 0.34, "opener_bonus_pct": 0.75, "strip_shield": true}),
		],
	}

static func _build_batch_4(out: Dictionary) -> void:
	out["laser+annihilator"] = {
		"lore": "3 Laser cutting drones that sweep lanes and melt up to 3 stacks of bug armor.",
		"tracks": {"damage": "Cutter Beams", "fire_rate": "Beam Cyclers", "range": "Sweeper Nav"},
		"damage": [
			_u("Superheat Slugs", "Shreds 2 armor stacks and ramps +6% per hit (5 stacks).", "laser_dmg_1", {"armor_shred_stacks": 2, "ramps_damage": true, "ramp_per_stack": 0.06, "ramp_max_stacks": 5}),
			_u("Slag Seeker", "Stops regen, shreds 3 armor, pops 36 AoE slag on kill.", "laser_dmg_3", {"armor_shred_stacks": 3, "ramps_damage": true, "ramp_per_stack": 0.08, "ramp_max_stacks": 6, "slag_nova_dmg": 36.0, "anti_regen": true}),
			_u("Shield Melter", "Breaks Conduit Shields, ignores Reflective, +25% vs Bosses.", "annihilator_dmg_3", {"armor_shred_stacks": 4, "ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 8, "slag_nova_dmg": 55.0, "anti_regen": true, "ignore_reflective": true, "strip_shield": true, "boss_dmg_bonus": 0.25}),
			_u("Colossus Furnace", "5 armor shred, +45% Boss bonus, 80 slag AoE.", "annihilator_dmg_4", {"armor_shred_stacks": 5, "ramps_damage": true, "ramp_per_stack": 0.10, "ramp_max_stacks": 10, "slag_nova_dmg": 80.0, "anti_regen": true, "ignore_reflective": true, "strip_shield": true, "boss_dmg_bonus": 0.45}),
			_u("Core-Breaker Spire", "7 armor shred, +65% Boss bonus, 115 slag nova, executes <14%.", "annihilator_dmg_5", {"armor_shred_stacks": 7, "ramps_damage": true, "ramp_per_stack": 0.11, "ramp_max_stacks": 12, "slag_nova_dmg": 115.0, "anti_regen": true, "ignore_reflective": true, "strip_shield": true, "boss_dmg_bonus": 0.65, "execute_hp_pct": 0.14}),
		],
		"fire_rate": [
			_u("Thermal Mag-Coils", "Quicker firing cycles on heavy melter shots.", "annihilator_spd_1"),
			_u("Prism Bounce", "Every 3rd blast forks to 1 nearby bug.", "laser_spd_2", {"ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Concussion Burn", "0.28s stagger and every 3rd shot cracks armor (1.40x).", "annihilator_spd_3", {"stun_duration": 0.28, "armor_crack_every": 3, "armor_crack_mult": 1.40, "ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Plasma Chain-MAC", "Every 2nd shot forks to 2 bugs with 0.38s stagger.", "laser_spd_4", {"stun_duration": 0.38, "armor_crack_every": 3, "armor_crack_mult": 1.50, "ricochet_every": 2, "ricochet_bounces": 2}),
			_u("Overheated Barrage", "Every shot forks to 2 bugs, 1.65x crack bursts, 0.50s stun.", "annihilator_spd_5", {"stun_duration": 0.50, "armor_crack_every": 2, "armor_crack_mult": 1.65, "ricochet_every": 1, "ricochet_bounces": 2}),
		],
		"range": [
			_u("Aligned Rail Optics", "Extends firing reach across the sector.", "laser_rng_1"),
			_u("Thermal Cloak Lock", "Detects and strips Cloak from hit targets.", "laser_rng_2", {"reveals_cloaked": true}),
			_u("Weakpoint Flare", "Marks targets for +15% team damage.", "annihilator_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.15}),
			_u("First-Melt Opener", "+45% opener hit and +24% Boss team mark.", "annihilator_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.20, "boss_mark_pct": 0.24, "opener_bonus_pct": 0.45}),
			_u("Smelter Overwatch", "+75% opener, +34% Boss mark, strips Conduit Shields.", "annihilator_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.26, "boss_mark_pct": 0.34, "opener_bonus_pct": 0.75, "strip_shield": true}),
		],
	}
	out["slow+railgun"] = {
		"lore": "Sub-zero chrono sniper that punches through packs and drops 40%-slow bubbles.",
		"tracks": {"damage": "Absolute Decay", "fire_rate": "Cryo-Rail Cycle", "range": "Permafrost Scope"},
		"damage": [
			_u("Frost Rail Slug", "Pierces +1 bug and makes chilled foes +12% brittle.", "slow_dmg_1", {"bonus_pierce": 1, "paint_mark_pct": 0.12}),
			_u("Decay Rift", "Stops target healing and shreds 2 armor stacks.", "railgun_dmg_2", {"bonus_pierce": 1, "paint_mark_pct": 0.16, "armor_shred_stacks": 2, "anti_regen": true}),
			_u("Shield Frost-Crack", "+2 line pierce, breaks Conduit Shields, +25% vs Bosses.", "slow_dmg_3", {"bonus_pierce": 2, "paint_mark_pct": 0.22, "armor_shred_stacks": 3, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.25}),
			_u("Zero-Kelvin Lance", "+3 line pierce, +28% brittle, +40% vs Bosses.", "railgun_dmg_4", {"bonus_pierce": 3, "paint_mark_pct": 0.28, "armor_shred_stacks": 4, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.40}),
			_u("Absolute Zero Cannon", "+4 line pierce, +34% brittle, executes frozen bugs <14% HP.", "slow_dmg_5", {"bonus_pierce": 4, "paint_mark_pct": 0.34, "armor_shred_stacks": 5, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.55, "execute_hp_pct": 0.14}),
		],
		"fire_rate": [
			_u("Chilled Capacitor", "Faster cryo-rail recharge cycles.", "slow_spd_1"),
			_u("Deep Lag Hold", "Bubbles last +1.4s longer with 0.28s rail stagger.", "slow_spd_2", {"slow_dur_add": 1.4, "stun_duration": 0.28}),
			_u("Cryo Maim", "0.45s stagger and +2.0s bubble hold.", "railgun_spd_3", {"slow_dur_add": 2.0, "stun_duration": 0.45}),
			_u("Perma-Frost Lock", "0.60s stagger and every 3rd shot forks to 1 nearby bug.", "slow_spd_4", {"slow_dur_add": 2.6, "stun_duration": 0.60, "ricochet_every": 3, "ricochet_bounces": 1}),
			_u("Timestop Rail", "0.78s stun, +3.4s hold, every 2nd shot forks to 2 bugs.", "railgun_spd_5", {"slow_dur_add": 3.4, "stun_duration": 0.78, "ricochet_every": 2, "ricochet_bounces": 2}),
		],
		"range": [
			_u("Long Cryo Sight", "Extends sniper bubble reach.", "railgun_rng_1"),
			_u("Cloak Frost-Scan", "Strips Cloak off every bug in line or bubble.", "slow_rng_2", {"reveals_cloaked": true}),
			_u("Shield Null Field", "Disrupts Conduit Shield Auras on hit.", "slow_rng_3", {"reveals_cloaked": true, "strip_shield": true}),
			_u("Boss Stasis Mark", "+40% opener hit and +26% Boss team vulnerability.", "railgun_rng_4", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.26, "opener_bonus_pct": 0.40}),
			_u("Glacier Overwatch", "+65% opener, +36% Boss mark, strips Shields.", "railgun_rng_5", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.36, "opener_bonus_pct": 0.65, "boss_dmg_bonus": 0.22}),
		],
	}
	out["slow+annihilator"] = {
		"lore": "3 Time stasis patrol drones dropping localized Stasis Bubbles onto moving swarms.",
		"tracks": {"damage": "Stasis Pods", "fire_rate": "Patrol Thrusters", "range": "Anchor Nav"},
		"damage": [
			_u("Brittle Sabot", "Shreds 2 armor and makes bubbled bugs +12% brittle.", "annihilator_dmg_1", {"armor_shred_stacks": 2, "paint_mark_pct": 0.12}),
			_u("Anti-Regen Lock", "Shuts down boss healing and hits fresh foes +25% harder.", "slow_dmg_2", {"armor_shred_stacks": 3, "paint_mark_pct": 0.16, "opener_bonus_pct": 0.25, "anti_regen": true}),
			_u("Shield-Snapper", "Breaks Conduit Shields, pierces 2 bosses, +28% vs Bosses.", "annihilator_dmg_3", {"armor_shred_stacks": 4, "paint_mark_pct": 0.22, "opener_bonus_pct": 0.35, "bonus_pierce": 1, "strip_shield": true, "boss_dmg_bonus": 0.28, "anti_regen": true}),
			_u("Titan Crusher", "+48% Boss damage, +26% brittle, executes below 10% HP.", "annihilator_dmg_4", {"armor_shred_stacks": 5, "paint_mark_pct": 0.26, "opener_bonus_pct": 0.50, "bonus_pierce": 1, "strip_shield": true, "boss_dmg_bonus": 0.48, "anti_regen": true, "execute_hp_pct": 0.10}),
			_u("Temporal Guillotine", "+70% Boss bonus, +32% brittle, executes below 16% HP.", "annihilator_dmg_5", {"armor_shred_stacks": 6, "paint_mark_pct": 0.32, "opener_bonus_pct": 0.70, "bonus_pierce": 2, "strip_shield": true, "boss_dmg_bonus": 0.70, "anti_regen": true, "execute_hp_pct": 0.16}),
		],
		"fire_rate": [
			_u("Stasis Rail Cycle", "Faster boss-locking MAC fire rate.", "annihilator_spd_1"),
			_u("Heavy Stagger", "MAC hits stun pinned bugs for 0.32s (+1.2s slow hold).", "slow_spd_2", {"stun_duration": 0.32, "slow_dur_add": 1.2}),
			_u("Crack & Pin", "0.46s stun and every 3rd shot cracks armor (1.45x).", "annihilator_spd_3", {"stun_duration": 0.46, "slow_dur_add": 1.8, "armor_crack_every": 3, "armor_crack_mult": 1.45}),
			_u("Lockdown Drum", "Hits 40% slow cap with 0.60s boss stagger.", "slow_spd_4", {"stun_duration": 0.60, "slow_add": 0.06, "slow_dur_add": 2.4, "armor_crack_every": 3, "armor_crack_mult": 1.55}),
			_u("Paradox Pinning", "0.78s stun, 40% cap bubbles, every 2nd cracks armor (1.70x).", "annihilator_spd_5", {"stun_duration": 0.78, "slow_add": 0.08, "slow_dur_add": 3.2, "armor_crack_every": 2, "armor_crack_mult": 1.70}),
		],
		"range": [
			_u("Anchor Barrel", "Extends heavy lock-breaker reach.", "annihilator_rng_1"),
			_u("Stasis Cloak Reveal", "Detects and strips Cloak from hit targets.", "slow_rng_2", {"reveals_cloaked": true}),
			_u("Shield Anchor", "Disrupts Conduit Shield Auras on contact.", "slow_rng_3", {"reveals_cloaked": true, "strip_shield": true}),
			_u("Boss Kill-Mark", "Marks pinned bosses for +26% team damage.", "annihilator_rng_4", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.26, "paint_mark_pct": 0.18}),
			_u("Singularity Lock", "+36% Boss team mark, strips Shields, +25% Boss bonus.", "annihilator_rng_5", {"reveals_cloaked": true, "strip_shield": true, "boss_mark_pct": 0.36, "paint_mark_pct": 0.24, "boss_dmg_bonus": 0.25}),
		],
	}
	out["railgun+annihilator"] = {
		"lore": "3 Shock EMP spotter drones that zap Reflective bugs and shatter Conduit Shields.",
		"tracks": {"damage": "EMP Coils", "fire_rate": "Arc Thrusters", "range": "Interceptor Nav"},
		"damage": [
			_u("Heavy Time Sabot", "Shreds 2 armor and hits fresh foes +25% harder.", "railgun_dmg_1", {"armor_shred_stacks": 2, "opener_bonus_pct": 0.25}),
			_u("Twin-Boss Pierce", "Pierces +1 extra boss and stops bug healing.", "annihilator_dmg_2", {"armor_shred_stacks": 3, "opener_bonus_pct": 0.35, "bonus_pierce": 1, "anti_regen": true}),
			_u("Shield Shatterer", "Breaks Conduit Shields, +2 pierce, +35% vs Bosses.", "railgun_dmg_3", {"armor_shred_stacks": 4, "opener_bonus_pct": 0.50, "bonus_pierce": 2, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.35}),
			_u("Singularity Slug", "+3 pierce, +55% Boss bonus, executes below 12% HP.", "annihilator_dmg_4", {"armor_shred_stacks": 5, "opener_bonus_pct": 0.70, "bonus_pierce": 3, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.55, "execute_hp_pct": 0.12}),
			_u("Omega Executioner", "+4 pierce, +80% Boss bonus, executes below 18% HP.", "annihilator_dmg_5", {"armor_shred_stacks": 6, "opener_bonus_pct": 0.95, "bonus_pierce": 4, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.80, "execute_hp_pct": 0.18}),
		],
		"fire_rate": [
			_u("Dual Rail Banks", "Faster omega capacitor recharge.", "railgun_spd_1"),
			_u("Shockwave Maim", "Impacts stun targets for 0.35s.", "railgun_spd_2", {"stun_duration": 0.35}),
			_u("Armor-Crack Rail", "0.50s stun and every 3rd shot cracks armor (1.45x).", "annihilator_spd_3", {"stun_duration": 0.50, "armor_crack_every": 3, "armor_crack_mult": 1.45, "slow_dur_add": 1.5}),
			_u("Chain Rail Burst", "0.65s stun and every 2nd shot forks to 1 nearby bug.", "railgun_spd_4", {"stun_duration": 0.65, "armor_crack_every": 3, "armor_crack_mult": 1.55, "ricochet_every": 2, "ricochet_bounces": 1, "slow_dur_add": 2.0}),
			_u("Omega Hyper-Cycle", "0.82s stun, 1.70x cracks, every 2nd forks to 2 bugs.", "railgun_spd_5", {"stun_duration": 0.82, "armor_crack_every": 2, "armor_crack_mult": 1.70, "ricochet_every": 2, "ricochet_bounces": 2, "slow_dur_add": 2.8}),
		],
		"range": [
			_u("Long-Shaft Optics", "Extends boss-killer sightline.", "railgun_rng_1"),
			_u("Phase Lock", "Detects and strips Cloak from pierced targets.", "railgun_rng_2", {"reveals_cloaked": true}),
			_u("Weakpoint Telemetry", "Marks targets for +16% team damage.", "annihilator_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.16}),
			_u("Boss Execution Tag", "Marks bosses for +28% damage from all towers.", "railgun_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.22, "boss_mark_pct": 0.28, "opener_bonus_pct": 0.40}),
			_u("Sector Omega Lock", "+38% Boss team mark, +65% opener, strips Shields.", "railgun_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.28, "boss_mark_pct": 0.38, "opener_bonus_pct": 0.65, "strip_shield": true}),
		],
	}
	out["relay+relay"] = {
		"lore": "Dual-core command nexus linking nearby turrets with shared damage, speed, and salvage.",
		"tracks": {"damage": "War-Net Core", "fire_rate": "Logistics Mint", "range": "Sector Uplink"},
		"damage": [
			_u("Synced Targeting", "Stronger linked damage aura across nearby turrets.", "relay_dmg_1"),
			_u("Armor-Pen Uplink", "Linked turrets gain +12% extra Armor Penetration.", "relay_dmg_2", {"aura_armor_pen_add": 0.12}),
			_u("Boss Fire-Control", "Linked turrets deal +14% bonus damage vs Bosses.", "relay_dmg_3", {"aura_armor_pen_add": 0.18, "aura_boss_dmg_add": 0.14}),
			_u("Shield-Breaker Link", "Linked turrets ignore Conduit Shields (+22% Boss dmg).", "relay_dmg_4", {"aura_armor_pen_add": 0.24, "aura_boss_dmg_add": 0.22, "aura_strip_shield": true}),
			_u("Master War-Net", "Linked turrets ignore Shields, +32% Armor Pen & +30% Boss dmg.", "relay_dmg_5", {"aura_armor_pen_add": 0.32, "aura_boss_dmg_add": 0.30, "aura_strip_shield": true}),
		],
		"fire_rate": [
			_u("Quick-Link Bus", "Stronger linked fire-rate aura for nearby turrets.", "relay_spd_1"),
			_u("Discount Fab Hub", "Linked towers cost 10% less to upgrade.", "relay_spd_2", {"aura_discount_add": 0.10}),
			_u("Salvage Scanner", "Linked kills pay +10% extra salvage cash (12% discount).", "relay_spd_3", {"aura_discount_add": 0.12, "aura_bounty_bonus_add": 0.10}),
			_u("Overclock Depot", "16% upgrade discount and +16% salvage cash on linked kills.", "relay_spd_4", {"aura_discount_add": 0.16, "aura_bounty_bonus_add": 0.16}),
			_u("Chrono Supply Core", "20% upgrade discount and +22% salvage cash on linked kills.", "relay_spd_5", {"aura_discount_add": 0.20, "aura_bounty_bonus_add": 0.22}),
		],
		"range": [
			_u("Boosted Dish", "Expands Nexus aura radius to link more turrets.", "relay_rng_1"),
			_u("Shared Camo Net", "All linked turrets detect Cloaked bugs.", "relay_rng_2"),
			_u("Blast Telemetry", "Linked splash turrets gain +16% wider splash radius.", "relay_rng_3", {"aura_splash_add": 0.16}),
			_u("Wide Sector Dish", "Huge link radius with +24% linked splash & Camo share.", "relay_rng_4", {"aura_splash_add": 0.24, "aura_armor_pen_add": 0.10}),
			_u("Asteroid Comms Array", "Massive link radius, +32% linked splash, Shield bypass.", "relay_rng_5", {"aura_splash_add": 0.32, "aura_armor_pen_add": 0.15, "aura_strip_shield": true}),
		],
	}
	out["blaster+relay"] = {
		"lore": "Fire-control gun turret boosting linked allies' attack speed while painting targets.",
		"tracks": {"damage": "Tracer Fire", "fire_rate": "Overclock Aura", "range": "Tactical Radar"},
		"damage": [
			_u("Shredder Rounds", "Shots strip 1 armor stack and feed linked targeting.", "blaster_dmg_1", {"armor_shred_stacks": 1}),
			_u("Linked Piercers", "Shreds 2 armor and grants linked allies +10% Armor Pen.", "relay_dmg_2", {"armor_shred_stacks": 2, "aura_armor_pen_add": 0.10}),
			_u("Armor-Crack Volley", "Every 4th shot cracks armor (1.40x) and blocks healing.", "blaster_dmg_3", {"armor_shred_stacks": 3, "armor_crack_every": 4, "armor_crack_mult": 1.40, "aura_armor_pen_add": 0.15, "anti_regen": true}),
			_u("Boss Coordinator", "Pierces 2 bugs and gives linked allies +16% Boss damage.", "relay_dmg_4", {"armor_shred_stacks": 3, "bonus_pierce": 1, "aura_armor_pen_add": 0.20, "aura_boss_dmg_add": 0.16, "anti_regen": true}),
			_u("Command Vulcan", "Pierces 3 bugs, executes <10%, allies ignore Shields +24% Boss.", "relay_dmg_5", {"armor_shred_stacks": 4, "bonus_pierce": 2, "aura_armor_pen_add": 0.26, "aura_boss_dmg_add": 0.24, "aura_strip_shield": true, "anti_regen": true, "execute_hp_pct": 0.10}),
		],
		"fire_rate": [
			_u("Cadence Uplink", "Faster own fire plus stronger linked attack-speed aura.", "relay_spd_1"),
			_u("Twin Ricochet Bus", "Every 4th shot bounces and cuts linked upgrade costs 8%.", "blaster_spd_2", {"ricochet_every": 4, "ricochet_bounces": 1, "aura_discount_add": 0.08}),
			_u("Rapid Fire-Net", "Every 3rd shot bounces (+10% linked salvage cash).", "relay_spd_3", {"ricochet_every": 3, "ricochet_bounces": 1, "aura_discount_add": 0.10, "aura_bounty_bonus_add": 0.10}),
			_u("Blitz Coordinator", "Every 2nd shot bounces to 2 bugs (+14% discount & salvage).", "blaster_spd_4", {"ricochet_every": 2, "ricochet_bounces": 2, "aura_discount_add": 0.14, "aura_bounty_bonus_add": 0.14}),
			_u("Hyper-Link Gunner", "Every shot bounces to 2 bugs (+18% discount & +20% salvage).", "relay_spd_5", {"ricochet_every": 1, "ricochet_bounces": 2, "aura_discount_add": 0.18, "aura_bounty_bonus_add": 0.20}),
		],
		"range": [
			_u("Extended Dish", "Wider firing and ally aura reach.", "relay_rng_1"),
			_u("Shared Dust Optics", "Detects Cloaked bugs and shares Cloak sight to linked allies.", "relay_rng_2", {"reveals_cloaked": true}),
			_u("Paint Tracers", "Strips Cloak and marks hit bugs for +14% team damage.", "blaster_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.14}),
			_u("Kill-Box Uplink", "+20% team paint mark and +16% linked splash radius.", "blaster_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.20, "aura_splash_add": 0.16}),
			_u("Sector Fire-Control", "+28% team mark, +24% Boss mark, strips Conduit Shields.", "relay_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.28, "boss_mark_pct": 0.24, "aura_splash_add": 0.22, "strip_shield": true}),
		],
	}

static func _build_batch_5(out: Dictionary) -> void:
	out["mortar+relay"] = {
		"lore": "Artillery spotter hub whose heavy shells paint hit targets so every tower deals +25..35% bonus damage.",
		"tracks": {"damage": "Flare Ordnance", "fire_rate": "Artillery Comms", "range": "Orbital Beacon"},
		"damage": [
			_u("Phosphor Crates", "+12% blast radius and +10% team splash mark.", "mortar_dmg_1", {"splash_mult": 1.12, "flare_mark_pct": 0.10}),
			_u("Flare Sub-Shells", "+1 flare bomblet and stops bug healing.", "mortar_dmg_2", {"splash_mult": 1.16, "bonus_mirv": 1, "flare_mark_pct": 0.14, "anti_regen": true}),
			_u("Slag Beacon", "+2 flare bomblets, 32 slag AoE, allies gain +12% Armor Pen.", "mortar_dmg_3", {"splash_mult": 1.20, "bonus_mirv": 2, "flare_mark_pct": 0.18, "slag_nova_dmg": 32.0, "anti_regen": true, "aura_armor_pen_add": 0.12}),
			_u("Spotter Cluster", "+3 bomblets, 50 slag AoE, allies deal +18% vs Bosses.", "mortar_dmg_4", {"splash_mult": 1.25, "bonus_mirv": 3, "flare_mark_pct": 0.24, "slag_nova_dmg": 50.0, "anti_regen": true, "aura_armor_pen_add": 0.18, "aura_boss_dmg_add": 0.18}),
			_u("Hammer of Rock 42", "+4 bomblets, 75 slag AoE, allies ignore Shields +25% Boss.", "mortar_dmg_5", {"splash_mult": 1.32, "bonus_mirv": 4, "flare_mark_pct": 0.30, "slag_nova_dmg": 75.0, "anti_regen": true, "aura_armor_pen_add": 0.24, "aura_boss_dmg_add": 0.25, "aura_strip_shield": true}),
		],
		"fire_rate": [
			_u("Quick-Load Chute", "Faster flare shell cycling.", "mortar_spd_1"),
			_u("Flashbang Flare", "Flares stun splashed bugs 0.25s (8% ally discount).", "mortar_spd_2", {"stun_duration": 0.25, "aura_discount_add": 0.08}),
			_u("Salvage Flares", "0.38s flash stun and +10% linked salvage cash.", "relay_spd_3", {"stun_duration": 0.38, "aura_discount_add": 0.10, "aura_bounty_bonus_add": 0.10}),
			_u("Saturation Feed", "0.48s stun, 14% discount, +15% salvage on linked kills.", "mortar_spd_4", {"stun_duration": 0.48, "aura_discount_add": 0.14, "aura_bounty_bonus_add": 0.15}),
			_u("Nonstop Flare Rain", "0.60s stun, 18% discount, +22% salvage on linked kills.", "relay_spd_5", {"stun_duration": 0.60, "aura_discount_add": 0.18, "aura_bounty_bonus_add": 0.22}),
		],
		"range": [
			_u("Wide Signal Dish", "Boosts firing arc and linked splash aura reach.", "relay_rng_1"),
			_u("Shared Flare Sight", "Strips Cloak in blast and shares Cloak sight to allies.", "mortar_rng_2", {"reveals_cloaked": true}),
			_u("Blast Relay", "Linked splash towers gain +18% wider blasts (+16% mark).", "relay_rng_3", {"reveals_cloaked": true, "flare_mark_pct": 0.16, "aura_splash_add": 0.18}),
			_u("Orbital Targeting", "Every 5th shell calls an Orbital Strike (+24% linked splash).", "mortar_rng_4", {"reveals_cloaked": true, "flare_mark_pct": 0.22, "aura_splash_add": 0.24, "orbital_every": 5, "orbital_dmg_mult": 1.45}),
			_u("Satellite Bombard", "Every 3rd shell calls an Orbital Strike (+30% splash & mark).", "mortar_rng_5", {"reveals_cloaked": true, "flare_mark_pct": 0.30, "aura_splash_add": 0.32, "orbital_every": 3, "orbital_dmg_mult": 1.75}),
		],
	}
	out["laser+relay"] = {
		"lore": "Prismatic holo-beacon stripping Conduit Shields while boosting linked allies' firepower.",
		"tracks": {"damage": "Shield-Melt Beam", "fire_rate": "Holo-Prism Net", "range": "Beacon Network"},
		"damage": [
			_u("Focused Uplink", "Ramps +6% beam heat (5 stacks) and strips Conduit Shields.", "laser_dmg_1", {"ramps_damage": true, "ramp_per_stack": 0.06, "ramp_max_stacks": 5, "strip_shield": true}),
			_u("Armor-Pen Relay", "Stops healing and gives linked allies +12% Armor Pen.", "relay_dmg_2", {"ramps_damage": true, "ramp_per_stack": 0.08, "ramp_max_stacks": 6, "strip_shield": true, "anti_regen": true, "aura_armor_pen_add": 0.12}),
			_u("Holo Slag-Burn", "Shreds 2 armor, 36 slag AoE, allies +14% vs Bosses.", "laser_dmg_3", {"ramps_damage": true, "ramp_per_stack": 0.09, "ramp_max_stacks": 8, "strip_shield": true, "armor_shred_stacks": 2, "slag_nova_dmg": 36.0, "anti_regen": true, "aura_armor_pen_add": 0.18, "aura_boss_dmg_add": 0.14}),
			_u("Anti-Mirror Link", "Ignores Reflective shells; linked allies ignore Conduit Shields.", "laser_dmg_4", {"ramps_damage": true, "ramp_per_stack": 0.10, "ramp_max_stacks": 9, "strip_shield": true, "armor_shred_stacks": 3, "slag_nova_dmg": 55.0, "anti_regen": true, "ignore_reflective": true, "aura_armor_pen_add": 0.22, "aura_boss_dmg_add": 0.20, "aura_strip_shield": true}),
			_u("Solar War-Beacon", "12-stack meltdown, 85 slag AoE, allies +28% Boss & Shield bypass.", "relay_dmg_5", {"ramps_damage": true, "ramp_per_stack": 0.11, "ramp_max_stacks": 12, "strip_shield": true, "armor_shred_stacks": 4, "slag_nova_dmg": 85.0, "anti_regen": true, "ignore_reflective": true, "aura_armor_pen_add": 0.28, "aura_boss_dmg_add": 0.28, "aura_strip_shield": true}),
		],
		"fire_rate": [
			_u("Pulse Relay", "Faster beam ticks and cleaner link sync.", "laser_spd_1"),
			_u("Prism Link", "Every 3rd beam forks to 1 bug (8% linked discount).", "laser_spd_2", {"ricochet_every": 3, "ricochet_bounces": 1, "aura_discount_add": 0.08}),
			_u("Salvage Optics", "Every 2nd beam forks to 2 bugs (+10% linked salvage).", "relay_spd_3", {"ricochet_every": 2, "ricochet_bounces": 2, "aura_discount_add": 0.10, "aura_bounty_bonus_add": 0.10}),
			_u("Refractor Hub", "Every beam chains 2 bugs (+14% discount & +15% salvage).", "laser_spd_4", {"ricochet_every": 1, "ricochet_bounces": 2, "aura_discount_add": 0.14, "aura_bounty_bonus_add": 0.15}),
			_u("Prismatic Mint", "Every beam chains 3 bugs (+18% discount & +20% salvage).", "relay_spd_5", {"ricochet_every": 1, "ricochet_bounces": 3, "aura_discount_add": 0.18, "aura_bounty_bonus_add": 0.20}),
		],
		"range": [
			_u("Wide Beacon Lens", "Expands beam reach and shared aura radius.", "relay_rng_1"),
			_u("Cloak Flash", "Strips Cloak on hit and shares Cloak sight to all linked towers.", "laser_rng_2", {"reveals_cloaked": true}),
			_u("Holo Paint", "Marks targets for +14% team damage.", "laser_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.14}),
			_u("Boss Spotlight", "+40% opener strike and +22% Boss team mark.", "relay_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.20, "boss_mark_pct": 0.22, "opener_bonus_pct": 0.40}),
			_u("Sector Lighthouse", "+65% opener, +30% Boss mark, +24% linked splash.", "relay_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.26, "boss_mark_pct": 0.30, "opener_bonus_pct": 0.65, "aura_splash_add": 0.24}),
		],
	}
	out["slow+relay"] = {
		"lore": "360-degree Temporal Lock field that jams alien blinks, rewinds, healing, and frost while speeding up nearby turrets.",
		"tracks": {"damage": "Entropy Aura", "fire_rate": "Time-Warp Haste", "range": "Dilation Field"},
		"damage": [
			_u("Decay Pulse", "360-degree Time Wave inflicts flat Decay damage.", "slow_dmg_1"),
			_u("Brittle Link", "Slowed bugs take +14% extra damage; allies +10% Armor Pen.", "slow_dmg_2", {"paint_mark_pct": 0.14, "aura_armor_pen_add": 0.10}),
			_u("Corrosion Wave", "Shreds 2 armor, +18% brittle, allies +14% vs Bosses.", "relay_dmg_3", {"paint_mark_pct": 0.18, "armor_shred_stacks": 2, "aura_armor_pen_add": 0.16, "aura_boss_dmg_add": 0.14}),
			_u("Shield-Breaker Wave", "Strips Conduit Shields; allies ignore Shields (+20% Boss).", "slow_dmg_4", {"paint_mark_pct": 0.24, "armor_shred_stacks": 3, "strip_shield": true, "aura_armor_pen_add": 0.22, "aura_boss_dmg_add": 0.20, "aura_strip_shield": true}),
			_u("Chrono Collapse", "+30% brittle, executes <12%, allies +28% Boss & Shield bypass.", "slow_dmg_5", {"paint_mark_pct": 0.30, "armor_shred_stacks": 4, "strip_shield": true, "aura_armor_pen_add": 0.28, "aura_boss_dmg_add": 0.28, "aura_strip_shield": true, "execute_hp_pct": 0.12}),
		],
		"fire_rate": [
			_u("Haste Relay", "Faster 360-degree wave pulses and stronger ally haste aura.", "slow_spd_1"),
			_u("Temporal Logistics", "+4% deeper slow, +1.2s hold, and 8% linked upgrade discount.", "relay_spd_2", {"slow_add": 0.04, "slow_dur_add": 1.2, "aura_discount_add": 0.08}),
			_u("Stutter Warp", "0.24s wave stagger and +10% linked salvage cash.", "slow_spd_3", {"slow_add": 0.08, "slow_dur_add": 1.8, "stun_duration": 0.24, "aura_discount_add": 0.10, "aura_bounty_bonus_add": 0.10}),
			_u("Deep Dilation", "Hits 40% slow cap, 0.34s stagger, 14% discount & +15% salvage.", "relay_spd_4", {"slow_add": 0.10, "slow_dur_add": 2.4, "stun_duration": 0.34, "aura_discount_add": 0.14, "aura_bounty_bonus_add": 0.15}),
			_u("Time-Lord Spire", "40% slow cap, 0.45s stagger, 18% discount & +22% salvage.", "slow_spd_5", {"slow_add": 0.12, "slow_dur_add": 3.2, "stun_duration": 0.45, "aura_discount_add": 0.18, "aura_bounty_bonus_add": 0.22}),
		],
		"range": [
			_u("Wide Dilation Coil", "Expands both 360-degree Time Wave and ally link radius.", "slow_rng_1"),
			_u("Shared Chrono-Sight", "Wave strips Cloak and shares Cloak detection to allies.", "relay_rng_2", {"reveals_cloaked": true}),
			_u("Splash Sync", "Linked splash turrets gain +18% wider blasts.", "slow_rng_3", {"reveals_cloaked": true, "aura_splash_add": 0.18}),
			_u("Boss Anchor Field", "Marks bosses for +22% team damage inside the sphere.", "relay_rng_4", {"reveals_cloaked": true, "aura_splash_add": 0.24, "boss_mark_pct": 0.22}),
			_u("Sector Time-Dome", "Massive sphere, +32% Boss mark, strips Conduit Shields.", "slow_rng_5", {"reveals_cloaked": true, "aura_splash_add": 0.30, "boss_mark_pct": 0.32, "strip_shield": true}),
		],
	}
	out["railgun+relay"] = {
		"lore": "Orbital uplink railgun tagging bosses for massive team damage while extending ally range.",
		"tracks": {"damage": "Uplink Rail", "fire_rate": "Telemetry Cycle", "range": "Orbital Grid"},
		"damage": [
			_u("Pierce Uplink", "Pierces +1 bug and strips 2 armor stacks.", "railgun_dmg_1", {"bonus_pierce": 1, "armor_shred_stacks": 2}),
			_u("Anti-Regen Tag", "Stops healing and gives linked allies +14% Armor Pen.", "relay_dmg_2", {"bonus_pierce": 1, "armor_shred_stacks": 2, "anti_regen": true, "aura_armor_pen_add": 0.14}),
			_u("Shield-Breaker Rail", "+2 pierce, strips Shields, allies +18% vs Bosses.", "railgun_dmg_3", {"bonus_pierce": 2, "armor_shred_stacks": 3, "anti_regen": true, "strip_shield": true, "aura_armor_pen_add": 0.20, "aura_boss_dmg_add": 0.18}),
			_u("Boss-Slayer Link", "+3 pierce, +35% Boss dmg, allies ignore Conduit Shields.", "railgun_dmg_4", {"bonus_pierce": 3, "armor_shred_stacks": 4, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.35, "aura_armor_pen_add": 0.24, "aura_boss_dmg_add": 0.24, "aura_strip_shield": true}),
			_u("Orbital Executioner", "+4 pierce, executes <14%, allies +32% Boss & Shield bypass.", "railgun_dmg_5", {"bonus_pierce": 4, "armor_shred_stacks": 5, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.55, "aura_armor_pen_add": 0.30, "aura_boss_dmg_add": 0.32, "aura_strip_shield": true, "execute_hp_pct": 0.14}),
		],
		"fire_rate": [
			_u("Fast Uplink Caps", "Quicker rail firing between boss marks.", "railgun_spd_1"),
			_u("Maim Telemetry", "Rail hits stun 0.32s and cut linked upgrade costs 8%.", "railgun_spd_2", {"stun_duration": 0.32, "aura_discount_add": 0.08}),
			_u("Bounty Rail", "0.46s stun and +12% salvage cash on linked kills.", "relay_spd_3", {"stun_duration": 0.46, "slow_dur_add": 1.4, "aura_discount_add": 0.10, "aura_bounty_bonus_add": 0.12}),
			_u("Split Uplink", "0.60s stun, every 3rd shot forks, +16% discount & salvage.", "railgun_spd_4", {"stun_duration": 0.60, "slow_dur_add": 2.0, "ricochet_every": 3, "ricochet_bounces": 1, "aura_discount_add": 0.15, "aura_bounty_bonus_add": 0.16}),
			_u("Hyper-Uplink Mint", "0.75s stun, every 2nd forks to 2 bugs, +20% discount & salvage.", "relay_spd_5", {"stun_duration": 0.75, "slow_dur_add": 2.8, "ricochet_every": 2, "ricochet_bounces": 2, "aura_discount_add": 0.20, "aura_bounty_bonus_add": 0.22}),
		],
		"range": [
			_u("Long Dish Scope", "Extends rail reach and ally range aura.", "railgun_rng_1"),
			_u("Shared Phase Radar", "Strips Cloak on hit and shares Cloak sight to allies.", "relay_rng_2", {"reveals_cloaked": true}),
			_u("Team Kill-Mark", "Marks all hit targets for +16% team damage.", "railgun_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.16}),
			_u("Boss Spotlight Array", "+40% opener hit and +28% Boss team vulnerability.", "railgun_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.22, "boss_mark_pct": 0.28, "opener_bonus_pct": 0.40}),
			_u("Orbital Overwatch", "+65% opener, +40% Boss team mark, strips Shields.", "relay_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.28, "boss_mark_pct": 0.40, "opener_bonus_pct": 0.65, "strip_shield": true}),
		],
	}
	out["annihilator+relay"] = {
		"lore": "3 Mobile Command drones that buff nearby towers as they fly, thaw frost, and collect salvage cash.",
		"tracks": {"damage": "Relay Pods", "fire_rate": "Salvage Rotors", "range": "Command Nav"},
		"damage": [
			_u("Siege AP Slugs", "Shreds 2 armor and grants linked allies +15% Armor Pen.", "annihilator_dmg_1", {"armor_shred_stacks": 2, "aura_armor_pen_add": 0.15}),
			_u("Breach Command", "+25% opener hit, stops regen, allies +20% Armor Pen.", "relay_dmg_2", {"armor_shred_stacks": 3, "opener_bonus_pct": 0.25, "anti_regen": true, "aura_armor_pen_add": 0.20}),
			_u("Shield-Cracker Hub", "Breaks Conduit Shields, pierces 2 bugs, allies +18% vs Bosses.", "annihilator_dmg_3", {"armor_shred_stacks": 4, "opener_bonus_pct": 0.40, "bonus_pierce": 1, "anti_regen": true, "strip_shield": true, "aura_armor_pen_add": 0.25, "aura_boss_dmg_add": 0.18}),
			_u("Titan War-Core", "+45% Boss bonus, allies ignore Shields & +24% Boss dmg.", "annihilator_dmg_4", {"armor_shred_stacks": 5, "opener_bonus_pct": 0.55, "bonus_pierce": 1, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.45, "aura_armor_pen_add": 0.30, "aura_boss_dmg_add": 0.24, "aura_strip_shield": true}),
			_u("Citadel Marshal", "+65% Boss bonus, executes <15%, allies +35% Armor Pen & +32% Boss.", "annihilator_dmg_5", {"armor_shred_stacks": 6, "opener_bonus_pct": 0.75, "bonus_pierce": 2, "anti_regen": true, "strip_shield": true, "boss_dmg_bonus": 0.65, "aura_armor_pen_add": 0.35, "aura_boss_dmg_add": 0.32, "aura_strip_shield": true, "execute_hp_pct": 0.15}),
		],
		"fire_rate": [
			_u("Heavy Loader Bus", "Faster MAC reload cycle.", "annihilator_spd_1"),
			_u("Shockwave Command", "0.28s MAC stagger and 10% linked upgrade discount.", "annihilator_spd_2", {"stun_duration": 0.28, "aura_discount_add": 0.10}),
			_u("War-Chest Salvage", "Every 3rd shot cracks armor (1.40x) + 12% linked salvage.", "relay_spd_3", {"stun_duration": 0.38, "armor_crack_every": 3, "armor_crack_mult": 1.40, "aura_discount_add": 0.12, "aura_bounty_bonus_add": 0.12}),
			_u("Siege Supply Drum", "0.50s stagger, 16% discount, +16% salvage on linked kills.", "annihilator_spd_4", {"stun_duration": 0.50, "armor_crack_every": 3, "armor_crack_mult": 1.55, "aura_discount_add": 0.16, "aura_bounty_bonus_add": 0.16}),
			_u("Marshal Barrage", "0.64s stun, 1.70x crack shots, 20% discount & +22% salvage.", "relay_spd_5", {"stun_duration": 0.64, "armor_crack_every": 2, "armor_crack_mult": 1.70, "aura_discount_add": 0.20, "aura_bounty_bonus_add": 0.22}),
		],
		"range": [
			_u("Command Sightline", "Wider firing and war-aura radius.", "annihilator_rng_1"),
			_u("Shared Siege Optics", "Strips Cloak on hit and shares Cloak sight to allies.", "relay_rng_2", {"reveals_cloaked": true}),
			_u("Artillery Sync", "Marks targets +15% team damage; allies +18% splash radius.", "annihilator_rng_3", {"reveals_cloaked": true, "paint_mark_pct": 0.15, "aura_splash_add": 0.18}),
			_u("Boss Kill-Order", "Marks bosses for +26% team damage (+24% linked splash).", "annihilator_rng_4", {"reveals_cloaked": true, "paint_mark_pct": 0.20, "boss_mark_pct": 0.26, "aura_splash_add": 0.24}),
			_u("Bastion Command Net", "+36% Boss team mark, +32% linked splash, strips Shields.", "relay_rng_5", {"reveals_cloaked": true, "paint_mark_pct": 0.26, "boss_mark_pct": 0.36, "aura_splash_add": 0.32, "strip_shield": true}),
		],
	}
