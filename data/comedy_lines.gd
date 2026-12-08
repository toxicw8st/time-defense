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

# --- Meta-Research Workshop Notes ---
const RESEARCH_FLAVOR: Dictionary = {
	"rapid_cycling": "Workshop Note: Greased the ammo belts with leftover breakroom cooking spray.",
	"reinforced_shots": "Workshop Note: Heavier scrap slugs. We had to bolt the pads down twice.",
	"extended_optics": "Workshop Note: Taped Earl's spare binoculars onto the camera rig. Surprisingly sharp.",
	"efficient_manipulator": "Workshop Note: Stopped Earl from kicking the lunchbox core to reset cooldowns.",
	"hive_breaker": "Workshop Note: Bigger capacitor, louder hum, zero inspection stickers.",
}

# --- Reactive 2-Voice Intercom Banter Pools (Earl + H.E.L.P.E.R.) ---
const BANTER: Dictionary = {
	"rewind": [
		{"speaker": "helper", "text": "Temporal rewind executed. Pests displaced backward along corridor."},
		{"speaker": "earl", "text": "Hah! Sent 'em right back down the hall. Yeah, I basically invented that. Don't ask me how."},
		{"speaker": "earl", "text": "Wait, did my coffee just un-drink itself? Helper, dial the lunchbox back a hair."},
	],
	"pause": [
		{"speaker": "helper", "text": "Stasis field active. Mold inhibition logic scaled to corridor pests."},
		{"speaker": "earl", "text": "Freeze 'em solid! See? Keeping that busted lunchbox was pure genius. Told ya."},
		{"speaker": "helper", "text": "Local time halted. Turret hardware excluded from pause."},
	],
	"haste": [
		{"speaker": "helper", "text": "Overclock active. Fabricator temperature exceeds human comfort limits."},
		{"speaker": "earl", "text": "Oh yeah, listen to those guns hum! That's the old Earl magic right there."},
		{"speaker": "helper", "text": "Attack speed increased. Coffee pot status: lukewarm."},
	],
	"ability_upgrade": [
		{"speaker": "helper", "text": "Lunchbox core upgraded. Safety margin reduced by 42%."},
		{"speaker": "earl", "text": "Uh, that hum got way louder. Is it supposed to smell like toasted tuna?"},
	],
	"rift_surge": [
		{"speaker": "helper", "text": "Notice: lower-shaft termites absorbed ambient core runoff. Logging minor efficiency dip."},
		{"speaker": "earl", "text": "Okay look, in my defense, I did NOT tell you to wire my lunchbox into the whole building!"},
		{"speaker": "helper", "text": "Mutation tier increased. Note: tuna melt remains preserved inside lower hive."},
		{"speaker": "earl", "text": "Wait, they're getting tougher AND faster? Uh... maybe don't mention my name on the safety report."},
	],
	"citadel_s1": [
		{"speaker": "earl", "text": "Whoa, the main building had pop-up guns?! Yeah, I totally remembered those were there."},
		{"speaker": "helper", "text": "Main Core defense turret online. Workshop blast door remains locked."},
	],
	"citadel_s2": [
		{"speaker": "helper", "text": "Main Core upgraded. Lunchbox coil output increased by 300%."},
		{"speaker": "earl", "text": "Hey, the lights just flickered and my wrench floated! That's... probably fine, right?"},
	],
	"citadel_s3": [
		{"speaker": "helper", "text": "Core overdrive maximum. Atomic disassembly confirmed. Recommending three additional units."},
		{"speaker": "earl", "text": "Helper, buddy, please do not erase Rock 42 from history just to get a 100% pest-free rating!"},
	],
	"surge": [
		{"speaker": "helper", "text": "Core pressure spike logged. Hull intact. Turret cycle rate reduced."},
		{"speaker": "earl", "text": "Whoops, that might've been the wire I bumped. Hit a time power to vent the pressure!"},
	],
	"combine": [
		{"speaker": "earl", "text": "Boom! Look at that thing! I drew two circles and an arrow on a napkin and look what I built!"},
		{"speaker": "helper", "text": "Blueprint fusion complete. Coffee stain interpreted as secondary cooling coil."},
		{"speaker": "earl", "text": "Yeah, I knew bolting those together would work. Pure blue-collar engineering. You're welcome."},
		{"speaker": "helper", "text": "Hybrid turret online. Napkin diagram scaled by 4,200%."},
	],
	"apex_t4": [
		{"speaker": "helper", "text": "Tier-4 upgrade complete. Eye protection advised when viewing corridor monitor."},
		{"speaker": "earl", "text": "Ooh, look how shiny that got! Honestly, I'm kind of a natural at this."},
	],
	"apex_t5": [
		{"speaker": "helper", "text": "Tier-5 Apex online. Equipment warranty void prior to fabrication."},
		{"speaker": "earl", "text": "Hahaha, YES! Look at that monster! ...Wait, is it humming through the floor? Don't touch it."},
	],
	"hive_charge": [
		{"speaker": "helper", "text": "Core purge beam charging. Direct visual observation not advised."},
		{"speaker": "earl", "text": "Uh, Helper? That beam is way bigger than what I sketched. Are we sure the rock holds?"},
	],
	"hive_fire": [
		{"speaker": "helper", "text": "Nest struck. Structural status updated to charred."},
		{"speaker": "earl", "text": "NAILED IT! First try! Okay, maybe third try, who's counting."},
	],
	"boss_wave": [
		{"speaker": "earl", "text": "Uh-oh, huge bug coming down the belt! Stack Piercing guns, Slow bubbles, and hit Time Freeze!"},
		{"speaker": "helper", "text": "Oversized pest in shaft. Heavy piercing rounds recommended."},
	],
	"cloak_wave": [
		{"speaker": "earl", "text": "Wait, why is the camera glitching? Those bugs ate a stasis spring! Upgrade Range to Lv 2!"},
		{"speaker": "helper", "text": "Cloaked pests detected. Use Lasers, Chrono Slow, Railguns, or Range Lv 2 optics."},
	],
	"exam_wave": [
		{"speaker": "helper", "text": "High-density pest surge inbound. Verify splash coverage."},
		{"speaker": "earl", "text": "Big crowd coming! Don't panic. Well, I'm panicking a little, you stay calm."},
	],
	"close_call": [
		{"speaker": "earl", "text": "Whew! That bug almost chewed right through the breakroom door. Totally had it under control."},
		{"speaker": "helper", "text": "Pest neutralized two meters from workshop door. Mop bucket undamaged."},
	],
	"leak": [
		{"speaker": "helper", "text": "Perimeter breach. One pest in main corridor. Shift remaining: 14 years."},
		{"speaker": "earl", "text": "Hey! One got past! Look, I didn't wire the aiming math, tighten up that choke point!"},
	],
	"sell": [
		{"speaker": "helper", "text": "Turret recycled. 75% scrap recovered. Napkin diagram archived."},
		{"speaker": "earl", "text": "Okay yeah, maybe that spot wasn't my best idea. Scrap it and put something louder there."},
	],
	"refinery": [
		{"speaker": "helper", "text": "Ore Refinery online. Salvage output active during combat waves only."},
		{"speaker": "earl", "text": "Nice, passive ore cash! Upgrade Refinery Tech in the right panel once you've got spare change."},
	],
	"refinery_tech": [
		{"speaker": "helper", "text": "Refinery Tech upgraded. Output logged as compound interest."},
		{"speaker": "earl", "text": "Now we're talking! Look at that salvage roll in. Told you I was good with budgets."},
	],
	# --- Phase 3: Once-Per-Run First-Appearance Enemy, Boss & Absurd-Combo Radio Popups ---
	"first_stutter_hopper": [
		{"speaker": "earl", "text": "Whoa, did that trap-jaw ant just snap itself forward and backward? Yeah, my spare relay wire is gone."},
	],
	"first_rust_belcher": [
		{"speaker": "helper", "text": "Classification note: exploding ant, not a termite. Detonation coats nearby bugs in armor dust."},
	],
	"first_thermos_hauler": [
		{"speaker": "earl", "text": "Hey, that honeypot ant drank my whole stasis thermos! Drop it before it spits out a second copy!"},
	],
	"first_freezer_moth": [
		{"speaker": "helper", "text": "Cryo-valve pest in sector. Localized turret frost risk. Snipe from range or trigger Overclock."},
	],
	"first_rewind_beetle": [
		{"speaker": "earl", "text": "Wait, is that beetle wearing the breakroom wall clock?! Hit it with Slow before it rewinds our hits!"},
	],
	"first_scrap_barge_queen": [
		{"speaker": "helper", "text": "Heavy weaver ant logged. Three stitched drop pods attached. Hull damage releases reinforcements."},
	],
	"first_megala_moth": [
		{"speaker": "earl", "text": "Oh boy, that's the Megala-Moth! Set First for front wings, Last for rear wings, Strongest for the body!"},
	],
	"absurd_combo_railgun": [
		{"speaker": "earl", "text": "I just drew a long arrow on a greasy napkin. Helper, why is the hallway humming like a microwave?"},
	],
	"absurd_combo_mortar": [
		{"speaker": "helper", "text": "Parcel launcher modified per sketch. Local gravity now classified as optional."},
	],
	"absurd_combo_annihilator": [
		{"speaker": "earl", "text": "Did the asteroid just shift three millimeters? ...I mean, yeah! Calculated recoil! Totally meant to do that."},
	],
}

