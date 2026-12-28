extends Control

signal entered
var background:Texture2D
var resume=false
var hot=false
const ACTION=Rect2(76,492,340,60)
const PAPER=Color("fff1d7")
const GOLD=Color("f2c181")

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var path="res://art/hive.jpg"
	if FileAccess.file_exists(path):
		var art=Image.load_from_file(path)
		if art: background=ImageTexture.create_from_image(art)
	elif ResourceLoader.exists(path):
		background=load(path)

func _text(x,y,line,px,tint):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("0c0a11"))
	var k=minf(size.x/1280,size.y/720)
	draw_set_transform((size-Vector2(1280,720)*k)*.5,0,Vector2.ONE*k)
	if background:
		draw_texture_rect(background,Rect2(0,0,1280,720),false)
	for i in 320:
		draw_rect(Rect2(i*4,0,4,720),Color(.043,.022,.059,.86*(1-smoothstep(.09,.73,i/320.0))+.055))
	draw_circle(Vector2(99,140),23,Color("c9394e"))
	draw_circle(Vector2(108,134),19,Color("1c101b"))
	_text(148,146,"N Y O N     /     F I R S T   H U N T",16,GOLD)
	_text(71,275,"CRIMSON",89,PAPER)
	_text(71,367,"SONATA",89,PAPER)
	draw_line(Vector2(78,401),Vector2(416,401),Color("b18163"),1)
	_text(78,440,"Six beds. One last tram.",23,PAPER)
	draw_rect(ACTION,Color("a53649") if hot else Color("771f36"))
	draw_rect(ACTION,GOLD,false,1)
	_text(102,530,"Continue hunt" if resume else "Awaken in the Ward",22,PAPER)
	_text(378,530,"›",28,GOLD)
	_text(77,587,"Enter  /  A     Begin       ·       M  in game     Journal",15,GOLD)
	_text(77,672,"0.2.2      •      DEVELOPMENT BUILD",13,Color("cebcb4"))

func _input(e):
	if not visible: return
	var accept=e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]: accept=true
	if e is InputEventMouse:
		var k=minf(size.x/1280,size.y/720)
		hot=ACTION.has_point((e.position-size*.5)/k+Vector2(640,360))
		queue_redraw()
		accept=hot and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	if accept:
		get_viewport().set_input_as_handled()
		entered.emit()
