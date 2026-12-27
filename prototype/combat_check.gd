extends SceneTree
## Isolated physics regression. Avoids campaign saves.
var failed := false

func _initialize():
	run.call_deferred()

func verify(ok, label):
	print("PASS " if ok else "FAIL ", label)
	failed = failed or not ok

func frames(n):
	for i in n:
		await physics_frame

func run():
	var floor_body := StaticBody3D.new()
	root.add_child(floor_body)
	var s := CollisionShape3D.new()
	s.shape = WorldBoundaryShape3D.new()
	floor_body.add_child(s)
	var p = preload("hunter.gd").new()
	p.position = Vector3(0,0.03,14)
	root.add_child(p)
	var f = preload("combat.gd").new()
	root.add_child(f)
	f.setup(p)
	await frames(5)
	f.unlocked = true
	f.queue_attack("lock")
	f.queue_attack("light")
	await frames(22)
	verify(f.locked and f.focus == f.guard and f.guard_hp == 36,"lock on Pallbearer and cut")
	f.queue_attack("heavy")
	await frames(50)
	verify(f.hp==68 and f.guard_hp==0 and not f.locked,"rake and counter")
	verify(f.harvest() and not f.harvest() and f.blood==1,"single harvest")
	f.queue_attack("cast")
	await frames(10)
	verify(f.blood==1 and f.attack=="","invalid target preserves blood")
	f.queue_attack("flask")
	await frames(26)
	verify(f.flasks==1 and f.hp==100,"flask heals to cap")
	await frames(30)
	f.queue_attack("flask")
	await frames(10)
	verify(f.flasks==1,"no waste at full health")
	p.position=Vector3(0,0,-30)
	f.queue_attack("lock")
	f.queue_attack("cast")
	await frames(13)
	verify(f.focus==f.boss and f.blood==0 and f.boss_hp==260,"blood cast on Tollkeeper")
	await frames(27)
	f.queue_attack("cast")
	await frames(14)
	verify(f.boss_hp==260 and f.blood==0,"no free cast")
	f.retry()
	f.restore_harvested()
	verify(f.harvested and not f.guard.visible and not f.harvest() and f.blood==0,"checkpoint corpse cannot be reused")
	f.forged=true
	p.position=Vector3(0,0,-38)
	f.queue_attack("lock")
	f.queue_attack("heavy")
	await frames(23)
	verify(f.boss_hp==276,"forged heavy +5")
	f.retry()
	p.position=Vector3(0,0,20)
	f.queue_attack("lock")
	f.queue_attack("throw")
	await frames(62)
	verify(f.guard_hp==17 and p.weapon.visible,"normal enemy receives both throw passes")
	quit(int(failed))
