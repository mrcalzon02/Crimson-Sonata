extends Node3D
## First Hunt. All range checks use metres, all attack timings use 60 Hz ticks.
const GUARD_POST := Vector3(0,0,12)
var guard := CharacterBody3D.new()
var mask := Node3D.new()
var guard_hp := 54
var guard_wind := 0
var guard_rest := 0
var guard_heading := Vector3.BACK
var blood := 0
var flasks := 2
var harvested := false
var forged := false
var tuned := false
var focus: CharacterBody3D
var cast_target: CharacterBody3D
const HOME := Vector3(0, 0, -40)
const PATTERNS := [
	# name, tell, recovery, damage, range, half angle
	["Hook", 39, 45, 45, 3.6, 70],
	["Crush", 67, 62, 70, 4.4, 38],
	["Backlash", 28, 29, 39, 3.1, 115],
	["Bell wave", 54, 43, 42, 16.0, 14]
]
const ARTS := {
	"light": [7, 21, 16, 18, 3.25],
	"heavy": [22, 48, 31, 39, 3.75],
	"cast": [12, 38, 0, 60, 23.0],
	"flask": [25, 52, 0, 45, 0.0],
	"throw": [8, 16, 28, 14, 12.0]
}
var build_stats:Dictionary={"health":100,"stamina":100,"recovery":38.0,"light":18,"heavy":39,"spell":60,"healing":45,"armor":0,"reach":146}
var hp := 100

func apply_build(stats:Dictionary):
	var full=hp==build_stats.health
	build_stats=stats
	hp=stats.health if full else mini(hp,stats.health)
	stamina=minf(stamina,stats.stamina)
	hunter.speed_scale=stats.speed/5.0
	hunter.roll_scale=stats.travel/175.0

func wound(amount:int):
	hp=maxi(0,hp-maxi(1,roundi(amount*(1.0-build_stats.armor/100.0))))

var boss_hp := 320
var unlocked := false
var stamina := 100.0
var status := ""
var locked := false
var hunter
var boss := CharacterBody3D.new()
var crown := Node3D.new()
var pupil := Node3D.new()
var tell := MeshInstance3D.new()
var limbs: Array[Array] = []
var attack := ""
var queued := ""
var buffer := 0
var tick := 0
var wind := 0
var rest := 0
var pattern := 0
var sequence := 0
var committed := Vector3.BACK
var time := 0.0
var flash := 0
var blade: Node3D
var flight := Vector3.ZERO
var travelled := 0.0
var returning := false
var hit_pass := false
var blocked := 0

func _surface(color: Color, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if glow > 0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return m

func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, size: Vector3) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = mat
	parent.add_child(obj)
	obj.position = pos
	obj.scale = size
	return obj

func setup(player) -> void:
	hunter = player
	add_child(boss)
	boss.name = "Tollkeeper"
	boss.position = HOME
	boss.add_child(crown)
	var collider := CollisionShape3D.new()
	collider.shape = CapsuleShape3D.new()
	collider.shape.radius = 0.84
	collider.shape.height = 3.7
	collider.position.y = 1.85
	boss.add_child(collider)
	var bone := _surface(Color("e1b690"), 0.23)
	var ink := _surface(Color("27182e"))
	var garnet := _surface(Color("8f1538"), 0.18)
	var fire := _surface(Color("ff1637"), 3.5)
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 8
	var thorn := CylinderMesh.new()
	thorn.top_radius = 0
	thorn.bottom_radius = 0.5
	thorn.radial_segments = 8
	_part(crown, ball, ink, Vector3.ZERO, Vector3(2.3, 2.9, 1.8))
	_part(crown, ball, garnet, Vector3(0,0,0.62), Vector3(2.14,1.28,0.86))
	crown.add_child(pupil)
	pupil.position.z = 0.99
	_part(pupil, ball, fire, Vector3.ZERO, Vector3(1.68,0.59,0.35))
	_part(pupil, ball, ink, Vector3(0,0,0.14), Vector3(0.17,0.60,0.14))
	for i in range(-3, 4):
		var spike := _part(crown, thorn, bone, Vector3(i*0.31, 1.38-abs(i)*0.13,0), Vector3(0.38, 1.6-abs(i)*0.21,0.36))
		spike.rotation.z = -i*0.24
	for i in 10:
		var chain := []
		for j in 7:
			var r := 0.46 - j*0.06
			chain.append(_part(boss, ball, bone if j==6 else (ink if i%2 else garnet),Vector3.ZERO,Vector3(r,r,r)))
		limbs.append(chain)
	boss.add_child(tell)
	var danger := _surface(Color("ff193d"), 1.3)
	danger.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	danger.albedo_color.a = 0.43
	danger.cull_mode = BaseMaterial3D.CULL_DISABLED
	tell.material_override = danger
	tell.visible = false
	add_child(guard)
	guard.name = "Pallbearer"
	var shell := CollisionShape3D.new()
	shell.shape = CapsuleShape3D.new()
	shell.shape.radius = 0.5
	shell.shape.height = 2.0
	shell.position.y = 1
	guard.add_child(shell)
	guard.add_child(mask)
	_part(mask,ball,ink,Vector3.ZERO,Vector3(1,1.6,0.85))
	_part(mask,ball,bone,Vector3(0,0.3,0.36),Vector3(0.68,0.79,0.34))
	_part(mask,ball,fire,Vector3(0,0.33,0.5),Vector3(0.48,0.13,0.12))
	for sign_x in [-1,1]:
		for j in 3:
			var hook := _part(mask,thorn,garnet,Vector3(sign_x*(0.47+j*0.14),0.18-j*0.12,0.04),Vector3(0.26,1.52,0.26))
			hook.rotation.z = PI + sign_x*(0.17+j*0.25)
		var horn := _part(mask,thorn,bone,Vector3(sign_x*0.3,0.81,0),Vector3(0.24,0.74,0.27))
		horn.rotation.z = -sign_x*0.34
	retry()
	_pose()

