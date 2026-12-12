class_name ComedyLines
extends RefCounted

## Centralized Comedy & Narrative Registry for TimeDefense (Rock 42).
## Cast:
##   - EARL: Clumsy, tired site mechanic locked in the workshop. Unsure at first,
##     overly proud when a wild tower works, and instantly embarrassed when things
##     break because H.E.L.P.E.R. actually built the crazy physics behind his doodle.
##   - H.E.L.P.E.R.: Polite, upbeat, hyper-literal Station AI with zero restraint
##     and full access to heavy industrial fabricators.

const SPEAKERS: Dictionary = {
	"earl": {
		"tag": "EARL",
		"role": "Site Mechanic",
		"color": Color(1.0, 0.80, 0.36),
	},
	"helper": {
		"tag": "H.E.L.P.E.R.",
		"role": "Station AI",
		"color": Color(0.38, 0.94, 1.0),
	},
}

# --- All 35 Tower Flavor Taglines (7 Base + 28 Combined) ---
const TOWER_FLAVOR: Dictionary = {
	"blaster": "Asteroid defense gun. Cracks space rocks and pests.",
	"mortar": "Short-range freight launcher. Now lobs blast pods.",
	"laser": "Mining rock-cutter. Melts bugs, hates shiny shells.",
	"slow": "Scaled-up lunchbox cooler. Pauses mold and pests.",
	"railgun": "Express mail rail + lunchbox coil. Hits next week.",
	"annihilator": "MAC parcel cannon. Mails unpadded slugs at Mach 20.",
	"relay": "Shift intercom hub. Broadcasts aim math to turrets.",
	"blaster+blaster": "Earl drew two barrels on a napkin. I removed the safety latch to save weight.",
	"blaster+mortar": "Fast shrapnel shells for when Earl cannot decide between holes and craters.",
	"blaster+laser": "Switches between slugs and rock-cutter beams on its own. Earl claims he wired it.",
	"blaster+slow": "Freezes their boots in lunchbox stasis, then fills their shells with rivets.",
	"blaster+railgun": "Prints tiny time-warped needles faster than the breakroom coffee maker drips.",
	"blaster+annihilator": "Bolts ore-crusher slugs onto a rapid loader. Shreds thick shells like tin foil.",
	"blaster+relay": "Sharing is mandatory. Links nearby barrels to one overly eager trigger.",
	"mortar+mortar": "Drops a bomb that drops smaller bombs. Earl said 'more boom' and walked away.",
	"mortar+laser": "Superheated slag shells. Great for termites and accidental breakroom barbecues.",
	"mortar+slow": "Gravity is now a suggestion in Sector 4.",
	"mortar+railgun": "Drops pocket time-wells from down the hall. Please tape down loose mugs.",
	"mortar+annihilator": "Cracks heavy shells open loudly enough to rattle Earl's workshop door.",
	"mortar+relay": "Paints sneaky bugs with bright mining flares so every mortar can see them.",
	"laser+laser": "The longer it stares, the hotter it burns. Do not toast sandwiches with it.",
	"laser+slow": "A cozy glowing lunchbox dome that gently microwaves every pest inside.",
	"laser+railgun": "Draws one crisp glowing line through a whole hallway of bugs.",
	"laser+annihilator": "He asked for a bigger hole. I obliged.",
	"laser+relay": "Hands out thermal goggles and extra wattage to every turret on the deck.",
	"slow+slow": "Technically a miniature time-pit. Filed under 'hallway speed bump.'",
	"slow+railgun": "Warranty void before this turret was built.",
	"slow+annihilator": "Holds giant termites dead still so the big cannon cannot possibly miss.",
	"slow+relay": "Borrows spare seconds from passing bugs and mails them straight to your guns.",
	"railgun+railgun": "Punches straight through three termites and half of last Tuesday.",
	"railgun+annihilator": "Earl sketched a giant arrow and left. This voids warranties in four timelines.",
	"railgun+relay": "Tags big pests from across the shaft with a glowing 'SHOOT HERE' beacon.",
	"annihilator+annihilator": "Bolted two ore-breakers together. Test fire nudged Rock 42 by three millimeters.",
	"annihilator+relay": "Hands nearby guns depleted-ore rounds and an encouraging status chime.",
	"relay+relay": "Overclocked station router. Cuts upgrade costs and makes every turret feel seen.",
}

