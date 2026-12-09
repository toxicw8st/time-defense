# TimeDefense Tower Overhaul & Economy Tracker

Resumable multi-part tracker for the BTD-inspired tower ability overhaul, Chrono Slow radial Time Wave sphere, dollar-value fusion credit carryover, and economy rebalance (locked in `DECISIONS.md` 2026-12-08).

> **Important:** Never stage, revert, or edit the owner's uncommitted files (`AGENTS.md`, `default_bus_layout.tres`, `scripts/sfx_manager.gd`, `tests/test_step4.gd`, `skills-lock.json`). Always stage only files modified by each part by name.

---

## Part 1 — Chrono Slow Radial Time Wave Sphere [DONE]
- [x] Mark standalone `slow` and `slow+relay` as `"radial_time_wave": true` (no projectiles / no thrown bubbles; emit an expanding 360-degree radial Time Wave sphere around the tower itself out to its full range).
- [x] Keep all weapon combos with `slow` (`blaster+slow`, `mortar+slow`, `laser+slow`, `slow+railgun`, `slow+annihilator`, `slow+slow`) firing outward across their range.
- [x] Implement pooled expanding Time Wave sphere VFX + hit sweep in `scripts/projectile.gd` & `scripts/tower.gd`, plus clear HUD readout & `"360"` tower badge in `scripts/hud.gd` & `scripts/map.gd`.
- [x] Visually verified radial Time Wave sphere in-game (`qa_time_wave_sphere.png`), passed `test_step8`, and committed Part 1.

## Part 2 — Remove 3-Rank Fusion Gate, Higher Fusion Cost & Dollar-Value Upgrade Credit Carryover [PENDING]
- [ ] Remove the 3-upgrade rank requirement (`COMBINE_MIN_TOTAL_RANKS = 0`) so players can fuse anytime they can afford the higher fusion surcharge.
- [ ] Raise fusion surcharge (`MERGE_SURCHARGE_RATIO` / combo costs) so fusions feel weighty and earned without being cheap.
- [ ] Track exact dollars spent per upgrade track (`upgrade_spent_by_stat` + partial pre-paid credit `upgrade_credit_by_stat`) on `TowerUnit` (persisted in saves too!).
- [ ] On fusion (`combine_two_towers` & `combine_tower_with_shop`), pool the exact upgrade dollars spent in both parents into each track of the fused tower: auto-unlock any full tiers covered and apply leftover cash as a visible discount/progress bar toward the next tier (e.g., `$80 left (pre-paid $200)` — zero wasted money, zero cheap-tower exploit).
- [ ] Update HUD fuse quotes, combine partner badges, and `test_step8` + `test_saves` assertions, verify, and commit.

## Part 3 — Bloons-Inspired Named Ability Upgrades for All 7 Base Towers [PENDING]
- [ ] Replace generic `Damage / Range / Fire Rate` stat-sticks with 3 tower-specific named ability tracks per base tower where every tier adds a tangible mechanic (e.g., Hollow-Point / Twin-Link / Shredder / Ricochet / Shrapnel Frags / Recursive Cluster / Napalm Paste / Focused Lens / Split Prism / Perma-Lag / Brittle Time / Deep Stasis / Maim Shot / Shockwave Impact / Radar Scanner / Discount Depot / Salvage Bonus).
- [ ] Re-tune base tower power & upgrade prices so unupgraded towers aren't cheap & overly strong, and investing in ability upgrades drives real tactical power.
- [ ] Ensure Fusions inherit parent abilities cleanly alongside their T4 Milestone & T5 Apex evolutions.
- [ ] Verify with `test_step0..9` (full 40-wave + Endless curve & FPS check) and visual QA, then report polish candidates to owner.

## Part 4 — Economy & Refinery Specialization Pass [PENDING]
- [ ] Review Refinery payback curves (aim ~6–9 waves payback for a 40-wave campaign) and display payback clarity in UI.
- [ ] Add meaningful economy playstyle choices (steady Extractor vs. compounding Temporal Bank vs. Command Relay Discount Depot / Salvage Bonus).
- [ ] Verify Waves 1–40 + Endless cash pacing with `test_step9` and live playtest telemetry once available.
