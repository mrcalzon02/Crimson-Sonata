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
const ENGINEER=Vector3(5,0,69)
const LOGS=[
	"Dispatch 17   /   No passengers after dusk. Medical freight takes priority.",
	"Signal log   /   We cut the power at dawn. The trains kept moving.",
	"Triage 06   /   We unloaded the patients. Someone had crossed six names off the manifest before we arrived."
]
var hud=preload("hunt_hud.gd").new()
var field=preload("field_menu.gd").new()
var front=preload("front.gd").new()
var engineer=false
var briefed=false
var backup=false
var pad=false
var region=""
var goal=""
var target=KEEPER
var residents=[]
var prompt=Label.new()
var journal=Label.new()
var remaining=0.0

func _ready():
	add_child(world)
	notes.append(world.MANIFEST)
	add_child(refuge)
	refuge.build_forge(FORGE)
	add_resident(KEEPER,"keeper")
	add_resident(ENGINEER,"engineer")
	player.position=Vector3(0,.1,84)
	add_child(player)
	add_child(fight)
	fight.setup(player)
	for p in [KEEPER,CACHE]+notes+[world.SWITCH,FORGE,ENGINEER]:
		var mark=refuge.block(p+Vector3.UP*(2.35 if p in [KEEPER,ENGINEER] else 1.6),Vector3(.38,.38,.38),"ffcb77" if markers.size()<2 or markers.size()>=5 else "83f8ec",false,true)
		mark.rotation.z=PI/4
		markers.append(mark)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for label in [prompt,journal]:
		layer.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color",Color("ffe4af"))
		label.add_theme_color_override("font_outline_color",Color("140f1b"))
		label.add_theme_constant_override("outline_size",6)
		label.add_theme_font_size_override("font_size",19)
	prompt.add_theme_font_size_override("font_size",16)
	prompt.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
	prompt.offset_bottom=-26
	journal.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
	journal.offset_bottom=-165
	journal.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	journal.offset_left=200
	journal.offset_right=-200
	say("The call bell is ringing in your bed. Find the keeper under the lift.")

	wheel.visible=false
	layer.add_child(wheel)
	wheel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wheel.setup(atlas)
	wheel.changed.connect(on_allocation)
	wheel.closed.connect(close_overlay)
	field.hide()
	layer.add_child(field)
	field.closed.connect(close_overlay)
	front.hide()
	layer.add_child(front)
	front.entered.connect(close_overlay)
	load_progress()
	apply_stats()
	objective()
	if slot=="user://first_hunt_v1" and DisplayServer.get_name()!="headless":
		show_entry()

func add_resident(p:Vector3,role:String):
	var npc=preload("survivor.gd").new()
	add_child(npc)
	npc.position=p
	npc.setup(role)
	residents.append(npc)
	var body=StaticBody3D.new()
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=.32
	col.shape.height=1.75
	col.position.y=.88
	body.add_child(col)
	npc.add_child(body)

func show_entry():
	front.resume=not Saves.latest(slot).is_empty()
	pause_game()
	front.show()
	front.queue_redraw()

func pause_game():
	mouse_before=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_tree().paused=true

func open_field():
	objective()
	var entries=[]
	for i in 3: entries.append(LOGS[i] if found[i] else "")
	pause_game()
	field.present({"goal":goal,"region":region,"logs":entries,"level":atlas.budget,
		"forged":fight.forged,"hp":fight.hp,"blood":fight.blood,"flasks":fight.flasks,
		"unlocked":fight.unlocked,"shortcut":world.shortcut_open,"restored":restored,
		"stats":atlas.stats(),"engineer":engineer,"backup":backup})

func apply_stats():
	atlas.budget=4 if restored else (3 if cargo else (2 if fight.unlocked else 1))
	fight.apply_build(atlas.stats())

func on_allocation():
	apply_stats()
	save_progress()

func close_overlay():
	wheel.hide()
	field.hide()
	front.hide()
	get_tree().paused=false
	Input.mouse_mode=mouse_before
	player._reset_controller()

func _input(event:InputEvent):
	if event is InputEventJoypadButton: pad=true
	if event is InputEventKey and event.keycode not in player.PAD_KEYS.values(): pad=false
	var key=event is InputEventKey and event.pressed and not event.echo
	var start=event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	var back=event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_BACK
	if (back or (key and event.keycode==KEY_M)) and fight.hp>0:
		get_viewport().set_input_as_handled()
		open_field()
		return
	if not (start or (key and event.keycode==KEY_G)): return
	if fight.hp<=0 or not fight.unlocked or player.position.z<65: return
	get_viewport().set_input_as_handled()
	pause_game()
	wheel.show()


