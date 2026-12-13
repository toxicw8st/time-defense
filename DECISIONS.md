# DECISIONS.md

Log of unspecified design choices, creator overrides, and algorithmic difficulty overhaul decisions.

## Notation Standard (Used Across Code, Comments & Docs)
- `s$` = spawn cost (threat cost to spawn an enemy unit)
- `b$` = bounty (player `$` earned for killing an enemy unit)
- `$` = player money (starting `$200`, tower costs, refinery costs, base-attack cost)
- `s$` and `b$` are strictly separate numbers for the same unit and are never equated.

## Step 0 + Pre-Step 1 Creator Rulings (Locked)
- **Workspace & Viewport**: `time-defense` (`GL Compatibility`, `1280x720`, `canvas_items` / `expand`).
- **#1 Research stacking**: Multiplicative with tower upgrades and surge (`base * (1 + upgrade_bonus) * (1 + research_bonus) * surge_penalty`).
- **#2 Base lock during Manipulator upgrade**: Manipulator upgrade and Hive Destroyer charging share the single Base slot — starting a Manipulator upgrade blocks new Hive Destroyer charges and new Refinery builds until finished; if a Hive Destroyer charge is active, starting a Manipulator upgrade is blocked until the charge finishes.
- **#3 Rewind behavior (BUILD-phase Replay)**: Rewind is triggered during `BUILD` phase between waves (once per build phase after clearing a wave, blocked before Wave 1 to prevent Wave 1 pre-farming). It replays the previously cleared wave deterministically with NO new mutation on the replayed wave, awards `b$` again (`0.25x` diminishing Research), adds `+1 Armoured` (`+5%` HP) applied AFTER the replay to the next NEW wave, and preserves all player state (towers, upgrades, refineries, builds in progress, `$`, persistent `meta_research`, manipulator level, and lost lives).
- **BUILD Phase Universal Pause**: Between waves (`BUILD` phase), all progression timers — Refineries, construction timers, Hive Destroyer charge timer, time-ability cooldowns, Surge countdown, and Mission Clock — pause.
- **Hive Destroyer Charge Pauses Time Abilities & Surge**: While Hive Destroyer is charging, all 3 time abilities (`Rewind`, `Pause`, `Haste`) are locked (`PAUSED (HIVE)`), active Pause/Haste effects and power cooldowns pause, and the Surge countdown pauses. Haste explicitly cannot speed base-attack charging.

## Algorithmic Difficulty, Economy & Meta-Progression Overhaul
1. **5 Towers Across All 4 Damage Types (`Piercing`, `Normal`, `Laser`, `Time`)**:
   - **Why**: Added `Laser Spire` (`$100`, `Laser` damage) for the 3×3 matrix, then added `Chrono Slow Tower` (`$100`, `115 px`, `30%/15%` slow + `Time` Decay DoT) and `Time Decay Rail Gun` (`$375`, `310 px` = `2.7x` range, `1 shot/5s`, `50%/25%` slow + `Time` Decay DoT) so slow/control and percentage DoT give Juggernaut-wave tactical options alongside `Blaster Turret` (`Piercing`, `180%` vs Juggernaut). Kept `Blaster` Piercing identity prominent on HUD & cards.
2. **Time Damage Row + Juggernaut HIGHEST-Only Rule + 30%/tick Cap**:
   - **Why**: `Time` Decay bypasses Normal/Piercing/Laser armor calculations and uses its own row (`100% Standard`, `120% Armored`, `150% Reflective`). On dual-tag `Armored + Reflective` (`Juggernaut`), `Balance.get_damage_multiplier("Time", ...)` takes the HIGHEST tag multiplier (`150%`, NOT `1.2 × 1.5 = 180%`), and `apply_time_decay_tick()` caps effective per-tick % HP damage at `30%`. Refreshes duration without stacking; executes when remaining HP drops `< 1.0`.
3. **Per-Tower Target Selection (`First` Default for All Towers)**:
   - **Why**: Every built tower starts on `First` (`1ST`) — including `Cluster Mortar` (re-targeted to `First` splash center instead of AoE cluster heuristics) — and cycles cleanly across `First / Last / Strongest / Weakest / Fastest / Slowest` via the right-panel `TargetModeButton` with short tag badges on the tower sprite.
