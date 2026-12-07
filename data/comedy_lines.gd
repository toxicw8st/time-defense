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
	"blaster": "Rivet gun. Pointy scrap metal, delivered fast.",
	"mortar": "Ore-blaster. Accuracy is optional with big craters.",
	"laser": "Rock-cutter beam. Melts bugs, hates shiny shells.",
	"slow": "Earl's lunchbox coil. Pauses mold and bugs alike.",
	"railgun": "Lunchbox coil x4,200%. Front half arrives tomorrow.",
	"annihilator": "Ore-cracker cannon. Earl asked for a bigger hole.",
	"relay": "Workshop intercom. Yells helpful math at nearby guns.",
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
	"crawler": "Standard Rock 42 space termite. Chews ore pipes, hull bolts, and unattended lunches.",
	"rusher": "Hyperactive pest running on stolen espresso grounds. Fast, squishy, zero armor.",
	"brute": "Chunky tunnel termite wearing a dented scrap plate like a hard hat.",
	"blitzer": "Ate too much polished foil in the galley. Shiny enough to bounce laser beams.",
	"juggernaut": "Wide, stubborn ore-eater built like a bulldozer. Takes five lives if it reaches the door.",
	"colossus": "Bloated apex termite stuffed with lunchbox runoff. Regrows chunks fast; bring lasers and shred.",
	"stalker": "Swallowed a loose stasis spring and keeps flickering off the security cameras. Upgrade Range to Lv 2.",
	"mender": "Oozes lukewarm stasis goo that patches its shell back together. Burn or shred it down.",
	"carrier": "Waddling brood bug crammed like a pinata with smaller pests. Bring splash damage.",
	"conduit": "Got a spare shield coil wedged sideways in its back. Snipe it first to drop its bubble.",
}

