extends SceneTree

var game
var slot="user://choice_"+str(OS.get_process_id())+"_"+str(Time.get_ticks_usec())
var failed=false

func _initialize(): run.call_deferred()

func verify(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok: failed=true

func boot():
	if game: game.free()
	game=preload("main.tscn").instantiate()
	game.slot=slot
	root.add_child(game)
	await process_frame

func press(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func run():
	await boot()
	game.show_entry()
	await process_frame
	verify(paused and game.front.visible and game.front.background!=null,"title and Hive key art")
	press(KEY_ENTER)
	verify(not paused and not game.front.visible,"enter resumes Ward")
	press(KEY_M)
	await process_frame
	verify(paused and game.field.visible and game.field.data.region=="Waking Ward","Ward journal")
	press(KEY_M)
	verify(not paused and not game.field.visible,"close journal")
	game.player.position=Vector3(4,0,68)
	game.interact()
	verify(game.briefed and not game.fight.unlocked,"engineer gives context without granting scythe")
	game.player.position=Vector3(0,0,73)
	game.interact()
	game.fight._damage(320)
	game.player.position=game.CACHE
	game.interact()
	game.player.position=Vector3(4,0,68)
	game.interact()
	await boot()
	verify(game.engineer and game.restored and not game.cargo and not game.backup,"engineer choice persisted")
	verify(game.refuge.forge_powered and game.refuge.lamps[0].material_override.albedo_color!=Color("8cfff1"),"forge illuminated while ward dark")
	game.player.position=game.FORGE+Vector3.BACK*2
	game.interact()
	verify(game.fight.tuned and game.fight.forged,"tuned blade")
	game.player.position=Vector3(0,0,73)
	game.interact()
	verify(game.practice and not game.backup,"cannot reconnect without records")
	game.player.position=Vector3(0,.05,-30)
	game.fight.queue_attack("lock")
	game.fight.queue_attack("throw")
	for i in 60: await physics_frame
	verify(game.fight.boss_hp==275,"14 outward and 31 return damage")
	game.fight._damage(320)
	await process_frame
	for p in game.notes:
		game.player.position=p
		game.interact()
	game.player.position=Vector3(0,0,73)
	game.interact()
	await boot()
	verify(game.backup and game.engineer and game.fight.tuned and game.refuge.lamps[5].material_override.albedo_color==Color("8cfff1"),"auxiliary circuit and forge survive reload")
	press(KEY_M)
	verify(game.field.data.logs==game.LOGS and game.field.data.backup and game.field.data.engineer,"journal reflects auxiliary circuit")
	press(KEY_ESCAPE)
	var old=game.Saves.latest(slot)
	for k in ["engineer","briefed","backup"]: old.erase(k)
	verify(game.Saves.valid(old),"0.2.1 checkpoint accepted")
	game.Saves.write(slot,old)
	await boot()
	verify(not game.engineer and not game.fight.tuned and game.restored and game.fight.forged,"old save retains original melee path")
	old.backup=true
	verify(not game.Saves.valid(old),"impossible auxiliary state rejected")
	for suffix in [".a",".b"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	quit(int(failed))
