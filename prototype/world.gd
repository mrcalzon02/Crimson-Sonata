extends Node3D
## Tram Grave. One metre per unit. North is -Z. Bracket the central avenue
## with a raised station to the west and a signal court to the east.
const STONE = "555363"
const IRON = "252333"
const GLASS = "141824"
const TRIM = "9a7661"
const RUST = "753346"
const BONE = "aba294"
const AMBER = "ffb054"
const RED = "ff3545"
const TEAL = "77e4db"
const SWITCH := Vector3(-17.5,5,3.5)
const MANIFEST := Vector3(-28,5,-4.8)
const SPAN := 9.5
const RISE := 5.0
var shortcut_open := false
var ramp := StaticBody3D.new()
var indicator := StandardMaterial3D.new()
var batches := {}
var body := StaticBody3D.new()
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 1843
    body.name = "TramCollisions"
    add_child(body)
    _box(Vector3(0,-0.5,0), Vector3(160,1,180), "403d4b", true)
    for side in [-1,1]:
        _box(Vector3(80*side,4,0),Vector3(2,8,180),IRON,true)
        _box(Vector3(0,4,90*side),Vector3(160,8,2),IRON,true)
    _railway()
    _station()
    _court()
    _skyline()
    _flush()

# Separate box collisions from the rendered batches. Keep decorative trim
# and small pieces of rubble clear of the player and the spring arm.
func _box(p:Vector3, size:Vector3, paint:String, solid:=false, rot:=Basis.IDENTITY) -> void:
    if not batches.has(paint):
        batches[paint] = []
    batches[paint].append(Transform3D(rot.scaled_local(size),p))
    if solid:
        var collider := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collider.shape = shape
        body.add_child(collider)
        collider.transform = Transform3D(rot,p)

func _flush() -> void:
    for paint in batches:
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(paint)
        if paint in [AMBER,RED,TEAL]:
            material.emission_enabled = true
            material.emission = Color(paint)
            material.emission_energy_multiplier = 1.65
        var box := BoxMesh.new()
        box.material = material
        var mesh := MultiMesh.new()
        mesh.transform_format = MultiMesh.TRANSFORM_3D
        mesh.mesh = box
        mesh.instance_count = batches[paint].size()
        for i in range(mesh.instance_count):
            mesh.set_instance_transform(i,batches[paint][i])
        var batch := MultiMeshInstance3D.new()
        batch.multimesh = mesh
        batch.name = "Tram_" + paint
        add_child(batch)
    batches.clear()

func _line(a:Vector3,b:Vector3,w:float,paint:String) -> void:
    var d := b-a
    var up := Vector3.RIGHT if absf(d.normalized().y)>0.95 else Vector3.UP
    _box((a+b)/2, Vector3(w,w,d.length()),paint,false,Basis.looking_at(d,up))

func _station() -> void:
    _box(Vector3(-21,4.7,0), Vector3(9,0.6,48),STONE,true)
    for s in [-1,1]:
        var tilt := Basis(Vector3.RIGHT,atan(0.25)*s)
        _box(Vector3(-21,2.5,s*34)-tilt.y*0.2, Vector3(9,0.4,sqrt(425.0)),STONE,true,tilt)
        for x in [-25,-17]:
            _box(Vector3(x,2.5,s*34)+tilt.y*0.02,Vector3(0.13,0.04,sqrt(425.0)),TEAL,false,tilt)
            _box(Vector3(x,5.02,s*12),Vector3(0.13,0.04,24),TEAL)
        for z in [7,21]:
            _box(Vector3(-21,2.3,s*z),Vector3(2.6,4.6,2.6),IRON,true)
            _box(Vector3(-21,4,s*z),Vector3(8,0.8,3),IRON,true)
        for z in [4,12]:
            _box(Vector3(-24.5,7,s*z),Vector3(0.36,4,0.36),TRIM,true)
        _box(Vector3(-21,9,s*8),Vector3(9,0.4,12),IRON,true)
        _box(Vector3(-17,8.72,s*8),Vector3(0.15,0.15,12),AMBER)
    _medical_car()
    _clock()
    _rescue_ramp()

