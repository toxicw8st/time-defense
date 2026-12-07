# TimeDefense Final 11 Animated Tower Sprites Tracker (#25–#35)

Completes the remaining 11 combo towers so all **35/35** towers use separated stationary bases (`*_base_sheet.png`), 4-tier rotating turrets (`*_turret_sheet.png`), combined sheets (`*_spritesheet.png`), `.import` sidecars, and `tower_anim:*` entries in `assets/sprites/sprite_pivots.json`.

> **Important:** Never stage, revert, or edit the owner's uncommitted files (`AGENTS.md`, `default_bus_layout.tres`, `scripts/sfx_manager.gd`, `tests/test_step4.gd`, `skills-lock.json`). Always stage only files modified by each batch by name.

---

## Batch A — Towers #25–#28 (Raw Art Already Generated) [DONE]
- [x] `#25` `mortar+relay` — Artillery Flare Spotter (`mortar_relay`)
- [x] `#26` `laser+slow` — Stasis Bubble Projector (`laser_slow`)
- [x] `#27` `laser+railgun` — Chrono-Lance Thermal Beam (`laser_railgun`)
- [x] `#28` `laser+annihilator` — Thermal Melter Rail-Spire (`laser_annihilator`)
- [x] Visually inspect all 4 `*_separated_qa.png` sheets and fix any seam/mask/alignment issues.
- [x] Register `tower_anim:*` metadata in `assets/sprites/sprite_pivots.json`.
- [x] Run `Godot --headless --import` to generate `.import` sidecars.
- [x] Live rendered `main.tscn` screenshot verification (Mk-I & Mk-IV on Aegis Prime at diagonal aim) + commit.

## Batch B — Towers #29–#32 (Raw Art Already Generated) [DONE]
- [x] `#29` `laser+relay` — Prismatic Holo-Beacon (`laser_relay`)
- [x] `#30` `slow+railgun` — Absolute Zero Chrono-Cannon (`slow_railgun`)
- [x] `#31` `slow+annihilator` — Temporal Lock Rail-Breaker (`slow_annihilator`)
- [x] `#32` `slow+relay` — Chrono-Dilation Spire (`slow_relay`)
- [x] Inspect canonical `.png` + raw `.jpg` sheets, choose cleanest versions, and build separated sheets.
- [x] Visually inspect all 4 `*_separated_qa.png` sheets and polish until spotless.
- [x] Register `tower_anim:*` metadata in `assets/sprites/sprite_pivots.json`, run `--import`, live rendered verification, and commit.

## Batch C — Towers #33–#35 (Generate Raw Art + Assemble) [DONE]
- [x] `#33` `railgun+annihilator` — Omega Singularity Gauss-Rail (`railgun_annihilator`)
- [x] `#34` `railgun+relay` — Orbital Uplink Array (`railgun_relay`)
- [x] `#35` `annihilator+relay` — Siege Command Bastion (`annihilator_relay`)
- [x] Generate raw anim & upgrade sheets via `image-generator` subagents matching canonical `.png` sprites.
- [x] Visually QA raw sheets, assemble + separate bases/turrets, and inspect all 3 `*_separated_qa.png`.
- [x] Register `tower_anim:*` metadata in `assets/sprites/sprite_pivots.json`, run `--import`, live rendered verification on Aegis Prime, and commit.
- [x] Run full regression suite (`test_step0..9`, `test_playtest_part2`, `test_saves`, `test_title_screen` — 13/13 passed) and build interactive HTML5 showcase widget (`35/35` towers complete).
