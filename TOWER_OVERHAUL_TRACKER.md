# TimeDefense Tower Overhaul & Economy Tracker

Resumable multi-part tracker for the BTD-inspired tower ability overhaul, Chrono Slow radial Time Wave sphere, dollar-value fusion credit carryover, and economy rebalance (locked in `DECISIONS.md` 2026-12-08).

> **Important:** Never stage, revert, or edit the owner's uncommitted files (`AGENTS.md`, `default_bus_layout.tres`, `scripts/sfx_manager.gd`, `tests/test_step4.gd`, `skills-lock.json`). Always stage only files modified by each part by name.

---

## Part 1 — Chrono Slow Radial Time Wave Sphere [DONE]
- [x] Mark standalone `slow` and `slow+relay` as `"radial_time_wave": true` (no projectiles / no thrown bubbles; emit an expanding 360-degree radial Time Wave sphere around the tower itself out to its full range).
- [x] Keep all weapon combos with `slow` (`blaster+slow`, `mortar+slow`, `laser+slow`, `slow+railgun`, `slow+annihilator`, `slow+slow`) firing outward across their range.
- [x] Implement pooled expanding Time Wave sphere VFX + hit sweep in `scripts/projectile.gd` & `scripts/tower.gd`, plus clear HUD readout & `"360"` tower badge in `scripts/hud.gd` & `scripts/map.gd`.
- [x] Visually verified radial Time Wave sphere in-game (`qa_time_wave_sphere.png`), passed `test_step8`, and committed Part 1.

## Part 2 — Remove 3-Rank Fusion Gate, Higher Fusion Cost & Dollar-Value Upgrade Credit Carryover [DONE]
- [x] Removed the 3-upgrade rank requirement (`COMBINE_MIN_TOTAL_RANKS = 0`) so players can fuse anytime they can afford the fusion fee.
- [x] Raised fusion surcharge (`MERGE_FEE_MULTIPLIER = 1.25`, +25% across all 28 combos, e.g. Blaster+Laser `$160 -> $200`, Railgun+Annihilator `$450 -> $565`) alongside removing the old 65%-off upgrade rank-copy subsidy (`get_merge_upgrade_transfer_fee` -> `$0`).
- [x] Added per-track pre-paid `upgrade_credit` on `TowerUnit` (persisted in `save_manager.gd` snapshots & verified by `test_saves.tscn`).
- [x] On fusion (`combine_two_towers` & `combine_tower_with_shop`), pooled exact dollars spent on both parents' upgrade tracks via `Balance.compute_merged_upgrade_tracks(...)` to auto-unlock full combo tiers and store remaining cash as pre-paid credit toward the next tier (`($310 • -$75 cr)` in HUD).
- [x] Updated HUD copy, verified all 12 CI suites (`ALL12_FAILED=0`), full 40-wave + Endless `test_step9` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`, W10 20/20, W16 10/20, W20 2/20, W30 5/20, W40 5/20, 95–148 FPS), visually verified `qa_fusion_credit.png`, and committed Part 2.

## Part 3 — Bloons-Inspired Named Ability Upgrades for All 7 Base Towers [PENDING]
- [ ] Replace generic `Damage / Range / Fire Rate` stat-sticks with 3 tower-specific named ability tracks per base tower where every tier adds a tangible mechanic (e.g., Hollow-Point / Twin-Link / Shredder / Ricochet / Shrapnel Frags / Recursive Cluster / Napalm Paste / Focused Lens / Split Prism / Perma-Lag / Brittle Time / Deep Stasis / Maim Shot / Shockwave Impact / Radar Scanner / Discount Depot / Salvage Bonus).
- [ ] Re-tune base tower power & upgrade prices so unupgraded towers aren't cheap & overly strong, and investing in ability upgrades drives real tactical power.
- [ ] Ensure Fusions inherit parent abilities cleanly alongside their T4 Milestone & T5 Apex evolutions.
- [ ] Verify with `test_step0..9` (full 40-wave + Endless curve & FPS check) and visual QA, then report polish candidates to owner.

## Part 4 — Economy & Refinery Specialization Pass [PENDING]
- [ ] Review Refinery payback curves (aim ~6–9 waves payback for a 40-wave campaign) and display payback clarity in UI.
- [ ] Add meaningful economy playstyle choices (steady Extractor vs. compounding Temporal Bank vs. Command Relay Discount Depot / Salvage Bonus).
- [ ] Verify Waves 1–40 + Endless cash pacing with `test_step9` and live playtest telemetry once available.
