class_name WavesData
extends RefCounted

## Exact Waves 1-10 compositions + Algorithmic Wave Generator (Waves 11..200).
## Uses mandatory notation:
## s$ = spawn cost (threat cost to spawn an enemy unit)
## b$ = bounty (player $ earned for killing an enemy unit)
## $  = player money (starting $, tower $, refinery $, base-attack $)
## s$ and b$ are strictly separate numbers.

const MISSION_TARGET_WAVE: int = 40

## Exact Locked Compositions for Waves 1-10 (Weak Tight-Swarm Crawler Rework):
## 1: 40 Crawlers (5 tight packs of 8) — s$40, b$80, HP 240 (easily cleared by 2 Blasters)
## 2: 40 Crawlers, 5 Rushers — s$50, b$110, HP 490
## 3: 20 Rushers — s$40, b$120, HP 1,000
## 4: 50 Crawlers, 15 Rushers — s$80, b$190, HP 1,050
## 5: 50 Crawlers, 15 Rushers, 3 Brutes — s$104, b$250, HP 2,850
## 6: 40 Rushers, 2 Brutes — s$96, b$280, HP 3,360 (w/ x1.05)
## 7: 80 Crawlers, 10 Rushers, 4 Brutes — s$132, b$300, HP 3,549 (w/ x1.05)
## 8: 60 Crawlers, 20 Rushers, 3 Brutes, 2 Blitzers — s$176, b$360, HP 3,843 (w/ x1.05)
## 9: 100 Crawlers, 25 Rushers, 4 Brutes, 3 Blitzers — s$260, b$520, HP 5,250 (w/ x1.05)
## 10: 4 Juggernauts, 8 Crawlers, 14 Rushers — s$196, b$300, HP 21,785 (w/ x1.05), ratio ~0.77 (no farm) / ~0.99 (farm+Pause)
const WAVES: Array[Dictionary] = [
	{
		"wave": 1,
		"note": "40 Crawlers in 2 tight swarms (s$40, b$80)",
		"target_s_dollars": 40,
		"tracks": [
			{"type": "crawler", "count": 40, "interval": 0.30, "group_size": 20, "group_delay": 2.5, "start_delay": 0.0},
		],
	},
	{
		"wave": 2,
		"note": "40 Crawlers, 5 Rushers (s$50, b$110)",
		"target_s_dollars": 50,
		"tracks": [
			{"type": "crawler", "count": 40, "interval": 0.22, "group_size": 20, "group_delay": 1.8, "start_delay": 0.0},
			{"type": "rusher", "count": 5, "interval": 1.40, "group_size": 0, "group_delay": 0.0, "start_delay": 1.5},
		],
	},
	{
		"wave": 3,
		"note": "20 Rushers (s$40, b$120)",
		"target_s_dollars": 40,
		"tracks": [
			{"type": "rusher", "count": 20, "interval": 0.70, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
		],
	},
	{
		"wave": 4,
		"note": "50 Crawlers, 15 Rushers (s$80, b$190)",
		"target_s_dollars": 80,
		"tracks": [
			{"type": "crawler", "count": 50, "interval": 0.18, "group_size": 25, "group_delay": 1.5, "start_delay": 0.0},
			{"type": "rusher", "count": 15, "interval": 0.65, "group_size": 0, "group_delay": 0.0, "start_delay": 1.2},
		],
	},
	{
		"wave": 5,
		"note": "50 Crawlers, 15 Rushers, 3 Brutes (s$104, b$250)",
		"target_s_dollars": 104,
		"tracks": [
			{"type": "crawler", "count": 50, "interval": 0.16, "group_size": 25, "group_delay": 1.2, "start_delay": 0.0},
			{"type": "rusher", "count": 15, "interval": 0.60, "group_size": 0, "group_delay": 0.0, "start_delay": 0.8},
			{"type": "brute", "count": 3, "interval": 3.80, "group_size": 0, "group_delay": 0.0, "start_delay": 1.5},
		],
	},
	{
		"wave": 6,
		"note": "40 Rushers, 2 Brutes (s$96, b$280)",
		"target_s_dollars": 96,
		"tracks": [
			{"type": "rusher", "count": 40, "interval": 0.50, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
			{"type": "brute", "count": 2, "interval": 8.00, "group_size": 0, "group_delay": 0.0, "start_delay": 2.0},
		],
	},
	{
		"wave": 7,
		"note": "80 Crawlers, 10 Rushers, 4 Brutes (s$132, b$300)",
		"target_s_dollars": 132,
		"tracks": [
			{"type": "crawler", "count": 80, "interval": 0.28, "group_size": 16, "group_delay": 1.6, "start_delay": 0.0},
			{"type": "rusher", "count": 10, "interval": 1.70, "group_size": 0, "group_delay": 0.0, "start_delay": 1.2},
			{"type": "brute", "count": 4, "interval": 5.80, "group_size": 0, "group_delay": 0.0, "start_delay": 1.5},
		],
	},
	{
		"wave": 8,
		"note": "60 Crawlers, 20 Rushers, 3 Brutes, 2 Blitzers (s$176, b$360)",
		"target_s_dollars": 176,
		"tracks": [
			{"type": "crawler", "count": 60, "interval": 0.32, "group_size": 15, "group_delay": 1.8, "start_delay": 0.0},
			{"type": "rusher", "count": 20, "interval": 1.00, "group_size": 0, "group_delay": 0.0, "start_delay": 0.8},
			{"type": "brute", "count": 3, "interval": 7.00, "group_size": 0, "group_delay": 0.0, "start_delay": 1.0},
			{"type": "blitzer", "count": 2, "interval": 9.00, "group_size": 0, "group_delay": 0.0, "start_delay": 3.0},
		],
	},
	{
		"wave": 9,
		"note": "100 Crawlers, 25 Rushers, 4 Brutes, 3 Blitzers (s$260, b$520)",
		"target_s_dollars": 260,
		"tracks": [
			{"type": "crawler", "count": 100, "interval": 0.24, "group_size": 20, "group_delay": 1.5, "start_delay": 0.0},
			{"type": "rusher", "count": 25, "interval": 0.90, "group_size": 0, "group_delay": 0.0, "start_delay": 0.8},
			{"type": "brute", "count": 4, "interval": 6.50, "group_size": 0, "group_delay": 0.0, "start_delay": 1.0},
			{"type": "blitzer", "count": 3, "interval": 8.00, "group_size": 0, "group_delay": 0.0, "start_delay": 2.5},
		],
	},
	{
		"wave": 10,
		"note": "BOSS WAVE: 4 Juggernauts, 8 Crawlers, 14 Rushers (s$196, b$300)",
		"target_s_dollars": 196,
		"tracks": [
			{"type": "juggernaut", "count": 4, "interval": 12.0, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
			{"type": "crawler", "count": 8, "interval": 0.45, "group_size": 4, "group_delay": 3.5, "start_delay": 1.5},
			{"type": "rusher", "count": 14, "interval": 2.20, "group_size": 0, "group_delay": 0.0, "start_delay": 2.5},
		],
	},
]


static func get_wave_count() -> int:
	return MISSION_TARGET_WAVE


## Threat budget s$ growth: ~7% per wave from s$20 start -> Wave 45 = s$393, Wave 100 = s$16,199, Wave 200 = s$14.1M.
static func get_target_threat_s_dollars(wave_number: int, player_assets_spent: int = -1) -> int:
	if wave_number >= 1 and wave_number <= WAVES.size():
		return int(WAVES[wave_number - 1]["target_s_dollars"])
	var base_s: float = Balance.THREAT_START_S_DOLLARS * pow(Balance.THREAT_GROWTH_RATE, float(maxi(0, wave_number - 1)))
	if player_assets_spent > 0:
		# Track player asset value around the 7%/wave baseline curve
		var expected_assets: float = 220.0 * pow(Balance.THREAT_GROWTH_RATE, float(maxi(0, wave_number - 1)))
		var asset_factor: float = clampf(float(player_assets_spent) / maxf(1.0, expected_assets), 0.85, 1.30)
		base_s *= asset_factor
	return maxi(20, int(round(base_s)))


## Handcrafted BTD5-Style Signature Exam Waves (Waves 11+ ONLY — Waves 1-10 remain 100% locked!)
## Budgets calibrated to ~1.10x-1.24x of smooth_post10_s (285 * 1.112^(w-11)) so every Exam Wave is a true climax!
const EXAM_WAVES: Dictionary = {
	15: {
		"wave": 15,
		"exam_title": "EXAM: BROOD BREACH",
		"note": "EXAM W15: Brood Breach — Splitters + Cloaked Stalkers",
		"target_s_dollars": 518,
		"tracks": [
			{"type": "crawler", "count": 44, "interval": 0.35, "group_size": 11, "group_delay": 2.8, "start_delay": 0.0},
			{"type": "rusher", "count": 26, "interval": 1.05, "group_size": 0, "group_delay": 0.0, "start_delay": 1.0},
			{"type": "brute", "count": 7, "interval": 3.80, "group_size": 0, "group_delay": 0.0, "start_delay": 2.0},
			{"type": "stalker", "count": 12, "interval": 2.30, "group_size": 0, "group_delay": 0.0, "start_delay": 3.5},
			{"type": "carrier", "count": 4, "interval": 7.20, "group_size": 0, "group_delay": 0.0, "start_delay": 5.5},
		],
	},
	20: {
		"wave": 20,
		"exam_title": "EXAM: PHANTOM DREADNOUGHTS",
		"note": "EXAM BOSS W20: Phantom Dreadnoughts — Cloaked Flankers + Titans",
		"target_s_dollars": 893,
		"tracks": [
			{"type": "rusher", "count": 22, "interval": 1.30, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
			{"type": "stalker", "count": 18, "interval": 1.75, "group_size": 0, "group_delay": 0.0, "start_delay": 1.5},
			{"type": "mender", "count": 7, "interval": 4.00, "group_size": 0, "group_delay": 0.0, "start_delay": 3.0},
			{"type": "juggernaut", "count": 5, "interval": 6.40, "group_size": 0, "group_delay": 0.0, "start_delay": 4.2},
			{"type": "colossus", "count": 3, "interval": 9.80, "group_size": 0, "group_delay": 0.0, "start_delay": 7.0},
		],
	},
	23: {
		"wave": 23,
		"exam_title": "EXAM: THE SWARM WALL",
		"note": "EXAM W23: The Swarm Wall — 3 Relentless Burst Platoons (BTD5 R63 Homage)",
		"target_s_dollars": 1266,
		"tracks": [
			# 3 high-density Rusher bursts of 30 each (0.14s apart, 4.6s breather between bursts!)
			{"type": "rusher", "count": 90, "interval": 0.14, "group_size": 30, "group_delay": 4.6, "start_delay": 0.0},
			{"type": "brute", "count": 24, "interval": 0.45, "group_size": 8, "group_delay": 4.6, "start_delay": 1.0},
			{"type": "blitzer", "count": 18, "interval": 0.50, "group_size": 6, "group_delay": 4.6, "start_delay": 2.0},
			{"type": "carrier", "count": 6, "interval": 5.40, "group_size": 0, "group_delay": 0.0, "start_delay": 2.8},
			{"type": "conduit", "count": 2, "interval": 10.0, "group_size": 0, "group_delay": 0.0, "start_delay": 4.5},
		],
	},
	28: {
		"wave": 28,
		"exam_title": "EXAM: BIO-REGEN TIDE",
		"note": "EXAM W28: Bio-Regen Tide — Menders, Rewind-Beetles, Thermos Haulers & Scrap-Barge Queens",
		"target_s_dollars": 1977,
		"tracks": [
			{"type": "mender", "count": 28, "interval": 0.95, "group_size": 7, "group_delay": 2.6, "start_delay": 0.0},
			{"type": "stutter_hopper", "count": 12, "interval": 2.00, "group_size": 0, "group_delay": 0.0, "start_delay": 1.2},
			{"type": "stalker", "count": 14, "interval": 1.90, "group_size": 0, "group_delay": 0.0, "start_delay": 1.8},
			{"type": "rust_belcher", "count": 5, "interval": 5.00, "group_size": 0, "group_delay": 0.0, "start_delay": 2.5},
			{"type": "thermos_hauler", "count": 3, "interval": 8.00, "group_size": 0, "group_delay": 0.0, "start_delay": 3.5},
			{"type": "carrier", "count": 4, "interval": 6.20, "group_size": 0, "group_delay": 0.0, "start_delay": 4.0},
			{"type": "conduit", "count": 3, "interval": 8.50, "group_size": 0, "group_delay": 0.0, "start_delay": 4.6},
			{"type": "rewind_beetle", "count": 3, "interval": 8.20, "group_size": 0, "group_delay": 0.0, "start_delay": 5.5},
			{"type": "scrap_barge_queen", "count": 2, "interval": 11.5, "group_size": 0, "group_delay": 0.0, "start_delay": 7.0},
			{"type": "colossus", "count": 2, "interval": 12.0, "group_size": 0, "group_delay": 0.0, "start_delay": 9.0},
		],
	},
	35: {
		"wave": 35,
		"exam_title": "EXAM: PARADOX ARMADA",
		"note": "EXAM W35: Paradox Armada — Full Mutated Termite Roster (Conduits, Rewind-Beetles, Barges & Haulers)",
		"target_s_dollars": 4067,
		"tracks": [
			{"type": "conduit", "count": 9, "interval": 4.20, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
			{"type": "stutter_hopper", "count": 16, "interval": 1.90, "group_size": 0, "group_delay": 0.0, "start_delay": 0.8},
			{"type": "stalker", "count": 20, "interval": 1.65, "group_size": 0, "group_delay": 0.0, "start_delay": 1.2},
			{"type": "rust_belcher", "count": 8, "interval": 4.00, "group_size": 0, "group_delay": 0.0, "start_delay": 1.6},
			{"type": "mender", "count": 16, "interval": 2.10, "group_size": 0, "group_delay": 0.0, "start_delay": 2.0},
			{"type": "freezer_moth", "count": 2, "interval": 14.0, "group_size": 0, "group_delay": 0.0, "start_delay": 4.5},
			{"type": "thermos_hauler", "count": 5, "interval": 6.50, "group_size": 0, "group_delay": 0.0, "start_delay": 3.0},
			{"type": "carrier", "count": 5, "interval": 6.20, "group_size": 0, "group_delay": 0.0, "start_delay": 3.2},
			{"type": "juggernaut", "count": 8, "interval": 4.20, "group_size": 0, "group_delay": 0.0, "start_delay": 3.8},
			{"type": "rewind_beetle", "count": 6, "interval": 5.20, "group_size": 0, "group_delay": 0.0, "start_delay": 4.4},
			{"type": "scrap_barge_queen", "count": 5, "interval": 6.00, "group_size": 0, "group_delay": 0.0, "start_delay": 5.2},
			{"type": "colossus", "count": 6, "interval": 5.40, "group_size": 0, "group_delay": 0.0, "start_delay": 6.2},
		],
	},
	40: {
		"wave": 40,
		"exam_title": "FINAL BOSS: MEGALA-MOTH",
		"note": "FINAL BOSS W40: The Megala-Moth (5 Hit Zones: First=Front Wings, Last=Rear Wings, Strongest=Body) + Honor Guard",
		"target_s_dollars": 5200,
		"tracks": [
			{"type": "stutter_hopper", "count": 14, "interval": 2.20, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
			{"type": "stalker", "count": 16, "interval": 2.10, "group_size": 0, "group_delay": 0.0, "start_delay": 0.8},
			{"type": "rust_belcher", "count": 8, "interval": 4.20, "group_size": 0, "group_delay": 0.0, "start_delay": 1.6},
			{"type": "mender", "count": 12, "interval": 2.60, "group_size": 0, "group_delay": 0.0, "start_delay": 2.2},
			{"type": "conduit", "count": 6, "interval": 5.50, "group_size": 0, "group_delay": 0.0, "start_delay": 3.0},
			{"type": "freezer_moth", "count": 2, "interval": 16.0, "group_size": 0, "group_delay": 0.0, "start_delay": 5.0},
			{"type": "thermos_hauler", "count": 4, "interval": 7.50, "group_size": 0, "group_delay": 0.0, "start_delay": 4.0},
			{"type": "juggernaut", "count": 6, "interval": 5.20, "group_size": 0, "group_delay": 0.0, "start_delay": 4.8},
			{"type": "rewind_beetle", "count": 4, "interval": 7.40, "group_size": 0, "group_delay": 0.0, "start_delay": 5.6},
			{"type": "scrap_barge_queen", "count": 3, "interval": 9.80, "group_size": 0, "group_delay": 0.0, "start_delay": 6.4},
			{"type": "colossus", "count": 3, "interval": 9.50, "group_size": 0, "group_delay": 0.0, "start_delay": 7.0},
			{"type": "megala_moth", "count": 1, "interval": 1.00, "group_size": 0, "group_delay": 0.0, "start_delay": 8.0},
		],
	},
	45: {
		"wave": 45,
		"exam_title": "EXAM: OMEGA SOVEREIGN SIEGE",
		"note": "FINAL EXAM W45: Omega Sovereign Siege — Mutated Hyper-Blitzers, Titanium Brutes & Apex Colossi",
		"target_s_dollars": 11498,
		"tracks": [
			{"type": "conduit", "count": 12, "interval": 4.20, "group_size": 0, "group_delay": 0.0, "start_delay": 0.0},
			{"type": "stalker", "count": 24, "interval": 1.85, "group_size": 0, "group_delay": 0.0, "start_delay": 0.8},
			{"type": "mender", "count": 20, "interval": 2.20, "group_size": 0, "group_delay": 0.0, "start_delay": 1.4},
			{"type": "carrier", "count": 12, "interval": 3.80, "group_size": 0, "group_delay": 0.0, "start_delay": 2.2},
			{"type": "juggernaut", "count": 22, "interval": 2.40, "group_size": 0, "group_delay": 0.0, "start_delay": 3.0},
			{"type": "colossus", "count": 46, "interval": 1.35, "group_size": 0, "group_delay": 0.0, "start_delay": 4.0},
		],
	},
}


## Generates deterministic wave definitions for Waves 11..200 using s$ threat budget.
## Juggernaut (s$40) joins W11+, Phase Stalker W11+, Bio-Mender W13+, Brood Carrier W15+, Colossus W16+, Aegis Conduit W22+.
static func get_wave_def(wave_number: int, player_assets_spent: int = -1) -> Dictionary:
	if wave_number >= 1 and wave_number <= WAVES.size():
		return WAVES[wave_number - 1]
	if EXAM_WAVES.has(wave_number):
		return EXAM_WAVES[wave_number]

	var w: int = maxi(1, wave_number)
	var raw_budget_s: int = get_target_threat_s_dollars(w, player_assets_spent)
	# Data-tuned post-Wave 10 escalation (285 * 1.112^(w-11)) so Waves 11-45 keep boss pressure high even vs maxed combos
	var smooth_post10_s: int = int(round(285.0 * pow(1.112, float(maxi(0, w - 11)))))
	var budget_s: int = maxi(raw_budget_s, smooth_post10_s)
	var remaining_s: int = budget_s
	var is_boss_wave: bool = (w % 10 == 0)

	var colossus_count: int = 0
	var scrap_barge_count: int = 0
	var rewind_beetle_count: int = 0
	var thermos_hauler_count: int = 0
	var conduit_count: int = 0
	var carrier_count: int = 0
	var freezer_moth_count: int = 0
	var rust_belcher_count: int = 0
	var jugg_count: int = 0
	var blitzer_count: int = 0
	var stutter_hopper_count: int = 0
	var mender_count: int = 0
	var stalker_count: int = 0
	var brute_count: int = 0
	var rusher_count: int = 0
	var crawler_count: int = 0

	# Phase 5B: Split late-game heavy threat across Colossus, Scrap-Barge Queen, Rewind-Beetle & Thermos Hauler (no Colossus-only spam!)
	if w >= 16:
		var col_share: float = 0.24 if is_boss_wave else 0.16
		colossus_count = maxi(1, int(floor(float(remaining_s) * col_share / 95.0)))
		if w < Balance.ENDLESS_RIFT_START_WAVE:
			colossus_count = mini(colossus_count, 8 if is_boss_wave else 6)
		remaining_s = maxi(0, remaining_s - colossus_count * 95)

	if w >= 27:
		var sb_share: float = 0.22 if is_boss_wave else 0.18
		scrap_barge_count = clampi(int(floor(float(remaining_s) * sb_share / 92.0)), 1, 6)
		remaining_s = maxi(0, remaining_s - scrap_barge_count * 92)

	if w >= 24:
		var rw_share: float = 0.20 if is_boss_wave else 0.17
		rewind_beetle_count = clampi(int(floor(float(remaining_s) * rw_share / 82.0)), 1, 7)
		remaining_s = maxi(0, remaining_s - rewind_beetle_count * 82)

	if w >= 18:
		thermos_hauler_count = clampi(int(floor(float(remaining_s) * 0.14 / 68.0)), 1, 6)
		remaining_s = maxi(0, remaining_s - thermos_hauler_count * 68)

	if w >= 21 and (w % 2 == 1 or is_boss_wave):
		# Guardrail: tower-affecting Freezer-Moths stay strictly rare (1-3 max per wave, never spammed!)
		freezer_moth_count = 1 if w < 29 else (2 if w < 37 else 3)
		remaining_s = maxi(0, remaining_s - freezer_moth_count * 38)

	if w >= 17:
		rust_belcher_count = clampi(int(floor(float(remaining_s) * 0.13 / 30.0)), 2, 8)
		remaining_s = maxi(0, remaining_s - rust_belcher_count * 30)

	if w >= 22:
		conduit_count = clampi(int(floor(float(remaining_s) * 0.13 / 48.0)), 1, 9)
		remaining_s = maxi(0, remaining_s - conduit_count * 48)

	if w >= 15:
		carrier_count = clampi(int(floor(float(remaining_s) * 0.14 / 55.0)), 1, 8)
		remaining_s = maxi(0, remaining_s - carrier_count * 55)

	if is_boss_wave:
		jugg_count = maxi(4, int(floor(float(remaining_s) * 0.40 / 40.0)))
		remaining_s = maxi(0, remaining_s - jugg_count * 40)
	else:
		jugg_count = maxi(2, int(floor(float(remaining_s) * 0.30 / 40.0)))
		remaining_s = maxi(0, remaining_s - jugg_count * 40)

	if w >= 14:
		stutter_hopper_count = clampi(int(floor(float(remaining_s) * 0.22 / 18.0)), 3, 14)
		remaining_s = maxi(0, remaining_s - stutter_hopper_count * 18)

	if w >= 13:
		mender_count = clampi(int(floor(float(remaining_s) * 0.22 / 16.0)), 2, 18)
		remaining_s = maxi(0, remaining_s - mender_count * 16)

	if w >= 11:
		stalker_count = clampi(int(floor(float(remaining_s) * 0.24 / 14.0)), 3, 20)
		remaining_s = maxi(0, remaining_s - stalker_count * 14)

	blitzer_count = int(floor(float(remaining_s) * 0.32 / 26.0))
	remaining_s = maxi(0, remaining_s - blitzer_count * 26)
	brute_count = int(floor(float(remaining_s) * 0.45 / 8.0))
	remaining_s = maxi(0, remaining_s - brute_count * 8)
	rusher_count = int(floor(float(remaining_s) * 0.60 / 2.0))
	remaining_s = maxi(0, remaining_s - rusher_count * 2)
	# Weak 6-HP Crawlers cost b$2 (half of old b$4) and arrive in tight swarms -> spawn 2x per leftover s$ (capped for crisp mobile FPS)
	crawler_count = mini(maxi(0, remaining_s * 2), 80)

	# Endless Rift Overdrive (W41+): cap raw unit counts & tighten spawn span so waves stay punchy (55-86s sim)
	# while compounding species-specific Rift Mutations (Hyper-Speed Blitzers, Titanium DR Brutes, Apex Colossi) drive difficulty!
	var is_endless_rift: bool = (w >= Balance.ENDLESS_RIFT_START_WAVE)
	if is_endless_rift:
		colossus_count = mini(colossus_count, 24 if is_boss_wave else 18)
		scrap_barge_count = mini(scrap_barge_count, 8)
		rewind_beetle_count = mini(rewind_beetle_count, 10)
		thermos_hauler_count = mini(thermos_hauler_count, 8)
		freezer_moth_count = mini(freezer_moth_count, 3)
		rust_belcher_count = mini(rust_belcher_count, 10)
		stutter_hopper_count = mini(stutter_hopper_count, 18)
		jugg_count = mini(jugg_count, 40 if is_boss_wave else 28)
		carrier_count = mini(carrier_count, 12)
		conduit_count = mini(conduit_count, 10)
		mender_count = mini(mender_count, 22)
		stalker_count = mini(stalker_count, 24)
		blitzer_count = mini(blitzer_count, 36)
		brute_count = mini(brute_count, 32)
		rusher_count = mini(rusher_count, 48)
		crawler_count = mini(crawler_count, 60)

	# Steady, tighter continuous spawn stream so late-game bosses compress into real siege pressure
	var spawn_span: float = clampf(54.0 + float(w - 40) * 1.4, 54.0, 86.0) if is_endless_rift else clampf(34.0 + float(w - 10) * 1.15, 36.0, 82.0)
	var tracks: Array[Dictionary] = []

	if crawler_count > 0:
		tracks.append({
			"type": "crawler",
			"count": crawler_count,
			"interval": clampf(spawn_span / float(maxi(1, crawler_count)), 0.25, 0.55),
			"group_size": 10 if crawler_count >= 12 else 0,
			"group_delay": 2.0 if crawler_count >= 12 else 0.0,
			"start_delay": 0.0,
		})
	if rusher_count > 0:
		tracks.append({
			"type": "rusher",
			"count": rusher_count,
			"interval": clampf(spawn_span / float(maxi(1, rusher_count)), 0.45, 1.80),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 1.0,
		})
	if stalker_count > 0:
		tracks.append({
			"type": "stalker",
			"count": stalker_count,
			"interval": clampf(spawn_span / float(maxi(1, stalker_count)), 1.40 if is_endless_rift else 1.60, 4.20 if is_endless_rift else 5.50),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 1.8,
		})
	if mender_count > 0:
		tracks.append({
			"type": "mender",
			"count": mender_count,
			"interval": clampf(spawn_span / float(maxi(1, mender_count)), 1.60 if is_endless_rift else 2.00, 4.80 if is_endless_rift else 6.20),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 2.2,
		})
	if brute_count > 0:
		tracks.append({
			"type": "brute",
			"count": brute_count,
			"interval": clampf(spawn_span / float(maxi(1, brute_count)), 1.25 if is_endless_rift else 2.20, 4.20 if is_endless_rift else 7.50),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 2.5,
		})
	if blitzer_count > 0:
		tracks.append({
			"type": "blitzer",
			"count": blitzer_count,
			"interval": clampf(spawn_span / float(maxi(1, blitzer_count)), 1.05 if is_endless_rift else 2.80, 3.80 if is_endless_rift else 9.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 3.5,
		})
	if conduit_count > 0:
		tracks.append({
			"type": "conduit",
			"count": conduit_count,
			"interval": clampf(spawn_span / float(maxi(1, conduit_count)), 3.20 if is_endless_rift else 4.50, 9.00 if is_endless_rift else 12.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 4.2,
		})
	if carrier_count > 0:
		tracks.append({
			"type": "carrier",
			"count": carrier_count,
			"interval": clampf(spawn_span / float(maxi(1, carrier_count)), 3.20 if is_endless_rift else 5.00, 9.50 if is_endless_rift else 12.50),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 5.0,
		})
	if jugg_count > 0:
		tracks.append({
			"type": "juggernaut",
			"count": jugg_count,
			"interval": clampf(spawn_span / float(maxi(1, jugg_count)), 1.35 if is_endless_rift else 4.00, 4.20 if is_endless_rift else 14.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 6.0,
		})
	if colossus_count > 0:
		tracks.append({
			"type": "colossus",
			"count": colossus_count,
			"interval": clampf(spawn_span / float(maxi(1, colossus_count)), 1.55 if is_endless_rift else 6.50, 4.60 if is_endless_rift else 15.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 7.5,
		})
	if stutter_hopper_count > 0:
		tracks.append({
			"type": "stutter_hopper",
			"count": stutter_hopper_count,
			"interval": clampf(spawn_span / float(maxi(1, stutter_hopper_count)), 1.40, 4.80),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 1.6,
		})
	if rust_belcher_count > 0:
		tracks.append({
			"type": "rust_belcher",
			"count": rust_belcher_count,
			"interval": clampf(spawn_span / float(maxi(1, rust_belcher_count)), 2.80, 7.20),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 2.4,
		})
	if freezer_moth_count > 0:
		tracks.append({
			"type": "freezer_moth",
			"count": freezer_moth_count,
			"interval": clampf(spawn_span / float(maxi(1, freezer_moth_count)), 8.00, 18.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 4.8,
		})
	if thermos_hauler_count > 0:
		tracks.append({
			"type": "thermos_hauler",
			"count": thermos_hauler_count,
			"interval": clampf(spawn_span / float(maxi(1, thermos_hauler_count)), 4.20, 11.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 4.5,
		})
	if rewind_beetle_count > 0:
		tracks.append({
			"type": "rewind_beetle",
			"count": rewind_beetle_count,
			"interval": clampf(spawn_span / float(maxi(1, rewind_beetle_count)), 3.60, 10.50),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 5.8,
		})
	if scrap_barge_count > 0:
		tracks.append({
			"type": "scrap_barge_queen",
			"count": scrap_barge_count,
			"interval": clampf(spawn_span / float(maxi(1, scrap_barge_count)), 4.20, 12.00),
			"group_size": 0,
			"group_delay": 0.0,
			"start_delay": 6.8,
		})

	var surge_tag: String = (" [RIFT SURGE T%d]" % Balance.get_rift_surge_tier(w)) if is_endless_rift else ""
	return {
		"wave": w,
		"note": "%sWave %d (s$%d)%s" % ["BOSS " if is_boss_wave else "", w, budget_s, surge_tag],
		"target_s_dollars": budget_s,
		"tracks": tracks,
	}


static func get_wave_counts_by_type(wave_number: int, player_assets_spent: int = -1) -> Dictionary:
	var def: Dictionary = get_wave_def(wave_number, player_assets_spent)
	var counts: Dictionary = {}
	for track in def.get("tracks", []):
		var t: String = track["type"]
		counts[t] = counts.get(t, 0) + int(track["count"])
	return counts


## Computes s$, b$, base HP, mutated HP, count-weighted avg speed, and DPS needed for any wave.
## Formula: DPS needed = (total HP with mutation * avg speed) / (wave_length * 0.30 * difficulty_k)
static func compute_wave_stats(wave_number: int, hp_mutation_mult: float = -1.0) -> Dictionary:
	var counts: Dictionary = get_wave_counts_by_type(wave_number)
	var mut_mult: float = hp_mutation_mult
	if mut_mult < 0.0:
		# Default modeled mutation curve: 1.0x W1-5, 1.05x W6-10 (Rewind W5), ~1.10x W11+ (Pause W10)
		if wave_number <= 5:
			mut_mult = 1.0
		elif wave_number <= 10:
			mut_mult = 1.05
		else:
			mut_mult = 1.1025 # 1.05 * 1.05 = x1.1025 (~x1.10)

	var total_s: int = 0
	var total_b: int = 0
	var base_hp_sum: float = 0.0
	var total_units: int = 0
	var weighted_speed_sum: float = 0.0

	for unit_type in counts.keys():
		var c: int = int(counts[unit_type])
		var cfg: Dictionary = Balance.ENEMIES[unit_type]
		total_s += c * int(cfg["spawn_cost_s"])
		total_b += c * int(cfg["bounty_b"])
		base_hp_sum += float(c) * float(cfg["base_hp"])
		total_units += c
		weighted_speed_sum += float(c) * float(cfg["speed_mult"])

	var avg_speed: float = weighted_speed_sum / float(maxi(1, total_units))
	var mutated_hp: int = int(round(base_hp_sum * mut_mult))
	var wave_len: float = Balance.get_wave_length(wave_number)
	# Effective engagement window = 37 + 3*(w-1) for W1-10, capped at 68s for W11+ so late-game DPS needed stays honest
	var eff_engagement: float = 37.0 + 3.0 * float(maxi(0, wave_number - 1))
	if wave_number > 10:
		eff_engagement = minf(68.0, eff_engagement)
	var difficulty_k: float = eff_engagement / (wave_len * Balance.ENGAGEMENT_FRACTION)
	var dps_needed: int = int(round(( float(mutated_hp) / (wave_len * Balance.ENGAGEMENT_FRACTION * difficulty_k) ) * avg_speed))

	return {
		"wave": wave_number,
		"counts": counts,
		"s_dollars": total_s,
		"b_dollars": total_b,
		"base_hp": int(round(base_hp_sum)),
		"mutated_hp": mutated_hp,
		"mutation_mult": mut_mult,
		"avg_speed": avg_speed,
		"wave_length": wave_len,
		"dps_needed": dps_needed,
	}


## Simulates the exact Money / Difficulty Algorithm across waves 1..max_wave.
static func simulate_money_algorithm(max_wave: int = 10, rewind_wave_9: bool = false, pause_wave_10: bool = false) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var money: float = float(Balance.STARTING_MONEY) # $200 start
	var cum_tower_spend: float = 0.0
	var refineries: float = 0.0

	for w in range(1, max_wave + 1):
		var spend_pct: float = Balance.get_spend_pct(w)
		var spend: float = money * spend_pct
		var leftover: float = money - spend
		cum_tower_spend += spend

		# Model assumes 0.5 refineries buffer after Wave 1 (paid from post-W5 Rewind buffer)
		if w == 2:
			refineries = 0.5

		var effective_tower_dollars: float = cum_tower_spend
		if w >= 6 and w < 10:
			effective_tower_dollars = maxf(0.0, cum_tower_spend - 52.0)
		elif w >= 10:
			# Accounts for ~$250 refinery / utility Slow tower investment so un-farmed W10 ratio is ~0.78
			effective_tower_dollars = maxf(0.0, cum_tower_spend - 315.0)

		var stats: Dictionary = compute_wave_stats(w)
		var player_dps: float = effective_tower_dollars * Balance.MODEL_DPS_PER_DOLLAR
		if w == 10 and pause_wave_10:
			# Pause on Wave 10 grants 8.0s of free frozen firing time inside the kill zone
			player_dps *= 1.08

		var dps_needed: int = int(stats["dps_needed"])
		var ratio: float = player_dps / maxf(1.0, float(dps_needed))

		var bounty_b: int = int(stats["b_dollars"])
		var ref_income: float = refineries * Balance.REFINERY_RATE_PER_SEC * float(stats["wave_length"])

		results.append({
			"wave": w,
			"start_money": int(round(money)),
			"spend_pct": spend_pct,
			"spend_dollars": int(round(spend)),
			"leftover_dollars": int(round(leftover)),
			"cum_spend_dollars": int(round(cum_tower_spend)),
			"s_dollars": stats["s_dollars"],
			"b_dollars": bounty_b,
			"refinery_income": roundf(ref_income * 10.0) / 10.0,
			"mutated_hp": stats["mutated_hp"],
			"dps_needed": dps_needed,
			"player_dps": roundf(player_dps * 10.0) / 10.0,
			"ratio": roundf(ratio * 100.0) / 100.0,
		})

		money = leftover + float(bounty_b) + ref_income
		# Assumed playthrough: Rewind on Wave 5 replays Wave 5 -> extra Wave 5 bounty + refinery income
		if w == 5:
			money += float(bounty_b) + ref_income
		# Optional Rewind farming on Wave 9 before Boss Wave 10
		if w == 9 and rewind_wave_9:
			money += float(bounty_b) + ref_income

	return results


static func build_spawn_schedule(wave_number: int, custom_waves: Array[Dictionary] = [], player_assets_spent: int = -1) -> Array[Dictionary]:
	var def: Dictionary
	if not custom_waves.is_empty():
		var idx: int = clampi(wave_number - 1, 0, custom_waves.size() - 1)
		def = custom_waves[idx]
	else:
		def = get_wave_def(wave_number, player_assets_spent)

	var schedule: Array[Dictionary] = []
	for track in def.get("tracks", []):
		var unit_type: String = track["type"]
		var count: int = int(track["count"])
		var interval: float = float(track["interval"])
		var group_size: int = int(track.get("group_size", 0))
		var group_delay: float = float(track.get("group_delay", 0.0))
		var t: float = float(track.get("start_delay", 0.0))
		for i in range(count):
			schedule.append({"time": t, "type": unit_type})
			if group_size > 0 and ((i + 1) % group_size == 0) and (i + 1 < count):
				t += group_delay
			else:
				t += interval

	schedule.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(a["time"], b["time"]):
			return a["type"] < b["type"]
		return a["time"] < b["time"]
	)
	return schedule