# --- All 10 Current Space Termite Field-Manual Quips ---
const ENEMY_FLAVOR: Dictionary = {
	"crawler": "Basic worker termite. Tiny, slow, soft—but they pour out of the shafts in tight carpets.",
	"rusher": "Winged swarmer termite buzzing on spilled espresso grounds. Fast, squishy, zero armor.",
	"brute": "Cork-headed soldier termite whose flat steel skull blocks narrow shafts like a walking hatch.",
	"blitzer": "Mirror-shelled silver ant tearing down the belt. Bounces lasers clean off its back.",
	"juggernaut": "Colossal Major soldier with a chrome-plated dome skull and ore-crusher jaws. Costs 5 lives on breach.",
	"colossus": "Overgrown mound-builder hauling vented ore-slag chimneys and regrowing armor fast. Pile on Lasers and Piercing.",
	"stalker": "Translucent tunnel nymph that swallowed a stasis spring and keeps flickering off the cameras. Push Range to Lv 2.",
	"mender": "Snouted termite farming glowing breakroom fungus on its back to patch its shell. Burn or shred it down.",
	"carrier": "Swollen brood matron stuffed like a pinata with Silver-Dashes and Zip-Wings. Bring splash damage.",
	"conduit": "Soldier with a bent intercom dish wedged into its snout, projecting a shield dome over nearby bugs. Snipe it first.",
	"stutter_hopper": "Trap-jaw ant that chewed a relay wire. Snaps itself forward, hiccups back, and lunges again.",
	"rust_belcher": "Exploding ant swollen with iron oxide. Pops on death into a dust cloud that toughens nearby bugs.",
	"thermos_hauler": "Honeypot ant that drank Earl's whole stasis thermos. Spills Trap-Skippers and leaves a half-health Time Echo.",
	"freezer_moth": "Ate a leaky cryo-valve. Rare pest that briefly frosts one nearby turret when damaged.",
	"rewind_beetle": "Wearing the breakroom wall clock upside down. Undoes recent damage unless slowed or frozen.",
	"scrap_barge_queen": "Armored weaver ant hauling three stitched drop pods. Dumps a fresh squad every quarter of its health.",
	"megala_moth": "The giant royal alate queen of Rock 42. Clip her 4 wings with First and Last to slow her and strip her armor, or focus Strongest on her body.",
	"megala_moth_wing": "One of the Megala-Moth's four stasis-charged wings. Breaking it slows the boss and weakens her armored core.",
}

# --- Asteroid Sector Maintenance Logs (Rock 42 Zones 1-5) ---
const LEVEL_LORE: Dictionary = {
	1: "LOG 01 // OUTER SURFACE. Termites breached outer airlock. Mechanic Earl requested wrench access. Safety door remains locked.",
	2: "LOG 02 // UTILITY DECKS. Pests entered breakroom and consumed Stasis Lunchbox. Hallway speed elevated. Tuna melt missing.",
	3: "LOG 03 // CRYO-COOLANT. Sub-zero air improves optical range (+8%). Workshop heater reduced to conserve turret power.",
	4: "LOG 04 // SMELTING TUNNELS. Pests ingested furnace slag (+8% HP). Petty-cash hopper opened (+$40). Defend central core.",
	5: "LOG 05 // PARADOX CORE. Ambient lunchbox runoff accelerated hive evolution (+15% HP, +10% salvage). Purge lower shaft.",
}

# --- 2-Beat Voiced Sector Opening Exchanges (Earl + H.E.L.P.E.R.) ---
const SECTOR_INTROS: Dictionary = {
	1: [
		{"id": "intro_s1_helper", "speaker": "helper", "text": "Sector one, Outer Surface. Termites breached the outer airlock. Workshop blast door locked for human safety."},
		{"id": "intro_s1_earl", "speaker": "earl", "text": "Hey, open the door, I've got my good wrench! Wait... did they head straight for the breakroom?"},
	],
	2: [
		{"id": "intro_s2_helper", "speaker": "helper", "text": "Sector two, Utility Decks. Pests entered the breakroom and consumed your Stasis Lunchbox. Corridor speed elevated."},
		{"id": "intro_s2_earl", "speaker": "earl", "text": "Wait, they ate my whole lunchbox?! Power coil and tuna melt? Alright, now it's personal!"},
	],
	3: [
		{"id": "intro_s3_helper", "speaker": "helper", "text": "Sector three, Cryo-Coolant. Sub-zero air improves turret optics by eight percent. Workshop heater disabled to conserve power."},
		{"id": "intro_s3_earl", "speaker": "earl", "text": "Brrr! Helper, turn the heater back on! I'm wearing a flannel shirt in here!"},
	],
	4: [
		{"id": "intro_s4_helper", "speaker": "helper", "text": "Sector four, Smelting Tunnels. Termites ingested furnace slag and gained extra armor. Petty-cash hopper opened."},
		{"id": "intro_s4_earl", "speaker": "earl", "text": "Great, fireproof bugs. Take the forty bucks out of the coffee jar and build something heavy!"},
	],
	5: [
		{"id": "intro_s5_earl", "speaker": "earl", "text": "Hold on... wiring my lunchbox into the main core supercharged the whole hive! Unplug it right now!"},
		{"id": "intro_s5_helper", "speaker": "helper", "text": "Negative, Earl. Core removal would halt instant turret fabrication. Recommending higher firepower instead."},
	],
}

