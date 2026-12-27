extends Node3D

const KEEPER=Vector3(-1.6,0,73)
const CACHE=Vector3(0,0,-53)
const NOTES=[Vector3(-21,5,0),Vector3(38,0,-18)]
var player=preload("hunter.gd").new()
var fight=preload("combat.gd").new()
var refuge=preload("refuge.gd").new()
var cargo=false
var restored=false
var found=[false,false]
var markers=[]
var title=Label.new()
var hud=Label.new()
var prompt=Label.new()
var journal=Label.new()
var remaining=0.0

func _ready():
	add_child(preload("world.gd").new())
	add_child(refuge)
	player.position=Vector3(0,.1,84)
	add_child(player)
	add_child(fight)
	fight.setup(player)
	for p in [KEEPER,CACHE,NOTES[0],NOTES[1]]:
		var mark=refuge.block(p+Vector3.UP*(2.4 if p==KEEPER else 1),Vector3(.38,.38,.38),"ffcb77" if markers.size()<2 else "83f8ec",false,true)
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

func say(line):
	journal.text=line
	remaining=4

func near(p):
	return player.position.distance_to(p)<3.1

func interact():
	if fight.hp<=0:
		fight.retry()
		player.position=Vector3(0,.2,63)
		player.velocity=Vector3.ZERO
		player.orbit.rotation.y=0
		player.set_physics_process(true)
		return
	if near(KEEPER):
		if cargo:
			cargo=false
			restored=true
			for lamp in refuge.lamps:
				lamp.material_override.albedo_color=Color("8cfff1")
			say("A bell rings in the ward. This time someone answers.")
		elif not fight.unlocked:
			fight.unlocked=true
			say("“Six beds. Six dead pumps. Bring back the cells from the last tram.”   •   Returning Crescent learned")
	elif near(CACHE) and fight.boss_hp<=0 and not restored and not cargo:
		cargo=true
		say("Pump cells recovered. Return south to the keeper.")
	else:
		for i in 2:
			if near(NOTES[i]) and not found[i]:
				found[i]=true
				say(["Dispatch 17   /   No passengers after dusk. Medical freight takes priority.","Signal log   /   We cut the power at dawn. The trains kept moving."][i])

func _unhandled_key_input(event:InputEvent):
	if event.pressed and not event.echo and event.keycode==KEY_E:
		interact()

func _process(dt):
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
	if restored: goal="Clinic online"
	elif cargo: goal="Deliver cells to the keeper"
	elif fight.unlocked:
		target=fight.boss.position if fight.boss_hp>0 else CACHE
		goal="Hunt the Tollkeeper" if fight.boss_hp>0 else "Recover pump cells"
	var offset=target-player.position
	var rel=player.orbit.basis.inverse()*offset
	var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(rel.x,-rel.z)*4/PI),8)]
	if not restored: goal+="   %s  %dm" % [arrow,offset.length()]
	hud.text="%s     •     Logs %d/2\nHP %d     /     Stamina %d     %s" % [goal,found.count(true),fight.hp,fight.stamina,fight.status]
	if fight.boss_hp>0 and player.position.distance_to(fight.boss.position)<24: hud.text+="\nTOLLKEEPER   %d / 320" % fight.boss_hp
	markers[0].visible=not fight.unlocked or cargo
	markers[1].visible=fight.boss_hp<=0 and not cargo and not restored
	for i in 2: markers[i+2].visible=not found[i]
	for mark in markers: mark.rotate_y(dt*1.5)
	prompt.text="WASD  Move    •    Shift  Run    •    E  Interact    •    Space  Dodge    •    J / K  Cut / Reap    •    R  Throw    •    Tab  Lock"
