# TimeDefense: Instructions for AI Agents

Read this before you touch the project. It covers how the owner likes to work, which skills to load for which job, the commands that work on this machine, and the mistakes earlier sessions already made so you don't repeat them.

---

## 1. Project snapshot

- **Game:** 2D sci-fi tower defense built around time powers (Time Freeze, Overclock, Temporal Rewind), tower fusions (two base towers combine into a hybrid, BTD5-style timed upgrades up to a Tier 5 Apex), a Chrono-Citadel the player upgrades, alien waves with mutations and Rift Surges after Wave 40, and a witty commander guide named **Vex**.
- **Engine:** Godot **4.7.2**, GL Compatibility renderer, base viewport 1280x720 (`canvas_items` / `expand`).
- **Platforms:** desktop and mobile are equally important. The reference phone is a **Pixel 11 Pro** (20:9 landscape around 1600x720, and portrait). The web/PWA build and the Android APK are deployed to GitHub Pages on every push.
- **Repo:** `c:\Users\toxic\time-defense`, branch `master`.

### Where things live

| Area | File(s) |
|---|---|
| All tuning numbers (towers, combos, enemies, costs, abilities, ranges) | `data/balance.gd` (the source of truth) |
| Waves | `data/waves.gd`, `scripts/wave_manager.gd` |
| Vex / comedy text | `data/comedy_lines.gd`, `scripts/guide_portrait.gd` |
| Map, pads, selection, drawing the bases | `scripts/map.gd` |
| Tower logic (upgrades, refunds, Apex, range) | `scripts/tower.gd` |
| The whole HUD (about 5,900 lines) | `scripts/hud.gd` + `scenes/hud.tscn` |
| Procedural UI icons | `scripts/ui_icons.gd` (API: `UIIcons.create_icon("name")`) |
| Sprites and pivots | `scripts/sprite_library.gd`, `assets/sprites/`, `assets/sprites/sprite_pivots.json` |
| Telemetry | `scripts/analytics_manager.gd` (autoload `AnalyticsManager`), `supabase/` |
| Tests | `tests/test_step0..9.tscn`, `tests/test_playtest_part2.tscn` |
| Visual QA capture | `tests/qa_capture.tscn` |
| Design rulings | `DECISIONS.md` (the owner's locked rulings), `TUNING.md` |
| Current work-in-progress checklist | `PLAYTEST_FEEDBACK_TRACKER.md` |

> `README.md`, `TUNING.md` and `tests/test_notes.md` lag behind the code (e.g. they still list old range and refinery numbers). When docs and code disagree, `data/balance.gd` wins. Update the doc if you change the number.

---

## 2. Start-of-session checklist

1. `git status`. **Never stage, revert or edit files you didn't change.** The owner often has their own uncommitted work in progress (recently `default_bus_layout.tres`, `scripts/sfx_manager.gd`, `skills-lock.json`).
2. Open `PLAYTEST_FEEDBACK_TRACKER.md` (or whatever tracker is newest). If a multi-part job is in progress, carry on from the first unchecked item.
3. If the owner says "check my messages", read Telegram with the `telegram-notify` MCP (`telegram_get_replies`). Big task lists often arrive there.
4. Load the skills that match the task (section 4) **before** you write code or assets.

---

## 3. Working with the owner

- **Guidance from other AIs is a guideline, not an order.** The owner often pastes plans from other AIs. You may depart from them, but say what you changed and why. The owner explicitly asks for an explanation whenever you change something from the design.
- **Ask about real design conflicts.** Offer a recommendation, then let the owner rule. Put rulings in `DECISIONS.md`.
- **Split big jobs into committable parts.** For any multi-item request, write a tracker `.md` with numbered parts, finish one part, test it, commit it, tick it off, then move on. The owner hands unfinished work to other AIs, so the tracker must always match reality.
- **When asked for "a prompt for another AI"**, give one self-contained block: current state, file paths, exact commands, and what's left.
- **Testing on the phone matters.** After a meaningful change, push so the GitHub Pages build updates (only when the owner wants it pushed).
- **Use real play data.** The owner plays, then asks you to check analytics. Query Supabase (section 5) and base balance/UX changes on what the data shows.
- **Tone:** the game is meant to be funny. Vex is witty, slightly smug and helpful. Player-facing text is short and plain.
- **Plain explanations.** The owner isn't a programmer by trade. Describe in-game effects ("Railguns no longer cover the whole map"), not just code.

### Standing design preferences learned so far

- The right-hand panel uses **real-looking buttons with an icon and a short title**. Longer descriptions show in a **fixed-size** info box on hover/tap. **The panel must never resize or shift on hover.** Text must fit the box.
- Upgrades and fusions should feel **weighty** (BTD5-like: they take build time and look visibly different per tier).
- The player must always know **what the next wave is**. The Next Wave Briefing stays visible, with Vex giving one short tip.
- Show money **next to** the build/upgrade buttons, show lives **at the Citadel** on the map, and show the wave number in **one** place only.
- No jargon tags like `[CAMO]`, no percentage soup, and no "Instant" in upgrade text. Use icons + "Detects Cloaked".
- Analytics must **always** be on, including in final builds.
- First level shouldn't be won by one base blast (about 3 felt right). The Citadel surge should **build up visibly**, then explode with electricity.
- Late game (40+) should eventually be unbeatable through Rift Surges, but with **hard caps** (e.g. a Blitzer must never cross the map in half a second).

---

## 4. Skills: which to load and when

Project skills live in `.agents/skills/<name>/SKILL.md`. Read the SKILL.md before starting the matching work.

| Task | Load these skills |
|---|---|
| Wave pacing, tower roles, targeting, economy feel, "this tower is too strong" | `tower-defense`, `game-balance` |
| Changing any number in `data/balance.gd` | `game-balance` (then run `test_step9`, see section 6) |
| HUD, menus, right panel, wave briefing, overlays, mobile layout | `game-ui-ux` **and** `godot-ui-control` (load both) |
| Phone layout, touch, safe areas, portrait/landscape, APK | `godot-mobile`, `godot-export` |
| Web/PWA export, CI deploy, blank web build | `godot-export` |
| Hit feedback, screen shake, juice, ability effects | `game-feel` |
| AnimationPlayer, tweens, AnimatedSprite2D | `godot-animation` |
| Tower sprite sheets, upgrade-tier art, rotating turret on a fixed base | `tower-sprite-animation` (project-specific, follow it exactly) |
| Other art (enemies, maps, icons, style consistency) | `create-game-assets` |
| Shaders | `godot-shaders` (code), `shader-programming` (the maths) |
| Background music / OST | `music-production` (+ `audio-design` for the mix) |
| Sound effects | `sound-effects`, or `elevenlabs-sound-effects` |
| Wiring audio in Godot, buses, volume sliders | `godot-audio`, `audio-design` |
| Where state lives, autoloads, save/load, scene flow | `godot-game-architecture` |
| Refactors, signals instead of polling, pooling | `godot-programming-patterns` |
| FPS drops, stutter, late-wave lag | `performance-optimization` |
| **Any player-facing text** (Vex lines, tips, upgrade descriptions, combination blurbs) | `humanizer` |
| Supabase queries, telemetry tables, SQL | `supabase`, `supabase-postgres-best-practices` |
| Uploading docs/prompts to Google Drive | `gdrive` |
| Media generation from the shell | `gemini-api-cli` |
| Auditing the live web build in a browser | `chrome-devtools` (or delegate to the browser subagent) |

---

## 5. Tools, MCPs and services

- **Telegram (`telegram-notify` MCP):** the owner sends tasks and receives completion notices here. Read with `telegram_get_replies`. Notify with `telegram_send` when a long job finishes. `fetch failed` errors are usually transient, so retry once on its own.
- **Supabase (`supabase_mcp`):** project `ojtcgdsryjylpryevurl`, table `public.timedefense_runs` (one row per run: waves, taps, disabled-button taps, upgrades, combos, guide stats, zoom stats, perf). It's on the free tier, so keep queries light.
- **Godot MCP (`godot`):** installed. Can run the project, take screenshots, and read and edit scenes. The CLI commands below are often simpler and more reliable.
- **Image generation:** use the `image-generator` subagent. It has a quota and returns **HTTP 429** when exhausted, which resets after some hours. Plan batches of about 4 towers (8 images) at a time. Save raw outputs before processing.
- **Google Drive (`gdrive` skill):** the owner keeps prompt packs and docs there and sometimes asks for them to be uploaded.

---

## 6. Commands that work on this machine

The shell is **PowerShell**: chain with `;`, never `&&`. `npx` is blocked by execution policy, so call it as `cmd /c "npx ..."`.

```powershell
# Godot console binary. Use this exact path. Do NOT search C:\Users\toxic for it (huge, slow).
$godot = 'C:\Users\toxic\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'

# Headless test (each prints a *_PASS / *_PASSED line on success)
& $godot --headless --path . "res://tests/test_step3.tscn"

# Full 40-wave + endless balance and perf run: about 4 minutes.
# Must print STEP9_40WAVE_ENDLESS_PERF_PASSED
& $godot --headless --path . "res://tests/test_step9.tscn"

# Rendered screenshots for visual QA (NOT headless). Saves build / tower / citadel / combinations shots.
& $godot --path . --resolution 1280x720 res://tests/qa_capture.tscn -- out_dir=C:/some/folder tag=after
```

- **A failed `assert` can leave headless Godot hanging.** Run tests with a timeout and kill on expiry:
  ```powershell
  $p = Start-Process $godot -ArgumentList '--headless','--path','.','res://tests/test_step8.tscn' -NoNewWindow -PassThru -RedirectStandardOutput o.txt -RedirectStandardError e.txt
  if (-not $p.WaitForExit(300000)) { $p.Kill() }; Get-Content o.txt,e.txt | Select-String 'PASS|Assertion|SCRIPT ERROR|at:'
  ```
- **CI runs `test_step0` to `test_step8` on every push** (`.github/workflows/deploy.yml`). A broken test blocks the phone/web deploy. Run them before pushing.
- `hud.gd` is huge. Find anchors with `Select-String -Path scripts\hud.gd -Pattern "..."` and read only the line ranges you need.

---

## 7. Best practices and lessons learned

### Testing and verification
- **Look at the game, not just the tests.** For any UI or art change, run `qa_capture` (or the Godot MCP screenshot), open the PNGs and check for clipping, overlap and missing pieces. An earlier sprite update quietly removed the stationary tower platform, and only a visual check caught it.
- **Tests hard-code balance constants.** If you change a number in `balance.gd`, search `tests/` for it (`test_step3` range ladder, `test_step4` refinery ramp, `test_step8` railgun range, refinery cost, HUD strings) and update the test in the same commit.
- **Check headless and real-renderer behavior separately.** Input in tests is simulated differently under `DisplayServer.get_name() == "headless"` (see `_send_left_click` in `test_step8.gd`).
- Check the API before calling it. Earlier parse errors came from inventing names like `UIIcons.get_power_icon()`. The real call is `UIIcons.create_icon(...)`. Time-ability costs live under `upgrade_cost`, not `cost`.

### Balance
- **Range tuning lesson:** early towers (Blaster 108px, Laser 112px) rely on range Lv1-3 (+25% / +55% / +90%) to cover the S-bends on Aegis Prime. Cutting those levels made Waves 14-17 leak. The "covers the whole map" problem came from late multipliers stacking (Lv4-5 + Relay + Apex) on long sniper base ranges. The fix was to trim sniper base ranges and add a hard cap (`MAX_TOWER_EFFECTIVE_RANGE = 340`). Cap the top end, and keep the early curve.
- After any balance change, run `test_step9`. It prints milestone lives/cash at W10/20/30/40, which shows where the curve broke.
- Wave 1 starts with $200. Nothing that isn't a tower (Refinery, Time Ability T2, Manipulator L2) may cost $200 or less, or new players spend everything and lose.
- One Apex (Tier 5) per combo type on the map at a time.

### UI
- Keep the RightPanel at a fixed size (desktop 340x480; `test_step8` asserts it). Space is tight, so make content compact instead of adding scroll areas.
- Layout modes in `hud.gd`: `desktop`, `landscape_wide`, `portrait`. Every UI change must look right in all three (`apply_responsive_layout`, `_apply_responsive_ergonomics`).
- Prefer driving the HUD from events/dirty flags over polling every frame (`_hud_dirty`).
- Telemetry showed players never clicked enemies (`enemies_inspected: 0`), never saw guide beats, and tapped disabled upgrade buttons 73 times. Put information where players already look.

### Art (towers)
- Follow `.agents/skills/tower-sprite-animation` exactly:
  - The base/pedestal sheet **stays still**. Only the turret sheet rotates. Never merge them back.
  - **Twin-barrel guns fire one barrel at a time** (5-column layout, `is_twin_barrel: true`).
  - **Never flip a frame vertically** for the bottom-barrel recoil. Lighting is top-left, and a flip makes half the sprite dark. Synthesize the frame on the lit idle hull.
  - Generate 4 separate 2x2 tier grids on flat #00FF00, never one 4x4 grid.
- **Never give tower or base sprites a negative `z_index`.** They disappear under the map.
- Process images with headless Godot scripts (`tools/process_sprites.gd`, the skill's `assemble_tower_sheet.gd`). Python isn't needed.

### Music
- The `music-production` runtime and Surge XT are installed under `C:\Users\toxic\.music-skill\`. Run its setup step only if it's missing.
- What the owner liked: retro techno, upbeat, **"taking on the bad guy and winning"**, a clear progression (low, in-sync start, then building drops, then a big victory peak), 3+ minutes so the loop doesn't feel repetitive, and a key/tone shift to show the enemy fighting back before the final build.
- Background-loop stems must be **less punchy** than a showcase track. They sit under gameplay.

### Git
- Stage files by name. Never use `git add -A` (it would sweep up the owner's in-progress files).
- Commit after each verified part with a clear message. Push only when asked, or when the owner wants to test on the phone.

---

## 8. Open items (as of 2026-12-04)

- **Playtest feedback pass:** Parts 1-2 are done (commit `c0489eb`). Part 3 (HUD cleanup, always-on Vex briefing, cash badge, lives at the Citadel) is **half done and uncommitted** in `scripts/hud.gd`. Parts 4-5 haven't started. See `PLAYTEST_FEEDBACK_TRACKER.md`.
- **Towers #25-#28:** raw sheets for `mortar_relay`, `laser_slow`, `laser_railgun` and `laser_annihilator` were generated but not assembled. They're in `C:\Users\toxic\.gemini\antigravity\brain\254c56da-5d02-447c-8138-d0e6a35936bb\` (`*_anim_sheet_*.jpg`, `*_upgrades_sheet_*.jpg`).
- **Background music:** the owner asked another AI to rework 3 stackable BGM stems to be less punchy. Check with the owner before replacing audio.
- **Before public release:** the owner deferred a security cleanup until before publishing the game. Run the Supabase security advisors and lock down access to `timedefense_runs` before anything goes public.
- **Campaign:** 15 maps planned (5 zones x 3 maps, one planet per zone). Map art prompts are in `docs/map_art_prompts_15.md`. Campaign details still need to be worked out with the owner.
