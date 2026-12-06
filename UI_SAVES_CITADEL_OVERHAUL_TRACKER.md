# TimeDefense v3.2 Overhaul Tracker (HUD, Citadel, Economy, Local Saves & Start Menu)

Master checklist for the Telegram #194–#196 feedback and creator rulings locked on 2026-12-05 (see `DECISIONS.md`). Broken into 7 self-contained, committable parts so any session can resume cleanly from the first unchecked part.

> **Important:** Do NOT stage, revert, or edit the owner's in-progress uncommitted files (`default_bus_layout.tres`, `scripts/sfx_manager.gd`, `tests/test_step4.gd`, `skills-lock.json`). Always stage only files modified by each part by name.

---

## Part 1 — Design Rulings, Backlog Notes & Master Tracker [DONE]
- [x] Record all locked design rulings in `DECISIONS.md` (Citadel Option C, 8-slot + auto-save wave-start local saves, 20% bounty-to-wave-clear shift + 10% early-call bonus, slim HUD + icon controls, standalone Start Menu page, Research Lab outside levels).
- [x] Record deferred backlog notes in `DECISIONS.md` (map redraw/space usage, icon polish pass, larger tower pad spacing to stop overlap).
- [x] Create this master tracker (`UI_SAVES_CITADEL_OVERHAUL_TRACKER.md`).

## Part 2 — Wave Economy Rebalance (20% Bounty Shift + 10% Scaling Early-Call) [DONE]
- [x] Add centralized economy constants in `data/balance.gd` (`KILL_BOUNTY_SHARE = 0.80`, `WAVE_CLEAR_BOUNTY_SHARE = 0.20`, `EARLY_CALL_INCOME_PCT = 0.10`).
- [x] Reduce per-alien kill bounty by 20% and pay that 20% out as a Wave Completion Award on wave clear (reconciled against per-unit rounding and also paid on early wave call so total wave income stays balanced).
- [x] Scale `WaveManager.get_early_call_bonus()` to ~10% of the incoming wave's total income instead of the old `$5-$35` cap.
- [x] Update Next Wave Briefing "Approx. Income" display to show total expected wave income cleanly.
- [x] Verify with `test_step2`, `test_step8`, `test_step9` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`) and update affected wave-economy test assertions.

## Part 3 — Citadel Upgrades Rework (Option C: Tower-Style Side Panel, Base Turret Add, Paid Modules) [DONE]
- [x] Remove the bottom-bar Citadel button (`ChargeButton`) and stop launching the full-screen `CitadelCommandOverlay` Sacrifice modal. Clicking the Citadel building on the map opens its upgrades in the right-hand panel.
- [x] Rework Citadel upgrades in `data/balance.gd`, `scripts/base_attack.gd`, `scripts/map.gd`, and `scripts/hud.gd` so the base upgrade is **Add Defense Turret**, followed by Citadel tier upgrades and 5 paid weapon/economy modules (no tower sacrificing), presented in the same compact side-panel style as tower upgrades (with 250px defense range ring and orbital module pylons).
- [x] Ensure Citadel upgrade hover/tap details display cleanly in the fixed `HoverInfoPanel` across Desktop, Wide Phone, and Portrait.
- [x] Verify with `test_step7`, `test_step8`, `test_playtest_part2` and update affected Citadel assertions.

## Part 4 — Compact Gameplay HUD & Expanded Map Area [DONE]
- [x] Remove the top red progress bar (`EnemyBaseBar` / `EnemyBaseBox`).
- [x] Remove `ResearchLabel` and `Levels / Lab` button from the in-wave TopBar (Research Lab lives outside levels).
- [x] Remove the `FullscreenButton` (`Full`) from TopBar.
- [x] Turn `MenuButton` into a compact icon button, and place a `Combinations` (book) icon button directly beside it in TopBar.
- [x] Replace the 4 speed buttons (`||`, `0.5x`, `1x`, `1.5x`) with one cycling button (`Pause -> 0.5x -> 1x -> 1.5x -> Pause`, starting at `1x`).
- [x] Turn Time Freeze, Overclock, and Temporal Rewind in BottomBar into compact icon buttons (with cost/cooldown badges and HoverInfoPanel tooltips).
- [x] Move **Build Refinery** out of BottomBar into the RightPanel build menu alongside towers (plus Refinery Tech upgrade shown once 1+ Refinery is owned).
- [x] Shrink TopBar and BottomBar heights and expand playable map area / camera framing with horizontal + vertical terrain bleed in `scripts/hud.gd` and `scripts/map.gd` across Desktop (`1280x720`), Wide Phone (`1608x720`), and Portrait (`720x1600`).
- [x] Verify with `test_step5`, `test_step8`, `test_playtest_part2` and visual `qa_capture` screenshots.

## Part 5 — Local Mid-Run Saves (8 Manual Slots + Auto-Save) & Revamped In-Wave Pause Menu [DONE]
- [x] Build `scripts/save_manager.gd` with versioned JSON snapshots under `user://saves/` (`autosave.json` + `slot_1.json`..`slot_8.json`), full schema validation, and corruption resilience.
- [x] Capture wave-start snapshots cleanly: auto-save after each wave completes (and on early-called waves; overwritten when starting a different level), and manual saves always capture the start of the current wave (current BUILD setup if between waves, or wave-start snapshot if mid-wave).
- [x] Implement full restore path in `scripts/main.gd`, `scripts/map.gd`, `scripts/tower.gd`, and `scripts/game_state.gd` (restores map, wave in BUILD phase, lives, cash, placed towers + upgrades/combos/apex/targeting/stats, refineries + tier, Citadel stage + modules, time ability tiers + cooldowns, cleared waves, difficulty, endless flag).
- [x] Redesign the in-wave Pause Menu cleanly into a 4-tab Game Menu (`Menu`, `Saves (8 Slots)`, `Settings`, `Guide` — zero Research Lab inside waves).
- [x] Add headless regression test `tests/test_saves.tscn` + `tests/test_saves.gd` covering auto-save, all 8 slots, mid-wave wave-start snapshotting, full restore round-trip, overwrite on level switch, malformed file handling, and Pause Menu tabs.

