extends Control
signal closed
const SIZE := Vector2(1180,650)
const TABS := ["Expedition","Recovered logs","Equipment","Controls"]
const LOCATIONS := ["West platform","Signal court","Triage room"]
const BRASS := Color("dbb581")
const BONE := Color("fff1da")
const MUTED := Color("c5b7ae")
const LINE := Color("71554b")
const RESUME := Rect2(954,575,185,49)
var data: Dictionary
var page := 0
var hot := -1
var plates := {}
var serif := SystemFont.new()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	serif.font_names = ["Georgia","Liberation Serif","DejaVu Serif","Times New Roman"]

func _plate(key: String, fraction: Rect2):
	if plates.has(key): return
	var path := "res://art/" + key + ".jpg"
	var img: Image
	if FileAccess.file_exists(path):
		img=Image.load_from_file(path)
	elif ResourceLoader.exists(path):
		img=load(path).get_image()
	if img == null or img.is_empty(): return
	if img.is_compressed() and img.decompress()!=OK: return
	var dim := Vector2(img.get_size())
	var cropped := img.get_region(Rect2i(Rect2(fraction.position*dim, fraction.size*dim)))
	plates[key] = ImageTexture.create_from_image(cropped)

func present(snapshot: Dictionary):
	data = snapshot
	_plate("hive",Rect2(0.23,0,0.55,1))
	_plate("region",Rect2(0.51,0.005,0.48,0.32))
	_plate("hunter",Rect2(0.01,0.007,0.31,0.975))
	page = 0
	hot = -1
	show()
	queue_redraw()

func _factor() -> float:
	return minf(size.x/1280.0,size.y/720.0)

func _tab(i: int) -> Rect2:
	return Rect2(40+i*275,90,275,53)

func _hit(pos: Vector2) -> int:
	var p := (pos-size/2)/maxf(_factor(),0.001)+SIZE/2
	if RESUME.has_point(p): return 4
	for i in 4:
		if _tab(i).has_point(p): return i
	return -1

func _input(event: InputEvent):
	if not is_visible_in_tree(): return
	var step := 0
	var leave := false
	if event is InputEventMouseMotion:
		hot = _hit(event.position)
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if hot >= 0 else CURSOR_ARROW
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: step = -1
			MOUSE_BUTTON_WHEEL_DOWN: step = 1
			MOUSE_BUTTON_LEFT:
				hot = _hit(event.position)
				if hot == 4: leave = true
				elif hot >= 0: page = hot
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_A,KEY_LEFT: step = -1
			KEY_D,KEY_RIGHT,KEY_TAB: step = 1
			KEY_ESCAPE,KEY_M,KEY_ENTER: leave = true
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_DPAD_LEFT: step = -1
			JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_DPAD_RIGHT: step = 1
			JOY_BUTTON_B,JOY_BUTTON_BACK: leave = true
	else: return
	get_viewport().set_input_as_handled()
	if leave:
		closed.emit()
		return
	page = posmod(page+step,4)
	queue_redraw()

