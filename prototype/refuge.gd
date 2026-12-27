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
void sky(){
	float d=distance(EYEDIR,normalize(vec3(.24,.30,-1.)));
	float h=clamp(EYEDIR.y*1.8,0.,1.);
	vec3 haze=mix(vec3(.76,.51,.48),vec3(.12,.11,.22),h);
	float grain=sin(EYEDIR.x*97.+sin(EYEDIR.y*133.))*sin(EYEDIR.y*76.);
	COLOR=haze+vec3(.4,.04,.02)*exp(-d*6.)+vec3(.68,.12,.08)*(1.-smoothstep(.089,.091,d))*(.88+.12*grain);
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
			for z in range(66,90,2):
				block(Vector3(side*7,y+.6,z),Vector3(.09,1.2,.09),IRON)
				block(Vector3(side*9.8,y+1.5,z),Vector3(.1,1,.67),GOLD,false,true)
			block(Vector3(side*7,y+1.2,77),Vector3(.1,.1,25),"aa7851")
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
			l.light_color=Color(GOLD)
			l.omni_range=8
			l.light_energy=3
			block(l.position,Vector3(.32,.69,.32),GOLD,false,true)
	block(Vector3(0,7,65),Vector3(6,6,1),IRON,true)
	block(Vector3(0,15,77),Vector3(22,1,26),IRON,true)
	block(Vector3(0,7,89),Vector3(22,15,1),IRON,true)
	# Suspended lift over the central aisle
	block(Vector3(0,7,73),Vector3(3,4,3),IRON,true)
	for i in range(-4,5):
		block(Vector3(i*.31,7,74.51),Vector3(.17,3,.04),GOLD,false,true)
		block(Vector3(i*.31,12,73),Vector3(.06,6,.06),IRON)
	block(Vector3(-1.6,.75,73),Vector3(.66,1.5,.55),"802337",true)
	block(Vector3(-1.6,1.68,73),Vector3(.42,.42,.42),"d5bc9c")

func build_forge(p:Vector3):
	block(p+Vector3.UP*.52,Vector3(1.9,1.04,1.2),IRON,true)
	block(p+Vector3.UP*1.06,Vector3(1.7,.10,1),"db5029",false,true)
	for i in range(-3,4):
		block(p+Vector3(i*.23,1.15,0),Vector3(.09,.11,1.05),IRON)
	block(p+Vector3(.7,1.6,0),Vector3(.6,1.4,1.3),"52403b",true)
	block(p+Vector3(.7,3,0),Vector3(.45,2,1),IRON)
	var fire=OmniLight3D.new()
	add_child(fire)
	fire.position=p+Vector3.UP*1.65
	fire.light_color=Color("ff6925")
	fire.omni_range=4.2
	fire.light_energy=3
