extends CharacterBody3D

# Local forward is -Z. The camera stays independent of the turning rig.
var facing := Vector3.FORWARD
var dodging := false
var weapon := Node3D.new()
var rig := Node3D.new()
var torso := Node3D.new()
var braid := Node3D.new()
var shoulder: Node3D
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var free_arm: Node3D
var tails: Array[Node3D] = []
var orbit := Node3D.new()
var arm := SpringArm3D.new()
var camera := Camera3D.new()
var lock_position := Vector3.ZERO
var lock_ticks := 0
var roll_time := 0.0
var speed_scale:=1.0
var roll_scale:=1.0
var roll_dir := Vector3.FORWARD
var cut_time := 0.0
var cut_length := 0.35
var stride := 0.0
var pace := 0.0
var zoom := 4.6
var surfaces := {}
var dodge_buffer := 0.0
var breath := 0.0
var motion_stick := Vector2.ZERO
var camera_stick := Vector2.ZERO
var pad_sprint := false
var pad_id := -1
var fade_parts: Array[MeshInstance3D] = []
var last_fade := 0.0
const PAD_KEYS = {
	JOY_BUTTON_X: KEY_J, JOY_BUTTON_Y: KEY_K, JOY_BUTTON_RIGHT_SHOULDER: KEY_R,
	JOY_BUTTON_RIGHT_STICK: KEY_TAB, JOY_BUTTON_B: KEY_E,
	JOY_BUTTON_LEFT_SHOULDER: KEY_Q, JOY_BUTTON_DPAD_LEFT: KEY_F
}
const STEP_HEIGHT := 0.32

