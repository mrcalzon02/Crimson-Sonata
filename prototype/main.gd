extends Node3D

const KEEPER=Vector3(-1.6,0,73)
const CACHE=Vector3(0,0,-53)
const Saves=preload("checkpoint.gd")
const FORGE=Vector3(4,0,72)
var world=preload("world.gd").new()
var slot="user://first_hunt_v1"
var last_blood=0
var save_warning=false
var notes=[Vector3(-21,5,0),Vector3(38,0,-18)]
var player=preload("hunter.gd").new()
var fight=preload("combat.gd").new()
var refuge=preload("refuge.gd").new()
var atlas=preload("atlas.gd").new()
var wheel=preload("atlas_view.gd").new()
var mouse_before
var cargo=false
var restored=false
var practice=false
var found=[false,false,false]
var markers=[]
var title=Label.new()
var hud=Label.new()
var prompt=Label.new()
var journal=Label.new()
var remaining=0.0

func _ready():
	add_child(world)
	notes.append(world.MANIFEST)
	add_child(refuge)
	refuge.build_forge(FORGE)
	player.position=Vector3(0,.1,84)
	add_child(player)
	add_child(fight)
	fight.setup(player)
	for p in [KEEPER,CACHE]+notes+[world.SWITCH,FORGE]:
		var mark=refuge.block(p+Vector3.UP*(2.4 if p==KEEPER else 1),Vector3(.38,.38,.38),"ffcb77" if markers.size()<2 or markers.size()>=5 else "83f8ec",false,true)
		mark.rotation.z=PI/4
		markers.append(mark)
	var layer=CanvasLayer.new()
	add_child(layer)
	for label in [title,hud,prompt,journal]:
		layer.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color",Color("ffe4af"))
		label.add_theme_color_override("font_outline_color",Color("140f1b"))
		label.add_theme_constant_override("outline_size",6)
		label.add_theme_font_size_override("font_size",19)
	title.offset_top=22
	title.add_theme_font_size_override("font_size",24)
	hud.offset_top=65
	prompt.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
	prompt.offset_bottom=-26
	journal.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	journal.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	journal.offset_left=200
	journal.offset_right=-200
	say("The call bell is ringing in your bed. Find the keeper under the lift.")

	wheel.visible=false
	layer.add_child(wheel)
	wheel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wheel.setup(atlas)
	wheel.changed.connect(on_allocation)
	wheel.closed.connect(close_atlas)
	load_progress()
	apply_stats()

func apply_stats():
	atlas.budget=4 if restored else (3 if cargo else (2 if fight.unlocked else 1))
	fight.apply_build(atlas.stats())

func on_allocation():
	apply_stats()
	save_progress()

func close_atlas():
	if not wheel.visible: return
	wheel.hide()
	get_tree().paused=false
	Input.mouse_mode=mouse_before
	player._reset_controller()

func _input(event:InputEvent):
	var key=event is InputEventKey and event.pressed and not event.echo
	var start=event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	if not (start or (key and event.keycode==KEY_G)): return
	if fight.hp<=0 or not fight.unlocked or player.position.z<65: return
	get_viewport().set_input_as_handled()
	mouse_before=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_tree().paused=true
	wheel.show()


func save_progress():
	last_blood=fight.blood
	save_warning=not Saves.write(slot,{
		"unlocked":fight.unlocked,"cargo":cargo,"restored":restored,
		"forged":fight.forged,"harvested":fight.harvested,"blood":fight.blood,
		"ids":atlas.owned,"shortcut":world.shortcut_open,"found":found
	})

func relight():
	for lamp in refuge.lamps:
		lamp.material_override.albedo_color=Color("8cfff1")

func load_progress():
	var data=Saves.latest(slot)
	if data.is_empty(): return
	var points=4 if data.restored else (3 if data.cargo else (2 if data.unlocked else 1))
	if not atlas.restore(data.ids,points): return
	found=data.found
	cargo=data.cargo
	restored=data.restored
	fight.unlocked=data.unlocked
	fight.forged=data.forged
	if data.harvested: fight.restore_harvested()
	fight.blood=int(data.blood)
	last_blood=fight.blood
	if data.shortcut: world.open_shortcut()
	if restored or cargo:
		fight.boss_hp=0
		fight.boss.visible=false
		fight.boss.collision_layer=0
	if restored: relight()
	if cargo:
		player.position=Vector3(0,.2,-53)
		player.orbit.rotation.y=PI
	elif fight.unlocked:
		player.position=Vector3(0,.2,76)
	say("Checkpoint restored.   •   "+("Take the cells south to the Hive." if cargo else "The ward remembers."))

func say(line):
	journal.text=line
	remaining=4

func near(p):
	return player.position.distance_to(p)<3.1

func action()->String:
	if fight.hp<=0: return "Retry"
	if near(KEEPER):
		if fight.forged and not practice: return "Practice hunt"
		if cargo: return "Deliver cells"
		if not fight.unlocked: return "Speak to keeper"
	if near(FORGE) and restored and not fight.forged: return "Hone scythe"
	if near(CACHE) and fight.boss_hp<=0 and not restored and not cargo: return "Take pump cells"
	if near(world.SWITCH) and not world.shortcut_open: return "Lower rescue ramp"
	if fight.can_harvest(): return "Harvest blood"
	for i in notes.size():
		if near(notes[i]) and not found[i]: return "Read log"
	return ""

