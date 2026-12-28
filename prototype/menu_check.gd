extends SceneTree
var menu = preload("field_menu.gd").new()
var failed := false

func _initialize():
	run.call_deferred()

func verify(ok,label):
	failed = failed or not ok
	print("PASS " if ok else "FAIL ", label)

func send(event):
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func key(code):
	var e := InputEventKey.new()
	e.keycode = code
	send(e)

func pad(code):
	var e := InputEventJoypadButton.new()
	e.button_index = code
	send(e)

func click(point):
	var e := InputEventMouseButton.new()
	e.position = (point-menu.SIZE/2)*menu._factor()+menu.size/2
	e.button_index = MOUSE_BUTTON_LEFT
	send(e)

func run():
	var layer := CanvasLayer.new()
	root.add_child(layer)
	menu.hide()
	layer.add_child(menu)
	menu.closed.connect(menu.hide)
	paused = true
	menu.present({"region":"Tram Grave","goal":"Find the pump cells in the last tram.","level":4,"forged":true,
		"stats":preload("atlas.gd").new().stats(),"hp":88,"flasks":2,"blood":1,"unlocked":true,
		"logs":["Dispatch 17   /   No passengers after dusk. Medical freight takes priority.","",
			"Triage 06   /   We unloaded the patients. Someone had crossed six names off the manifest before we arrived."],
		"engineer":true,"shortcut":true,"restored":true})
	await process_frame
	verify(menu.visible and menu.page==0 and menu.plates.size()==3,"journal opens with three plates")
	key(KEY_RIGHT)
	await process_frame
	verify(menu.page==1,"logs via keyboard")
	pad(JOY_BUTTON_RIGHT_SHOULDER)
	await process_frame
	verify(menu.page==2,"engineer equipment via gamepad")
	click(menu._tab(3).get_center())
	await process_frame
	verify(menu.page==3,"controls via mouse")
	pad(JOY_BUTTON_DPAD_RIGHT)
	verify(menu.page==0,"gamepad wrap")
	menu.plates.clear()
	menu.queue_redraw()
	await process_frame
	verify(menu.visible and menu.page==0,"journal remains open without plates")
	click(menu.RESUME.get_center())
	verify(not menu.visible,"resume click")
	for code in [KEY_M,KEY_ESCAPE]:
		menu.show()
		key(code)
		verify(not menu.visible,"keyboard resume")
	for code in [JOY_BUTTON_B,JOY_BUTTON_BACK]:
		menu.show()
		pad(code)
		verify(not menu.visible,"gamepad resume")
	quit(int(failed))