func retry() -> void:
	harvested = false
	flasks = 2
	blood = 0
	guard_hp = 54
	guard.visible = true
	guard.collision_layer = 1
	guard.position = GUARD_POST
	guard.rotation = Vector3.ZERO
	guard_wind = 0
	guard_rest = 0
	mask.position.y = 1
	mask.rotation = Vector3.ZERO
	focus = null
	cast_target = null
	hp = build_stats.health
	boss_hp = 320
	stamina = build_stats.stamina
	boss.position = HOME
	boss.rotation.y = 0
	boss.visible = true
	boss.collision_layer = 1
	locked = false
	tell.visible = false
	sequence = 0
	wind = 0
	rest = 0
	flash = 0
	attack = ""
	queued = ""
	buffer = 0
	status = ""
	_catch()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo:
		queue_attack({KEY_Q:"cast",KEY_F:"flask",KEY_J:"light",KEY_K:"heavy",KEY_R:"throw",KEY_TAB:"lock"}.get(event.keycode, ""))

func queue_attack(action: String) -> void:
	if not hunter or hp <= 0:
		return
	if action == "lock":
		focus = null if locked else _nearest()
		locked = focus != null
	elif ARTS.has(action) and (action != "throw" or unlocked):
		queued = action
		buffer = 9

func _physics_process(delta: float) -> void:
	if not hunter or hp <= 0:
		return
	time += delta
	var gap: Vector3 = hunter.global_position - boss.global_position
	if locked and not _valid(focus,24):
		locked = false
	if locked:
		hunter.aim_at(focus.global_position)
	if attack == "":
		stamina = minf(build_stats.stamina, stamina + delta * build_stats.recovery)
		if buffer > 0 and not hunter.dodging and not blade and stamina >= ARTS[queued][2]:
			if queued == "cast":
				cast_target = _nearest()
				if blood == 0 or not cast_target:
					buffer = 0
				else:
					blood -= 1
			elif queued == "flask":
				if flasks == 0 or hp >= build_stats.health:
					buffer = 0
				else:
					flasks -= 1
			if buffer > 0:
				attack = queued
				stamina -= ARTS[attack][2]
				buffer = 0
				tick = 0
				if attack in ["light","heavy","throw"]:
					hunter.swing(attack == "heavy")
	buffer = maxi(0, buffer - 1)
	if attack != "":
		tick += 1
		var art: Array = ARTS[attack]
		if tick == art[0]:
			if attack == "throw":
				_launch()
			elif attack == "flask":
				hp = mini(build_stats.health, hp + build_stats.healing)
			elif attack == "cast":
				if _valid(cast_target, art[4]):
					_strike(cast_target, build_stats.spell)
			else:
				for foe in [guard,boss]:
					var direction: Vector3 = foe.global_position - hunter.global_position
					if hunter.facing.dot(direction.normalized()) > 0.3 and _valid(foe,art[4]*build_stats.reach/146.0):
						_strike(foe, build_stats[attack] + (5 if forged and not tuned else 0))
		if tick >= art[1]:
			attack = ""
	if blade:
		_fly(delta)
	status = ""
	if boss_hp > 0:
		_ai(gap)
		_pose()
	if guard_hp > 0:
		_patrol()
	if locked:
		status = "LOCK  ·  " + status if status else "Locked on"
	elif status.is_empty() and _nearest():
		status = "Tab  ·  Lock on"
	if wind == 0 and guard_wind == 0:
		if blade:
			status = "Returning Crescent" if returning else "Scythe in flight"
		elif attack in ["cast","flask"]:
			status = "Blood rite" if attack == "cast" else "Drinking"

