extends Node3D
## rendert assets/trees.png (Billboard-Atlas) aus den echten Baum-Meshes
func _ready() -> void:
	var out := Image.create(2048, 512, false, Image.FORMAT_RGBA8); var vp := SubViewport.new(); vp.size = Vector2i(1024, 1024); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 1.0; vp.add_child(e)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-1.0, .3, 0); l.light_energy = .55; l.shadow_enabled = true; vp.add_child(l)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(c)
	var lm := ShaderMaterial.new(); lm.shader = load("res://shaders/leaf.gdshader"); lm.set_shader_parameter("tex", World.load_tex("res://assets/flora.png"))
	var mi := MeshInstance3D.new(); vp.add_child(mi)
	for t in 4:
		mi.mesh = Flora.tree_mesh(t); mi.mesh.surface_set_material(0, lm); var h: float = Flora.H[t] if t < 3 else 2.2; c.size = h * 1.02; c.position = Vector3(0, h * .5, 60); c.far = 120
		for i in 4: await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(512, 512, Image.INTERPOLATE_LANCZOS); out.blit_rect(im, Rect2i(0, 0, 512, 512), Vector2i(t * 512, 0))
	out.fix_alpha_edges(); out.save_png("res://assets/trees.png"); print("ok"); get_tree().quit()