func _tram(p:Vector3, r:Basis, solid:=true) -> void:
    _box(p,Vector3(3.4,3.4,15),BONE,solid,r)
    var detail := func(q:Vector3,size:Vector3,color:String):
        _box(p+r*q,size,color,false,r)
    detail.call(Vector3(0,-0.81,0),Vector3(3.46,0.34,15.07),RUST)
    detail.call(Vector3(0,-1.55,0),Vector3(3.5,0.46,15.17),IRON)
    detail.call(Vector3(0,1.68,0),Vector3(3.52,0.18,15.08),STONE)
    for s in [-1,1]:
        detail.call(Vector3(0,0.54,7.52*s),Vector3(2.9,1.55,0.08),GLASS)
        detail.call(Vector3(0,0.54,7.6*s),Vector3(0.16,1.55,0.08),TRIM)
        for side in [-1,1]:
            detail.call(Vector3(side,-1,7.55*s),Vector3(0.32,0.26,0.14),AMBER)
            detail.call(Vector3(side,-1.85,5*s),Vector3(0.55,0.6,2.2),GLASS)
        for i in range(-3,4):
            var x: float = 1.73*s
            detail.call(Vector3(x,0.54,i*2),Vector3(0.12,1.51,1.64),IRON)
            detail.call(Vector3(x*1.04,0.54,i*2),Vector3(0.05,1.3,1.45),GLASS)
            detail.call(Vector3(x*1.06,0.91,i*2),Vector3(0.04,0.07,1.43),STONE)
            detail.call(Vector3(x,-1,i*2+0.9),Vector3(0.08,rng.randf_range(0.4,1.2),0.09),TRIM)

func _railway() -> void:
    for x in [0,-28,14]:
        for z in range(-80,63,2):
            _box(Vector3(x,0.028,z),Vector3(3.85,0.07,0.43), "66534a" if rng.randf()<0.7 else STONE)
        for s in [-1,1]:
            _box(Vector3(x+1.15*s,0.09,-9),Vector3(0.14,0.12,144),TRIM)
            _box(Vector3(x+1.15*s,0.16,-9),Vector3(0.18,0.04,144),BONE)
    # The paired wrecks form the peaked arch from sheet 01-06, panel 02.
    for s in [-1,1]:
        _tram(Vector3(s*7.45,7.4,35),Basis(Vector3.BACK,-s*0.48)*Basis(Vector3.UP,PI/2))
        _tram(Vector3(s*12,1.9,44),Basis(Vector3.UP,s*0.21)*Basis(Vector3.BACK,s*0.18))
        _box(Vector3(s*10,2.15,35),Vector3(2,4.3,3.36),IRON,true)
        _line(Vector3(13*s,0,35),Vector3(s*6,5.72,35),0.5,IRON)
        for i in range(22):
            var x := rng.randf_range(0,12)
            var a := Vector3(x*s,9-x*0.52,rng.randf_range(33.4,36.6))
            _line(a,a-Vector3(rng.randf_range(-0.2,0.2),rng.randf_range(0.3,2.9),0),0.075,"454630")
    for z in [-15,-61]:
        for s in [-1,1]:
            _box(Vector3(s*12,6,z),Vector3(1.8,12,2),STONE,true)
            _line(Vector3(s*12,6,z),Vector3(s*6,12,z),0.8,STONE)
        _box(Vector3(0,12,z),Vector3(48,1.3,5),STONE,true)
        _box(Vector3(0,12.8,z),Vector3(48,0.35,5.1),IRON)
    _tram(Vector3(14,1.68,-21),Basis(Vector3.BACK,-0.11))
    _tram(Vector3(14,14.8,-15),Basis(Vector3.UP,PI/2))
    _tram(Vector3(-39,1.68,-36),Basis(Vector3.UP,0.7))
    for i in range(420):
        var x := rng.randf_range(2.8,10) if i<240 else rng.randf_range(15,60)
        x *= 1 if i%2 else -1
        var z := rng.randf_range(-66,61)
        var base := Vector3(x,0,z)
        for j in range(5):
            var a := base+Vector3(rng.randf_range(-0.48,0.48),0,rng.randf_range(-0.5,0.5))
            var d := Vector3(rng.randf_range(-0.5,0.5),rng.randf_range(0.42,1.15),0.13)
            _line(a,a+d,0.066,"8e804e" if j%2 else "696333")
            if j<2:
                _line(a+d,a+d*1.26,0.11,"e8cc9c" if i%3 else "c595b2")