4. **Physical Speed & Single-Lane Range Calibration (`BASE_UNIT_SPEED_PX = 12.0 px/s`, Tower Ranges `108–135 px` + `2x` Range Upgrades)**:
   - **Why**: On the `1,891.1 px` S-path, `12.0 px/s` gives a `~180 s` Wave 1 length (`+10 s/wave`). Base tower ranges (`108–135 px`) cover one lane initially, while upgraded range (`+25% / +60% / +100%` total at `$75 / $160 / $320`) unlocks cross-lane coverage at a higher `$` investment.
5. **5-Wave Surge Deadline (`SURGE_WAVE_SPAN = 5`) & Lighter `+5%` Mutations**:
   - **Why**: With 3-minute waves, the Surge deadline is the beginning of Wave 6 if no time power is used during Waves 1–5 (`-5%` permanent tower attack speed). Mutations were tuned down to `+5%` per use (`Armoured` `+5%` HP, `Thaw-hardened` `+5%` HP = `x1.1025` combined, `Swift` `+5%` alien speed) while Haste was redefined to `+50%` tower attack speed + `+50%` build speed for `30 s` and Pause extended `+2 s` (`8 s` base, `10 s` at Manipulator Lv 3).
6. **Rogue-Like Persistent Meta-Research & Between-Levels Lab**:
   - **Why**: Removed `ResearchBox` from the in-game `RightPanel` shop completely and moved research spending to `BetweenLevelsOverlay` (`Levels / Lab`), with persistent `GameState.meta_research`, multi-rank costs `[100, 250, 600, 1400, 3200]`, a `60 R` per-mission cap (`< 100 R` Rank 1 cost), and `0.25x` diminishing returns on Rewind replays.

## Mobile + Desktop Cross-Platform, PWA & Download Distribution Decisions
- **Pixel 11 Pro `20:9` Full-Bleed Responsive Layout (`aspect="expand"`, `SCREEN_SENSOR_LANDSCAPE`)**: Enabled `window/stretch/aspect="expand"` and `window/handheld/orientation=4` in `project.godot`, plus `HUD.apply_responsive_layout(vp_size)` in `scripts/hud.gd` and extended arena margins in `scripts/map.gd`. Preserves fixed `1280×720` (`RightPanel` `340×480`) on desktop `16:9`, eliminates black pillarbox bars on Pixel 11 Pro `20:9` widescreen (`~1603×720`, centering the map with extended grid/corridor margins and cutout-safe bar padding), and stacks all panels full-width in `9:20` portrait fallback (`1280×2844`) with a tappable landscape/fullscreen pill.
- **Touch Ergonomics Without Keyboard or Mouse Hover**: Added on-screen `Menu`, `Dbg`, `Full`, and `DL / App` buttons in `TopBar` (with `Full` calling `ttdToggleLandscapeFullscreen()` on Web), expanded `_find_pad_at` touch hit radius to `34 px`, and wired `gui_input` tap-to-inspect on both enabled and disabled buttons.
- **Fullscreen PWA + Auto-Updating Service Worker + Download Modal (`TimeDefense-Web.zip` + `TimeDefense.apk`)**: Configured `progressive_web_app/display=0` (`fullscreen`) and `orientation=1` (`landscape`) with SHA-stamped `CACHE_VERSION`, `skipWaiting()`/`clients.claim()`, and `controllerchange` auto-reload so installed Pixel 11 Pro PWAs pick up updates automatically.

## v3.2 UI Streamline, Citadel Rework, Wave Economy, Local Saves & Standalone Start Menu (Locked 2026-12-05)
1. **Citadel Upgrades (Option C — No Tower Sacrifices)**:
   - Removed the bottom-bar Citadel button and full-screen Sacrifice popup. Players click the Citadel building on the map to inspect and upgrade it in the same right-hand side panel style as towers.
   - Base Citadel upgrade adds a defense turret first (`Add Defense Turret`), followed by Citadel tier upgrades and paid weapon/economy modules inside the same panel instead of sacrificing towers.
