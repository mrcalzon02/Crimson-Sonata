extends SceneTree
var failed=false
var game
var slot="user://probe_"+str(OS.get_process_id())+"_"+str(Time.get_ticks_usec())
func _initialize():
	run.call_deferred()

func check(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok: failed=true

func boot():
	if game:
		game.free()
	game=load("res://main.tscn").instantiate()
	game.slot=slot
	root.add_child(game)
	await process_frame

func key(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	Input.parse_input_event(event)
	await process_frame
	event.pressed=false
	Input.parse_input_event(event)
	await process_frame

func run():
	await boot()
	await key(KEY_G)
	check(not paused and not game.wheel.visible,"Atlas locked before keeper")
	game.player.position=Vector3(0,0,73)
	game.interact()
	await key(KEY_G)
	check(paused and game.wheel.visible,"Atlas pauses gameplay")
	await key(KEY_ENTER)
	check(game.atlas.owned==[0] and game.fight.hp==103,"UI investment changes health")
	await key(KEY_ESCAPE)
	check(not paused and not game.wheel.visible,"close and resume")
	paused=false
	game.player.position=game.world.SWITCH
	game.interact()
	game.player.position=game.world.MANIFEST
	game.interact()
	await boot()
	check(game.world.shortcut_open and game.found[2],"ramp and medical manifest reload")
	check(game.fight.unlocked and game.atlas.owned==[0] and game.fight.hp==103,"allocation and unlock reload")
	game.fight.guard_hp=0
	game.player.position=game.fight.guard.position+Vector3.BACK*2
	game.interact()
	await boot()
	check(game.fight.harvested and game.fight.blood==1 and not game.fight.guard.visible,"harvest reload")
	game.player.position=Vector3(0,0,-29)
	game.fight.queue_attack("cast")
	for i in 16: await physics_frame
	await boot()
	check(game.fight.harvested and game.fight.blood==0,"spent blood stays spent")
	game.fight._damage(320)
	game.player.position=game.CACHE
	game.interact()
	await boot()
	check(game.cargo and game.fight.boss_hp==0 and game.atlas.budget==3,"resume with cargo at cache")
	game.player.position=Vector3(0,0,73)
	game.interact()
	game.player.position=game.FORGE+Vector3.BACK*2
	game.interact()
	await boot()
	check(game.restored and game.fight.forged and game.atlas.budget==4,"clinic and forge persisted")
	var latest=game.Saves.latest(slot)
	var path=slot+(".a" if int(latest.generation)%2 else ".b")
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string('{"version":')
	file.close()
	await boot()
	check(game.restored and not game.fight.forged,"truncated latest falls back to last good generation")
	game.player.position=game.FORGE+Vector3.BACK*2
	game.interact()
	await boot()
	check(game.fight.forged and game.restored,"repaired generation survives reopen")
	game.player.position=Vector3(0,0,73)
	game.interact()
	check(game.practice and game.fight.boss_hp==320 and game.fight.forged and game.fight.harvested,"practice reopens boss with forge and harvest state")
	game.fight._damage(320)
	await process_frame
	game.player.position=game.CACHE
	game.interact()
	check(not game.practice and not game.cargo and game.restored,"practice grants no extra cargo")
	for suffix in [".a",".b"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	quit(int(failed))
