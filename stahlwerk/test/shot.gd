extends Node3D
## godot --path . test/shot.tscn -- out stunde x,y,z,yaw,pitch[,fov] ...   (y relativ zum Boden)
var w: World; var cam := Camera3D.new(); var args: PackedStringArray; var i := 2; var wait := 0.0; var sky: Sky2; var t0 := 0.0
func _ready() -> void:
	args = OS.get_cmdline_user_args(); sky = Sky2.new(); add_child(sky); sky.set_time(float(args[1])); cam.far = 26000; cam.near = .08; add_child(cam); cam.make_current(); w = World.new(); add_child(w); _pose(); w.setup("bb", cam); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
func _pose() -> void:
	var a := args[i].split_floats(","); cam.position = Vector3(a[0], a[1] + (w.height(a[0], a[2]) if w.region != "" else 170.0), a[2]); cam.rotation = Vector3(deg_to_rad(a[4]), deg_to_rad(a[3]), 0); cam.fov = a[5] if a.size() > 5 else 70; wait = 0
func _process(dt: float) -> void:
	t0 += dt; wait += dt
	var full := w.ready_near and w._busy == 0
	if (full and wait > 1.5) or wait > 25:
		if i >= args.size(): return
		var a := args[i].split_floats(","); if absf(cam.position.y - a[1] - w.height(a[0], a[2])) > .1: _pose(); return
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [args[0], i - 1], .86); print("shot ", i - 1, " t=", t0, " fps=", Engine.get_frames_per_second(), " prim=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " mem=", OS.get_static_memory_usage() / 1048576, " vram=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576)
		i += 1; if i >= args.size(): get_tree().quit()
		else: _pose()
