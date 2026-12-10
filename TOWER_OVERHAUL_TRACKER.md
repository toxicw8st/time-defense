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

## Part 2B — Freeform Off-Track Placement, Red-Staged Anywhere Drag & Starter Pacing [DONE]
- [x] Removed rectangular placement rows & pad circles completely (`scripts/map.gd`); anywhere off-track (clearing track, Refinery, Rift, Citadel, and other towers) is buildable.
- [x] Dropping a tower on an invalid spot (e.g. track) keeps the ghost staged in RED with `Can't Place / Cancel`; pressing and dragging anywhere on screen moves the staged tower by finger delta without covering it (`qa_freeform_red_stage.png`).
- [x] Simplified fusion-credit upgrade buttons to show only the net price (`$310` / `FREE`) with no subtraction text clutter.
- [x] Raised Gnawer (`crawler`) speed from `0.75` to `0.90` and slowed Lv 0 Blaster (`1.20 -> 0.90/s`) and Laser (`2.50 -> 1.85/s`) fire rates. Committed `fa95f5a`.

## Part 3 — Bloons-Inspired Named Ability Upgrades (7 Towers × 3 × 5 = 105 Abilities) & Full Field Manual Viewer [DONE]
- [x] Created `data/tower_abilities.gd` with 105 unique named abilities across all 7 base towers (Option A: 3 open tracks × 5 tiers) plus complete 17-alien Codex data (`ENEMY_CODEX_INFO`).
- [x] Wired real mechanics into `scripts/tower.gd` and `scripts/projectile.gd` (Armor Shred, Armor Crack, Pierce, Ricochet/Split Prism Chain, MIRV Clusters, Napalm Slag, Beam Heat Ramp, Reflective Bypass, Brittle Paint, Boss Marks, Maim Stun, Time Wave Micro-Freeze & Pull, Shield Strip, Execute, Relay Discount Depot, Salvage Ops, MIB, Radar Scanner) inherited cleanly by all 28 fusions.
- [x] Trimmed raw stat-stick multipliers (`TOWER_DAMAGE_TOTAL_BONUSES` `3.35x -> 2.60x`, `TOWER_FIRE_RATE_TOTAL_BONUSES` `2.20x -> 1.90x`) so named abilities carry the real power curve.
- [x] Upgraded HUD upgrade buttons (`qa_named_abilities_hud.png`) and the top-bar book modal into a 3-tab in-game Field Manual (`28 Fusions`, `Towers & Abilities (7)`, `Aliens & Stats (17)` — `qa_codex_towers.png`, `qa_codex_aliens.png`) plus self-contained offline HTML5 Almanac (`rock42_towers_and_aliens_almanac.html`).
- [x] Verified all 12 CI suites (`ALL12_FAILED=0`) + full 40-wave + Endless `test_step9` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`, 77–148 FPS) and committed Part 3.

## Part 3B — Unique Painted Icons for All 105 Named Tower Upgrades [IN PROGRESS]
- [ ] Generate 7 matching 5×3 sci-fi industrial icon grids (15 unique icons per base tower = 105 total) on solid `#00FF00` chroma green.
- [ ] Auto-slice and center all 105 icons into crisp `96×96` transparent PNGs under `assets/sprites/upgrades/<tower>_<track>_<tier>.png` and visually QA contact sheets.
- [ ] Wire unique upgrade icons into `SpriteLibrary`, HUD upgrade buttons (`scripts/hud.gd`), In-Game Field Manual (`Towers & Abilities`), and standalone HTML5 Almanac (`rock42_towers_and_aliens_almanac.html`).

## Part 4 — Economy, Refinery Specialization & Fusion-Unique Abilities [PENDING]
- [ ] Review Refinery payback curves (aim ~6–9 waves payback for a 40-wave campaign) and display payback clarity in UI (Relay `Discount Depot` + `Salvage Ops` already live in Part 3!).
- [ ] Give the 28 fused towers their own bespoke upgrade abilities (per owner 2026-12-08 feedback) after playtesting the current 105 base-tower abilities.
- [ ] Verify Waves 1–40 + Endless cash pacing with `test_step9` and live playtest telemetry once available.