2. **Mid-Run Local Save System (8 Manual Slots + 1 Auto-Save Slot)**:
   - Stored locally under `user://saves/` (`autosave.json` and `slot_1.json`..`slot_8.json`) with a versioned JSON schema.
   - Auto-save writes automatically after each wave completes and resets/overwrites when starting a different level.
   - Both manual saves and auto-saves restore cleanly to the **start of the current wave** (in BUILD phase, saving captures the current setup ready for the upcoming wave; mid-wave, saving captures the wave-start snapshot so enemies/projectiles never deserialize mid-flight).
3. **Wave Economy Shift (80% Kill Bounty / 20% Wave Completion Award + 10% Scaling Early-Call)**:
   - Alien kill bounties are reduced by 20%, and that 20% is paid out as a lump-sum Wave Completion Award when the wave clears (preserving total wave income).
   - Early next-wave call bonus scales to ~10% of the wave's total income instead of a flat `$5-$35` clamp.
4. **Compact Gameplay HUD & Map Space Expansion**:
   - Removed the top red progress bar, the in-wave Research readout, the Fullscreen button, and the bottom-bar Citadel button.
   - Replaced the 4 speed buttons with a single cycling button (`Pause -> 0.5x -> 1x -> 1.5x`, starting at `1x`).
   - Turned Menu into an icon button with the Combinations (book) icon button right next to it.
   - Turned Time Freeze, Overclock, and Temporal Rewind into compact icon buttons; moved Build Refinery into the build panel alongside towers.
   - Reclaimed the freed top and bottom bar height to expand the playable map area across Desktop, Wide Phone, and Portrait layouts.
5. **Standalone Start Menu Page & Revamped In-Wave Pause Menu**:
   - Replaced the translucent start overlay on top of the level with a dedicated standalone Start Menu page (`scenes/title_screen.tscn`) containing Continue/Saves, Choose Level, Detailed Combinations Book, Research Lab (moved fully outside of levels), and Settings.
   - Revamped the in-wave Pause Menu to stay focused on Resume, Save/Load (8 slots + Auto-Save), Settings, Restart Level, and Return to Title Screen.

## Deferred Backlog Notes (For Later Passes)
- Edit the maps later to better fill the expanded play space freed up by the slimmer HUD.
- Upgrade and polish UI icons in a dedicated art pass.
- Increase tower pad area/spacing on maps so placed towers stop overlapping each other.

## Asteroid Time-Loop Story Bible & Space Termite Retheme (Locked 2026-12-06)
1. **Setting (1 Mining Asteroid, 5 Industrial Zones x 3 Maps = 15 Maps):**
   - Replaced the old 5-planet setup with a single automated mining asteroid progressing deeper into 5 industrial zones: Outer Surface Pads (reusing `aegis_prime.jpg` for Map 1-1), Breakroom & Utility Decks, Smelting Tunnels, Cryo-Coolant Shafts, and the Temporal Core / Paradox Hive.
2. **Cast & Tone (Retire Vex and Warlord Krag):**
   - Retired Commander Vex and Warlord Krag. The story centers strictly on the exhausted blue-collar **Mechanic** (locked safely in the workshop, feeding napkin sketches over intercom) and the polite, hyper-literal **Station AI** (the player) fighting dumb, silly, over-mutated **Space Termites**.
   - No megacorporation satire, no talking alien warlords, no pocket stasis-clamp (the starting time device is the **Stasis Lunchbox**).
3. **Fabricator Build-Time Lore:**
   - Standard/Hard print towers immediately via the lunchbox-wired main core; Nightmare takes ~3s per build/upgrade because the overheated printer is running flat out.
