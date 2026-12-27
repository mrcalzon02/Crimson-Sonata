extends SceneTree

# Run with godot --headless --fixed-fps 60 --script controller_check.gd
class Listener extends Node:
	var seen := []
	func _unhandled_key_input(event: InputEvent) -> void:
		if event.pressed:
			seen.append(event.keycode)

var failed := false
var listener := Listener.new()
var hunter := preload("hunter.gd").new()

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ",label)
	failed = failed or not ok

func box(at: Vector3, size: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	wall.add_child(collider)
	wall.position = at
	root.add_child(wall)
	return wall

func axis(id: JoyAxis, amount: float) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.device = 3
	motion.axis = id
	motion.axis_value = amount
	Input.parse_input_event(motion)

func button(id: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 3
	event.button_index = id
	event.pressed = pressed
	Input.parse_input_event(event)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func run() -> void:
	box(Vector3(0,-0.5,0),Vector3(30,1,40))
	box(Vector3(0,0.125,-4),Vector3(6,0.25,4))
	box(Vector3(0,0.25,-8),Vector3(6,0.50,4))
	box(Vector3(0,1,-10.5),Vector3(6,2,1))
	var wall := box(Vector3(0,1.5,2),Vector3(4,3,0.20))
	root.add_child(listener)
	root.add_child(hunter)
	await frames(10)
	verify(hunter.camera.global_position.z < 1.9 and hunter.camera.global_position.z > 1,"spring arm clears wall")
	wall.queue_free()
	axis(JOY_AXIS_LEFT_Y,-0.10)
	await frames(10)
	verify(hunter.camera.global_position.z > 4 and absf(hunter.position.z) < 0.001,"camera recovers and stick deadzone holds")
	for id in [JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_B,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_DPAD_LEFT]:
		button(id,true)
		button(id,false)
		await frames(3)
	verify(listener.seen == [KEY_J,KEY_K,KEY_R,KEY_TAB,KEY_E,KEY_Q,KEY_F],"single key dispatch per gamepad press")
	axis(JOY_AXIS_LEFT_Y,-1)
	await frames(50)
	verify(hunter.position.y>0.23 and hunter.position.z < -3,"walk up first curb")
	button(JOY_BUTTON_LEFT_STICK,true)
	await frames(30)
	verify(hunter.position.y>0.48 and hunter.velocity.z < -7,"sprint up second curb")
	await frames(30)
	verify(hunter.position.z > -10 and hunter.position.z < -9.5 and hunter.position.y < 0.52,"high wall blocks movement")
	axis(JOY_AXIS_LEFT_Y,0)
	button(JOY_BUTTON_LEFT_STICK,false)
	axis(JOY_AXIS_RIGHT_X,1)
	axis(JOY_AXIS_RIGHT_Y,1)
	button(JOY_BUTTON_DPAD_UP,true)
	await frames(30)
	verify(hunter.orbit.rotation.y < -0.8 and hunter.arm.rotation.x < -0.8 and hunter.zoom < 4.6,"right stick orbit and D-pad zoom")
	axis(JOY_AXIS_RIGHT_X,0)
	axis(JOY_AXIS_RIGHT_Y,0)
	axis(JOY_AXIS_LEFT_Y,-1)
	button(JOY_BUTTON_A,true)
	await frames(7)
	verify(hunter.dodging and hunter.position.x>0.4,"camera-relative dodge")
	await frames(35)
	verify(not hunter.dodging,"held button does not repeat dodge")
	hunter._controller_change(3,false)
	await frames(24)
	verify(hunter.motion_stick == Vector2.ZERO and hunter.velocity.length()<0.05,"disconnect releases movement")
	quit(int(failed))
