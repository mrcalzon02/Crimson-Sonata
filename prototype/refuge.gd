extends Node3D
var lamps=[]
const IRON="34303b"
const GOLD="ffb151"

func block(p:Vector3,s:Vector3,c:String,solid=false,lit=false):
	var b=MeshInstance3D.new()
	b.mesh=BoxMesh.new()
	b.mesh.size=s
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	if lit: m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	b.material_override=m
	add_child(b)
	b.position=p
	if solid:
		var body=StaticBody3D.new()
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=s
		body.add_child(col)
		b.add_child(body)
	return b

func _ready():
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type sky;
float hash_cell(vec2 p) {
    vec3 h = fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
    h += vec3(dot(h,h.yzx+vec3(19.19)));
    return fract((h.x+h.y)*h.z);
}
float weather(vec2 p) {
    vec2 cell = floor(p);
    vec2 a = fract(p);
    a = a*a*(vec2(3.)-2.*a);
    return mix(mix(hash_cell(cell),hash_cell(cell+vec2(1.,0.)),a.x),
               mix(hash_cell(cell+vec2(0.,1.)),hash_cell(cell+vec2(1.,1.)),a.x),a.y);
}
void sky(){
	float d=distance(EYEDIR,normalize(vec3(.45,.53,-1.)));
	float h=clamp(EYEDIR.y*1.8,0.,1.);
	vec3 haze=mix(vec3(.76,.51,.48),vec3(.12,.11,.22),h);
	vec2 uv=EYEDIR.xz*4.0/max(.13,EYEDIR.y+.05);
    float cloud=weather(uv)*.55+weather(uv*2.4)*.3+weather(uv*6.8)*.15;
    haze=mix(haze,vec3(.22,.17,.28),.76*smoothstep(.36,.7,cloud)*smoothstep(.02,.27,h));
    float grain=weather(EYEDIR.xy*52.)+weather(EYEDIR.xy*107.)-.95;
	COLOR=haze+vec3(.4,.04,.02)*exp(-d*6.)+vec3(.68,.12,.08)*(1.-smoothstep(.089,.091,d))*(.81+.37*grain);
}"""
	env.sky.sky_material=mat
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b6b5cc")
	env.ambient_light_energy=.67
	env.fog_enabled=true
	env.fog_density=.006
	env.fog_light_color=Color("ab8388")
	var we=WorldEnvironment.new()
	we.environment=env
	add_child(we)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-38,-32,0)
	sun.light_color=Color("ffe1bd")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=80
	for side in [-1,1]:
		block(Vector3(side*11,8,77),Vector3(1,16,26),IRON,true)
		block(Vector3(side*7,7,65),Vector3(8,14,1),IRON,true)
		for floor_id in 4:
			var y=3.5+floor_id*3
			block(Vector3(side*9,y,77),Vector3(4,.35,25),"565059",true)
			_gallery(side,y,floor_id)
		for z in [80,83,86]:
			block(Vector3(side*4,.42,z),Vector3(3,.84,1.45),"6d707b",true)
			block(Vector3(side*4,.93,z),Vector3(2.9,.19,1.42),"d2c5b5")
			block(Vector3(side*5,1.1,z),Vector3(.7,.21,1.2),"fff0da")
			block(Vector3(side*6,1.6,z),Vector3(.12,3.2,2.4),"345064",true)
			lamps.append(block(Vector3(side*5.8,2.6,z),Vector3(.3,.24,.7),"523541",false,true))
		for z in [67,74,81]:
			var l=OmniLight3D.new()
			add_child(l)
			l.position=Vector3(side*3,3,z)
			var tint := "b3d7ee" if z==81 else GOLD
			l.light_color=Color(tint)
			l.omni_range=8
			l.light_energy=3
			block(l.position,Vector3(.32,.69,.32),tint,false,true)
	block(Vector3(0,7,65),Vector3(6,6,1),IRON,true)
	block(Vector3(0,15,77),Vector3(22,1,26),IRON,true)
	block(Vector3(0,7,89),Vector3(22,15,1),IRON,true)
	_lift()
	_market()
	_ward()
	_batch(details,false)
	_batch(luminous,true)

# Fixed furnishings share a pair of instanced draws. Keep interactive lights,
# solid architecture and the six pump indicators separate from these batches.
const COPPER="ab704a"
const INK="211d29"
const CANVAS="e3c298"
const BANNER="962737"
var details: Array = []
var luminous: Array = []
var forge_light := OmniLight3D.new()
var coals: MeshInstance3D
var forge_powered := false
var furnace := Node3D.new()

func _part(p:Vector3,s:Vector3,c:String,r:=Basis.IDENTITY,lit:=false):
	var items := luminous if lit else details
	items.append([Transform3D(r.scaled_local(s),p),Color(c)])

func _beam(a:Vector3,b:Vector3,w:float,c:String,lit:=false):
	var d := b-a
	var up := Vector3.RIGHT if absf(d.normalized().y)>0.95 else Vector3.UP
	_part((a+b)*0.5,Vector3(w,w,d.length()),c,Basis.looking_at(d,up),lit)

func _batch(items:Array,lit:bool):
	var inst := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	if lit:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mm.mesh = BoxMesh.new()
	mm.mesh.material = m
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.instance_count = items.size()
	for i in items.size():
		mm.set_instance_transform(i,items[i][0])
		mm.set_instance_color(i,items[i][1])
	inst.multimesh = mm
	inst.name = "HiveLights" if lit else "HiveFittings"
	add_child(inst)
	items.clear()

func _gallery(side:int,y:float,tier:int):
	# Pull the ends of each balcony around the central shaft. Behind each
	# parapet, alternate occupied windows, canvas shades and blackout panels.
	var previous := Vector3.ZERO
	for i in 25:
		var t := (i-12)/12.0
		var x := side*(7.08-3*t*t)
		var point := Vector3(x,y,77+12*t)
		if i:
			var delta := point-previous
			var mid := (point+previous)*0.5
			var frame := Basis.looking_at(delta,Vector3.UP)
			_part(mid+Vector3(side*1.9,0,0),Vector3(3.94,.34,1.3), "504655")
			_part(mid,Vector3(.16,.44,delta.length()+.08),COPPER,frame)
			for h in [.36,1.08]:
				_beam(previous+Vector3.UP*h,point+Vector3.UP*h,.055,INK)
			if i%3==0:
				_part(point+Vector3.UP*.83,Vector3(.16,.34,.16),GOLD,Basis.IDENTITY,true)
		_part(point+Vector3.UP*.52,Vector3(.063,1.12,.063),IRON)
		if i%2:
			var window := Vector3(10.38*side,y+1.4,point.z)
			_part(window,Vector3(.16,2.32,1.82),INK)
			if (i+tier+side)%5!=0:
				_part(window-Vector3(.1*side,0,0),Vector3(.07,1.18,1.36),GOLD if i%4==1 else "e98447",Basis.IDENTITY,true)
				_part(window-Vector3(.18*side,0,0),Vector3(.07,1.28,.08),INK)
				_part(window-Vector3(.18*side,0,0),Vector3(.07,.09,1.4),INK)
		if i in [4,18]:
			_part(point+Vector3(-.18*side,-.82,0),Vector3(.08,1.9,.92),BANNER)
			_part(point+Vector3(-.23*side,-.82,0),Vector3(.04,1.14,.08),CANVAS)
			_part(point+Vector3(-.23*side,-.65,0),Vector3(.04,.08,.58),CANVAS)
		previous=point
	# Hangers run along the gallery front, outside the camera's path.
	for offset in [69,77]:
		var start := Vector3(5.6*side,y+1.72,offset)
		for j in 12:
			var u := j/12.0
			var hook := Vector3(side*(5.6-.65*sin(PI*u)),y+1.72-.6*sin(PI*u),offset+u*7)
			if j:
				_beam(start,hook,.025,INK)
				if (j+tier)%4:
					var length := .58+.21*((j+tier)%3)
					_part(hook-Vector3.UP*length/2,Vector3(.038,length,.46),[CANVAS,BANNER,"547481"][(j+tier)%3],Basis(Vector3.BACK,.18*sin(j)))
			start=hook

func _lift():
	block(Vector3(0,7,73),Vector3(3,4,3),INK,true)
	for i in 4:
		var r := Basis(Vector3.UP,i*PI/2)
		var face := Vector3(0,7,73)+r.z*1.54
		for h in [-.85,.85]:
			_part(face+Vector3.UP*h,Vector3(2.74,1.49,.05),GOLD,r,true)
			for j in [-1,1]:
				_beam(face+r.z*.1+Vector3.UP*(h-.72)+r.x*1.33*j,face+r.z*.1+Vector3.UP*(h+.72)-r.x*1.33*j,.055,INK)
		for j in range(-4,5):
			_part(face+r.x*j*.36+r.z*.075,Vector3(.085,3.95,.12),IRON,r)
		for h in [-1.91,0,1.91]:
			_part(face+Vector3.UP*h+r.z*.11,Vector3(3.48,.18,.19),COPPER,r)
		for j in [-1,1]:
			_part(face+r.x*j*1.32+Vector3.UP*5,Vector3(.085,6,.085),INK)
		for j in 16:
			var a := j*TAU/16
			var b := a+TAU/16
			_beam(Vector3(0,14.32,73)+Vector3(cos(a),0,sin(a))*(1+i*.68),Vector3(0,14.32,73)+Vector3(cos(b),0,sin(b))*(1+i*.68),.14,"ed6043",true)
	for z in [68,77,84]:
		var start := Vector3(-8,8,z)
		for j in range(1,21):
			var u := j/20.0
			var end := Vector3(-8+16*u,8-3*sin(PI*u),z+.6*sin(PI*u))
			_beam(start,end,.069,INK)
			_beam(start+Vector3.UP*.24,end+Vector3.UP*.24,.046,COPPER)
			if j%4==2: _part(end-Vector3.UP*.19,Vector3(.17,.37,.17),GOLD,Basis.IDENTITY,true)
			start=end

func _market():
	for side in [-1,1]:
		for z in [68,73,77]:
			var p := Vector3(8.3*side,0,z)
			block(p+Vector3.UP*.52,Vector3(1.7,1.04,3), "674235",true)
			_part(p+Vector3.UP*1.04,Vector3(1.85,.1,3.16),COPPER)
			for j in [-1,1]:
				_part(p+Vector3(-.8*side,1.34,1.43*j),Vector3(.08,2.7,.08),INK)
				_part(p+Vector3(-.87*side,2.2,1.38*j),Vector3(.22,.41,.22),GOLD,Basis.IDENTITY,true)
			for j in range(-4,5):
				_part(p+Vector3(0,2.8,j*.38),Vector3(3,.11,.39),CANVAS if j%2 else BANNER,Basis(Vector3.BACK,side*.27))
				_part(p+Vector3(-1.4*side,2.32,j*.38),Vector3(.1,.3,.38),CANVAS if j%2 else BANNER)
				for k in 3:
					var h := .18+.13*posmod(j+k,3)
					_part(p+Vector3(-.5*side+k*.3,1.09+h/2,j*.3),Vector3(.21,h,.21),["947944","be5330","75834a"][posmod(j*k,3)])

func _ward():
	for x in range(-6,7):
		for z in range(79,89):
			_part(Vector3(x,.005,z),Vector3(.986,.012,.986),"595969" if (x+z)%2 else "645e68")
	for side in [-1,1]:
		for z in [80,83,86]:
			for h in [.4,1.32]:
				_part(Vector3(side*2.47,h,z),Vector3(.06,.065,1.4),COPPER)
			for k in [-1,1]:
				_part(Vector3(side*2.47,.7,z+k*.69),Vector3(.06,1.35,.059),IRON)
			_part(Vector3(side*4.25,2.64,z+.76),Vector3(2.56,.065,.055),COPPER)
			for i in 7:
				_part(Vector3(side*(3.28+i*.33),1.54,z+.76+.062*(i%2)),Vector3(.35,2.12-.05*(i%3),.07),"436071" if i%2 else "324755",Basis(Vector3.UP,.31*side*(-1 if i%2 else 1)))
	# A damaged overhead light grid and the abandoned drip stands distinguish
	# the cold ward from the warm lift yard just beyond it.
	for x in [-2,0,2]:
		for z in [80,83,86]:
			_part(Vector3(x,6.4,z),Vector3(1.96,.08,2.96),IRON)
			_part(Vector3(x,6.33,z),Vector3(1.78,.045,2.76),"b2cfdd" if x+z!=80 else "526075",Basis.IDENTITY,true)
	for x in [-2.86,2.86]:
		for z in [80,83,86]:
			var base := Vector3(x,1.02,z-.6)
			_part(base+Vector3.UP*.71,Vector3(.049,1.42,.05),INK)
			_part(base+Vector3.UP*1.42,Vector3(.55,.04,.06),INK)
			_part(base+Vector3(.19,1.17,0),Vector3(.21,.38,.09),"c8d6dc")
			_beam(base+Vector3(.19,1,0),base+Vector3(.08,.03,.25),.023,IRON)
	# Braided tendrils enter from the ceiling and split around the last bed.
	for strand in 7:
		var last := Vector3.ZERO
		for i in 35:
			var t := i/34.0
			var phase := t*13+strand*TAU/7
			var p := Vector3(4.65-3.15*t+1.1*sin(9*t)+.57*cos(phase),.1+13.9*t,78.2+1.55*sin(6*t)+.7*sin(phase))
			if i:
				_beam(last,p,.39 if strand%2 else .26,"491326" if strand%2 else INK)
				if strand%2: _beam(last-Vector3(.16,0,-.15),p-Vector3(.16,0,-.15),.047,"fb4637",true)
			last=p

func build_forge(p:Vector3):
	block(p+Vector3.UP*.52,Vector3(1.9,1.04,1.2),IRON,true)
	coals=block(p+Vector3.UP*1.06,Vector3(1.7,.10,1),"392636",false,true)
	for i in range(-3,4):
		block(p+Vector3(i*.23,1.15,0),Vector3(.09,.11,1.05),IRON)
	block(p+Vector3(.7,1.6,0),Vector3(.6,1.4,1.3),"52403b",true)
	block(p+Vector3(.7,3,0),Vector3(.45,2,1),IRON)
	add_child(forge_light)
	forge_light.position=p+Vector3.UP*1.65
	forge_light.light_color=Color("ff6925")
	forge_light.omni_range=5.8
	forge_light.light_energy=0
	add_child(furnace)
	for i in 4:
		var ring=block(p+Vector3(.7,1.5+i*.5,0),Vector3(.64,.17,1.34),GOLD,false,true)
		ring.reparent(furnace)
	furnace.visible=false
	if forge_powered: power_forge()

func power_forge():
	forge_powered=true
	if not coals: return
	forge_light.light_energy=5
	coals.material_override.albedo_color=Color("ffac33")
	furnace.visible=true