func _court() -> void:
    for i in range(12):
        var a := TAU*i/12
        var p := Vector3(38+10*cos(a),0,-18+10*sin(a))
        var h := rng.randf_range(3,8)
        _box(p+Vector3.UP*h*0.5,Vector3(1,h,1),IRON,true)
        _box(p+Vector3.UP*h,Vector3(1.1,0.28,1.1),AMBER)
    for j in range(20):
        var a := TAU*j/20
        var q := Vector3(38,7,-18)
        _line(q+Vector3(0,cos(a),sin(a))*5,q+Vector3(0,cos(a+TAU/20),sin(a+TAU/20))*5,0.25,AMBER)

func _skyline() -> void:
    for i in range(56):
        var p := Vector3(rng.randf_range(-73,73),0,rng.randf_range(-80,55))
        if i<16:
            p = Vector3((i%2*2-1)*69,0,-75+18*floori(i/2.0))
        elif i<28:
            p = Vector3((i-22)*12,0,-81)
        elif (p.x>-37 and p.x<26) or p.distance_to(Vector3(38,0,-18))<20 or p.distance_to(Vector3(-39,0,-36))<14:
            continue
        var h := rng.randf_range(12,48) if i<28 else rng.randf_range(4,19)
        var w := rng.randf_range(6,10)
        _box(p+Vector3.UP*h/2,Vector3(w,h,w),STONE,true)
        for s in [-1,1]:
            for j in range(1,int(h/3)):
                _box(p+Vector3(0.5,3*j,w*0.5*s),Vector3(w-2,1.4,0.1),IRON)
                _box(p+Vector3(w*0.5*s,3*j,0),Vector3(0.1,1.4,w-2),IRON)
                if rng.randf()<0.2:
                    _box(p+Vector3(1,3*j,w*0.51*s),Vector3(1,1.36,0.12),AMBER)
            _box(p+Vector3(s*w*0.45,h/2,0),Vector3(0.57,h+1,w+0.32),IRON)
            _box(p+Vector3(0,h/2,s*w*0.43),Vector3(w+0.4,h+2,0.25),IRON)
        _box(p+Vector3(0,h+1,0),Vector3(0.21,5,0.21),IRON)
        _box(p+Vector3(0,h+3.5,0),Vector3(0.25,0.32,0.25),RED)

func _medical_car() -> void:
    # Raised rail bed and a short footbridge into a converted emergency car.
    _box(Vector3(-28,4.77,0),Vector3(4,0.46,16),IRON,true)
    _box(Vector3(-25.75,4.8,0),Vector3(0.5,0.4,3.8),TRIM,true)
    _box(Vector3(-28,8.85,0),Vector3(4.3,0.3,16.4),BONE,true)
    for s in [-1,1]:
        _box(Vector3(-28,2.35,6*s),Vector3(3.6,4.7,1),STONE,true)
        _box(Vector3(-28,6.85,7.9*s),Vector3(4,3.7,0.2),BONE,true)
        _box(Vector3(-28,7.15,7.9*s),Vector3(3.4,1.55,0.26),GLASS)
        _box(Vector3(-28,6.05,7.9*s),Vector3(4.1,0.32,0.26),RUST)
        _box(Vector3(-28,8.65,4*s),Vector3(0.15,0.08,6.7),AMBER)
        _box(Vector3(-28,5.02,4*s),Vector3(0.055,0.03,6.7),TRIM)
        # Match the ivory panels, crimson stripe and dark windows of the wrecks.
        var x:float = -28+1.9*s
        _box(Vector3(x,8.43,0),Vector3(0.23,0.56,16),BONE,true)
        for side in [-1,1]:
            _box(Vector3(x,5.71,side*4.95),Vector3(0.2,1.42,6.1),BONE,true)
            _box(Vector3(x,6.05,side*4.95),Vector3(0.24,0.32,6.1),RUST)
        for z in [-6,-4,-2,2,4,6]:
            _box(Vector3(x,7.3,z),Vector3(0.2,1.88,0.15),TRIM,true)
        # Six empty cots, six unplugged cardiac monitors. The aisle stays clear.
        for z in [-5.9,-3.25,4.6]:
            _box(Vector3(-28+1.35*s,5.29,z),Vector3(0.8,0.58,2.1),IRON,true)
            _box(Vector3(-28+1.35*s,5.62,z),Vector3(0.84,0.12,2.13),BONE)
            _box(Vector3(-28+1.35*s,5.73,z-0.76),Vector3(0.6,0.14,0.44),"eadbc8")
            _box(Vector3(-28+1.7*s,6.05,z-0.78),Vector3(0.27,0.4,0.62),GLASS)
            _box(Vector3(-28+1.7*s,6.02,z-0.78),Vector3(0.29,0.037,0.44),RED)
            _line(Vector3(-28+1.52*s,5.9,z-0.72),Vector3(-28+1.2*s,5.7,z),0.035,IRON)
    _box(Vector3(-29.9,6.8,0),Vector3(0.2,3.7,3.8),RUST,true)
    _box(Vector3(-29.78,6.85,0),Vector3(0.08,1.55,0.48),BONE)
    _box(Vector3(-29.78,6.85,0),Vector3(0.08,0.48,1.55),BONE)
    _box(Vector3(-25.86,8.42,0),Vector3(0.08,0.11,3.8),TEAL)
    var lantern := OmniLight3D.new()
    lantern.position = Vector3(-28,7.9,-1)
    lantern.light_color = Color("ffcd88")
    lantern.omni_range = 6
    lantern.light_energy = 1.4
    add_child(lantern)