func interact():
	match action():
		"Practice hunt":
			practice=true
			var blood=fight.blood
			var consumed=fight.harvested
			fight.retry()
			if consumed: fight.restore_harvested()
			fight.blood=blood
			say("Practice hunt   •   The Tollkeeper returns. No additional pump cells.")
			return
		"Retry":
			var blood=fight.blood
			var consumed=fight.harvested
			fight.retry()
			if consumed: fight.restore_harvested()
			fight.blood=blood
			if cargo and not restored:
				atlas.reset()
			cargo=false
			if restored and not practice:
				fight.boss_hp=0
				fight.boss.visible=false
				fight.boss.collision_layer=0
			player.position=Vector3(0,.2,63)
			player.velocity=Vector3.ZERO
			player.orbit.rotation.y=0
			player.set_physics_process(true)
			say("Back at the gate.")
		"Deliver cells":
			cargo=false
			restored=true
			relight()
			say("A bell rings in the ward. This time someone answers.")
		"Speak to keeper":
			fight.unlocked=true
			say("“Six beds. Six dead pumps. Bring back the cells from the last tram.”   •   Returning Crescent learned")
		"Hone scythe":
			fight.forged=true
			say("The forge is hot again.   •   +5 light and heavy damage")
		"Take pump cells":
			cargo=true
			say("Pump cells recovered. Return south to the keeper.")
		"Lower rescue ramp":
			world.open_shortcut()
			say("The rescue ramp unfolds over the tracks.")
		"Harvest blood":
			fight.harvest()
			say("Blood collected.   •   Q to cast")
		"Read log":
			for i in notes.size():
				if near(notes[i]) and not found[i]:
					found[i]=true
					say(["Dispatch 17   /   No passengers after dusk. Medical freight takes priority.","Signal log   /   We cut the power at dawn. The trains kept moving.","Triage 06   /   We unloaded the patients. Someone had crossed six names off the manifest before we arrived."][i])
					break
		_: return
	apply_stats()
	save_progress()

func _unhandled_key_input(event:InputEvent):
	if event.pressed and not event.echo and event.keycode==KEY_E:
		interact()

func _process(dt):
	if last_blood!=fight.blood: save_progress()
	remaining-=dt
	if remaining<=0: journal.text=""
	if fight.hp<=0:
		player.set_physics_process(false)
		journal.text="THE BELL TOLLS AGAIN     /     E   Retry at the gate"
		remaining=0
		return
	var z=player.position.z
	title.text="01    /    W A K I N G   W A R D" if z>78 else ("T H E   H I V E" if z>65 else "02    /    T R A M   G R A V E")
	var target=KEEPER
	var goal="Find the keeper"
	if practice and fight.boss_hp<=0:
		practice=false
		say("Practice complete. The clinic is still online.")
	if practice:
		target=fight.boss.position
		goal="Practice   •   Tollkeeper"
	elif restored:
		target=FORGE
		goal="Clinic online   •   Scythe +5" if fight.forged else "Visit the forge"
	elif cargo: goal="Deliver cells to the keeper"
	elif fight.unlocked:
		target=fight.boss.position if fight.boss_hp>0 else CACHE
		goal="Hunt the Tollkeeper" if fight.boss_hp>0 else "Recover pump cells"
	var offset=target-player.position
	var rel=player.orbit.basis.inverse()*offset
	var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(rel.x,-rel.z)*4/PI),8)]
	if not fight.forged or practice: goal+="   %s  %dm" % [arrow,offset.length()]
	hud.text="%s     •     Logs %d/3\nHP %d     /     Stamina %d     /     Blood %d     /     Flasks %d     %s" % [goal,found.count(true),fight.hp,fight.stamina,fight.blood,fight.flasks,fight.status]
	if fight.unlocked and fight.boss_hp>0 and player.position.distance_to(fight.boss.position)<24: hud.text+="\nTOLLKEEPER   %d / 320" % fight.boss_hp
	markers[0].visible=not fight.unlocked or cargo or (fight.forged and not practice)
	markers[1].visible=fight.boss_hp<=0 and not cargo and not restored
	for i in notes.size(): markers[i+2].visible=not found[i]
	markers[5].visible=not world.shortcut_open
	markers[6].visible=restored and not fight.forged
	if save_warning: hud.text+="\nUnable to write checkpoint"
	for mark in markers: mark.rotate_y(dt*1.5)
	var offer=action()
	prompt.text="WASD  Move   •   Shift  Run   •   Space  Dodge   •   J / K  Attack   •   R  Throw   •   Tab  Lock   •   Q  Blood   •   F  Flask"
	if z>=65 and fight.unlocked: prompt.text+="   •   G  Atlas  Lv.%d" % atlas.budget
	if offer!="": prompt.text="E   /   "+offer+"\n"+prompt.text