# --- Meta-Research Workshop Notes ---
const RESEARCH_FLAVOR: Dictionary = {
	"rapid_cycling": "Workshop Note: Greased the ammo belts with leftover breakroom cooking spray.",
	"reinforced_shots": "Workshop Note: Heavier scrap slugs. We had to bolt the pads down twice.",
	"extended_optics": "Workshop Note: Taped Earl's spare binoculars onto the camera rig. Surprisingly sharp.",
	"efficient_manipulator": "Workshop Note: Stopped Earl from kicking the lunchbox core to reset cooldowns.",
	"hive_breaker": "Workshop Note: Bigger capacitor, louder hum, zero inspection stickers.",
}

# --- Reactive 2-Voice Intercom Banter Pools (Earl + H.E.L.P.E.R.) ---
# Every entry has a unique "id" matching res://assets/audio/vo/<id>.ogg.
const BANTER: Dictionary = {
	"rewind": [
		{"id": "rewind_helper_01", "speaker": "helper", "text": "Temporal rewind executed. Pests displaced backward along corridor."},
		{"id": "rewind_earl_01", "speaker": "earl", "text": "Hah! Sent 'em right back down the hall. Yeah, I basically invented that. Don't ask me how."},
		{"id": "rewind_earl_02", "speaker": "earl", "text": "Wait, did my coffee just un-drink itself? Helper, dial the lunchbox back a hair."},
	],
	"pause": [
		{"id": "pause_helper_01", "speaker": "helper", "text": "Stasis field active. Mold inhibition logic scaled to corridor pests."},
		{"id": "pause_earl_01", "speaker": "earl", "text": "Freeze 'em solid! See? Keeping that busted lunchbox was pure genius. Told ya."},
		{"id": "pause_helper_02", "speaker": "helper", "text": "Local time halted. Turret hardware excluded from pause."},
	],
	"haste": [
		{"id": "haste_helper_01", "speaker": "helper", "text": "Overclock active. Fabricator temperature exceeds human comfort limits."},
		{"id": "haste_earl_01", "speaker": "earl", "text": "Oh yeah, listen to those guns hum! That's the old Earl magic right there."},
		{"id": "haste_helper_02", "speaker": "helper", "text": "Attack speed increased. Coffee pot status: lukewarm."},
	],
	"ability_upgrade": [
		{"id": "ability_upgrade_helper_01", "speaker": "helper", "text": "Lunchbox core upgraded. Safety margin reduced by 42%."},
		{"id": "ability_upgrade_earl_01", "speaker": "earl", "text": "Uh, that hum got way louder. Is it supposed to smell like toasted tuna?"},
	],
	"rift_surge": [
		{"id": "rift_surge_helper_01", "speaker": "helper", "text": "Notice: lower-shaft termites absorbed ambient core runoff. Logging minor efficiency dip."},
		{"id": "rift_surge_earl_01", "speaker": "earl", "text": "Okay look, in my defense, I did NOT tell you to wire my lunchbox into the whole building!"},
		{"id": "rift_surge_helper_02", "speaker": "helper", "text": "Mutation tier increased. Note: tuna melt remains preserved inside lower hive."},
		{"id": "rift_surge_earl_02", "speaker": "earl", "text": "Wait, they're getting tougher AND faster? Uh... maybe don't mention my name on the safety report."},
	],
	"citadel_s1": [
		{"id": "citadel_s1_earl_01", "speaker": "earl", "text": "Whoa, the main building had pop-up guns?! Yeah, I totally remembered those were there."},
		{"id": "citadel_s1_helper_01", "speaker": "helper", "text": "Main Core defense turret online. Workshop blast door remains locked."},
	],
	"citadel_s2": [
		{"id": "citadel_s2_helper_01", "speaker": "helper", "text": "Main Core upgraded. Lunchbox coil output increased by 300%."},
		{"id": "citadel_s2_earl_01", "speaker": "earl", "text": "Hey, the lights just flickered and my wrench floated! That's... probably fine, right?"},
	],
	"citadel_s3": [
		{"id": "citadel_s3_helper_01", "speaker": "helper", "text": "Core overdrive maximum. Atomic disassembly confirmed. Recommending three additional units."},
		{"id": "citadel_s3_earl_01", "speaker": "earl", "text": "Helper, buddy, please do not erase Rock 42 from history just to get a 100% pest-free rating!"},
	],
	"surge": [
		{"id": "surge_helper_01", "speaker": "helper", "text": "Core pressure spike logged. Hull intact. Turret cycle rate reduced."},
		{"id": "surge_earl_01", "speaker": "earl", "text": "Whoops, that might've been the wire I bumped. Hit a time power to vent the pressure!"},
	],
	"combine": [
		{"id": "combine_earl_01", "speaker": "earl", "text": "Boom! Look at that thing! I drew two circles and an arrow on a napkin and look what I built!"},
		{"id": "combine_helper_01", "speaker": "helper", "text": "Blueprint fusion complete. Coffee stain interpreted as secondary cooling coil."},
		{"id": "combine_earl_02", "speaker": "earl", "text": "Yeah, I knew bolting those together would work. Pure blue-collar engineering. You're welcome."},
		{"id": "combine_helper_02", "speaker": "helper", "text": "Hybrid turret online. Napkin diagram scaled by 4,200%."},
	],
	"apex_t4": [
		{"id": "apex_t4_helper_01", "speaker": "helper", "text": "Tier-4 upgrade complete. Eye protection advised when viewing corridor monitor."},
		{"id": "apex_t4_earl_01", "speaker": "earl", "text": "Ooh, look how shiny that got! Honestly, I'm kind of a natural at this."},
	],
	"apex_t5": [
		{"id": "apex_t5_helper_01", "speaker": "helper", "text": "Tier-5 Apex online. Equipment warranty void prior to fabrication."},
		{"id": "apex_t5_earl_01", "speaker": "earl", "text": "Hahaha, YES! Look at that monster! ...Wait, is it humming through the floor? Don't touch it."},
	],
	"hive_charge": [
		{"id": "hive_charge_helper_01", "speaker": "helper", "text": "Core purge beam charging. Direct visual observation not advised."},
		{"id": "hive_charge_earl_01", "speaker": "earl", "text": "Uh, Helper? That beam is way bigger than what I sketched. Are we sure the rock holds?"},
	],
	"hive_fire": [
		{"id": "hive_fire_helper_01", "speaker": "helper", "text": "Nest struck. Structural status updated to charred."},
		{"id": "hive_fire_earl_01", "speaker": "earl", "text": "NAILED IT! First try! Okay, maybe third try, who's counting."},
	],
	"boss_wave": [
		{"id": "boss_wave_earl_01", "speaker": "earl", "text": "Uh-oh, huge bug coming down the belt! Stack Piercing guns, Slow bubbles, and hit Time Freeze!"},
		{"id": "boss_wave_helper_01", "speaker": "helper", "text": "Oversized pest in shaft. Heavy piercing rounds recommended."},
	],
	"cloak_wave": [
		{"id": "cloak_wave_earl_01", "speaker": "earl", "text": "Wait, why is the camera glitching? Those bugs ate a stasis spring! Upgrade Range to Lv 2!"},
		{"id": "cloak_wave_helper_01", "speaker": "helper", "text": "Cloaked pests detected. Use Lasers, Chrono Slow, Railguns, or Range Lv 2 optics."},
	],
	"exam_wave": [
		{"id": "exam_wave_helper_01", "speaker": "helper", "text": "High-density pest surge inbound. Verify splash coverage."},
		{"id": "exam_wave_earl_01", "speaker": "earl", "text": "Big crowd coming! Don't panic. Well, I'm panicking a little, you stay calm."},
	],
	"close_call": [
		{"id": "close_call_earl_01", "speaker": "earl", "text": "Whew! That bug almost chewed right through the breakroom door. Totally had it under control."},
		{"id": "close_call_helper_01", "speaker": "helper", "text": "Pest neutralized two meters from workshop door. Mop bucket undamaged."},
	],
	"leak": [
		{"id": "leak_helper_01", "speaker": "helper", "text": "Perimeter breach. One pest in main corridor. Shift remaining: 14 years."},
		{"id": "leak_earl_01", "speaker": "earl", "text": "Hey! One got past! Look, I didn't wire the aiming math, tighten up that choke point!"},
		{"id": "leak_earl_02", "speaker": "earl", "text": "Whoa, something just bumped the blast door! Did you leave a gap on that bend?"},
		{"id": "leak_earl_03", "speaker": "earl", "text": "Ow! My coffee mug rattled right off the desk! Plug that hole before they reach the breakroom!"},
		{"id": "leak_earl_04", "speaker": "earl", "text": "Okay, that one definitely bit a power cable. Keep 'em off the main door!"},
		{"id": "leak_earl_05", "speaker": "earl", "text": "Hey, I can hear scratching right outside the workshop! Throw another turret up there!"},
		{"id": "leak_earl_06", "speaker": "earl", "text": "Not good, not good! One slipped right through! Don't look at me, I'm locked in here!"},
		{"id": "leak_earl_07", "speaker": "earl", "text": "Well, there goes the hallway paint. Can we maybe shoot the ones near the base first?"},
		{"id": "leak_earl_08", "speaker": "earl", "text": "Yikes, that shook the whole locker! Hit Time Freeze or Rewind if they pile up!"},
		{"id": "leak_earl_09", "speaker": "earl", "text": "Uh, Helper? Tell me that thud wasn't a big one hitting the core."},
		{"id": "leak_earl_10", "speaker": "earl", "text": "Great, now there's chitin dust in my vents. Lock down that last corner!"},
		{"id": "leak_helper_02", "speaker": "helper", "text": "Hull impact logged. Breakroom microwave clock reset to blinking twelve."},
		{"id": "leak_helper_03", "speaker": "helper", "text": "Pest contacted main core shield. Adding paint touch-up to maintenance ticket."},
		{"id": "leak_helper_04", "speaker": "helper", "text": "Breach confirmed. Workshop safety bolts holding at ninety-two percent."},
	],
	"low_lives": [
		{"id": "low_lives_earl_01", "speaker": "earl", "text": "Alright, now I'm officially sweating! The blast door is starting to bend!"},
		{"id": "low_lives_earl_02", "speaker": "earl", "text": "Helper, bolt the second latch! We are running real thin on hull here!"},
		{"id": "low_lives_earl_03", "speaker": "earl", "text": "Okay, joke's over! Dump your cash into upgrades before they eat my workbench!"},
		{"id": "low_lives_earl_04", "speaker": "earl", "text": "We are one bad wave away from sharing the workshop with space bugs! Hit a time power!"},
		{"id": "low_lives_earl_05", "speaker": "earl", "text": "Do NOT let another one touch that door! My spare wrench is NOT going to stop a swarm!"},
		{"id": "low_lives_helper_01", "speaker": "helper", "text": "Warning: core integrity critical. Recommend immediate deployment of remaining funds."},
		{"id": "low_lives_helper_02", "speaker": "helper", "text": "Hull threshold low. Sealing emergency snack locker until corridor clears."},
	],
	"mid_wave": [
		{"id": "mid_wave_earl_01", "speaker": "earl", "text": "Man, listen to those turrets go. Beats listening to the ore crusher rattle all afternoon."},
		{"id": "mid_wave_earl_02", "speaker": "earl", "text": "Wait, did that bug just glow blue? Better not be from my lunchbox."},
		{"id": "mid_wave_earl_03", "speaker": "earl", "text": "Hold steady! Looks like the choke point is doing the heavy lifting."},
		{"id": "mid_wave_earl_04", "speaker": "earl", "text": "I swear these bugs are getting weirder every ten minutes. Somebody check the air filter."},
		{"id": "mid_wave_earl_05", "speaker": "earl", "text": "Ooh, clean shot! See? Good placement beats expensive hardware every time."},
		{"id": "mid_wave_earl_06", "speaker": "earl", "text": "Just found half a stale donut behind the console. Morale on Rock 42 is officially back up."},
		{"id": "mid_wave_earl_07", "speaker": "earl", "text": "Keep an eye on that back bend. Those sneaky ones love cutting the corner."},
		{"id": "mid_wave_earl_08", "speaker": "earl", "text": "If we survive this shift, I'm putting in for a raise. And a heavier lock on the fridge."},
		{"id": "mid_wave_earl_09", "speaker": "earl", "text": "Ha, chew on that! Nothing says keep out like industrial mining hardware."},
		{"id": "mid_wave_earl_10", "speaker": "earl", "text": "Wait a second... did the wall clock just tick backward? Never mind, keep shooting."},
		{"id": "mid_wave_earl_11", "speaker": "earl", "text": "Got spare cash sitting there? Fuse a couple turrets and let's see what happens."},
		{"id": "mid_wave_earl_12", "speaker": "earl", "text": "From the security cam this almost looks easy. Glad I'm not out there with a broom."},
		{"id": "mid_wave_earl_13", "speaker": "earl", "text": "Whoa, nice volley! Helper, make sure you write my name at the top of this shift log."},
		{"id": "mid_wave_earl_14", "speaker": "earl", "text": "Smells like ozone and burnt toast in here. Pretty sure that means the guns are warmed up."},
		{"id": "mid_wave_helper_01", "speaker": "helper", "text": "Turret ammunition reserves nominal. Corridor sweep continuing on schedule."},
		{"id": "mid_wave_helper_02", "speaker": "helper", "text": "Mid-wave telemetry check: ambient lunchbox runoff remains within acceptable limits."},
		{"id": "mid_wave_helper_03", "speaker": "helper", "text": "Pest count decreasing steadily. Breakroom coffee temperature remains disappointing."},
		{"id": "mid_wave_helper_04", "speaker": "helper", "text": "Fabrication drones standing by. Additional turret blueprints welcome anytime."},
	],
	"wave_clear": [
		{"id": "wave_clear_earl_01", "speaker": "earl", "text": "Boom, shaft's clear! Grab a breather and spend that salvage."},
		{"id": "wave_clear_earl_02", "speaker": "earl", "text": "Not a scratch on the door! Yeah, we're getting pretty good at this."},
		{"id": "wave_clear_earl_03", "speaker": "earl", "text": "Alright, swept 'em clean. Check what's coming next before you hit start."},
		{"id": "wave_clear_earl_04", "speaker": "earl", "text": "Easy money! Go upgrade something loud before the next bunch shows up."},
		{"id": "wave_clear_earl_05", "speaker": "earl", "text": "Ha! Another wave down. Think my tuna melt is still warm out there?"},
		{"id": "wave_clear_earl_06", "speaker": "earl", "text": "Clean sweep! Told you bolting mining gear to the floor was a smart call."},
		{"id": "wave_clear_earl_07", "speaker": "earl", "text": "Nice work! Keep stacking upgrades—these tunnels only get nastier."},
		{"id": "wave_clear_earl_08", "speaker": "earl", "text": "Whew, quiet again. Enjoy it for five seconds while the next swarm lines up."},
		{"id": "wave_clear_helper_01", "speaker": "helper", "text": "Wave neutralized. Salvage credits deposited. Recommend checking next wave briefing."},
		{"id": "wave_clear_helper_02", "speaker": "helper", "text": "Corridor clear. Zero structural complaints logged by workshop intercom."},
		{"id": "wave_clear_helper_03", "speaker": "helper", "text": "Sector sweep complete. Preparing fabricators for next deployment."},
	],
	"sell": [
		{"id": "sell_helper_01", "speaker": "helper", "text": "Turret recycled. 75% scrap recovered. Napkin diagram archived."},
		{"id": "sell_earl_01", "speaker": "earl", "text": "Okay yeah, maybe that spot wasn't my best idea. Scrap it and put something louder there."},
	],
	"refinery": [
		{"id": "refinery_helper_01", "speaker": "helper", "text": "Ore Refinery online. Salvage output active during combat waves only."},
		{"id": "refinery_earl_01", "speaker": "earl", "text": "Nice, passive ore cash! Upgrade Refinery Tech in the right panel once you've got spare change."},
	],
	"refinery_tech": [
		{"id": "refinery_tech_helper_01", "speaker": "helper", "text": "Refinery Tech upgraded. Output logged as compound interest."},
		{"id": "refinery_tech_earl_01", "speaker": "earl", "text": "Now we're talking! Look at that salvage roll in. Told you I was good with budgets."},
	],
	# --- Phase 3: Once-Per-Run First-Appearance Enemy, Boss & Absurd-Combo Radio Popups ---
	"first_stutter_hopper": [
		{"id": "first_stutter_hopper_earl_01", "speaker": "earl", "text": "Whoa, did that trap-jaw ant just snap itself forward and backward? Yeah, my spare relay wire is gone."},
	],
	"first_rust_belcher": [
		{"id": "first_rust_belcher_helper_01", "speaker": "helper", "text": "Classification note: exploding ant, not a termite. Detonation coats nearby bugs in armor dust."},
	],
	"first_thermos_hauler": [
		{"id": "first_thermos_hauler_earl_01", "speaker": "earl", "text": "Hey, that honeypot ant drank my whole stasis thermos! Drop it before it spits out a second copy!"},
	],
	"first_freezer_moth": [
		{"id": "first_freezer_moth_helper_01", "speaker": "helper", "text": "Cryo-valve pest in sector. Localized turret frost risk. Snipe from range or trigger Overclock."},
	],
	"first_rewind_beetle": [
		{"id": "first_rewind_beetle_earl_01", "speaker": "earl", "text": "Wait, is that beetle wearing the breakroom wall clock?! Hit it with Slow before it rewinds our hits!"},
	],
	"first_scrap_barge_queen": [
		{"id": "first_scrap_barge_queen_helper_01", "speaker": "helper", "text": "Heavy weaver ant logged. Three stitched drop pods attached. Hull damage releases reinforcements."},
	],
	"first_megala_moth": [
		{"id": "first_megala_moth_earl_01", "speaker": "earl", "text": "Oh boy, that's the Megala-Moth! Set First for front wings, Last for rear wings, Strongest for the body!"},
	],
	"absurd_combo_railgun": [
		{"id": "absurd_combo_railgun_earl_01", "speaker": "earl", "text": "I just drew a long arrow on a greasy napkin. Helper, why is the hallway humming like a microwave?"},
	],
	"absurd_combo_mortar": [
		{"id": "absurd_combo_mortar_helper_01", "speaker": "helper", "text": "Parcel launcher modified per sketch. Local gravity now classified as optional."},
	],
	"absurd_combo_annihilator": [
		{"id": "absurd_combo_annihilator_earl_01", "speaker": "earl", "text": "Did the asteroid just shift three millimeters? ...I mean, yeah! Calculated recoil! Totally meant to do that."},
	],
	# --- Snappy Tower-Placement Barks (StarCraft-style Earl unit responses) ---
	"build_blaster": [
		{"id": "build_blaster_01", "speaker": "earl", "text": "Blaster bolted down! Classic asteroid rock-chipper."},
		{"id": "build_blaster_02", "speaker": "earl", "text": "Two barrels, zero fancy math. Let 'em rip!"},
	],
	"build_mortar": [
		{"id": "build_mortar_01", "speaker": "earl", "text": "Parcel cannon's live! Special delivery for the swarm."},
		{"id": "build_mortar_02", "speaker": "earl", "text": "Short-range freight launcher online. Mind the blast radius."},
	],
	"build_laser": [
		{"id": "build_laser_01", "speaker": "earl", "text": "Mining laser's hot! Do not stare straight into the beam."},
		{"id": "build_laser_02", "speaker": "earl", "text": "Cranked the rock-cutter past safety limits. Burns through cloaked bugs too!"},
	],
	"build_slow": [
		{"id": "build_slow_01", "speaker": "earl", "text": "Lunchbox cooler's humming! That'll slow 'em down."},
		{"id": "build_slow_02", "speaker": "earl", "text": "Scaled-up stasis coil online. Keeps pests and sandwiches fresh!"},
	],
	"build_railgun": [
		{"id": "build_railgun_01", "speaker": "earl", "text": "Mail rail's charged! Stand clear of the hallway."},
		{"id": "build_railgun_02", "speaker": "earl", "text": "Express railgun ready. Hits so hard their front half arrives tomorrow."},
	],
	"build_annihilator": [
		{"id": "build_annihilator_01", "speaker": "earl", "text": "Heavy MAC cannon bolted down! Mind your fillings."},
		{"id": "build_annihilator_02", "speaker": "earl", "text": "Mach-twenty parcel launcher online. Point it at the big ugly ones."},
	],
	"build_relay": [
		{"id": "build_relay_01", "speaker": "earl", "text": "Intercom hub's live! Sharing aim math with nearby turrets."},
		{"id": "build_relay_02", "speaker": "earl", "text": "Command Relay online. Push Range to level two and everybody sees cloaked bugs!"},
	],
}

