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

## Phase 3 — Portraits, Radio Comms & "Cold Lunch" Easter Egg [IN PROGRESS]
- [ ] Generate gritty/silly Mechanic portrait(s) and Station AI terminal icon (once image-gen cooldown resets), wire into `assets/sprites/characters/` and `scripts/guide_portrait.gd`.
- [ ] Add Pre-Map Maintenance Log cards and non-blocking corner radio popups on first enemy/boss/absurd-combo appearances (plus optional 2-choice AI reply if chosen).
- [ ] Implement "Cold Lunch" hidden achievement (win with zero time towers & zero time abilities) + hidden ending dialogue.

## Phase 4 — Asteroid Sector Maps & Tower Pad Spacing Pass [PENDING]
- [ ] Rewrite `docs/map_art_prompts_15.md` into 5 Asteroid Industrial Zones x 3 Maps (keeping `aegis_prime.jpg` as Sector 1-1).
- [ ] Expand playable map usage for the slim HUD and widen tower pad spacing across maps so placed towers stop overlapping.
- [ ] Generate remaining asteroid sector map backgrounds in batches as quota allows.

## Phase 5 — Silly Space Termite Sprite Redesign & New Late-Game Enemies [PENDING]
- [ ] Implement approved new late-game Space Termite mechanics (Time-Skipper forward/back/forward glitch, 1–2 new Carrier variants, plus chosen Colossus alternatives like Rust-Belcher / Rewind-Beetle / Freeze-Moth) in `data/balance.gd`, `data/waves.gd`, and `scripts/enemy.gd`.
- [ ] Rebalance waves 18–40+ so late game has lively variety instead of Colossus spam, verified with `test_step9` (`STEP9_40WAVE_ENDLESS_PERF_PASSED`).
- [ ] Generate and wire new silly/gritty Space Termite sprites (with glowing temporal crack variants for late-wave mutations).
