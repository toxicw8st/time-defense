# TimeDefense Playtester Feedback & Telemetry Tracker

Master checklist for the new-player playtest recommendations (Telegram message #170) plus telemetry insights from Supabase (`timedefense_runs`). Broken into 5 self-contained, committable parts so any AI or session can resume cleanly from the next unchecked part.

## Telemetry Insights (Supabase `timedefense_runs`)
- `p_1795572375_1796385115_2` (Standard, W1–W3) & `p_1795572375_1796354687_2` (Hard, W1–W76, 1,183 taps):
  - **73 disabled upgrade taps** (`UpgradeDmgButton`: 25, `UpgradeRngButton`: 24, `UpgradeSpdButton`: 24) because cash sat far from the build/upgrade buttons and buttons clipped.
  - **`enemies_inspected: 0`** across 76 waves: players never clicked enemies on the path to learn weaknesses, confirming the need for clickable damage/defense type icons in the HUD and always-on wave brief.
  - **`guide_stats.beats_shown: 0`**: first-time players did not see the commander guide beats, matching the request for the info guy speech bubble in the always-on Next Wave Briefing.
  - **81 `CombineButton` presses vs 23 actual combines**: players tapped Fuse before meeting rank/cash/partner requirements.
  - **39 Apex upgrades stacked** in one run (`Upgrades.apex: 39`): supports capping each combo type to 1 Apex tower on the map at a time.
  - **`zoom_stats.pan_count: 0`, `button_count: 4`** across 1,183 taps: zoom buttons add clutter without earning their space.
  - **Wave 1 cash trap**: `STARTING_MONEY = $200` allowed buying a `$200` Refinery or `$200` Time Ability upgrade on Wave 1 with `$0` left for towers.

---

## Part 1 — Telemetry Audit, Humanizer Skill & Master Tracker [DONE]
- [x] Read Telegram feedback prompt (#170) and query Supabase telemetry runs.
- [x] Install Wikipedia anti-AI writing skill (`blader/humanizer` -> `.agents/skills/humanizer/SKILL.md`).
- [x] Map all 23 feedback items into resumable parts and create this tracker.

## Part 2 — Economy, Undo, Citadel Inspector, Ranges, Fuse Gate & 1-Apex Cap [DONE]
- [x] **Refineries & Citadel/Time upgrades too expensive for Wave 1** (`data/balance.gd`): `REFINERY_BASE_COST` 200 -> 250 (ramp 250/450/810/1460/2625); Time Ability T2 `upgrade_cost` pause 280 / haste 260 / rewind 320; `MANIPULATOR_UPGRADES[2]` 150 -> 260.
- [x] **100% Undo / Full Refund in build phase**: `TowerUnit.placed_wave`, `placed_during_build_phase`, `can_undo_placement()`; `get_sell_refund()` returns 100% while undoable; HUD sell button reads `Undo (+$X)` and is single-click; map floater `UNDONE! +$X`.
- [x] **Fuse button hidden until eligible**: `GameMap.has_eligible_fuse_option()`; `combine_button.visible = is_picking or can_fuse_ready`.
- [x] **1 Apex (T5, `apex_tier == 2`) of each kind on the map**: `GameMap.has_other_apex_of_type()`, `TowerUnit.is_apex_blocked_by_map_limit()`, HUD shows `APEX LIMIT (1/1)`.
- [x] **Tone down overkill ranges**: sniper base ranges trimmed (railgun 310 -> 230 etc.), `TOWER_RANGE_TOTAL_BONUSES = [0, .25, .55, .90, 1.10, 1.25]`, hard cap `MAX_TOWER_EFFECTIVE_RANGE = 340` in `get_effective_range()`.
- [x] **Click Citadel -> inline Citadel & Time upgrades**: `GameMap.select_citadel()` + gold ring; HUD `citadel_panel_box` inside RightPanel scroll (3 Time Abilities + Ascension + Back).
- [x] Verified: `test_step9` (40 waves + endless) PASSED, new `tests/test_playtest_part2.tscn` PASSED, `test_step3` / `test_step4` PASSED with updated constants (`test_step8` constants updated; its camo-label asserts get reworked in Part 4).

## Part 3 — HUD De-Cluttering, Layout Fixes, Commander Brief & Base Lives [DONE]
- [x] **Move cash (`$`) right beside the tower build bar** (`scripts/hud.gd`): gold `Cash: $X` badge docked directly above the RightPanel build/upgrade scroll with refinery income rate; distant TopBar `MoneyLabel` hidden.
- [x] **Fix cut-off tower and upgrade buttons** (`scripts/hud.gd`, `scripts/ui_icons.gd`): 2-column compact tower grid across all viewports with 24px icons, tightened wave brief + hover panel heights, and compact inline Citadel panel so zero buttons clip in Build, Tower, or Citadel views.
- [x] **Always-visible Next Wave Briefing with Info Guy speech bubble + "Approx. Income"** (`scripts/hud.gd`): always visible in build and active waves, Commander Vex portrait + speech bubble with one short humanized tip, `Approx. Income: $X` bounty label, and no redundant `FIELD NOTE` block.
- [x] **Consolidate duplicate Wave indicators down to 1** (`scripts/hud.gd`): only TopBar `WaveLabel` displays the wave number (`Best: W0 | Chrono-Citadel: Base` + `NEXT WAVE BRIEFING` / `UP NEXT` without wave numbers).
- [x] **Remove `Wave X Cleared (b$120)` toast/banner** (`scripts/hud.gd`, `scripts/wave_manager.gd`): `wave_summary_label` stays hidden and clear summary is no longer logged to the event feed.
- [x] **Remove Zoom `+` / `-` / `1x` buttons** (`scripts/hud.gd`): `zoom_bar` stays permanently hidden while pinch & scroll-wheel zoom keep working.
- [x] **Move Lives out of top HUD -> constant Lives badge beside the Citadel/Base on the map** (`scripts/hud.gd`, `scripts/map.gd`): `TopStatusLabel` hidden; high-contrast vector heart + `20 / 20` pill drawn permanently below the Citadel on all 5 maps (green -> amber -> red).
- [x] **Hide live tower damage/kills stats during gameplay; showcase on End Screen** (`scripts/hud.gd`): removed live `Dmg`/`Kills`/`Slowed` from `tower_status_label`, replaced `[CAMO]` with `Detects Cloaked`, and added `TOP TOWERS (Damage & Kills)` MVP breakdown to `_on_mission_ended`.
- [x] Verified: `test_step8` PASSED, `test_step9` (40 waves + endless) PASSED, `test_playtest_part2` PASSED, and rendered `qa_capture` screenshots checked visually with zero clipped buttons.

## Part 4 — Visual Combinations Book, Clickable Damage/Defense Icons & Humanized Copy [DONE]
- [x] **Move Combinations button into Menu with a Book icon; rename all "Recipes" -> "Combinations"** (`scripts/hud.gd`, `scripts/ui_icons.gd`): added `"book"` icon; `PauseRecipesButton` now reads `Combinations` with Book icon; removed `BuildRecipesButton` from build menu; renamed overlay title, career button, and guide lines to `Combinations`.
- [x] **Rebuild Combinations view into visual illustrated cards** (`scripts/hud.gd`): all 28 cards render `[Pic A] + [Pic B] = [Result Pic]` + Result Name + clickable Damage Type pill + one short, witty humanized sentence explaining how it improves the pair (no dense spec walls).
- [x] **Clickable Damage & Defense Type Icons with visual popover** (`scripts/hud.gd`, `scripts/ui_icons.gd`): added 10 distinct icons (`dmg_normal`, `dmg_piercing`, `dmg_laser`, `dmg_time`, `dmg_support`, `def_standard`, `def_armored`, `def_reflective`, `def_mutated`, `def_cloaked`) plus `"eye"` icon; mounted clickable icons on Build grid slot #8, Tower Inspector header (Damage + Cloaked Eye), Next Wave Briefing enemy chips, and Combinations cards; clicking any opens the `TypeGuidePopover` showing Strong Against / Weak Against icons.
- [x] **Scrub upgrade & HUD copy using `humanizer` skill** (`data/balance.gd`, `scripts/hud.gd`): removed `"Instant"`/`"instantly"`, stripped percentage soup from tower/upgrade/ability/evolution descriptions & buttons, replaced `[CAMO]`/`+CAMO!`/`Camo@L2` with Eye icon + `"Detects Cloaked"` / `"+Detects Cloaked"` / `"Cloak Lv 2"`, and humanized guide/help copy.
- [x] Verified: `test_step8` PASSED (with updated Cloaked wording assertions) and rendered `qa_capture` screenshots confirmed crisp visual Combinations cards, Menu Book button, and TypeGuidePopover.

## Part 5 — Live Rendered Visual QA, Full Regression Suite & Final Push [DONE]
- [x] Captured and visually inspected live rendered `main.tscn` screenshots across Desktop (`1280x720`), Wide Phone Landscape (`1608x720`), and Portrait Phone (`720x1600`) covering: build grid + cash badge, zero cut-off buttons, always-on Commander Vex wave brief with `Approx. Income`, constant base lives pill, Citadel inline upgrades, clickable Damage/Defense type popover, and Menu -> visual Combinations book; fixed Portrait icon/font scaling and immediate briefing restore on modal close.
- [x] Full regression suite passed 100%: `test_step0`..`test_step9` + `test_playtest_part2` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`, `ALL_OVERHAUL_SELF_TESTS_PASSED`, `PLAYTEST_PART2_PASSED`).
- [x] All 5 parts checked off, committed cleanly, and pushed to `master`.
