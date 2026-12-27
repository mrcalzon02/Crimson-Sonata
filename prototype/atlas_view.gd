extends Control

signal changed
signal closed

const PAGE := Vector2(1280,720)
const HUB := Vector2(398,360)
const INK := Color("100f19")
const GOLD := Color("e3b975")
const PAPER := Color("fff1da")
const DIM := Color("ac989b")
const RUBY := Color("dc405a")
const MUTED := Color("584251")
const INVEST := Rect2(845,448,356,54)
const RESET := Rect2(845,513,356,43)
const CLOSE := Rect2(1126,47,83,36)
var selected := 0
var model
var note := ""
var confirming := false
var pointer := Vector2(-1,-1)
var points := PackedVector2Array()

func setup(source) -> void:
	model = source
	_refresh()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for id in 400:
		points.append(_radial(id/20,36+12.5*(1+id%20)))
	visibility_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	confirming = false
	note = ""
	pointer = Vector2(-1,-1)
	queue_redraw()

func _radial(spoke: int, radius: float) -> Vector2:
	return HUB + Vector2.UP.rotated(spoke*TAU/20)*radius

func _factor() -> float:
	return maxf(0.01,minf(size.x/PAGE.x,size.y/PAGE.y))

func _label(pos: Vector2, value: String, px: int, color: Color, centered := false) -> void:
	var font := ThemeDB.fallback_font
	if centered:
		pos.x -= font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2
	draw_string(font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _button(area: Rect2, caption: String, primary := false) -> void:
	var over := area.has_point(pointer)
	draw_rect(area,Color("a92d48") if primary else Color("291c29"))
	draw_rect(area,PAPER if over else GOLD if primary else MUTED,false,2 if over else 1)
	_label(area.get_center()+Vector2(0,6),caption,18 if primary else 15,PAPER if primary or over else GOLD,true)

func _link(a: int, b: int) -> void:
	var lit: bool = a in model.owned and b in model.owned
	draw_line(points[a],points[b],GOLD if lit else MUTED,2 if lit else 1,true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if not model or points.size()!=400:
		return
	var scale_by := _factor()
	draw_set_transform((size-PAGE*scale_by)/2,0,Vector2.ONE*scale_by)
	for i in range(12,0,-1):
		draw_circle(HUB,26*i,Color(0.53,0.06,0.18,0.032))
	for r in [37,98.5,161,223.5,286,299,303]:
		draw_arc(HUB,r,0,TAU,180,MUTED,1,true)
	for s in 20:
		var chosen := selected/20 == s
		_label(_radial(s,330)+Vector2(0,5),model.PATHS[s][0],17 if chosen else 15,PAPER if chosen else GOLD,true)
		draw_line(_radial(s,30),points[s*20],GOLD if s*20 in model.owned else MUTED,1,true)
	for id in 400:
		if id%20 < 19:
			_link(id,id+1)
		if id%20 in [4,9,14]:
			_link(id,(id+20)%400)
	draw_line(_radial(selected/20,34),points[selected],Color("e8bc7644"),4,true)
	for id in 400:
		var pos := points[id]
		var owned: bool = id in model.owned
		var border := GOLD if owned or id%20==19 else RUBY if id%20==0 else DIM
		var radius := 4.6 if id%20 in [4,9,14] else 3.0
		if id%20==19:
			var diamond := PackedVector2Array([pos+Vector2.UP*8,pos+Vector2.RIGHT*8,pos+Vector2.DOWN*8,pos+Vector2.LEFT*8])
			draw_colored_polygon(diamond,border)
			radius = 4
		draw_circle(pos,radius,border,true,-1,true)
		if not owned:
			draw_circle(pos,radius-1.15,INK,true,-1,true)
	draw_circle(points[selected],8,PAPER,false,1.6,true)
	draw_circle(HUB,27,RUBY,true,-1,true)
	draw_circle(HUB+Vector2(9,-5),23,Color("241324"),true,-1,true)

	draw_rect(Rect2(796,0,484,720),Color("17121e"))
	draw_line(Vector2(796,0),Vector2(796,720),MUTED,1)
	_label(Vector2(845,70),"H I V E    /    L U M I N O U S",14,GOLD)
	_button(CLOSE,"Close")
	_label(Vector2(842,133),"Blood Atlas",45,PAPER)
	_label(Vector2(845,177),"%d  /  %d points available" % [model.budget-model.owned.size(),model.budget],21,GOLD)
	draw_line(Vector2(845,210),Vector2(1201,210),MUTED,1)
	var depth := selected%20+1
	var category := "KEYSTONE" if depth == 20 else "BRIDGE" if depth%5==0 else "MINOR"
	_label(Vector2(845,250),"%s   /   %02d of 20   /   %s" % [model.PATHS[selected/20][0],depth,category],16,GOLD)
	draw_multiline_string(ThemeDB.fallback_font,Vector2(845,294),model.describe(selected),HORIZONTAL_ALIGNMENT_LEFT,356,19,5,PAPER)
	_label(Vector2(845,427),note,15,Color("ff99a2"))
	_button(INVEST,"Refund node" if selected in model.owned else "Invest 1 point",true)
	_button(RESET,"Confirm refund of every node" if confirming else "Refund all",false)
	_label(Vector2(845,605),"← →   Discipline       ↑ ↓   Depth",16,DIM)
	_label(Vector2(845,634),"Enter   Invest / refund       Backspace   Reset",15,DIM)
	_label(Vector2(845,663),"G / Esc   Return to the Hive",15,DIM)

func _select(id: int) -> void:
	selected = posmod(id,400)
	confirming = false
	note = ""
	queue_redraw()

func _toggle() -> void:
	confirming = false
	if model.toggle(selected):
		note = ""
		changed.emit()
	else:
		note = "Keep a path to the center." if selected in model.owned else "Check points and connect to an active node."
	queue_redraw()

func _reset() -> void:
	if confirming:
		model.reset()
		_refresh()
		changed.emit()
	else:
		confirming = true
		note = "Press again to return all invested points."
		queue_redraw()

func _pick() -> void:
	if INVEST.has_point(pointer):
		_toggle()
	elif RESET.has_point(pointer):
		_reset()
	elif CLOSE.has_point(pointer):
		closed.emit()
	else:
		for id in 400:
			if pointer.distance_squared_to(points[id]) <= 38:
				_select(id)
				return
		for s in 20:
			if Rect2(_radial(s,330)-Vector2(36,12),Vector2(72,24)).has_point(pointer):
				_select(s*20 + selected%20)
				return
		_refresh()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not model:
		return
	if event is InputEventMouse:
		pointer = (get_global_transform_with_canvas().affine_inverse()*event.position - size*0.5)/_factor()+PAGE*0.5
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_pick()
		queue_redraw()
	elif event is InputEventKey or event is InputEventJoypadButton:
		if not event.pressed:
			return
		var code: int
		if event is InputEventKey:
			code = event.keycode
			if event.echo and code not in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
				return
		else:
			code = {JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,
				JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT}.get(event.button_index,0)
		if code in [KEY_G,KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			closed.emit()
			return
		match code:
			KEY_LEFT: _select(selected-20)
			KEY_RIGHT: _select(selected+20)
			KEY_UP: _select(selected+int(selected%20<19))
			KEY_DOWN: _select(selected-int(selected%20>0))
			KEY_ENTER, KEY_KP_ENTER: _toggle()
			KEY_BACKSPACE: _reset()
			_: return
	else:
		return
	get_viewport().set_input_as_handled()