## Part 6 — Standalone Start Menu Page (Title Hub Outside Levels) [DONE]
- [x] Create dedicated standalone Start Menu scene (`scenes/title_screen.tscn` + `scripts/title_screen.gd`) with opaque sci-fi background and full-page navigation (no battlefield peeking behind it).
- [x] Wire Start Menu pages:
  - Home Hub (Continue from Auto-Save if available, Choose Level, Load Saved Game, Combinations Book, Research Lab, Sandbox Mode, Settings + Commander Vex greeting)
  - Choose Level / Campaign (planet cards, stars, best waves, planet preview art, difficulty, Launch Mission & Launch Sandbox)
  - Detailed Combinations Book (search, base-tower filter chips, inline Damage/Defense matchup guide, all 28 visual cards + Tier 4 & Tier 5 Apex upgrade details)
  - Research Lab (meta-research spending moved completely outside of levels via `GameState.buy_meta_research`)
  - Load Save (8 manual slots + Auto-Save with Load & Delete)
  - Settings (audio sliders, mute, accessibility, gameplay toggles)
- [x] Set `run/main_scene="res://scenes/title_screen.tscn"` in `project.godot` and wire clean scene transitions between `title_screen.tscn` and `main.tscn` (preserving direct `main.tscn` test execution).
- [x] Add headless layout/navigation test (`tests/test_title_screen.tscn` + `tests/test_title_screen.gd` — `TITLE_SCREEN_TEST_PASSED`) for `title_screen.tscn` across Desktop, Wide Phone, and Portrait viewports.

## Part 7 — Full Visual QA Sweep & Regression Verification [DONE]
- [x] Capture and visually inspect rendered screenshots across Desktop (`1280x720`), Wide Phone (`1608x720`), and Portrait (`720x1600`) for Title Screen pages, slim gameplay HUD + expanded map, Citadel tower-style panel, new Pause Menu, and 8-slot Save/Load screen (fixed Wide Phone Citadel button height clipping, cleaned up Combinations Book filter pills & Apex label formatting, and added Portrait phone scaling on the Start Menu).
- [x] Run full regression suite: `test_step0` through `test_step9` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`), `test_playtest_part2`, `test_saves`, and `test_title_screen` — all 13/13 passed.
- [x] Mark all parts done and commit cleanly.

---

## Deferred Backlog Notes (For Future Sessions)
- Edit the maps to use the newly expanded play area better.
- Upgrade/polish UI icons in a dedicated art pass.
- Increase tower pad area/spacing on maps so placed towers do not overlap each other.
