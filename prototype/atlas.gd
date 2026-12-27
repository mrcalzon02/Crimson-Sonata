extends RefCounted
## Blood Atlas. Spokes and baseline values mirror rules.js. Movement, dodge
## distance and reach are converted to 3D scale by the runtime using ratios.
const PATHS = [
 ['Vessel','Second Pulse','Once per hunt, survive a fatal blow with 30 health.', 'health',3],
 ['Thorn','Briar Crown','Reflect 35 damage on each unguarded wound.', 'armor',1],
 ['Reap','Red Dividend','Heavy hits restore 12 health. Flasks stop working.', 'heavy',2],
 ['Fervor','Last Light','Double scythe damage below 35% health.', 'light',1],
 ['Silk','Slipstream','Dodging costs no stamina. Halve dodge travel.', 'speed',0.08],
 ['Fang','Passing Cut','Deal 22 when a dodge crosses the enemy.', 'travel',2],
 ['Thread','Seam Ripper','Cancel an attack into dodge after impact.', 'recovery',0.65],
 ['Wake','Ghost Step','Gain 8 invulnerable frames but dodging costs 12 more.', 'stamina',2],
 ['Steel','Black Anchor','Heavy windup reduces incoming damage by 75%.', 'armor',1],
 ['Bell','Toll','Heavy hits interrupt a windup once per enemy phase.', 'heavy',2],
 ['Orbit','Long Eclipse','Triple heavy reach. Add 14 frames of windup.', 'reach',2],
 ['Flurry','Whirlwind','Light cuts strike twice for 65% each, 8 frames apart.', 'light',1],
 ['Hunger','Open Vein','Cast with 22 health when blood is empty. Cannot kill you.', 'spell',2],
 ['Choir','Still Choir','Casting freezes the enemy for 80 frames instead of hurting it.', 'stamina',2],
 ['Suture','Transfusion','Casting heals 55 instead of dealing damage.', 'healing',2],
 ['Mirror','Return Stroke','Evading a hit automatically counters for 38.', 'recovery',0.65],
 ['Vow','Glass Saint','Cap health at 1. Triple all direct attack damage.', 'speed',0.08],
 ['Hearth','Last Refuge','Flasks replenish all stamina and grant 45 frames of safety.', 'healing',2],
 ['Tide','Undertow','Casting pulls the target into melee and deals damage.', 'spell',2],
 ['Dawn','Sunless','Start each hunt with two extra blood charges but no flasks.', 'reach',2]
]
const LABELS = {
	"recovery":"stamina / second", "speed":"movement speed", "travel":"dodge distance",
	"reach":"scythe range", "armor":"% damage reduction", "spell":"cast damage",
	"healing":"flask healing", "heavy":"heavy damage", "light":"light damage",
	"health":"health", "stamina":"stamina"
}
const BASE = {
	"health":100, "stamina":100, "recovery":38.0, "light":18, "heavy":39,
	"spell":60, "healing":45, "speed":5.0, "travel":175, "reach":146, "armor":0
}
var owned: Array = []
var budget: int = 1

func links(id: int) -> Array:
	var neighbors := []
	if id < 0 or id >= 400:
		return neighbors
	var depth := id % 20 + 1
	if depth > 1:
		neighbors.append(id - 1)
	if depth < 20:
		neighbors.append(id + 1)
	if depth in [5,10,15]:
		neighbors.append((id+20)%400)
		neighbors.append((id+380)%400)
	return neighbors

func toggle(id: int) -> bool:
	var proposed := owned.duplicate()
	if proposed.has(id):
		proposed.erase(id)
	else:
		proposed.append(id)
	return restore(proposed, budget)

func reset() -> void:
	owned.clear()

func restore(ids: Array, points: int) -> bool:
	# JSON numbers may arrive as floats. Validate before normalizing.
	if points < 0 or points > 60 or ids.size() > points:
		return false
	var selected := {}
	var stack := []
	for raw in ids:
		if typeof(raw) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(raw):
			return false
		if raw < 0 or raw >= 400 or int(raw) != raw or selected.has(int(raw)):
			return false
		var id := int(raw)
		selected[id] = true
		if id % 20 == 0:
			stack.append(id)
	# Flood from all spokes connected to the free center. A bridge may
	# keep a branch attached even when its original parent is refunded.
	var reached := {}
	while not stack.is_empty():
		var id: int = stack.pop_back()
		if reached.has(id):
			continue
		reached[id] = true
		for neighbor in links(id):
			if selected.has(neighbor):
				stack.append(neighbor)
	if reached.size() != selected.size():
		return false
	owned = selected.keys()
	budget = points
	return true

func _amount(id: int):
	return PATHS[id / 20][4] * (3 if id % 5 == 4 else 1)

func describe(id: int) -> String:
	if id < 0 or id >= 400:
		return ""
	var path: Array = PATHS[id / 20]
	var depth := id % 20 + 1
	if depth == 20:
		return "%s · Future keystone\n%s" % [path[1],path[2]]
	var stat: String = path[3]
	var value := str(_amount(id))
	if stat in ["speed","travel","reach"]:
		value = "%.2f%%" % (100.0 * _amount(id) / BASE[stat])
	return "%s %d · %s\n+%s %s" % [path[0], depth, "Notable" if depth%5==0 else "Minor", value, LABELS[stat]]

func stats() -> Dictionary:
	var totals := BASE.duplicate()
	totals["keys"] = []
	for id in owned:
		if id % 20 == 19:
			totals["keys"].append(id / 20)
		else:
			totals[PATHS[id / 20][3]] += _amount(id)
	totals.armor = mini(50, totals.armor)
	if totals["keys"].has(16):
		totals.health = 1
	return totals