4. **Enemy Expansion & Silly Retheme:**
   - Keep basic early termites (e.g. Crawler) **smaller and simpler** visually so late-game mutated pests stand out sharply.
   - **Early-Wave Crawler Weak-Swarm Rework (Locked 2026-12-07):** Crawlers are weak (`6 HP`, so a single Blaster shot at `8.625` damage is clean overkill) and slow (`0.75x` speed, `9 px/s` base), threatening through high counts and tight grouped swarms (`b$2` each = `$1` kill + `$1` clear award, preserving Wave 1–10 income). Wave 1 (`40 Crawlers` in 5 tight packs of 8) is easily winnable with 2 Blasters (`$180`), then difficulty ramps sharply from Wave 2 onward as Rushers and Brutes stack behind dense Crawler floods.
   - Re-theme the existing 10 enemies into industrial Space Termites (prioritizing remakes of `blitzer`, `conduit`, `rusher`, and `colossus` first) and add all 6 locked new late-game Space Termites:
     - **Stutter-Hopper:** forward / blink ahead / glitch backward / lurch forward time-skipper.
     - **Thermos Hauler (Carrier #2):** pops pests and spawns a delayed half-HP Time Echo.
     - **Scrap-Barge Queen (Carrier #3):** late-game Colossus alternative dropping mini-squads every 25% HP lost.
     - **Rust-Belcher (revised 2026-12-07):** late-wave support/hazard pest that **explodes into a rust cloud on death, granting nearby termites temporary damage resistance**.
     - **Rewind-Beetle:** self-rewinding tank that undoes its own last 2 seconds unless slowed, frozen, or burst down.
     - **Freezer-Moth:** rare tower-freezing frosty pest.
   - **Tower-disruptor guardrail:** Keep tower-affecting enemies rare (never spammed) so defenses stay fun and responsive.
5. **Wave 40 Final Boss — The Megala-Moth (5-Hit-Zone Boss, Locked 2026-12-07):**
   - Giant campaign-climax boss on Wave 40 with **5 independent destructible hit zones** (2 Front Wings, 2 Rear Wings, and 1 heavy armored Central Body with the highest HP and defenses).
   - Designed specifically to reward `First` / `Last` / `Strongest` tower targeting: **`First`** hits the leading front wings, **`Last`** hits the trailing back wings, and **`Strongest`** focuses the armored central body.
   - Destroying the **Central Body** defeats the Megala-Moth immediately. Each intact wing both **boosts movement speed** (`+15%` per intact wing: `100% -> 85% -> 70% -> 55% -> 40%` crawl) and grants the Central Body a **damage-reduction boost** (`+10%` DR per intact wing, up to `40%` DR with 4/4 wings down to `0%` DR when all wings are clipped), rewarding players who mix `First`/`Last` wing-breakers with `Strongest` body-killers.
6. **Canonical Cast & Personality (Locked 2026-12-07):**
   - **Mechanic:** **Earl** — clumsy and unsure of himself, then overly proud when a wild tower works, and immediately embarrassed when things break or mutate because H.E.L.P.E.R. actually built the crazy physics behind his napkin doodle.
   - **Station AI (Player):** **H.E.L.P.E.R.** — **dry, clipped, straightforward older-AI log style** (clinical, deadpan, matter-of-fact; no bubbly exclamation marks or forced quips).
   - **Asteroid:** **Rock 42**
7. **Repurposed Industrial Base-Tower Backstories (Locked 2026-12-07):**
   - None of Rock 42's base towers started as military hardware: **Blaster** = micrometeorite / small-asteroid defense shooter (first tower available), **Laser** = ore-cutting mining laser, **Mortar** = short-range supply/package pod launcher between nearby rocks, **Gauss Annihilator (MAC)** = magnetic parcel-mail mass accelerator, **Slow** = upscaled Stasis Lunchbox emitter, **Railgun** = express mail rail wired to a lunchbox coil, **Relay** = shift-intercom & sensor repeater.
8. **Full 17-Termite Biologically-Inspired Roster Rename & Art Remake (Locked 2026-12-07):**
   - All 10 original sci-fi enemies renamed & redesigned around real termite castes + Rock 42 industrial props (internal code IDs unchanged for save/test compatibility): `crawler` -> **Gnawer** (Worker), `rusher` -> **Zip-Wing** (Alate Swarmer), `brute` -> **Plug-Head** (Phragmotic Soldier), `blitzer` -> **Foil-Snapper** (Snapping-Jaw Soldier), `juggernaut` -> **Bore-Major** (*Macrotermes* Major Soldier), `stalker` -> **Ghost-Nymph** (Translucent Subterranean Nymph), `mender` -> **Mold-Nurse** (Fungus-Farming Nasute), `carrier` -> **Grub-Sack** (Physogastric Brood Queen), `conduit` -> **Dish-Drummer** (Alarm-Drumming Nasute), `colossus` -> **Mound-Titan** (Cathedral Mound-Builder).
   - **5 Ant Swaps for Roster Silhouette Variety (Locked 2026-12-08):** Pivoted 5 roles to specialized real-world ants alongside the termites/moths/beetle: `blitzer` -> **Silver-Dash** (Saharan Silver Ant), `stutter_hopper` -> **Trap-Skipper** (Trap-Jaw Ant), `rust_belcher` -> **Rust-Popper** (Exploding Ant), `thermos_hauler` -> **Thermos-Pot** (Honeypot Ant), `scrap_barge_queen` -> **Pod-Weaver** (Weaver/Leafcutter Carrier Ant).
   - Full story bible saved in `docs/STORY_BIBLE.md`.

## Tower Overhaul, Radial Time Wave & BTD-Inspired Upgrades/Economy (Locked 2026-12-08)
1. **Chrono Slow Radial Time Wave Sphere:**
   - Standalone **Chrono Slow** (`slow`) and **Chrono Slow + Command Relay** (`slow+relay`) do **not** shoot projectiles or distant bubbles; they pulse an expanding 360-degree radial **Time Wave sphere** directly around themselves out to their effective range (rewarding bend/loop placement like BTD's Ice Monkey / Tack Shooter).
   - Combining **Chrono Slow** with any weapon tower (`blaster+slow`, `mortar+slow`, `laser+slow`, `slow+railgun`, `slow+annihilator`, `slow+slow`) **does** shoot out projectiles, beams, or ranged bubbles across its range.
2. **Remove 3-Rank Fusion Gate -> Higher Fusion Cost + Dollar-Value Upgrade Credit Carryover:**
   - Removed the 3-upgrade rank requirement (`COMBINE_MIN_TOTAL_RANKS = 0`) so players can fuse two base towers whenever they can afford the higher fusion surcharge.
   - Instead of copying raw upgrade levels (or charging awkward sync fees), **every dollar spent on upgrades on the two parent towers carries over as dollar-value credit into the fused tower's pricier upgrade tracks**. Upgrading a cheaper base tower before fusing acts as a proportional down-payment (e.g., 3 cheap Blaster upgrades pay for ~1.5 tiers of an expensive hybrid track, auto-unlocking covered tiers and discounting the next tier by the leftover partial credit—zero wasted cash, zero free-level exploit).
3. **Bloons-Inspired Ability-Per-Upgrade Rework & Economy Polish:**
   - Move base towers away from generic cheap stat-sticks (`Damage / Range / Fire Rate`) toward **tower-specific named ability upgrades** where every tier adds a distinct, tangible mechanic/ability (inspired by BTD5/BTD6).
   - **Open 3 Tracks (Option A) for now:** All 3 upgrade tracks remain open to Lv 5 (`7 × 3 × 5 = 105` named abilities in `data/tower_abilities.gd`), inherited cleanly by fusions; raw stat-stick bonuses trimmed (`3.35x -> 2.60x` damage, `2.20x -> 1.90x` fire rate) so abilities carry the power curve.
   - **Early Wave Pacing:** Gnawer (`crawler`) speed bumped `0.75 -> 0.90`; base Lv 0 Blaster (`1.20 -> 0.90/s`) and Laser (`2.50 -> 1.85/s`) fire rates slowed so Wave 1 isn't trivially shredded.
   - **Upgrade Button Credit Display:** Show only the net discounted price (`$310` / `FREE`) on upgrade buttons without subtraction text clutter.
   - **Freeform Off-Track Placement & Red-Staged Anywhere Drag:** Placement rows removed completely — all map area outside the track, Refinery, Rift, Citadel, and other towers is buildable. Dropping on an invalid spot (e.g., track) keeps the ghost staged in RED (`Can't Place / Cancel`), and pressing + dragging anywhere on screen smoothly moves that staged tower by finger delta without covering it.
   - **Field Manual & Almanac Viewers:** Upgraded the in-game book modal into a 3-tab Field Manual (`28 Fusions`, `Towers & Abilities (7)`, `Aliens & Stats (17)`) plus a self-contained offline HTML5 Almanac.
   - **Unique Upgrade Icons (105 Painted Icons):** Add a unique, custom-painted sci-fi icon for every single named upgrade tier (`7 base towers × 3 tracks × 5 tiers = 105 icons`) displayed on right-panel upgrade buttons, the in-game Field Manual, and the HTML Almanac.
   - **Future Fusion-Unique Abilities (Parked for Post-Playtest):** Keep parent-inherited abilities on the 28 fusions for now to playtest; next overhaul pass will design unique fusion-exclusive upgrade abilities so every fusion feels distinct.
   - Re-tune base tower power/costs and Refinery/Relay economy (inspired by BTD payback curves & support-income tradeoffs) across iterative multi-part passes so towers require real investment and strategic decisions.

## Battlefield Readability & Tower Time-Control Caps (Locked 2026-12-10)
1. **No Floating Enemy Health Bars on the Battlefield:** Because all 17 Method-3 animated alien rigs display damage visually (glowing cracked shells below 50% HP, rising soot smoke, and progressive severed limbs/mandibles/wings), floating HP bars above enemies are removed for cleaner, more immersive combat. (Optional Enemy Inspector on click still displays exact stats.)
2. **40% Hard Cap on Tower Slow (`Balance.MAX_TOWER_SLOW_PCT = 0.40`):** Tower-applied slows (Chrono Slow, Railgun, combos, bubbles, Time Waves, and Apex evolutions) must never reduce an enemy's speed by more than 40% (minimum 60% speed before active Time Freeze).
3. **Zero Tower Pushback / Backward Pull:** Towers must never push or pull enemies backward along the track (`bubble_pull_px_per_sec` / `wave_pull_px` removed; `apply_vortex_pull` disabled) so bugs cannot get perma-trapped in reverse. The player's active **Temporal Rewind** Citadel cooldown ability remains intact.


## 2026-12-12 — BTD6-Style Upgrade Trees, Crosspathing & Direct Fusion Shop
1. **BTD6 Crosspathing (`5-2-0` Rule):** Every tower (all 7 Base Towers and all 28 Fusions) has 3 upgrade paths × 5 tiers. Picking Tier 1 on two paths locks the 3rd path (`PATH CLOSED`), and upgrading any path to Tier 3 caps the secondary crosspath at Tier 2 (`MAX CROSSPATH`), yielding distinct `5-2-0` / `2-5-0` / `0-2-5` builds instead of `5-5-5` stat-stick snowballs.
2. **Bespoke Fusion Upgrade Trees (No Parent-Kit Double-Dipping):** All 28 fusions get their own dedicated 3×5 upgrade paths tailored to that fusion's identity (instead of merging both parents' kits), plus a glowing **Apex Overdrive** capstone column unlocked when a fusion reaches Tier 5 on any path (1 Apex per fusion type on the map). Fusion upgrades reuse matched icons from the 105 painted upgrade icons first so gameplay and balance can be playtested immediately.
3. **Direct Fusion Purchase in the BTD6 Build Rail:** All 35 towers (7 Base + 28 Fusions, plus Refinery) appear directly in the right-hand 2-column BTD6 portrait shop rail at their full combined outright cost (fusions cost more than base towers). Players can still drag-fuse or two-tower fuse existing base towers on the map to save money and carry over upgrade credit cleanly.
4. **BTD6 In-Game Layout & Floating Wave Briefing:**
   - Compact 2-column tower portrait rail stays docked on the far right (with top `UPGRADES` Codex button and bottom `Start Wave / Speed` controls).
   - Selecting any tower slides out a dedicated **BTD6 Upgrade Drawer** directly beside the right rail (portrait, kills, `(i)` tree button, `< FIRST >` targeting, 3 horizontal 5-pip upgrade rows with painted icon cards, `FUSE`/`APEX`, `SELL`, `X` close).
   - **Next Wave Briefing** moves to a sleek, fixed-height floating strip along the top/bottom of the battlefield so next wave + Earl's tip stay visible without crowding the shop rail.
   - Full-screen **BTD6 `UPGRADES` Tree Codex** shows all 35 towers' `3 × 5` icon trees + glowing vertical Apex Capstone banner with `< >` navigation.


### 2026-12-13 — Command Relay Briefing Uplink & Omniscience Core Smart Fire Control
- **Command Relay (`relay`) Lv 0 trim & Briefing Uplink:**
  - Base Command Relay Lv 0 starting aura trimmed slightly (`+8%/+6%/+6%` → `+5%` Fire Rate / `+4%` Damage / `+4%` Range; Lv 5 caps stay strong at `+30%/+28%/+20%`).
  - **Next Wave Briefing** now stays hidden until at least one built Command Relay (or Relay fusion) is active on the map — giving Command Relay concrete strategic utility and keeping the battlefield clean when no Relay is placed.
- **Max `relay+relay` T5 Apex (*Omniscience Core*) — Map-Wide Smart Fire Control:**
  - Replaces resistance-ignoring (`aura_adaptive_mib`) on T5 *Omniscience Core* with **Map-Wide Smart Fire Control** (`global_smart_targeting: true`).
  - Every combat tower on the map automatically prioritizes the in-range alien with the highest damage-type effectiveness multiplier (`Balance.get_damage_multiplier`), falling back to that tower's own targeting setting (`First / Last / Strongest / Weakest / Fastest / Slowest`) whenever eligible enemies tie.


### 2026-12-13 — Tower Identity, Shock Damage Type, Mining Drone Bay & Active Abilities Overhaul
- **5th Damage Type — `Shock` (EMP / Magnetic) for Railgun (`railgun`):**
  - Matrix: `0.75×` vs Standard, `1.15×` vs Armored, `1.60×` vs Reflective, `1.25×` vs Mutated; native Shield-Buster and line-piercing rail shots. Separates Railgun cleanly from both Blaster (`Piercing`) and Chrono Slow (`Time`).
- **MAC (`annihilator`) Reinvented as `Mining Drone Bay`:**
  - Keeps internal key `"annihilator"` for save/analytics compatibility while becoming **Mining Drone Bay** (`3` autonomous drones at base, `6` on `Carrier Drone Wing` (`annihilator+annihilator`), `12` during temporary *Scramble Swarm* ability).
  - **Upgrade-Unlocked Flight Pathing:** Defaults to geometric patrol patterns (**Circle**, **Figure-8**, **Straight Line**); mid upgrades unlock **Lock Spot** (player-placed patrol anchor) and **Target Tracking** (autonomous pursuit across the track).
  - **`drone+relay` (*Mobile Command Bay*):** Flying drones follow bugs/patrol while acting as moving mini-Command Relays (buffing nearby towers' speed & damage + thawing frosted towers) and collecting salvage cash from kills.
- **BTD6-Style Active Tower Abilities Bar:**
  - Compact cooldown ability bar on the HUD for utility/area-effect abilities (`drone+drone` 12-Drone Scramble Swarm, `slow+relay` System Jammer Pulse, `relay+relay` Emergency Overdrive, `drone+relay` Salvage Sweep, `mortar+relay` Target Paint Barrage).
- **Signature Unique Fusion Mechanics:**
  - `laser+laser`: Player-aimed straight-line piercing laser → continuous **Ray of Doom** beam at T5/Apex.
  - `mortar+mortar`: Map-wide **Aimed Artillery** (place anywhere, set fixed track reticle).
  - `blaster+blaster`: Spin-up Minigun. `blaster+laser`: Ricochet Bolts. `laser+mortar`: Molten Slag Pools. `railgun+railgun`: Full-map Line-Piercing Shock Rail. `slow+relay`: Ability-Jamming Chrono Field. `mortar+relay`: High-explosive damage shells that paint/mark hit targets for bonus damage from all towers.
- **Open for Next Design Pass:** `slow+slow` final identity and a Cloak rework (currently too many towers counter Cloak effortlessly).
