# Tower Identity, Shock Damage Type, Mining Drone Bay & Active Abilities Tracker

Locked design rulings live in `DECISIONS.md` (2026-12-13 Tower Identity section).

## Parts

- [x] **Part 1 — 5th Damage Type (`Shock` / EMP) & Railgun Rework**
  - Add `"Shock"` to `Balance.DAMAGE_MATRIX` (`Standard: 0.75`, `Armored: 1.15`, `Reflective: 1.60`, `Mutated: 1.25`), native shield-pierce bonus, and line-piercing rail shots on `railgun` / `railgun+railgun`.
  - Generate & import painted `assets/sprites/icons/dmg_shock.png`; wire `"dmg_shock"` across `UIIcons`, `SpriteLibrary`, `HUD` (`TYPE_GUIDE_DATA`, Damage Legend), `TitleScreen`, `Omniscience Core Smart Fire Control`, and `Codex`.
  - Update affected tests & verify `test_step0..8` + `test_title_screen`.

- [x] **Part 2 — Signature Aimed & Mechanical Fusions**
  - `laser+laser` (*Prismatic Beam Spire*): Player-set aim line (`Set Aim` button + tap map), piercing line bolts, and continuous thick **Ray of Doom** laser beam at Tier 5 / Apex!
  - `mortar+mortar` (*MIRV Siege Battery*): Map-wide infinite range + player-set fixed target reticle (`Set Target` button + tap track) for constant bombardment.
  - `blaster+blaster` (*Twin-Linked Vulcan*): Continuous fire spin-up minigun ramp.
  - `blaster+laser` (*Pulse-Plasma Carbine*): Ricochet bolts bouncing `2–5×` between nearby bugs.
  - `laser+mortar` (*Solar Plasma Artillery*): Lingering molten slag ground pools (`4.5s` DoT).
  - `railgun+railgun` (*EMP Rail Cannon*): Full-map straight-line piercing Shock rail bolt.
  - `slow+relay` (*Temporal Lock Array*): Passive ability-jamming aura suppressing blinks/rewinds/regen/frost.
  - `mortar+relay` (*Artillery Spotter Hub*): High-explosive shells that paint/mark hit targets (`+25%`–`+35%` vulnerability from all towers).

- [x] **Part 3 — Mining Drone Bay (`annihilator` Rework) & Flying Drone Engine**
  - Convert `annihilator` into **Mining Drone Bay** (`3` base drones; `6` on `annihilator+annihilator`) with real flying drone entities, rendered trails, and combat AI.
  - Flight pathing progression: Lv 0 cycles **Circle / Figure-8 / Straight Line**; Range/Nav T2 unlocks **Lock Spot** (player-placed patrol anchor); T3 unlocks **Target Tracking** (active pursuit across track).
  - Implement all 7 Drone fusion behaviors (partner damage-type inheritance, Gunship, Bomber, Laser Sweeper, Stasis Patrol, EMP Spotter, Carrier Wing, and `drone+relay` **Mobile Command Relay** flying aura + tower frost-thaw + salvage cash pickup).

- [x] **Part 4 — BTD6-Style Active Tower Abilities HUD Bar & Cooldown Engine**
  - Add compact clickable HUD Ability Bar showing owned tower abilities with icons and live cooldown timers (no overlap with Briefing, Time Powers, or Drawer across Desktop/Wide/Portrait).
  - Wire active abilities:
    - `annihilator+annihilator`: **Scramble Swarm** (`6 → 12` drones for `10s`)
    - `slow+relay`: **System Jammer Pulse** (map-wide `8s` alien ability silence + shield break)
    - `relay+relay`: **Emergency Overdrive** (`+40%` fire speed surge to linked towers for `8s`)
    - `annihilator+relay`: **Salvage Sweep** (bonus salvage cash drop + instant frost clear)
    - `mortar+relay`: **Target Paint Barrage** (carpet strike marking a pack with `+35%` damage taken)

- [x] **Part 5 — Custom Mining Drone Bay & Flying Drone Art Pass (`tower-sprite-animation`)**
  - Generate painted stationary launch bays + animated radar/hatch sheets for Mining Drone Bay + 7 Drone fusions + flying Drone sprites in quota-safe batches of 4 towers.

- [x] **Part 6 — Full 12-Test `test_step0..9` Balance Pass, Complete Codex Rebuild & Push** (open design check-in: `slow+slow` identity & Cloak rework awaiting owner ruling!)
  - Verified full 40-wave + endless balance (`STEP9_40WAVE_ENDLESS_PERF_PASSED`, 130.0 avg FPS, W40 120 FPS) and all 11 CI tests green.
  - Regenerated `docs/TimeDefense-Complete-Codex.html` with 5×4 `Shock` matrix, 8 Mining Drone Bays + flying drone sprites, and all 5 Active Tower Abilities, and pushed to `origin/master`.
  - **Open Follow-Up:** Owner ruling needed on `slow+slow` unique identity & Cloak rework.