static var _banter_decks: Dictionary = {}
static var _banter_last_id: Dictionary = {}


static func get_tower_flavor(tower_type: String) -> String:
	return str(TOWER_FLAVOR.get(tower_type, "Jury-rigged Rock 42 hardware (warranty expired)."))


static func get_enemy_flavor(enemy_type: String) -> String:
	return str(ENEMY_FLAVOR.get(enemy_type, "Unregistered Rock 42 space termite."))


static func get_level_lore(level_id: int) -> String:
	return str(LEVEL_LORE.get(level_id, "Uncharted Rock 42 mining sector. Bring extra fuses."))


static func get_research_flavor(node_key: String) -> String:
	return str(RESEARCH_FLAVOR.get(node_key, "Workshop Note: Passed two out of five safety checks."))


static func pick_banter(category: String) -> Dictionary:
	var pool: Array = BANTER.get(category, [])
	if pool.is_empty():
		return {}
	var deck: Array = _banter_decks.get(category, [])
	if deck.is_empty():
		for i in range(pool.size()):
			deck.append(i)
		if deck.size() > 1:
			deck.shuffle()
			var prev_id: String = str(_banter_last_id.get(category, ""))
			if prev_id != "" and str(pool[int(deck[0])].get("id", "")) == prev_id:
				var first_idx: int = int(deck[0])
				deck[0] = deck[deck.size() - 1]
				deck[deck.size() - 1] = first_idx
		_banter_decks[category] = deck
	var idx: int = int(deck.pop_front())
	var item: Dictionary = pool[idx]
	var vo_id: String = str(item.get("id", ""))
	_banter_last_id[category] = vo_id
	var spk_key: String = str(item.get("speaker", "earl"))
	var spk: Dictionary = SPEAKERS.get(spk_key, SPEAKERS["earl"])
	return {
		"id": vo_id,
		"speaker": spk_key,
		"tag": str(spk["tag"]),
		"color": spk["color"],
		"text": str(item.get("text", "")),
	}