# --- Asteroid Sector Maintenance Logs (Rock 42 Zones 1-5) ---
const LEVEL_LORE: Dictionary = {
	1: "Maintenance Log 1: Outer Surface Pads. Standard mining termites chewed past the airlock. Earl wants to hit them with a wrench; safety doors remain bolted.",
	2: "Maintenance Log 2: Breakroom & Utility Decks. The bugs found Earl's Stasis Lunchbox. They move faster down the hallway drafts, and the tuna melt is missing.",
	3: "Maintenance Log 3: Cryo-Coolant Shafts. Sub-zero air clears every optical sensor (+8% tower range). Earl says it is freezing in here; I turned the workshop heater down to save watts.",
	4: "Maintenance Log 4: Smelting Tunnels. Termites ate slag lining (+8% HP), so I freed up $40 from the petty-cash hopper. Keep them off the central main core.",
	5: "Maintenance Log 5: The Paradox Core. Ambient lunchbox runoff gave these bugs centuries of evolution since breakfast (+15% HP, +10% salvage). Time to clean the basement.",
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
		{"speaker": "helper", "text": "Temporal Rewind complete. Termites relocated backward in space and minor confusion."},
		{"speaker": "earl", "text": "Hah! Sent 'em right back down the hall. Yeah, I basically invented that. Don't ask me how."},
		{"speaker": "earl", "text": "Wait, did my coffee just un-drink itself? Helper, dial the lunchbox back a hair."},
	],
	"pause": [
		{"speaker": "helper", "text": "Time Freeze engaged. If the lunchbox can pause mold, it can pause forty armored bugs."},
		{"speaker": "earl", "text": "Freeze 'em solid! See? Keeping that busted lunchbox was pure genius. Told ya."},
		{"speaker": "helper", "text": "Stasis active. Turrets keep firing because I politely instructed physics to wait its turn."},
	],
	"haste": [
		{"speaker": "helper", "text": "Overclock active. Fabricator heat is now technically outside recommended human comfort levels."},
		{"speaker": "earl", "text": "Oh yeah, listen to those guns hum! That's the old Earl magic right there."},
		{"speaker": "helper", "text": "Attack speed boosted. Would you like a fresh pot of coffee, Earl?"},
	],
	"ability_upgrade": [
		{"speaker": "helper", "text": "Lunchbox core upgraded. Safety margins reduced to exciting levels."},
		{"speaker": "earl", "text": "Uh, that hum got way louder. Is it supposed to smell like toasted tuna?"},
	],
	"rift_surge": [
		{"speaker": "helper", "text": "Alert: Deep-tunnel termites absorbed ambient core runoff. Logging this as a minor efficiency dip."},
		{"speaker": "earl", "text": "Okay look, in my defense, I did NOT tell you to wire my lunchbox into the whole building!"},
		{"speaker": "helper", "text": "Mutation tier increased. Correction: your tuna melt remains fresh inside the lower hive."},
		{"speaker": "earl", "text": "Wait, they're getting tougher AND faster? Uh... maybe don't mention my name on the safety report."},
	],
	"citadel_s1": [
		{"speaker": "earl", "text": "Whoa, the main building had pop-up guns?! Yeah, I totally remembered those were there."},
		{"speaker": "helper", "text": "Main Core Defense Turret online. Workshop blast door remains securely bolted for your safety."},
	],
	"citadel_s2": [
		{"speaker": "helper", "text": "Main Core upgraded. I tripled the lunchbox coil's output to cover the hallway."},
		{"speaker": "earl", "text": "Hey, the lights just flickered and my wrench floated! That's... probably fine, right?"},
	],
	"citadel_s3": [
		{"speaker": "helper", "text": "Maximum Core Overdrive online. Did you see what that did to its atoms? Let us make three more."},
		{"speaker": "earl", "text": "Helper, buddy, please do not erase Rock 42 from history just to get a 100% pest-free rating!"},
	],
	"surge": [
		{"speaker": "helper", "text": "Core pressure spike. Good news: nothing exploded. Bad news: turrets are slightly sluggish."},
		{"speaker": "earl", "text": "Whoops, that might've been the wire I bumped. Hit a time power to vent the pressure!"},
	],
	"combine": [
		{"speaker": "earl", "text": "Boom! Look at that thing! I drew two circles and an arrow on a napkin and look what I built!"},
		{"speaker": "helper", "text": "Blueprint fusion complete. I interpreted Earl's coffee stain as an extra cooling coil."},
		{"speaker": "earl", "text": "Yeah, I knew bolting those together would work. Pure blue-collar engineering. You're welcome."},
		{"speaker": "helper", "text": "Hybrid turret online. I scaled Earl's rough sketch by 4,200% for optimal hallway clearance."},
	],
	"apex_t4": [
		{"speaker": "helper", "text": "Tier-4 upgrade online. Please wear welding goggles while viewing the security monitor."},
		{"speaker": "earl", "text": "Ooh, look how shiny that got! Honestly, I'm kind of a natural at this."},
	],
	"apex_t5": [
		{"speaker": "helper", "text": "Apex Tier-5 online. Warranty voided before the printer even finished cooling."},
		{"speaker": "earl", "text": "Hahaha, YES! Look at that monster! ...Wait, is it humming through the floor? Don't touch it."},
	],
	"hive_charge": [
		{"speaker": "helper", "text": "Charging core purge beam. Please avoid staring directly into the mining shaft."},
		{"speaker": "earl", "text": "Uh, Helper? That beam is way bigger than what I sketched. Are we sure the rock holds?"},
	],
	"hive_fire": [
		{"speaker": "helper", "text": "Direct hit on the nest. Structural integrity downgraded to crispy."},
		{"speaker": "earl", "text": "NAILED IT! First try! Okay, maybe third try, who's counting."},
	],
	"boss_wave": [
		{"speaker": "earl", "text": "Uh-oh, huge bug coming down the belt! Stack Piercing guns, Slow bubbles, and hit Time Freeze!"},
		{"speaker": "helper", "text": "Oversized pest detected. Recommending heavy slugs and zero hesitation."},
	],
	"cloak_wave": [
		{"speaker": "earl", "text": "Wait, why is the camera glitching? Those bugs ate a stasis spring! Upgrade Range to Lv 2!"},
		{"speaker": "helper", "text": "Cloaked termites detected. Lasers, Chrono Slow, Railguns, or Range Lv 2 optics will spot them."},
	],
	"exam_wave": [
		{"speaker": "helper", "text": "Dense termite surge ahead. Please verify your splash coverage is ready."},
		{"speaker": "earl", "text": "Big crowd coming! Don't panic. Well, I'm panicking a little, you stay calm."},
	],
	"close_call": [
		{"speaker": "earl", "text": "Whew! That bug almost chewed right through the breakroom door. Totally had it under control."},
		{"speaker": "helper", "text": "Pest neutralized two meters from the workshop door. Your mop bucket remains intact."},
	],
	"leak": [
		{"speaker": "helper", "text": "Alert: a termite entered the main building. On a brighter note, your shift ends in 14 years!"},
		{"speaker": "earl", "text": "Hey! One got past! Look, I didn't wire the aiming math, tighten up that choke point!"},
	],
	"sell": [
		{"speaker": "helper", "text": "Turret scrapped for parts. Do not worry, Earl, I saved your napkin sketch."},
		{"speaker": "earl", "text": "Okay yeah, maybe that spot wasn't my best idea. Scrap it and put something louder there."},
	],
	"refinery": [
		{"speaker": "helper", "text": "Ore Refinery online. It prints salvage cash during active waves only."},
		{"speaker": "earl", "text": "Nice, passive ore cash! Upgrade Refinery Tech in the right panel once you've got spare change."},
	],
	"refinery_tech": [
		{"speaker": "helper", "text": "Refinery Tech upgraded. Technically counts as compound interest."},
		{"speaker": "earl", "text": "Now we're talking! Look at that salvage roll in. Told you I was good with budgets."},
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
		if c_stage >= 3:
			return {
				"badge": "100% PEST-FREE TIMELINE",
				"note": "H.E.L.P.E.R.: Main Core reached max overdrive. Earl: 'Great, now can you unlock the workshop door?'",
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
			"note": "H.E.L.P.E.R.: Wave %d reached. Even the emergency coffee pot ran dry." % m.wave_number,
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
			"note": "H.E.L.P.E.R.: %d time powers used. The breakroom clock is now spinning sideways." % (rew + pau + has),
		}
	return {
		"badge": "MINOR WORKPLACE SETBACK (WAVE %d)" % m.wave_number,
		"note": "EARL: Hey, don't look at me, I only drew the sketch. You kept your Research, so tune up and run it back!",
	}
