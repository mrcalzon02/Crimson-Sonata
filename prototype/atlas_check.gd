extends SceneTree
var failed := false
var model := preload("atlas.gd").new()

func verify(ok, label):
	if not ok:
		failed = true
	print("PASS " if ok else "FAIL ", label)

func _initialize():
	var paired := true
	var previews := 0
	var edges := 0
	for id in 400:
		var desc := model.describe(id)
		if desc.contains("Future keystone"):
			previews += 1
		paired = paired and not desc.is_empty()
		for neighbor in model.links(id):
			edges += 1
			paired = paired and model.links(neighbor).has(id)
	verify(paired and edges == 880 and previews == 20, "400 descriptions, 440 reciprocal edges, 20 future keystones")
	verify(model.toggle(0) and not model.toggle(20) and model.stats().health == 103, "budget and minor")
	verify(model.restore(range(5),6) and model.stats().health == 121, "notable triple")
	verify(model.toggle(384) and not model.toggle(4) and model.owned.has(4), "wraparound and disconnected refund refusal")
	verify(model.restore(range(5)+range(20,25),10) and model.toggle(2) and not model.toggle(4), "bridge keeps a severed branch attached")
	verify(model.restore(JSON.parse_string("[0,1,2]"),4) and typeof(model.owned[0])==TYPE_INT,"JSON round trip")
	for invalid in [[0,0],[0,1.2],[-1],[400],[1],[0,true],[null],["0"],[NAN],[0,1,2,3,4]]:
		if model.restore(invalid,4):
			failed = true
	verify(model.owned == [0,1,2] and model.budget==4 and not model.restore([],61), "malformed saves fail atomically")
	model.reset()
	verify(model.owned.is_empty() and model.budget==4, "refund all preserves budget")
	verify(model.restore(range(20,40)+range(160,180)+range(320,340),60), "level 60 allocation")
	var totals := model.stats()
	verify(totals.health==1 and totals.armor==50 and is_equal_approx(totals.speed,7.0) and totals["keys"]==[1,8,16],"armor cap, Glass Saint and fractional bonuses")
	verify(model.restore([40,60,120,140,200,240,280,100],8),"multiple roots")
	totals = model.stats()
	verify(totals.light==19 and totals.heavy==41 and totals.reach==148 and totals.stamina==102 and totals.healing==47 and totals.spell==62 and totals.travel==177 and is_equal_approx(totals.recovery,38.65),"combat stat totals")
	quit(int(failed))
