extends Node3D
## Hive residents stand on local y=0, facing +Z. Their placement and physical
## bodies belong to the settlement. Only their idle poses animate here.

const INK := 0x221b28
const LINEN := 0xe7d5ad
const TEAL := 0x29515a
const RED := 0x9b253a
const OCHRE := 0xbb6428
const BRASS := 0xe7ae61
const GLOW := 0xffd985
const BLUE := 0x6ce9de
var role := ""
var body: Node3D
var head: Node3D
var elbow: Node3D
var clock := 0.0
var palette := {}

func _pivot(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	parent.add_child(joint)
	joint.position = at
	return joint

func _attach(parent: Node3D, mesh: Mesh, at: Vector3, tint: int) -> MeshInstance3D:
	if not palette.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.hex((tint<<8)|255)
		mat.roughness = 0.64
		if tint in [GLOW, BLUE]:
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = 1.7
		if tint == BRASS:
			mat.metallic = 0.7
		palette[tint] = mat
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = palette[tint]
	parent.add_child(part)
	part.position = at
	return part

func _round(parent: Node3D, at: Vector3, extents: Vector3, tint: int) -> MeshInstance3D:
	var ball := SphereMesh.new()
	ball.radial_segments = 14
	ball.rings = 8
	var piece := _attach(parent,ball,at,tint)
	piece.scale = extents*2
	return piece

func _band(parent: Node3D, at: Vector3, h: float, bottom: float, top: float, tint: int, depth := 1.0) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.height = h
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.radial_segments = 16
	var piece := _attach(parent,shape,at,tint)
	piece.scale.z = depth
	return piece

func _box(parent: Node3D, at: Vector3, size: Vector3, tint: int) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	return _attach(parent,box,at,tint)

func setup(job: String) -> void:
	assert(job in ["keeper","engineer"] and role.is_empty())
	role = job
	var medic := role == "keeper"
	var cloth := LINEN if medic else OCHRE
	var skin := 0xb17154 if medic else 0x93563c
	var width := 0.19 if medic else 0.24
	body = _pivot(self,Vector3(0,0.93,0))
	head = _pivot(body,Vector3(0,0.65,0.026))
	_band(body,Vector3(0,0.22,0),0.51,width*0.88,width,cloth,0.76)
	_band(body,Vector3.ZERO,0.087,width,width,TEAL if medic else INK,0.8)
	_box(body,Vector3(0,0,0.8*width),Vector3(0.088,0.06,0.023),BRASS)
	_band(body,Vector3(0,0.49,0),0.106,0.14,0.105,TEAL if medic else INK)
	_round(head,Vector3.ZERO,Vector3(0.133,0.166,0.141),skin)
	_round(head,Vector3(0,-0.018,0.133),Vector3(0.02,0.038,0.021),skin)
	_round(head,Vector3(0,-0.072,0.126),Vector3(0.038,0.007,0.008),INK)
	for side in [-1,1]:
		var s := float(side)
		_round(head,Vector3(0.132*s,0,0),Vector3(0.021,0.036,0.017),skin)
		_round(head,Vector3(0.05*s,0.014,0.131),Vector3(0.024,0.009,0.009),INK)
		_round(head,Vector3(0.051*s,0.039,0.13),Vector3(0.033,0.006,0.008),INK).rotation.z = 0.09*s
		var leg := _pivot(self,Vector3(s*width*0.57,0,0))
		leg.rotation.y = s*0.12
		_band(leg,Vector3(0,0.642,0),0.591,0.078,width*0.5,TEAL)
		_band(leg,Vector3(0,0.233,0),0.38,0.068,0.085,INK)
		_band(leg,Vector3(0,0.37,0),0.027,0.09,0.09,cloth)
		_round(leg,Vector3(0,0.072,0.065),Vector3(0.079,0.072,0.146),INK)
		var arm := _pivot(body,Vector3(s*width,0.408,0))
		arm.rotation.z = s*0.22
		_round(arm,Vector3.ZERO,Vector3(0.093,0.088,0.11),cloth)
		_band(arm,Vector3(0,-0.153,0),0.305,0.066,0.084,cloth)
		_band(arm,Vector3(0,-0.123,0),0.057,0.078,0.08,RED if medic else INK)
		var fore := _pivot(arm,Vector3(0,-0.29,0))
		fore.rotation.x = -0.31
		_band(fore,Vector3(0,-0.115,0),0.26,0.053,0.072,TEAL)
		_round(fore,Vector3(0,-0.271,0),Vector3(0.051,0.076,0.056),skin if medic else INK)
		if s < 0:
			elbow = fore
			fore.rotation.y = 0.41
	if medic:
		# White apron, cross, tied hair and the ward's illuminated register.
		_band(body,Vector3(0,-0.29,0),0.54,0.301,0.186,LINEN,0.78)
		_band(body,Vector3(0,-0.531,0),0.033,0.302,0.297,TEAL,0.79)
		_round(head,Vector3(0,0.062,-0.036),Vector3(0.146,0.127,0.152),0x483542)
		_round(head,Vector3(0,0.137,-0.15),Vector3(0.107,0.10,0.094),0x483542)
		_band(head,Vector3(0,0.109,0),0.064,0.151,0.158,LINEN)
		_box(body,Vector3(0,0.308,0.146),Vector3(0.048,0.146,0.022),RED)
		_box(body,Vector3(0,0.308,0.146),Vector3(0.146,0.048,0.022),RED)
		_box(elbow,Vector3(0.063,-0.277,0.062),Vector3(0.219,0.301,0.032),INK)
		for line in 4:
			_box(elbow,Vector3(0.063,-0.345+line*0.045,0.083),Vector3(0.152,0.009,0.008),BLUE)
	else:
		# Half-mask, brass welding goggles, hard hat and caged inspection lamp.
		_band(head,Vector3(0,0.103,0),0.034,0.183,0.175,OCHRE,1.14)
		_round(head,Vector3(0,0.108,0),Vector3(0.153,0.107,0.165),OCHRE)
		_round(head,Vector3(0,-0.081,0.076),Vector3(0.121,0.091,0.098),TEAL)
		for s in [-1,1]:
			_round(head,Vector3(0.064*s,0.021,0.134),Vector3(0.066,0.06,0.043),BRASS)
			_round(head,Vector3(0.064*s,0.021,0.157),Vector3(0.052,0.049,0.03),INK)
			_round(head,Vector3(0.057*s,0.036,0.182),Vector3(0.023,0.006,0.005),BLUE)
			_box(body,Vector3(0.14*s,0.233,0.135),Vector3(0.059,0.47,0.038),INK).rotation.z = -0.15*s
			_box(body,Vector3(0.21*s,0,0.088),Vector3(0.1,0.14,0.13),0x633f30)
		_box(body,Vector3(0,0.222,-0.188),Vector3(0.394,0.537,0.192),TEAL)
		var lamp := _pivot(elbow,Vector3(0,-0.3,0))
		lamp.rotation.x = 0.62
		_band(lamp,Vector3(0,-0.063,0),0.12,0.015,0.015,BRASS)
		_band(lamp,Vector3(0,-0.21,0),0.196,0.067,0.067,GLOW)
		for y in [-0.111,-0.309]:
			_band(lamp,Vector3(0,y,0),0.041,0.09,0.09,INK)
		for i in 4:
			_band(lamp,Vector3(0.07,-0.21,0).rotated(Vector3.UP,i*PI/2),0.199,0.008,0.008,BRASS)
		scale = Vector3.ONE*1.065
	_process(0.0)

func _process(delta: float) -> void:
	if not body:
		return
	clock += delta
	var medic := role == "keeper"
	var cycle := clock*(1.94 if medic else 1.47)
	body.position.y = 0.93 + 0.007*sin(cycle)
	body.rotation.y = 0.056*sin(0.53*cycle)
	head.rotation.y = 0.22*sin(0.79*cycle)
	head.rotation.x = 0.08*sin(cycle) + (0.18 if medic else 0.02)
	elbow.rotation.x = (-1.54 if medic else -0.62) + 0.09*cos(cycle)
