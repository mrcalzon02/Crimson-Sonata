extends SceneTree
## godot --headless --fixed-fps 60 -s world_check.gd
## Drive the actual Hunter capsule. No campaign state or saves involved.
var district := preload("world.gd").new()
var player := preload("hunter.gd").new()
var failures := 0

func _initialize() -> void:
    run.call_deferred()

func expect(ok: bool, label: String) -> void:
    if ok:
        print("PASS ",label)
    else:
        failures += 1
        push_error("%s at %s" % [label,player.position])

func walk(x:float,z:float,height:float,label:String) -> void:
    var goal := Vector3(x,height,z)
    var limit := int(player.position.distance_to(goal)*19)+50
    for i in limit:
        var delta := goal-player.position
        delta.y = 0
        if delta.length()<0.09:
            break
        player.velocity = delta.normalized()*4.8
        player.velocity.y = -0.4 if player.is_on_floor() else -4
        player.move_and_slide()
        await physics_frame
    expect(player.is_on_floor() and player.position.distance_to(goal)<0.16,label)

func run() -> void:
    root.add_child(district)
    player.position = Vector3(-21,0.02,48)
    root.add_child(player)
    player.set_physics_process(false)
    await physics_frame
    await physics_frame
    await walk(-21,0,5,"south approach and platform")
    await walk(-28,0,5,"triage entrance")
    await walk(district.MANIFEST.x,district.MANIFEST.z,5,"manifest between cots")
    await walk(-28,0,5,"return through aisle")
    await walk(-21,0,5,"exit onto platform")
    for i in 100:
        player.velocity = Vector3(4.8,-0.4,0)
        player.move_and_slide()
        await physics_frame
    expect(not district.shortcut_open and player.position.x < -16.5 and player.position.y>4.9,"closed rescue ramp blocks east exit")
    await walk(-18.5,2.6,5,"release console")
    expect(player.position.distance_to(district.SWITCH)<2,"console reachable")
    district.open_shortcut()
    var deployed := district.ramp.transform
    district.open_shortcut()
    await physics_frame
    expect(district.shortcut_open and deployed.is_equal_approx(district.ramp.transform),"repeat activation stays deployed")
    await walk(-18.5,0,5,"return to platform edge")
    await walk(-11.75,0,2.5,"descend rescue ramp")
    await walk(0,0,0,"reach central rails")
    await walk(-21,0,5,"re-enter via rescue ramp")
    await walk(-21,-48,0,"north approach")
    await walk(-21,0,5,"reverse northern incline")
    await walk(0,0,0,"return to avenue")
    await walk(0,64,0,"clear route through suspended trams")
    await walk(0,-53,0,"open avenue to cache")
    quit(int(failures>0))