const IRON = 0x232132
const STEEL = 0x535266
const EDGE = 0xe4e3ef
const BRASS = 0xd39756
const COAT = 0x901927
const LINING = 0x530c20
const LEATHER = 0x1d1620
const HAIR = 0xece4ed

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.38
	floor_constant_speed = true
	floor_max_angle = deg_to_rad(49)
	var body := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.84
	capsule.radius = 0.31
	body.shape = capsule
	body.position.y = 0.92
	add_child(body)
	add_child(orbit)
	orbit.position.y = 1.38
	orbit.add_child(arm)
	arm.rotation.x = -0.22
	arm.spring_length = zoom
	var camera_shape := SphereShape3D.new()
	camera_shape.radius = 0.18
	arm.shape = camera_shape
	arm.margin = 0.06
	Input.joy_connection_changed.connect(_controller_change)
	arm.collision_mask = 1
	arm.add_excluded_object(get_rid())
	arm.add_child(camera)
	camera.fov = 61
	camera.near = 0.055
	camera.current = true
	_build_rig()
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _joint(parent: Node3D, pos: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = pos
	parent.add_child(joint)
	return joint

func _piece(parent: Node3D, mesh: Mesh, pos: Vector3, tint: int) -> MeshInstance3D:
	if not surfaces.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.hex((tint << 8) | 255)
		if tint in [STEEL, EDGE, BRASS, IRON]:
			mat.metallic = 0.54
			mat.roughness = 0.34
		if tint in [EDGE, BRASS, COAT, HAIR]:
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = 0.24
		surfaces[tint] = mat
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.material_override = surfaces[tint]
	parent.add_child(part)
	fade_parts.append(part)
	return part

func _oval(parent: Node3D, pos: Vector3, size: Vector3, tint: int) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radial_segments = 12
	m.rings = 6
	var piece := _piece(parent,m,pos,tint)
	piece.scale = size
	return piece

func _taper(parent: Node3D, pos: Vector3, height: float, bottom: float, top: float, tint: int, depth := 1.0) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.radial_segments = 12
	m.height = height
	m.bottom_radius = bottom
	m.top_radius = top
	var piece := _piece(parent,m,pos,tint)
	piece.scale.z = depth
	return piece

func _build_rig() -> void:
	add_child(rig)
	rig.position.y = 0.91
	rig.add_child(torso)
	_taper(torso,Vector3(0,0,0),0.25,0.235,0.148,LINING,0.72)
	_taper(torso,Vector3(0,0.21,0),0.25,0.144,0.209,IRON,0.76)
	_oval(torso,Vector3(0,0.37,-0.025),Vector3(0.46,0.135,0.35),STEEL)
	_taper(torso,Vector3(0,0.10,0),0.058,0.178,0.169,BRASS,0.79)
	_taper(torso,Vector3(0,0.499,0),0.16,0.14,0.132,IRON,0.84)
	_oval(torso,Vector3(0,0.674,-0.025),Vector3(0.244,0.166,0.253),0xc5886d)
	_oval(torso,Vector3(0,0.732,0.018),Vector3(0.293,0.15,0.297),HAIR)
	_taper(torso,Vector3(0,0.635,-0.032),0.084,0.121,0.134,IRON)
	torso.add_child(braid)
	braid.position = Vector3(0,0.78,0.13)
	_oval(braid,Vector3.ZERO,Vector3(0.126,0.07,0.15),BRASS)
	_taper(braid,Vector3(0,-0.374,0.047),0.77,0.018,0.082,HAIR)
	_taper(braid,Vector3(0.043,-0.315,0.083),0.65,0.011,0.051,0xc5bbcd)
	for side in [-1.0,1.0]:
		var s: float = side
		_oval(torso,Vector3(0.108*s,0.669,-0.079),Vector3(0.071,0.129,0.091),HAIR)
		_oval(torso,Vector3(0.052*s,0.696,-0.142),Vector3(0.052,0.009,0.02),LEATHER)
		var leg := _joint(rig,Vector3(0.104*s,0,0))
		legs.append(leg)
		_taper(leg,Vector3(0,-0.215,0),0.44,0.067,0.095,LEATHER)
		var knee := _joint(leg,Vector3(0,-0.42,0))
		knees.append(knee)
		_taper(knee,Vector3(0,-0.181,0),0.457,0.049,0.083,IRON)
		_taper(leg,Vector3(0,-0.40,0),0.033,0.081,0.086,BRASS)
		_oval(knee,Vector3(0,-0.014,-0.057),Vector3(0.14,0.098,0.085),STEEL)
		_oval(knee,Vector3(0,-0.426,-0.052),Vector3(0.129,0.066,0.248),LEATHER)
		var tail := _joint(torso,Vector3(s*0.108,0.077,0.096))
		tails.append(tail)
		tail.rotation.z = -s*0.15
		_taper(tail,Vector3(0,-0.376,0),0.756,0.149,0.089,COAT,0.27)
		_taper(tail,Vector3(0,-0.710,0),0.019,0.149,0.147,BRASS,0.28)
		_taper(tail,Vector3(s*0.12,-0.237,-0.075),0.5,0.078,0.045,LINING,0.88)
		var upper := _joint(torso,Vector3(s*0.241,0.424,0))
		if s > 0:
			shoulder = upper
		else:
			free_arm = upper
		upper.rotation.z = s*0.19
		_taper(upper,Vector3(0,-0.154,0),0.313,0.052,0.066,LEATHER)
		_oval(upper,Vector3.ZERO,Vector3(0.222,0.098,0.26),STEEL)
		_taper(upper,Vector3(0,-0.042,0),0.039,0.112,0.098,BRASS)
		var lower := _joint(upper,Vector3(0,-0.293,0))
		lower.rotation.x = 0.92 if s > 0 else 0.3
		_taper(lower,Vector3(0,-0.144,0),0.261,0.043,0.064,LINING)
		_oval(lower,Vector3(0,-0.288,0),Vector3(0.117,0.073,0.133),LEATHER)
		if s > 0:
			lower.add_child(weapon)
			weapon.position.y = -0.288
	_build_weapon()
	_animate(0.0)

func _build_weapon() -> void:
	_taper(weapon,Vector3(0,0.134,0),2.195,0.024,0.022,LEATHER)
	for y in [-0.938,-0.23,0.22,0.95,1.19]:
		_taper(weapon,Vector3(0,y,0),0.071,0.034,0.034,BRASS)
	_oval(weapon,Vector3(0,1.154,0),Vector3(0.149,0.075,0.12),COAT)
	# Bent crescent with a tapered cutting edge and a weighted pommel.
	_taper(weapon,Vector3(0,-1.02,0),0.114,0.024,0.035,COAT)
	_taper(weapon,Vector3(0,-1.09,0),0.036,0.001,0.032,BRASS)
	var last := Vector3(0.087,1.16,0)
	for i in range(1,15):
		var t := i / 14.0
		var next := Vector3(0.087 - sin(1.55*t)*1.15,1.16 + 0.28*t - 0.88*t*t,0)
		var segment := _taper(weapon,(last+next)/2.0,next.distance_to(last)+0.009,0.108*(1.0-t+1.0/14),0.108*(1.0-t),EDGE,0.22)
		segment.rotation.z = atan2(last.x-next.x,next.y-last.y)
		last = next

func aim_at(point: Vector3) -> void:
	lock_position = point
	lock_ticks = 2

func swing(heavy: bool) -> void:
	cut_length = 0.80 if heavy else 0.35
	cut_time = cut_length

func _reset_controller() -> void:
	motion_stick = Vector2.ZERO
	camera_stick = Vector2.ZERO
	pad_sprint = false
	dodge_buffer = 0
	pad_id = -1

func _controller_change(device: int, connected: bool) -> void:
	if not connected and pad_id == device:
		_reset_controller()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_reset_controller()

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion or event is InputEventJoypadButton:
		if pad_id != event.device:
			_reset_controller()
			pad_id = event.device
	if event is InputEventJoypadMotion:
		match event.axis:
			JOY_AXIS_LEFT_X: motion_stick.x = event.axis_value
			JOY_AXIS_LEFT_Y: motion_stick.y = event.axis_value
			JOY_AXIS_RIGHT_X: camera_stick.x = event.axis_value
			JOY_AXIS_RIGHT_Y: camera_stick.y = event.axis_value
	elif event is InputEventJoypadButton:
		if PAD_KEYS.has(event.button_index):
			# Route through the same gameplay handlers as keyboard input.
			var key := InputEventKey.new()
			key.keycode = PAD_KEYS[event.button_index]
			key.pressed = event.pressed
			Input.parse_input_event.call_deferred(key)
		match event.button_index:
			JOY_BUTTON_LEFT_STICK: pad_sprint = event.pressed
			JOY_BUTTON_A:
				if event.pressed and is_physics_processing():
					dodge_buffer = 0.15
			JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN:
				if event.pressed:
					zoom = clampf(zoom + (-0.4 if event.button_index == JOY_BUTTON_DPAD_UP else 0.4),2.25,7.5)
		get_viewport().set_input_as_handled()

func _analog(value: Vector2) -> Vector2:
	var strength := clampf((value.length()-0.18)/0.82,0,1)
	return value.normalized()*strength

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE and is_physics_processing():
		dodge_buffer = 0.15
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		orbit.rotate_y(-event.relative.x*0.003)
		arm.rotation.x = clampf(arm.rotation.x-event.relative.y*0.003,-1.08,0.38)
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			MOUSE_BUTTON_WHEEL_UP: zoom = maxf(2.25,zoom-0.4)
			MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(7.5,zoom+0.4)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Probe the tread beyond the capsule rim. Lift only by the vertical rise,
# so movement speed and blocking geometry are still handled by move_and_slide.
func _step_up(displacement: Vector3) -> void:
	if not is_on_floor() or displacement.length_squared() < 0.000001:
		return
	var wall := KinematicCollision3D.new()
	if not test_move(global_transform,displacement,wall) or wall.get_normal().y >= cos(floor_max_angle):
		return
	var lift := Vector3.UP*STEP_HEIGHT
	if test_move(global_transform,lift):
		return
	var raised := global_transform.translated(lift)
	var ahead := displacement + displacement.normalized()*0.32
	if test_move(raised,ahead):
		return
	var tread := KinematicCollision3D.new()
	if not test_move(raised.translated(ahead),-lift,tread) or tread.get_normal().y < cos(floor_max_angle):
		return
	var rise := STEP_HEIGHT + tread.get_travel().y
	if rise > 0.01:
		global_position.y += rise
		orbit.position.y = maxf(1.02,orbit.position.y-rise)

func _physics_process(dt: float) -> void:
	var look := _analog(camera_stick)
	look.x += float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT))
	look.y += float(Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_UP))
	orbit.rotate_y(-look.x*dt*2.7)
	arm.rotation.x = clampf(arm.rotation.x-look.y*dt*1.9,-1.08,0.38)
	arm.spring_length = move_toward(arm.spring_length,zoom,dt*5)
	var locked := lock_ticks > 0
	if locked:
		lock_ticks -= 1
		var offset := lock_position-global_position
		offset.y = 0
		if offset.length_squared() > 0.01:
			facing = offset.normalized()
			orbit.rotation.y = lerp_angle(orbit.rotation.y,atan2(-facing.x,-facing.z),1.0-exp(-dt*10))
	var stick := _analog(motion_stick)
	stick.x += float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
	stick.y += float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
	var direction := orbit.basis * Vector3(stick.x,0,stick.y).limit_length()
	roll_time = maxf(0,roll_time-dt)
	if roll_time <= 0 and cut_time <= 0 and is_on_floor() and dodge_buffer > 0:
		dodge_buffer = 0
		roll_time = 0.60
		roll_dir = direction.normalized() if direction.length_squared() > 0.01 else facing
	dodge_buffer = maxf(0,dodge_buffer-dt)
	dodging = roll_time > 0.30
	if not locked and direction.length_squared() > 0.01 and cut_time <= 0:
		facing = direction.normalized()
	var speed := 7.9 if Input.is_key_pressed(KEY_SHIFT) or pad_sprint else 4.8
	if cut_time > 0:
		speed *= 0.36
	var travel := roll_dir*10.7*roll_scale if dodging else direction*speed*speed_scale
	var horizontal := Vector3(velocity.x,0,velocity.z)
	var acceleration := 55.0 if is_on_floor() else 14.0
	if not dodging:
		travel = horizontal.move_toward(travel,acceleration*dt)
	velocity.x = travel.x
	velocity.z = travel.z
	orbit.position.y = lerpf(orbit.position.y,1.38,1.0-exp(-dt*13))
	_step_up(travel*dt)
	velocity.y = -0.4 if is_on_floor() else velocity.y-dt*21
	move_and_slide()
	cut_time = maxf(0,cut_time-dt)
	var ground_speed := Vector3(get_real_velocity().x,0,get_real_velocity().z).length()
	pace = move_toward(pace,minf(1,ground_speed/4.8),dt*9)
	stride += dt*ground_speed*2.2*(-1 if travel.dot(facing)<0 else 1)
	# Fade the rig when backed against a wall to keep nearby threats visible.
	var fade := 1.0-smoothstep(0.38,1.15,arm.get_hit_length())
	if not is_equal_approx(last_fade,fade):
		for part in fade_parts:
			part.transparency = fade
		last_fade = fade
	_animate(dt)