func _text(x,y,line,px=19,tint=BONE,heading=false):
	draw_string(serif if heading else ThemeDB.fallback_font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func _paragraph(y,line,px=20):
	draw_multiline_string(ThemeDB.fallback_font,Vector2(488,y),line,HORIZONTAL_ALIGNMENT_LEFT,645,px,-1,MUTED)

func _row(y, label, value):
	_text(488,y,label,18,MUTED)
	_text(761,y,value,18)
	draw_line(Vector2(488,y+13),Vector2(1139,y+13),LINE)

func _art():
	var tram: bool = "tram" in data.region.to_lower()
	var key: String = ["region" if tram else "hive","region","hunter","hive"][page]
	var frame := Rect2(40,166,410,370)
	draw_rect(frame,Color("251722"))
	if plates.has(key):
		var image: Texture2D = plates[key]
		var dims := image.get_size()
		var ratio := maxf(frame.size.x/dims.x,frame.size.y/dims.y)
		if key == "hunter":
			ratio = frame.size.y/dims.y
			frame.size.x = dims.x * ratio
			frame.position.x = 245-frame.size.x/2
		var crop := frame.size/ratio
		draw_texture_rect_region(image,frame,Rect2((dims-crop)/2,crop),Color("e3d5c2"))
	else:
		for r in [94,102,150]:
			draw_arc(frame.get_center(),r,0,TAU,128,LINE,1.5,true)
		draw_circle(frame.get_center(),73,Color("a2334a"))
		draw_circle(frame.get_center()+Vector2(21,-10),66,Color("251722"))
	draw_rect(frame,BRASS,false,1)

func _draw():
	if data.is_empty(): return
	draw_rect(Rect2(Vector2.ZERO,size),Color("09070cdd"))
	var s := _factor()
	draw_set_transform((size-SIZE*s)/2,0,Vector2.ONE*s)
	draw_rect(Rect2(Vector2.ZERO,SIZE),Color("140f16"))
	draw_rect(Rect2(0,0,1180,76),Color("30151f"))
	draw_rect(Rect2(Vector2.ZERO,SIZE),LINE,false,2)
	_text(40,53,"Field journal",42,BONE,true)
	_text(791,46,"NYON     /     FIRST HUNT     •     PAUSED",16,BRASS)
	for i in 4:
		var box := _tab(i)
		if i==page or hot==i:
			draw_rect(box,Color("50202c") if i==page else Color("291923"))
		draw_line(box.position+Vector2(0,53),box.end,BRASS if i==page else LINE,3 if i==page else 1)
		_text(box.position.x+17,124,"0%d"%[i+1],15,BRASS)
		_text(box.position.x+57,125,TABS[i],21,BONE if i==page else MUTED)
	_art()
	var engineer: bool = data.get("engineer",false)
	match page:
		0:
			_text(488,201,data.region,36,BONE,true)
			_text(488,248,"CURRENT OBJECTIVE",16,BRASS)
			_paragraph(285,data.goal,22)
			var powered: bool = data.get("backup",false) if engineer else data.restored
			_row(380,"Clinic pumps","Running" if powered else "Offline")
			_row(427,"Rescue ramp","Lowered" if data.shortcut else "Raised")
			_row(474,"Recovered logs","%d  /  3" % (3-data.logs.count("")))
			_row(521,"Hunter level","%02d" % data.level)
		1:
			for i in 3:
				var y := 191+i*127
				_text(488,y,"0%d    /    %s" % [i+1,LOCATIONS[i].to_upper()],16,BRASS)
				_paragraph(y+34,data.logs[i] if data.logs[i] else "No record recovered.",19)
		2:
			var b: Dictionary = data.stats
			var buff := 5 if data.forged and not engineer else 0
			_text(488,201,("Tuned crescent" if engineer else "Honed scythe") if data.forged else "Hunter’s scythe",36,BONE,true)
			var art := "Learned" if data.unlocked else "Locked"
			if data.forged and engineer: art = "+8 damage on return"
			_row(244,"Returning Crescent",art)
			_row(289,"Light   /   Heavy","%d   /   %d damage" % [b.light+buff,b.heavy+buff])
			_row(334,"Health   /   Armor","%d of %d HP   /   %d%%" % [data.hp,b.health,b.armor])
			_row(379,"Stamina   /   Recovery","%d   /   %.2f per second" % [b.stamina,b.recovery])
			_row(424,"Blood   /   Rite","%d charges   /   %d damage" % [data.blood,b.spell])
			_row(469,"Flasks   /   Healing","%d left   /   %d HP each" % [data.flasks,b.healing])
			_row(514,"Blood Atlas","G  or  Start   •   In the Hive")
		3:
			var controls := [
				["Move   /   Sprint","WASD, Shift   •   Left stick, L3"],
				["Look   /   Zoom","Mouse, wheel   •   Right stick, ↑ ↓"],
				["Light   /   Heavy","J, K   •   X, Y"],
				["Throw   /   Lock","R, Tab   •   RB, R3"],
				["Dodge   /   Interact","Space, E   •   A, B"],
				["Blood   /   Flask","Q, F   •   LB, D-pad left"],
				["Blood Atlas in Hive","G   •   Start"],
				["Journal","M   •   Back"]
			]
			for i in controls.size():
				_row(191+i*46,controls[i][0],controls[i][1])
	draw_line(Vector2(40,558),Vector2(1140,558),LINE)
	_text(40,606,"←  →   /   LB  RB     Change page                     M   /   Esc   /   B     Resume",17,MUTED)
	draw_rect(RESUME,Color("93404d") if hot==4 else Color("702337"))
	draw_rect(RESUME,BRASS,false,1)
	_text(1008,607,"Resume",20)
