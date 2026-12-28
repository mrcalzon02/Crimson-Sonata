extends SceneTree
## Isolate the two environment builders. No save slots or encounter AI.
## godot --headless --fixed-fps 60 -s area_check.gd
var failures := 0
var hive := preload("refuge.gd").new()
var world := preload("world.gd").new()
var hunter := preload("hunter.gd").new()

func _initialize() -> void:
	run.call_deferred()

func expect(ok:bool, label:String) -> void:
	if ok:
		print("PASS ",label)
	else:
		failures += 1
		push_error(label)

func walk(point:Vector3,label:String) -> void:
	var frames := ceili(point.distance_to(hunter.position)*15)+40
	for i in frames:
		var delta := point-hunter.position
		delta.y = 0
		if delta.length()<.09: break
		hunter.velocity = delta.normalized()*4.8
		hunter.velocity.y = -.4 if hunter.is_on_floor() else -4
		hunter.move_and_slide()
		await physics_frame
	expect(hunter.position.distance_to(point)<.15 and hunter.is_on_floor(),label)

func run() -> void:
	var started := Time.get_ticks_usec()
	root.add_child(world)
	root.add_child(hive)
	hive.build_forge(Vector3(4,0,72))
	print("Area build µs ",Time.get_ticks_usec()-started)
	hunter.position=Vector3(0,.02,84)
	root.add_child(hunter)
	hunter.set_physics_process(false)
	for i in 6: await physics_frame
	var fittings := hive.get_node("HiveFittings") as MultiMeshInstance3D
	var lights := hive.get_node("HiveLights") as MultiMeshInstance3D
	print("Hive static detail pieces ",fittings.multimesh.instance_count+lights.multimesh.instance_count)
	expect(fittings.multimesh.instance_count>1000 and lights.multimesh.instance_count>=100,"instanced gallery furnishings and lights")
	expect(not hive.furnace.visible and hive.forge_light.light_energy==0 and not hive.forge_powered,"forge initially cold")
	var cold:Color = hive.coals.material_override.albedo_color
	var n := hive.get_child_count()
	hive.power_forge()
	hive.power_forge()
	expect(hive.furnace.visible and hive.forge_powered and hive.forge_light.light_energy>0 and hive.coals.material_override.albedo_color!=cold,"engineer lights forge")
	expect(n==hive.get_child_count() and hive.lamps.size()==6 and hive.lamps.all(func(l):return l.material_override.albedo_color==Color("523541")),"repeat power creates no duplicates and leaves all six clinic lamps off")
	var camera := hunter.camera
	expect(camera.current and camera.global_position.z>87,"third-person spawn clearance")
	await walk(Vector3(0,0,73),"ward to lift")
	await walk(Vector3(-1.6,0,73),"keeper space")
	await walk(Vector3(0,0,69),"under suspended cage")
	await walk(Vector3(5,0,69),"engineer space")
	await walk(Vector3(4,0,70.8),"forge approach")
	await walk(Vector3(0,0,69),"return to gate")
	await walk(Vector3(0,0,62),"cross gate")
	await walk(Vector3(0,0,32),"pass under suspended tram arch")
	await walk(Vector3(0,0,-53),"through patrol and boss territory to cache")
	quit(int(failures>0))