static var _banter_cursors: Dictionary = {}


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
	var idx: int = int(_banter_cursors.get(category, 0)) % pool.size()
	_banter_cursors[category] = (idx + 1) % pool.size()
	var item: Dictionary = pool[idx]
	var spk_key: String = str(item.get("speaker", "earl"))
	var spk: Dictionary = SPEAKERS.get(spk_key, SPEAKERS["earl"])
	return {
		"speaker": spk_key,
		"tag": str(spk["tag"]),
		"color": spk["color"],
		"text": str(item.get("text", "")),
	}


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
			}
		if c_stage >= 3:
			return {
				"badge": "100% PEST-FREE TIMELINE",
				"note": "H.E.L.P.E.R.: Core overdrive maximum. Sector cleared. Workshop door remains locked.",
			}
		if m.lives >= Balance.PLAYER_STARTING_LIVES:
			return {
				"badge": "SPOTLESS SHIFT ON ROCK 42",
				"note": "EARL: 40 waves, zero leaks! I knew my napkin plans were gold. Ready for Endless?",
			}
		return {
			"badge": "SECTOR CLEARED - ENDLESS UNLOCKED",
			"note": "EARL: We held the shaft! Tap Continue Endless if you want to see how weird these bugs get.",
		}
	if m.wave_number >= 60:
		return {
			"badge": "LEGENDARY OVERTIME (WAVE %d)" % m.wave_number,
			"note": "H.E.L.P.E.R.: Wave %d logged. Emergency coffee reserve depleted." % m.wave_number,
		}
	if c_stage >= 3:
		return {
			"badge": "OVERCLOCKED MAIN CORE (WAVE %d)" % m.wave_number,
			"note": "EARL: Okay, maybe we overdid it with the lunchbox, but Wave %d was awesome." % m.wave_number,
		}
	if m.wave_number == 10:
		return {
			"badge": "FLATTENED BY A DOZER-BUG",
			"note": "EARL: My bad, forgot to mention the huge armored ones! Stack Piercing, Slow, and Time Freeze.",
		}
	if m.wave_number == 11:
		return {
			"badge": "MISSED THE FLICKER-BUGS",
			"note": "EARL: Sorry, those cloaked termites glitched right past my monitor. Push Range to Lv 2 or use Lasers and Slow!",
		}
	if (rew + pau + has) >= 8:
		return {
			"badge": "CERTIFIED LUNCHBOX PHYSICIST",
			"note": "H.E.L.P.E.R.: %d time powers logged. Breakroom wall clock no longer linear." % (rew + pau + has),
		}
	return {
		"badge": "MINOR WORKPLACE SETBACK (WAVE %d)" % m.wave_number,
		"note": "EARL: Hey, don't look at me, I only drew the sketch. You kept your Research, so tune up and run it back!",
	}
