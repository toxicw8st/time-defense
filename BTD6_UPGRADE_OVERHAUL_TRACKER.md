# BTD6-Style Upgrade & Fusion Overhaul Tracker

Locked design rulings live in `DECISIONS.md` (2026-12-12 section).

## Parts

- [x] **Part 1 — Fix Accidental Duplicate-Tower Placement Bugs**
  - Clear `pending_build_type` on drag cancel / stage cancel / touch-swipe abort (`scripts/map.gd`, `scripts/hud.gd`).
  - Suppress post-drag button `pressed` + release shop button UI focus + swallow trailing touch-emulated mouse release so Spacebar / tap-after-drop never re-arms the same tower (`scripts/hud.gd`).
  - When `pending_build_type` is armed and player taps directly on an existing non-combinable tower (e.g., combo tower or already-placed tower), select it & disarm instead of nudging a duplicate beside it (`scripts/map.gd`).
  - Add regression verification, pass CI suite, commit cleanly.

- [x] **Part 2 — BTD6 Crosspathing Engine (`5-2-0`) + 28 Bespoke Fusion Upgrade Trees + Direct Fusion Purchase**
  - Enforce `5-2-0` crosspathing on all towers in `scripts/tower.gd` (`can_upgrade_stat`, lock reason `"path_closed"` / `"crosspath_cap"`, crosspath-safe merge credit transfer).
  - Unlock fusion **Apex Overdrive** capstone once ANY path reaches Tier 5 (`1` Apex per fusion type on map).
  - Author all **28 bespoke Fusion 3×5 upgrade trees** (420 tailored fusion upgrades with matched icons from `assets/sprites/icons/upgrades/`) in `data/fusion_abilities.gd` wired via `data/tower_abilities.gd`, removing parent-kit double-dipping.
  - Enable outright purchase of all 28 fusions in `scripts/map.gd` (`build_tower_in_zone` / `build_tower_on_pad` / drag placement) while keeping drag-to-fuse & 2-tower combine intact.
  - Update affected tests & verify `test_step0..8` + `test_step9` (40-wave balance sanity).

- [x] **Part 3 — BTD6 In-Game Layout: Far-Right 2-Column Tower Rail (All 35 Towers) + Floating Next Wave Briefing Strip**
  - Restyle `RightPanel` into the compact BTD6 far-right 2-column square tower portrait rail (`UPGRADES` button top, Cash, Base + Refinery + all 28 Fusions with outright prices, `Start Wave / Speed / Auto` bottom).
  - Relocate `NextWaveIntelCard` into a sleek fixed-height floating briefing strip along the top/bottom of the battlefield (zero overflow, always visible).
  - Adapt cleanly across Desktop (`1280×720`), Phone Wide (`1608×720`), and Portrait (`540×960`); visually verify screenshots.

- [x] **Part 4 — BTD6 Slide-Out Tower Upgrade Drawer**
  - Build the BTD6 slide-out Upgrade Drawer docked beside the right rail whenever a tower is selected (keeps shop rail open for dragging/fusing).
  - Include Tower Name, Kills/Damage counter, `(i)` Codex jump button, large Tower Portrait, `< FIRST >` targeting stepper, 3 horizontal 5-pip upgrade rows with painted icon cards (`PATH CLOSED` / `MAX` / affordable green / locked slate states), Apex Capstone bar, Fuse shortcut, Sell row, and `X` close button.
  - Visually verify base tower, `3-2-0` crosspath lock, `5-2-0` maxed fusion + Apex, and Citadel across Desktop, Wide, and Portrait.

- [x] **Part 5 — Full-Screen BTD6 `UPGRADES` Tree Codex Screen**
  - Build the full-screen BTD6 Upgrade Tree viewer accessible from the top `UPGRADES` button and any tower's `(i)` button.
  - Left column: tower sprite, name, description, outright cost, `< >` prev/next arrows, Base/Fusions filter.
  - Center: `3 × 5` connected upgrade icon nodes (`Tier 1–4` badges + glowing gold `Tier 5` star frames) with clickable detail footer.
  - Right column: glowing purple/cyan vertical **Apex Overdrive** capstone card.
  - Visually verify across Desktop, Wide, and Portrait.

- [x] **Part 6 — Telemetry-Informed Balance Pass + Full `test_step0..9` Verification**
  - Tuned W3 Rusher spacing (`0.70s` → `0.84s`), W10 Bore-Major spacing (`12.0s` → `13.5s`), reined in Refinery T3–T4 cash flood (`$1.25/$1.75/s`, interest caps `$450/$700`), and boosted Megala-Moth durability (`185k` body / `30k` wings) under `5-2-0` crosspathing.
  - Full CI + 40-wave/endless suite (`test_step0..9` + `test_playtest_part2`) 100% green + visual QA verified across Desktop, Wide, and Portrait (`ov_rail=0`, `ov_drawer=0`). Ready for owner review & push.
