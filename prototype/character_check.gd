extends SceneTree
## Validate geometry, articulated motion, and flight-copy ownership without a GPU.
var failed := false

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool, description: String) -> void:
	print("PASS " if ok else "FAIL ",description)
	failed = failed or not ok

func bounds(node: Node3D) -> AABB:
	var box := AABB(node.global_position,Vector3.ZERO)
	for part in node.find_children("*","MeshInstance3D",true,false):
		box = box.merge(part.global_transform*part.get_aabb())
	return box

func run() -> void:
	var hero := preload("hunter.gd").new()
	root.add_child(hero)
	hero.set_physics_process(false)
	for job in ["keeper","engineer"]:
		var npc := preload("survivor.gd").new()
		root.add_child(npc)
		npc.setup(job)
		var box := bounds(npc)
		verify(box.size.y>1.65 and box.size.y<2.08 and absf(box.position.y)<0.02,job+" stands at origin")
		var pose := npc.elbow.global_transform
		var face := npc.head.global_transform
		npc._process(1.4)
		verify(pose!=npc.elbow.global_transform and face!=npc.head.global_transform,job+" head and hand animation")
		verify(npc.palette.has(npc.BLUE) and npc.palette.has(npc.GLOW)==(job=="engineer"),job+" role details")
	var initial := hero.locks[0].global_transform
	var coat := hero.tails[0].global_transform
	var grip := hero.weapon.global_position
	hero.swing(true)
	hero.cut_time = hero.cut_length*0.55
	hero.pace = 1
	hero.stride = 1.6
	hero._animate(0.15)
	verify(hero.locks.size()==7 and initial!=hero.locks[0].global_transform and coat!=hero.tails[0].global_transform,"ponytail and split coat follow movement")
	verify(hero.weapon.global_position.distance_to(grip)>0.2,"heavy strike moves grip")
	var flight := hero.weapon.duplicate() as Node3D
	root.add_child(flight)
	flight.transform = Transform3D.IDENTITY # Measure in grip space, independent of pose.
	hero.weapon.hide()
	var size := bounds(flight).size
	verify(flight.is_visible_in_tree() and size.y>2.1 and size.x>0.8,"independent scythe in flight")
	quit(int(failed))