func _animate(dt: float) -> void:
	var swing_phase := 1.0-cut_time/cut_length
	breath += dt*2.4
	var idle := sin(breath)*(1.0-pace)
	var strike := sin(PI*swing_phase)
	var crouch := sin(PI*clampf((0.60-roll_time)/0.32,0,1))
	var impact := 22.0/48 if cut_length > 0.5 else 7.0/21
	var arc := smoothstep(impact-0.15,impact+0.16,swing_phase)
	free_arm.rotation.x = -sin(stride)*pace*0.48 + strike*0.64 + idle*0.04
	var yaw := atan2(-facing.x,-facing.z)
	rig.rotation.y = lerp_angle(rig.rotation.y,yaw,1.0-exp(-dt*20))
	rig.position.y = 0.91+0.009*idle-0.048*absf(sin(stride))*pace-0.24*crouch
	torso.rotation.x = -pace*0.16-0.78*crouch
	torso.rotation.y = sin(stride)*pace*0.11+strike*(arc-0.48)*1.31
	shoulder.rotation.x = 0.13+strike*1.58
	shoulder.rotation.y = strike*(arc-0.48)*2.6
	weapon.rotation = Vector3(-1.48 + 0.32*strike,0,-0.55-strike*0.96)
	braid.rotation.x = -0.32-pace*0.55-0.09*pace*sin(stride)
	braid.rotation.z = 0.18+sin(stride*0.55)*pace*0.22-strike*0.56
	for i in range(2):
		var step := sin(stride+PI*i)*pace
		var bend := maxf(0,cos(stride+PI*i))*pace*0.78 + crouch*1.29
		legs[i].rotation.x = step*0.50+bend*0.53
		knees[i].rotation.x = -bend
		tails[i].rotation.x = -0.36-pace*0.54+step*0.14
