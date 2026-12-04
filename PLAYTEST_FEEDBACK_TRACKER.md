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

## Part 3 — HUD De-Cluttering, Layout Fixes, Commander Brief & Base Lives [PENDING]
- [ ] **Move cash (`$`) right beside the tower build bar** (`scripts/hud.gd`) so balance is always right next to tower & upgrade prices.
- [ ] **Fix cut-off tower and upgrade buttons** (`scripts/hud.gd`, `scenes/hud.tscn` if applicable): audit minimum heights, padding, font sizes, and responsive layout across Desktop (`1280x720`) and Mobile viewports so zero buttons clip.
- [ ] **Always-visible Next Wave Briefing with Info Guy speech bubble + "Approx. Income"** (`scripts/hud.gd`, `scripts/guide_portrait.gd`): keep Next Wave Briefing visible during both build and combat waves, embed the Commander/Info Guy portrait with a crisp speech bubble explaining the upcoming wave, and label the wave bounty as `Approx. Income: $X`.
- [ ] **Consolidate duplicate Wave indicators down to 1** (`scripts/hud.gd`): remove redundant wave readouts so wave number appears in only ONE clear place.
- [ ] **Remove `Wave X Cleared (b$120)` toast/banner** (`scripts/hud.gd`).
- [ ] **Remove Zoom `+` / `-` / `1x` buttons** (`scripts/hud.gd`).
- [ ] **Move Lives out of top HUD -> constant Lives badge beside the Citadel/Base on the map** (`scripts/hud.gd`, `scripts/map.gd`).
- [ ] **Hide live tower damage/kills stats during gameplay** (`scripts/hud.gd`) while preserving and showcasing Tower Stats on the End-of-Game Victory/Defeat summary.
- [ ] Verify headless tests + live screenshot check and commit.

## Part 4 — Visual Combinations Book, Clickable Damage/Defense Icons & Humanized Copy [PENDING]
- [ ] **Move Combinations button into Menu with a Book icon; rename all "Recipes" -> "Combinations"** (`scripts/hud.gd`, `scripts/ui_icons.gd`).
- [ ] **Rebuild Combinations view into visual illustrated cards** (`scripts/hud.gd`, `data/balance.gd`): `[Tower A Pic] + [Tower B Pic] = [Result Pic]` + short witty human-written 1-liner explaining how it upgrades the base pair (no giant spec sheet).
- [ ] **Clickable Damage & Defense Type Icons with visual popover** (`scripts/hud.gd`, `scripts/ui_icons.gd`): draw distinct icons for `Normal`, `Piercing`, `Laser`, `Time`, `Support` damage and `Standard`, `Armored`, `Reflective`, `Mutated`, `Cloaked` defenses; clicking any icon opens a small visual card explaining what it beats and what beats it.
- [ ] **Scrub upgrade & HUD copy using `humanizer` skill** (`data/balance.gd`, `scripts/hud.gd`, `scripts/tower.gd`):
  - Remove `"Instant"` / `"instantly"` from upgrade descriptions.
  - Remove percentage increase numbers (`+15%`, `+25%`, etc.) from upgrade button labels & descriptions (use clean plain-English strength cues / stat deltas).
  - Replace confusing `[CAMO]` tags with a clear Eye icon + `"Detects Cloaked"` / `"Reveals Cloaked"`.
  - Remove AI-sounding prose patterns across updated descriptions and Commander bubble lines.
- [ ] Verify headless tests and commit.

## Part 5 — Live Rendered Visual QA, Full Regression Suite & Final Push [PENDING]
- [ ] Capture and visually inspect live rendered `main.tscn` screenshots (Desktop `1280x720` + narrow/mobile check) covering: build bar + cash placement, zero cut-off buttons, always-on Commander wave brief bubble, constant base lives badge, Citadel click inspector, clickable damage/defense popover, and Menu -> Combinations book.
- [ ] Run `res://tests/test_step9.tscn` (and any affected step tests `test_step0..8`) confirming full pass.
- [ ] Update this tracker to 100% DONE and push clean commits.