static func get_sector_intro(level_id: int) -> Array:
	return SECTOR_INTROS.get(level_id, SECTOR_INTROS[1])


static func get_end_of_run_review(outcome: String, m: Object) -> Dictionary:
	var rew: int = int(m.stats["powers_used"].get("rewind", 0))
	var pau: int = int(m.stats["powers_used"].get("pause", 0))
	var has: int = int(m.stats["powers_used"].get("haste", 0))
	var c_stage: int = int(m.citadel_stage)
	if outcome == "won":
		if bool(m.stats.get("cold_lunch_awarded", false)):
			return {
				"badge": "ACHIEVEMENT UNLOCKED: COLD LUNCH",
				"note": "EARL: Wait, we beat all 40 waves without touching my lunchbox—so why were the bugs still glowing?\nH.E.L.P.E.R.: Main fabricator core wired to stasis coil at shift start. Surplus runoff vented down waste chute. Tuna melt remains fresh.",
				"vo_beats": [
					{"id": "end_cold_lunch_earl", "speaker": "earl"},
					{"id": "end_cold_lunch_helper", "speaker": "helper"},
				],
			}
		if c_stage >= 3:
			return {
				"badge": "100% PEST-FREE TIMELINE",
				"note": "H.E.L.P.E.R.: Core overdrive maximum. Sector cleared. Workshop door remains locked.",
				"vo_beats": [{"id": "end_victory_overdrive_helper", "speaker": "helper"}],
			}
		if m.lives >= Balance.PLAYER_STARTING_LIVES:
			return {
				"badge": "SPOTLESS SHIFT ON ROCK 42",
				"note": "EARL: 40 waves, zero leaks! I knew my napkin plans were gold. Ready for Endless?",
				"vo_beats": [{"id": "end_victory_spotless_earl", "speaker": "earl"}],
			}
		return {
			"badge": "SECTOR CLEARED - ENDLESS UNLOCKED",
			"note": "EARL: We held the shaft! Tap Continue Endless if you want to see how weird these bugs get.",
			"vo_beats": [{"id": "end_victory_standard_earl", "speaker": "earl"}],
		}
	if m.wave_number >= 60:
		return {
			"badge": "LEGENDARY OVERTIME (WAVE %d)" % m.wave_number,
			"note": "H.E.L.P.E.R.: Wave %d logged. Emergency coffee reserve depleted." % m.wave_number,
			"vo_beats": [{"id": "end_defeat_w60_helper", "speaker": "helper"}],
		}
	if c_stage >= 3:
		return {
			"badge": "OVERCLOCKED MAIN CORE (WAVE %d)" % m.wave_number,
			"note": "EARL: Okay, maybe we overdid it with the lunchbox, but Wave %d was awesome." % m.wave_number,
			"vo_beats": [{"id": "end_defeat_overclock_earl", "speaker": "earl"}],
		}
	if m.wave_number == 10:
		return {
			"badge": "FLATTENED BY A DOZER-BUG",
			"note": "EARL: My bad, forgot to mention the huge armored ones! Stack Piercing, Slow, and Time Freeze.",
			"vo_beats": [{"id": "end_defeat_w10_earl", "speaker": "earl"}],
		}
	if m.wave_number == 11:
		return {
			"badge": "MISSED THE FLICKER-BUGS",
			"note": "EARL: Sorry, those cloaked termites glitched right past my monitor. Push Range to Lv 2 or use Lasers and Slow!",
			"vo_beats": [{"id": "end_defeat_w11_earl", "speaker": "earl"}],
		}
	if (rew + pau + has) >= 8:
		return {
			"badge": "CERTIFIED LUNCHBOX PHYSICIST",
			"note": "H.E.L.P.E.R.: %d time powers logged. Breakroom wall clock no longer linear." % (rew + pau + has),
			"vo_beats": [{"id": "end_defeat_time_helper", "speaker": "helper"}],
		}
	return {
		"badge": "MINOR WORKPLACE SETBACK (WAVE %d)" % m.wave_number,
		"note": "EARL: Hey, don't look at me, I only drew the sketch. You kept your Research, so tune up and run it back!",
		"vo_beats": [{"id": "end_defeat_generic_earl", "speaker": "earl"}],
	}
