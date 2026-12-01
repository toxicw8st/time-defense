# Time Defense — Planet Map Art Direction Brief (`v3.3`)

## Technical Frame
- **Engine / Renderer:** Godot `4.7.2`, `gl_compatibility` (Android + WebGL 2.0 + Desktop).
- **View / Projection:** Strict 90° top-down orthographic tactical view (zero horizon, zero vanishing-point tilt).
- **Playfield Dimensions:** Logical arena `940×480` (`1.958:1`); shipped map textures normalized to **`1880×960` PNG** (2× high-DPI for sharp zoom up to `2.5x` on Pixel/flagship phones; opaque RGB, ETC2/ASTC mobile VRAM compressed).
- **Figure-Ground Value Rule (CRITICAL):**
  - Background terrain must stay within **10%–28% perceived luminance** with low-to-medium saturation so live towers (`36–64px`), glowing Command Relay tethers, projectiles, range rings, and aliens (`24–112px`) read instantly on phone screens.
  - **Never bake roads, placement pads, turrets, units, text, or UI frames into the background texture.** `scripts/map.gd` draws biome-themed carved road trenches, riveted/themed build-zone platforms, and ambient planetary particles directly on top of the terrain so collision/pathing and visuals stay 100% aligned across all aspect ratios (including widescreen `20:9` horizontal bleed margins).

## Visual System (Sci-Fi 5-World Campaign Arc)
- **Cohesion Rules:** Shared crisp painterly-tactical sci-fi brushwork, top-left directional rim lighting (`~315°`), subtle planetary micro-texture (rock strata, craters, seams, ice fissures, basalt cracks), dark quiet center playfield, richer environmental storytelling tucked near outer perimeter edges.
- **5 Locked Worlds:**
  1. **Planet 1 — Aegis Prime (`aegis_prime`)** — *Lunar Orbital Outpost*: Deep slate-blue cratered lunar regolith (`#0e1522`–`#213046`), faint brushed-steel outpost foundation seams, cool moonlight crater rims (`#3a5270`), sparse tiny blue perimeter beacons. Ambient FX: drifting silver lunar dust motes.
  2. **Planet 2 — Verdant-9 (`verdant_9`)** — *Bioluminescent Jungle Canyon*: Deep twilight moss & obsidian jungle canopy (`#0b1a16`–`#1a382c`), subtle glowing emerald/teal flora pockets along edges, carved canyon strata. Ambient FX: floating bioluminescent spores.
  3. **Planet 3 — Cryo-Vesper (`cryo_vesper`)** — *Glacial Crystal Islands*: Dark abyssal glacial ice & fractured amethyst-cobalt frost shelves (`#0d1226`–`#252c52`), crystalline veins, subtle snow drifts. Ambient FX: drifting diamond snow crystals.
  4. **Planet 4 — Pyro-Forge IV (`pyro_forge`)** — *Volcanic Caldera Spiral*: Charred dark obsidian basalt plates (`#1a100e`–`#361c14`), hairline smoldering amber magma fissures tucked beneath crust, ash dunes. Ambient FX: slow rising golden-orange embers.
  5. **Planet 5 — Xeno-Singularity (`xeno_singularity`)** — *Alien Hive Homeworld*: Dark violet-crimson bio-chitin crust (`#180b14`–`#351526`), pulsing magenta/crimson organic rift veins, fractured alien monolith plates. Ambient FX: drifting crimson-violet void ash.

## Approval Gate
- **Planet 1 (`aegis_prime`)** is generated, normalized, QA-checked, wired into `GameMap`, and verified in-game first as the hero visual benchmark. Planets 2–5 will reuse `aegis_prime.png` as their style/density reference upon user approval.
