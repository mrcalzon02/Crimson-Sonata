extends SceneTree
## Run in a graphical session from the project directory.
## godot --windowed --resolution 1280x720 --fixed-fps 60 -s visual_check.gd -- --shots=PATH
## Positions are the Hunter's feet. Keep the actual spring arm and game camera.
const VIEWS := [
    ["01-ward", Vector3(0,0,83.5), -0.19, 4.25],
    ["02-arch", Vector3(0,0,50), 0.075, 4.6],
    ["03-medical-tram", Vector3(-28,5,2.8), -0.16, 3.6],
    ["04-tollkeeper", Vector3(-1.25,0,-34), -0.07, 4.15]
]
const UI_VIEWS := ["05-title","06-hud","07-expedition","08-logs","09-equipment","10-controls"]
var folder := ""
var frames: Array[Image] = []

func _initialize() -> void:
    run.call_deferred()

func reject(reason:String) -> void:
    printerr("FAIL graphical smoke check: ", reason)
    quit(1)

func prepare_folder() -> bool:
    var args := OS.get_cmdline_user_args()
    if args.size()!=1 or not args[0].begins_with("--shots="):
        return false
    folder = args[0].trim_prefix("--shots=").strip_edges().replace("\\","/")
    if folder.is_empty() or "://" in folder:
        return false
    if not folder.is_absolute_path():
        folder = DirAccess.open(".").get_current_dir().path_join(folder)
    folder = folder.simplify_path()
    if not DirAccess.dir_exists_absolute(folder):
        if DirAccess.make_dir_recursive_absolute(folder)!=OK:
            return false
    var directory := DirAccess.open(folder)
    if not directory:
        return false
    directory.include_hidden = true
    directory.include_navigational = false
    if directory.list_dir_begin()!=OK:
        return false
    var empty := directory.get_next().is_empty()
    directory.list_dir_end()
    return empty

func nonblank(frame:Image) -> bool:
    if not frame or frame.is_empty() or frame.get_width()<640 or frame.get_height()<360:
        return false
    var small := frame.duplicate() as Image
    small.resize(64,36,Image.INTERPOLATE_BILINEAR)
    var sum := 0.0
    var squares := 0.0
    var levels := {}
    for y in 36:
        for x in 64:
            var l := small.get_pixel(x,y).get_luminance()
            levels[roundi(255*l)] = true
            sum += l
            squares += l*l
    var mean := sum/(64*36)
    return levels.size()>=12 and squares/(64*36)-mean*mean>0.0005

func visible_hunter(player:CharacterBody3D, camera:Camera3D) -> bool:
    if not camera.current or not player.is_visible_in_tree():
        return false
    for height in [0.1,1.0,1.86]:
        var p: Vector3 = player.global_position + Vector3.UP*height
        if not camera.is_position_in_frustum(p):
            return false
        var query := PhysicsRayQueryParameters3D.create(camera.global_position,p,1,[player.get_rid()])
        if not player.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
            return false
    return true

func run() -> void:
    if DisplayServer.get_name().to_lower()=="headless":
        reject("A headed display and active renderer are required.")
        return
    var adapter := RenderingServer.get_video_adapter_name().strip_edges()
    if adapter.is_empty() or "dummy" in adapter.to_lower():
        reject("No active graphics adapter.")
        return
    if not prepare_folder():
        reject("Pass -- --shots=PATH pointing to a new or empty filesystem directory.")
        return
    print("Renderer ",RenderingServer.get_current_rendering_method()," / ",adapter)
    var game = preload("main.tscn").instantiate()
    game.slot = ""
    root.add_child(game)
    var hunter = game.player
    # Freeze live movement and combat, leaving SpringArm3D physics enabled.
    game.set_process(false)
    game.set_process_unhandled_key_input(false)
    game.fight.set_physics_process(false)
    game.fight.set_process_unhandled_key_input(false)
    hunter.set_physics_process(false)
    hunter.set_process_input(false)
    hunter.set_process_unhandled_input(false)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    # Exclude HUD text so it cannot make a blank scene pass.
    game.hud.get_parent().visible = false
    for view in VIEWS:
        hunter.position = view[1]
        hunter.orbit.rotation = Vector3.ZERO
        hunter.arm.rotation.x = view[2]
        hunter.arm.spring_length = view[3]
        hunter.reset_physics_interpolation()
        for i in 4:
            await physics_frame
        if not hunter.rig.is_visible_in_tree() or not visible_hunter(hunter,hunter.camera):
            reject(view[0]+" has an obstructed Hunter or inactive camera.")
            return
        for i in 2:
            await RenderingServer.frame_post_draw
        var frame := root.get_texture().get_image()
        if not nonblank(frame):
            reject(view[0]+" produced no usable image.")
            return
        for previous in frames:
            if previous.get_data() == frame.get_data():
                reject(view[0]+" repeated a previous frame.")
                return
        frames.append(frame)
    # Capture the actual overlays separately so the world checks stay independent.
    game.hud.get_parent().visible = true
    hunter.position = VIEWS[0][1]
    hunter.arm.rotation.x = VIEWS[0][2]
    hunter.arm.spring_length = VIEWS[0][3]
    hunter.reset_physics_interpolation()
    for i in 4:
        await physics_frame
    game.objective()
    game.update_hud(0.0)
    for i in UI_VIEWS.size():
        if i == 0:
            game.show_entry()
        elif i == 1:
            game.close_overlay()
        else:
            if i == 2:
                game.open_field()
            game.field.page = i-2
            game.field.queue_redraw()
        for j in 2:
            await RenderingServer.frame_post_draw
        var frame := root.get_texture().get_image()
        if not nonblank(frame) or frames.back().get_data() == frame.get_data():
            reject(UI_VIEWS[i]+" produced a blank or unchanged image.")
            return
        frames.append(frame)
    game.close_overlay()
    for i in frames.size():
        var name := str(VIEWS[i][0]) if i<VIEWS.size() else str(UI_VIEWS[i-VIEWS.size()])
        var path := folder.path_join(name+".png")
        if FileAccess.file_exists(path) or frames[i].save_png(path)!=OK:
            reject("Could not safely write "+path)
            return
        print("PASS ",path," ",frames[i].get_size())
    quit(0)