func _valid(foe: CharacterBody3D, radius: float) -> bool:
	if not unlocked or not foe or (guard_hp if foe == guard else boss_hp) <= 0:
		return false
	return hunter.global_position.distance_to(foe.global_position) <= radius and _wall(hunter.global_position+Vector3.UP,foe.global_position+Vector3.UP).is_empty()

func _nearest() -> CharacterBody3D:
	var closest: CharacterBody3D
	var radius := 23.0
	for foe in [guard,boss]:
		if _valid(foe,radius):
			closest = foe
			radius = hunter.global_position.distance_to(foe.global_position)
	return closest

func _strike(foe: CharacterBody3D, amount: int) -> void:
	if foe == boss:
		_damage(amount)
	elif unlocked and guard_hp > 0:
		guard_hp = maxi(0, guard_hp - amount)
		if guard_hp == 0:
			guard.collision_layer = 0
			mask.rotation.x = PI/2
			mask.position.y = 0.4
			guard_wind = 0
			if focus == guard:
				locked = false

func can_harvest() -> bool:
	return hp > 0 and guard_hp == 0 and not harvested and hunter.global_position.distance_to(guard.global_position) <= 2.8 and _wall(hunter.global_position+Vector3.UP,guard.global_position+Vector3.UP).is_empty()

func harvest() -> bool:
	if not can_harvest():
		return false
	restore_harvested()
	blood += 1
	return true

func restore_harvested() -> void:
	harvested = true
	guard_hp = 0
	guard.visible = false
	guard.collision_layer = 0
	guard_wind = 0
	if focus == guard:
		locked = false

func _patrol() -> void:
	var offset: Vector3 = hunter.global_position - guard.global_position
	mask.position.y = 1.0 + sin(time*4)*0.08 + guard_wind*0.009
	mask.rotation.x = -0.52 if guard_wind else (0.6 if guard_rest > 31 else 0.0)
	if guard_wind > 0:
		guard_wind -= 1
		status = "Rake  ·  %.2fs" % (guard_wind/60.0)
		if guard_wind == 0:
			guard_rest = 42
			if not hunter.dodging and guard_heading.dot(offset.normalized()) > 0.4 and _valid(guard,3.0):
				wound(32)
	elif guard_rest > 0:
		guard_rest -= 1
	elif _valid(guard,13):
		guard.rotation.y = atan2(offset.x,offset.z)
		if offset.length() <= 2.5:
			guard_heading = offset.normalized()
			guard_wind = 36
		else:
			var goal := Vector3(clampf(hunter.global_position.x,-4,4),0,clampf(hunter.global_position.z,4,20))
			guard.velocity = (goal - guard.global_position).limit_length() * 3.8
			guard.move_and_slide()
	if status.is_empty() and offset.length() <= 20:
		status = "Pallbearer  ·  %d HP" % guard_hp

