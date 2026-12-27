class_name Mirror extends MeshInstance3D
## Echter Spiegel: zweite Kamera, nur aktiv wenn der Spieler davor steht. Flaeche in xy, zeigt nach +z
var vp := SubViewport.new()
var cam := Camera3D.new()
var sz := Vector2.ONE
var reach := 7.0
var tk := 0
static func make(n: Node3D, p: Vector3, ry: float, s: Vector2, px := 420.0) -> Mirror:
	var m := Mirror.new(); m.sz = s; m.position = p; m.rotation.y = ry; m.vp.size = Vector2i(int(px * s.x / s.y) if s.x > s.y else int(px), int(px) if s.x > s.y else int(px * s.y / s.x)); m.vp.size.x = mini(m.vp.size.x, 960); n.add_child(m); return m
func _ready() -> void:
	var q := QuadMesh.new(); q.size = sz; mesh = q; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.positional_shadow_atlas_size = 0; vp.scaling_3d_scale = .8; add_child(vp); vp.add_child(cam); cam.far = 24; vp.mesh_lod_threshold = 4.0; cam.cull_mask = 0xFFFFF
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/mirror.gdshader"); m.set_shader_parameter("t", vp.get_texture()); material_override = m; visibility_range_end = 40
func _process(_d: float) -> void:
	var c := get_viewport().get_camera_3d(); if not c: return
	var l := to_local(c.global_position); var on: bool = l.z > .02 and l.z < reach and absf(l.x) < sz.x / 2 + reach * .7 and absf(l.y) < 6 and is_visible_in_tree() and c.is_position_in_frustum(global_position) or l.z > .02 and l.z < 3 and absf(l.x) < sz.x / 2
	tk += 1; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on and tk % 2 == 0 else SubViewport.UPDATE_DISABLED
	if not on: return
	# gespiegelter Augpunkt, schiefer Sichtkegel genau durch die Spiegelflaeche
	var e := Vector3(l.x, l.y, -l.z); cam.global_transform = global_transform * Transform3D(Basis(Vector3.UP, PI), e); var nr := maxf(.03, l.z); cam.set_frustum(sz.y, Vector2(e.x, -e.y), nr, nr + 22.0)
