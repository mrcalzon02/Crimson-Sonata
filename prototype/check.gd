extends SceneTree
var game
var failed=false
func _initialize():
	run.call_deferred()

func check(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok: failed=true

func run():
	game=load("res://main.tscn").instantiate()
	game.slot=""
	root.add_child(game)
	var p=game.player
	var f=game.fight
	for i in 30: await physics_frame
	check(p.is_on_floor() and p.camera.current,"spawn and third-person camera")
	# Drive the actual capsule through the ward and gate.
	p.set_physics_process(false)
	for i in 180:
		p.velocity=Vector3(0,-1,-6)
		p.move_and_slide()
		if i==110: game.interact()
		await physics_frame
	check(f.unlocked and p.position.z<67,"keeper unlock and ward exit")
	p.set_physics_process(true)
	p.position=Vector3(0,.05,-30)
	f.queue_attack("lock")
	f.queue_attack("throw")
	for i in 60: await physics_frame
	check(f.boss_hp==283 and p.weapon.visible,"outbound, inbound and catch")
	for i in 600: await physics_frame
	check(f.hp==0,"idle death")
	game.interact()
	check(f.hp==100 and f.boss_hp==320 and p.is_physics_processing(),"retry")
	p.position=game.CACHE
	game.interact()
	check(not game.cargo,"cache protected")
	p.position=Vector3(0,.1,-28)
	for i in 80: await physics_frame
	p.position=Vector3(0,.1,-23)
	f.queue_attack("lock")
	for i in 165: await physics_frame
	check(f.hp<100 and f.pattern==3,"patrol boundary counter")
	for i in 1100:
		if f.boss_hp<=0: break
		if f.wind==12:
			p.roll_time=.60
			p.roll_dir=Vector3.RIGHT if p.position.x<0 else Vector3.LEFT
		if not f.blade and f.attack=="" and f.wind>27: f.queue_attack("throw")
		if f.rest>20 and not f.blade and f.attack=="": f.queue_attack("throw")
		await physics_frame
	check(f.boss_hp==0 and f.hp>0,"ranged clear")
	p.position=game.CACHE
	game.interact()
	check(game.cargo and not game.restored,"cargo requires delivery")
	p.position=Vector3(0,0,73)
	game.interact()
	game.interact()
	check(game.restored and not game.cargo and game.refuge.lamps[0].material_override.albedo_color==Color("8cfff1"),"clinic restored once")
	quit(int(failed))