func _wall(a: Vector3, b: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(a, b, 1, [boss.get_rid(), guard.get_rid(), hunter.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query)

func _clear() -> bool:
	return _wall(hunter.global_position + Vector3.UP, boss.global_position + Vector3.UP).is_empty()

func _damage(amount: int) -> void:
	if not unlocked or boss_hp <= 0:
		return
	boss_hp = maxi(0, boss_hp - amount)
	flash = 7
	if boss_hp == 0:
		boss.visible = false
		boss.collision_layer = 0
		locked = false
		wind = 0

func _launch() -> void:
	blade = hunter.weapon.duplicate()
	add_child(blade)
	blade.global_transform = hunter.weapon.global_transform
	hunter.weapon.hide()
	flight = hunter.facing.normalized()
	travelled = 0
	returning = false
	hit_pass = false
	blocked = 0

func _catch() -> void:
	if blade:
		blade.queue_free()
		blade = null
		hunter.weapon.show()

func _fly(delta: float) -> void:
	var a := blade.global_position
	var hand: Vector3 = hunter.weapon.global_position
	var b := a.move_toward(hand, 33 * delta) if returning else a + flight * 24 * delta
	var wall := _wall(a,b)
	if wall:
		b = a.move_toward(wall.position, maxf(0,a.distance_to(wall.position)-0.05))
		if returning:
			blocked += 1
			if blocked >= 12:
				# Recall without damage if a pillar separates the hand from the blade.
				_catch()
				return
	if not hit_pass and a.distance_squared_to(b)>0.00001:
		for foe in [guard,boss]:
			if (guard_hp if foe == guard else boss_hp) <= 0:
				continue
			var target: Vector3 = foe.global_position + Vector3.UP * (1.0 if foe == guard else 1.4)
			if Geometry3D.get_closest_point_to_segment(target,a,b).distance_to(target) < (1.12 if foe == guard else 1.45):
				_strike(foe,(31 if forged and tuned else 23) if returning else 14)
				hit_pass = true
				break
	blade.global_position = b
	blade.global_rotate(Vector3.UP, 24 * delta)
	travelled += a.distance_to(b)
	if not returning and (wall or travelled >= 12):
		returning = true
		hit_pass = false
	elif returning and b.distance_to(hand) < 0.15:
		_catch()

func _warn() -> void:
	var spec: Array = PATTERNS[pattern]
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		mesh.surface_add_vertex(Vector3.UP * 0.045)
		for j in [i, i+1]:
			var angle := deg_to_rad(spec[5] * (j/16.0-1))
			mesh.surface_add_vertex(Vector3.UP * 0.045 + Vector3.BACK.rotated(Vector3.UP, angle) * spec[4])
	mesh.surface_end()
	tell.mesh = mesh
	tell.visible = true

func _ai(gap: Vector3) -> void:
	var distance := gap.length()
	var flat := Vector3(gap.x,0,gap.z).normalized()
	if wind > 0:
		wind -= 1
		var spec: Array = PATTERNS[pattern]
		status = "%s  ·  %.2fs" % [spec[0], wind / 60.0]
		if wind == 0:
			tell.visible = false
			rest = spec[2]
			if distance <= spec[4] and committed.dot(flat) >= cos(deg_to_rad(spec[5])) and not hunter.dodging and _clear():
				wound(spec[3])
		return
	if rest > 0:
		rest -= 1
		status = "Recovering"
		return
	if distance > 16 or not unlocked:
		return
	boss.rotation.y = atan2(flat.x, flat.z)
	pattern = [0,1][sequence%2] if boss_hp > 160 else [2,0,2,1][sequence%4]
	var goal := Vector3(clampf(hunter.global_position.x,-5,5),0,clampf(hunter.global_position.z,-50,-30))
	if distance > 3.8 and goal.distance_to(boss.position)<1.2:
		pattern=3
	if distance < PATTERNS[pattern][4] - 0.4 and _clear():
		committed = flat
		wind = PATTERNS[pattern][1]
		sequence += 1
		_warn()
		return
	boss.velocity = (goal - boss.global_position).limit_length(1.0) * 4.0
	boss.move_and_slide()

func _pose() -> void:
	var charge: float = 1.0 - float(wind)/PATTERNS[pattern][1] if wind > 0 else 0.0
	flash = maxi(flash-1,0)
	crown.position = Vector3(0,2.15+0.12*sin(time*3)+charge*0.45,-charge*0.25)
	crown.rotation.x = 0.25 if flash else (-charge*0.5 if wind else 0.12*sin(time*2))
	pupil.scale.y = 1.0+charge*2.0
	for i in limbs.size():
		var radial := Vector3.RIGHT.rotated(Vector3.UP, TAU*i/limbs.size())
		var start := crown.position+radial*0.49
		for j in 7:
			var t := (j+1.0)/7.0
			var end := crown.position.lerp(Vector3.ZERO,t)+radial*(0.49+t*1.46+0.32*sin(t*TAU+time*3+i))
			end.y += 0.19 + t*(0.24*sin(time*4+i)+charge*1.9)
			var link: MeshInstance3D = limbs[i][j]
			link.position = (start+end)*0.5
			link.look_at(boss.to_global(end),Vector3.FORWARD if absf((end-start).normalized().y)>0.95 else Vector3.UP)
			link.scale.z = start.distance_to(end)+0.19
			start = end
