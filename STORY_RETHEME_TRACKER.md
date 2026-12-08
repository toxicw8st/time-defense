# TimeDefense Story Retheme & Space Termite Expansion Tracker

Resumable master checklist for pivoting TimeDefense to the **Asteroid Time-Loop / Stasis Lunchbox / Space Termites** narrative (`docs/STORY_BIBLE.md`) and expanding late-game enemy variety.

> **Important:** Never stage, revert, or edit the owner's uncommitted files (`AGENTS.md`, `default_bus_layout.tres`, `scripts/sfx_manager.gd`, `tests/test_step4.gd`, `skills-lock.json`). Always stage only files modified by each phase by name.

---

## Phase 1 — Story Bible, Rulings & Master Tracker [DONE]
- [x] Save permanent narrative bible to `docs/STORY_BIBLE.md`.
- [x] Record locked story rulings in `DECISIONS.md` (1 Mining Asteroid 5-zone campaign, retire Vex & Warlord Krag, Stasis Lunchbox core lore, Standard instant vs. Nightmare ~3s printing, silly Space Termite retheme + new late-game enemies & carriers).
- [x] Propose candidate character/asteroid names and the expanded silly Space Termite roster (existing 10 re-themed + 6 new temporal/carrier termites) for owner selection.
- [x] Commit Phase 1 cleanly.

## Phase 2 — Writing & Voice Overhaul (Zero Balance Risk) [DONE]
- [x] Lock character names (Earl, H.E.L.P.E.R., Rock 42) and dialogue tone options in `DECISIONS.md` and `docs/STORY_BIBLE.md`.
- [x] Rewrite `data/comedy_lines.gd` (retire Vex & Warlord Krag; convert all speakers, 35 tower/combo taglines, 10 termite field notes, 5 sector maintenance logs, banter, and end-of-run reviews to Earl + H.E.L.P.E.R. voice using `humanizer`).
- [x] Update HUD briefing labels, guide beats, map sector watermarks, and Start Menu chapter blurbs (`scripts/hud.gd`, `scripts/title_screen.gd`, `scripts/map.gd`, `data/balance.gd`) and update affected copy assertions in `tests/test_step8.gd` & `tests/test_title_screen.gd`.
- [x] Verify full regression suite (`test_step0..8`, `test_playtest_part2`, `test_saves`, `test_title_screen` — 12/12 passed) + live rendered `qa_capture` visual QA and commit.

## Phase 3 — Portraits, Radio Comms & "Cold Lunch" Easter Egg [DONE]
- [x] Generated gritty/silly Mechanic portrait (**Earl** `assets/sprites/characters/earl.png`) and clinical CRT mainframe portrait (**H.E.L.P.E.R.** `assets/sprites/characters/helper.png`), wired into `scripts/guide_portrait.gd`, HUD Next Wave Briefing, and `ChronoCommsToast`.
- [x] Added Pre-Map Maintenance Log radio cards on Wave 1 (`LOG 01..05`) and non-blocking once-per-run corner radio popups on first appearances of all 6 new Space Termites, Wave 40 Megala-Moth, and absurd combos.
- [x] Implemented **"Cold Lunch"** hidden achievement (win Wave 40 with zero time towers and zero active time abilities, persisted in save cfg) + secret Earl/H.E.L.P.E.R. ending dialogue and Title Screen badge.

## Phase 4 — Asteroid Sector Maps & Tower Pad Spacing Pass [PENDING]
- [ ] Rewrite `docs/map_art_prompts_15.md` into 5 Asteroid Industrial Zones x 3 Maps (keeping `aegis_prime.jpg` as Sector 1-1).
- [ ] Expand playable map usage for the slim HUD and widen tower pad spacing across maps so placed towers stop overlapping.
- [ ] Generate remaining asteroid sector map backgrounds in batches as quota allows.