func save_progress():
	last_blood=fight.blood
	save_warning=not Saves.write(slot,{
		"unlocked":fight.unlocked,"cargo":cargo,"restored":restored,
		"forged":fight.forged,"harvested":fight.harvested,"blood":fight.blood,
		"engineer":engineer,"briefed":briefed,"backup":backup,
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
	engineer=data.get("engineer",false)
	briefed=data.get("briefed",false)
	backup=data.get("backup",false)
	fight.tuned=engineer
	if engineer or fight.forged: refuge.power_forge()
	if data.harvested: fight.restore_harvested()
	fight.blood=int(data.blood)
	last_blood=fight.blood
	if data.shortcut: world.open_shortcut()
	if restored or cargo:
		fight.boss_hp=0
		fight.boss.visible=false
		fight.boss.collision_layer=0
	if restored and (not engineer or backup): relight()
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
		if engineer and not backup and found.count(true)==3: return "Reconnect the ward"
		if fight.forged and not practice: return "Practice hunt"
		if cargo: return "Power clinic  •  +5 melee at forge"
		if not fight.unlocked: return "Speak to keeper"
	if near(FORGE) and restored and not fight.forged: return "Tune Crescent" if engineer else "Hone scythe"
	if near(ENGINEER):
		if cargo: return "Power forge  •  +8 return, clinic dark"
		return "Speak to engineer"
	if near(KEEPER): return "Ask about ward"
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
		"Speak to engineer":
			briefed=true
			if engineer and not backup: say("“Three records will tell us which tram still has a live circuit. Bring them to the keeper.”")
			elif restored: say("“Hear the relay click? That's the sound of six good pumps.”")
			else: say("“Give me the cells and I can tune your returning blade. The ward will have to wait.”")
		"Ask about ward":
			if engineer and not backup: say("“Check the western platform, the medical tram and the eastern signal court. There must be another feed.”")
			elif restored: say("“Tonight we can take another six.”")
			else: say("“The engineer wants those cells too. I have six people waiting.”")
		"Reconnect the ward":
			backup=true
			relight()
			say("The signal log names the live circuit. Six lamps turn green.")
		"Power forge  •  +8 return, clinic dark":
			cargo=false
			restored=true
			briefed=true
			engineer=true
			fight.tuned=true
			refuge.power_forge()
			say("The forge wakes. Find the three tram records to restore the ward on auxiliary power.")
		"Power clinic  •  +5 melee at forge":
			cargo=false
			restored=true
			relight()
			say("A bell rings in the ward. This time someone answers.")
		"Speak to keeper":
			fight.unlocked=true
			say("“Six beds. Six dead pumps. Bring back the cells from the last tram.”   •   Returning Crescent learned")
		"Tune Crescent":
			fight.forged=true
			say("Returning Crescent   •   +8 damage on the return pass")
		"Hone scythe":
			refuge.power_forge()
			fight.forged=true
			say("The forge is hot again.   •   +5 light and heavy damage")
		"Take pump cells":
			cargo=true
			say("Give the cells to the keeper for the clinic or the engineer for the forge.")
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
					say(LOGS[i])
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
	for resident in residents:
		var d=player.position-resident.position
		if d.length()<4 and d.length_squared()>.1:
			resident.rotation.y=lerp_angle(resident.rotation.y,atan2(d.x,d.z),minf(1,dt*6))
	objective()
	update_hud(dt)

func objective():
	var z=player.position.z
	region="Waking Ward" if z>78 else ("The Hive" if z>65 else "Tram Grave")
	target=KEEPER
	goal="Find the keeper"
	if practice and fight.boss_hp<=0:
		practice=false
		say("Practice complete. The Tollkeeper falls silent.")
	if practice:
		target=fight.boss.position
		goal="Practice   •   Tollkeeper"
	elif restored:
		target=FORGE
		goal="Clinic online   •   Scythe +5" if fight.forged else "Visit the forge"
		if engineer and fight.forged:
			goal="Clinic online   •   Return +8"
			if not backup:
				target=KEEPER
				goal="Reconnect the ward"
				for i in 3:
					if not found[i]:
						target=notes[i]
						goal=["Check west platform","Check signal court","Check medical tram"][i]
						break
	elif cargo: goal="Choose clinic or forge"
	elif fight.unlocked:
		target=fight.boss.position if fight.boss_hp>0 else CACHE
		goal="Hunt the Tollkeeper" if fight.boss_hp>0 else "Recover pump cells"

func update_hud(dt):
	var z=player.position.z
	var offset=target-player.position
	var rel=player.orbit.basis.inverse()*offset
	var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(rel.x,-rel.z)*4/PI),8)]
	var heading=goal
	if not fight.forged or practice or (engineer and not backup):
		heading+="   %s  %dm" % [arrow,offset.length()]
	var boss_hp=fight.boss_hp if fight.unlocked and fight.boss_hp>0 and player.position.distance_to(fight.boss.position)<24 else -1
	hud.update_view({"goal":heading,"region":region,"offer":action(),"pad":pad,
		"level":atlas.budget,"hp":fight.hp,"max_hp":fight.build_stats.health,"stamina":int(fight.stamina),
		"max_stamina":fight.build_stats.stamina,"blood":fight.blood,"flasks":fight.flasks,"boss":boss_hp,
		"status":fight.status,"logs":found.count(true),"warning":save_warning})
	markers[0].visible=not fight.unlocked or cargo or (fight.forged and not practice)
	markers[1].visible=fight.boss_hp<=0 and not cargo and not restored
	for i in notes.size(): markers[i+2].visible=not found[i]
	markers[5].visible=not world.shortcut_open
	markers[6].visible=restored and not fight.forged
	markers[7].visible=cargo or (not briefed and not restored)
	for mark in markers: mark.rotate_y(dt*1.5)
	prompt.text="Back   Journal     •     A   Dodge     •     X / Y   Attack     •     RB   Throw     •     R3   Lock     •     LB   Blood     •     ←   Flask" if pad else "M   Journal     •     Space   Dodge     •     J / K   Attack     •     R   Throw     •     Tab   Lock     •     Q   Blood     •     F   Flask"
	if z>=65 and fight.unlocked: prompt.text+="     •     Start   Atlas" if pad else "     •     G   Atlas"
