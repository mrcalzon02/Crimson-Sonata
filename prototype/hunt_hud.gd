extends Control
## Keep the lower center clear for the Hunter's weapon and enemy tells.
const IVORY=Color("fff2da")
const GOLD=Color("e6b87b")
const PANEL=Color("0d0914d9")
const LINE=Color("805963")
var state={}

func update_view(next:Dictionary):
	if state!=next:
		state=next
		queue_redraw()

func label(at:Vector2,line:String,px:int,color:Color=IVORY,center=false):
	var font=ThemeDB.fallback_font
	if center: at.x-=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
	draw_string_outline(font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,px,4,Color("0b0712d8"))
	draw_string(font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func meter(at:Vector2,w:float,ratio:float,tint:Color):
	draw_rect(Rect2(at,Vector2(w,8)),Color("493440"))
	draw_rect(Rect2(at,Vector2(w*clampf(ratio,0,1),8)),tint)

func _draw():
	if state.is_empty(): return
	var s=state
	draw_rect(Rect2(24,24,298,106),PANEL)
	draw_line(Vector2(24,24),Vector2(24,130),GOLD,2)
	label(Vector2(42,49),"B L O O D   H U N T E R     /     %02d" % s.level,14,GOLD)
	meter(Vector2(43,61),191,s.hp/float(s.max_hp),Color("dc4058"))
	meter(Vector2(43,82),191,s.stamina/float(s.max_stamina),Color("72c8b3"))
	label(Vector2(249,70),str(s.hp),14)
	label(Vector2(249,92),str(s.stamina),14)
	label(Vector2(42,116),"Blood  %d     •     Flasks  %d     •     Logs  %d / 3" % [s.blood,s.flasks,s.logs],14)
	var x=size.x-424
	draw_rect(Rect2(x,24,400,81),PANEL)
	draw_line(Vector2(x,24),Vector2(x+400,24),GOLD,1)
	label(Vector2(x+16,52),s.region,16,GOLD)
	label(Vector2(x+16,83),s.goal,17)
	if s.boss>=0:
		draw_rect(Rect2(size.x/2-163,24,326,62),PANEL)
		label(Vector2(size.x/2,50),"T H E   T O L L K E E P E R",14,GOLD,true)
		meter(Vector2(size.x/2-143,64),286,s.boss/320.,Color("da694b"))
	if s.status!="": label(Vector2(size.x/2,130),s.status,20,IVORY,true)
	if s.warning: label(Vector2(size.x/2,165),"Checkpoint unavailable",17,GOLD,true)
	if s.offer!="":
		var msg=("B    " if s.pad else "E    ")+s.offer
		var w=ThemeDB.fallback_font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+46
		var box=Rect2((size.x-w)*.5,size.y-151,w,46)
		draw_rect(box,PANEL)
		draw_rect(box,GOLD,false,1)
		label(box.get_center()+Vector2(0,7),msg,19,IVORY,true)