## Phase 5 — Space Termite Redesign, Early Swarm Rework, 6 New Enemies & Wave 40 Megala-Moth Boss [DONE]
- [x] **Part 5A — Crawler Weak-Swarm & Early Wave Pacing Rework:** Rebalance Crawler (`6 HP` = 1-shot Blaster overkill, `0.75x` slow speed, smaller `20px` sprite with 5-lane visual scurry spread & clean HP-bar hiding while undamaged, `b$2` = `$1` kill + `$1` clear) and tight-pack Waves 1–10 so Wave 1 (`40` Crawlers in 2 tight packs of 20) is easily cleared by 2 Blasters and ramps cleanly from Wave 2+. Verified `test_step0..9`, `test_playtest_part2`, `test_saves`, `test_title_screen` (13/13 pass) + live visual QA.
- [x] **Part 5B — 6 New Space Termites & Wave 18–39 Variety Overhaul:** Implemented `stutter_hopper`, `thermos_hauler`, `scrap_barge_queen`, `rust_belcher` (death rust-cloud DR aura), `rewind_beetle`, and rare `freezer_moth` with distinct procedural visuals, HUD Wave Intel badges/tips, and replaced excessive late-game Colossus spam across Waves 14–39. Verified mechanics, `test_step8`, and `test_step9` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`, 122 FPS avg) + live visual QA.
- [x] **Part 5C — Wave 40 Megala-Moth 5-Hit-Zone Boss:** Implemented linked 5-hit-zone boss (`2 Front Wings` for `First`, `2 Rear Wings` for `Last`, `Central Body` for `Strongest`; killing Body wins immediately; breaking each wing cuts speed `100% -> 40%` and strips a `+10%` Body DR boost `40% -> 0%`; Temporal Rewind pulls boss + wings in lockstep). Verified dedicated 5-zone boss test + all 13 regression tests (`ALL13_FAILED=0`, `test_step9` 123.6 FPS avg) + live Wave 40 visual QA.
- [x] **Part 5D — Custom Space Termite Art Pass (17/17 Brand-New Bespoke Sprites Live!):**
  - [x] Renamed all 10 original enemies to real-termite Rock 42 names (`Gnawer`, `Zip-Wing`, `Plug-Head`, `Foil-Snapper`, `Bore-Major`, `Ghost-Nymph`, `Mold-Nurse`, `Grub-Sack`, `Dish-Drummer`, `Mound-Titan`) across `data/balance.gd`, `data/comedy_lines.gd`, `scripts/hud.gd`, and `DECISIONS.md`.
  - [x] Pivoted 5 key roles to specialized real-world **Space Ants** for silhouette & color variety alongside the Termites, Moths & Beetle: **Silver-Dash** (`blitzer.png`, Saharan Silver Ant), **Trap-Skipper** (`stutter_hopper.png`, Trap-Jaw Ant), **Rust-Popper** (`rust_belcher.png`, Exploding Ant), **Thermos-Pot** (`thermos_hauler.png`, Honeypot Ant), and **Pod-Weaver** (`scrap_barge_queen.png`, Weaver/Leafcutter Drop-Pod Ant).
  - [x] Generated, chroma-keyed, imported, and visually QA'd custom PNGs for **all 17 Rock 42 Swarm Enemies** (`crawler.png` Gnawer, `rusher.png` Zip-Wing, `brute.png` Plug-Head, `blitzer.png` Silver-Dash, `juggernaut.png` Bore-Major, `stalker.png` Ghost-Nymph, `mender.png` Mold-Nurse, `carrier.png` Grub-Sack, `conduit.png` Dish-Drummer, `colossus.png` Mound-Titan, `stutter_hopper.png` Trap-Skipper, `rust_belcher.png` Rust-Popper, `thermos_hauler.png` Thermos-Pot, `freezer_moth.png`, `rewind_beetle.png`, `scrap_barge_queen.png` Pod-Weaver, and the **5-piece detachable Wave 40 Megala-Moth** `megala_moth.png` + `megala_moth_wing_0..3.png`).