func _clock() -> void:
    # Stopped at 06:17. Both approaches see the same face.
    _box(Vector3(-21,11,6),Vector3(1.8,4,1.8),IRON)
    var center := Vector3(-21,15,6)
    for yaw in [0,PI/2,PI,3*PI/2]:
        var frame := Basis(Vector3.UP,yaw)
        var dial := center + frame.z*3.15
        _box(dial,Vector3(6.3,6.3,0.22),IRON,false,frame)
        for i in 36:
            var a := i*TAU/36
            var radial := frame.x*sin(a)+Vector3.UP*cos(a)
            var next := frame.x*sin(a+TAU/36)+Vector3.UP*cos(a+TAU/36)
            var front := dial+frame.z*0.16
            _line(front+radial*2.95,front+next*2.95,0.11,AMBER)
            if i%3 == 0:
                _line(front+radial*2.35,front+radial*2.72,0.15,BONE)
        for hand in [17.0/60,6.0/12+17.0/720]:
            var angle:float = hand*TAU
            var d := frame.x*sin(angle)+Vector3.UP*cos(angle)
            var pin := dial+frame.z*0.21
            _line(pin,pin+d*(2.2 if hand<0.5 else 1.45),0.17,AMBER)
    _box(center+Vector3.UP*3.3,Vector3(6.9,0.45,6.9),TRIM)
    _box(center-Vector3.UP*3.3,Vector3(6.9,0.45,6.9),TRIM)

func _rescue_ramp() -> void:
    # Both visuals and collision share the same hinge. No respawn or teleport.
    ramp.name = "RescueRamp"
    ramp.position = Vector3(-16.5,RISE,0)
    add_child(ramp)
    var length := Vector2(SPAN,RISE).length()
    var deck := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(length,0.32,3.8)
    deck.shape = shape
    deck.position = Vector3(length/2,-0.16,0)
    ramp.add_child(deck)
    _panel(deck.position,shape.size,IRON)
    for s in [-1,1]:
        _panel(Vector3(length/2,0.015,s*1.78),Vector3(length,0.05,0.1),TEAL)
        _panel(Vector3(length/2,-0.35,s*1.78),Vector3(length,0.07,0.1),TRIM)
    for i in 13:
        _panel(Vector3(0.38+i*0.825,0.011,0),Vector3(0.09,0.022,3.45),TRIM)
    # The signal is visible from both the landing and the ground.
    _box(SWITCH+Vector3.UP*0.56,Vector3(0.55,1.12,0.55),IRON,true)
    var lamp := MeshInstance3D.new()
    lamp.mesh = BoxMesh.new()
    lamp.mesh.size = Vector3(0.58,0.22,0.58)
    lamp.position = SWITCH+Vector3.UP*1.2
    lamp.material_override = indicator
    indicator.emission_enabled = true
    add_child(lamp)
    _sync_ramp()

func _panel(pos:Vector3,size:Vector3,paint:String) -> void:
    var panel := MeshInstance3D.new()
    panel.mesh = BoxMesh.new()
    panel.mesh.size = size
    panel.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(paint)
    if paint == TEAL:
        material.emission_enabled = true
        material.emission = Color(TEAL)
    panel.material_override = material
    ramp.add_child(panel)

func _sync_ramp() -> void:
    ramp.rotation.z = -atan2(RISE,SPAN) if shortcut_open else PI/2
    indicator.emission = Color(TEAL if shortcut_open else RED)
    indicator.albedo_color = indicator.emission

func open_shortcut() -> void:
    shortcut_open = true
    _sync_ramp()
