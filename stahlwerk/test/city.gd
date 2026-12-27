extends Node
## Bus, Fussgaenger, Polizei, Mitfahrt, Gleitschirm
var out := ""; var i := 1
func shot(t: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [out, i], .85); i += 1; print(t, " fps ", Engine.get_frames_per_second())
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 15.0; await m._begin(false); G.ui.close(); var P := G.player; var p := Vector3(214, 0, 112); p.y = m.world.height(p.x, p.z) + .3; P.place(p, 0); await m._ready_world(); await get_tree().create_timer(3).timeout; var T: Traffic = m.traffic; var cam := Camera3D.new(); add_child(cam); cam.fov = 60; cam.far = 20000
	if "glide" in OS.get_cmdline_user_args(): _gl(m, P); return
	var bd := 1e9; var b = null; for q in T.buses.values(): var d: float = q.n.global_position.distance_to(P.global_position); if d < bd: bd = d; b = q
	if b: var n: Node3D = b.n; cam.global_position = n.global_transform * Vector3(-7, 3.0, 11); cam.look_at(n.global_transform * Vector3(0, 1.4, 0)); cam.make_current(); await shot("bus %.0f m stop %d v %.1f" % [bd, b.stop, b.v]); P.cam.make_current(); T.ride = b; b.last = b.stop; P.mode = "off"; P.visible = false; P.col.disabled = true; await get_tree().create_timer(2).timeout; await shot("mitfahrt"); T._alight()
	print(T.board_for("", P.global_position, 5)); print(T.sb.get_meta("txt") if T.sb else "-")
	P.place(p, 0); await get_tree().create_timer(2).timeout
	if T.peds.size():
		var h: Human = T.peds[0]; for q in T.peds: if q.ready_ and q.global_position.distance_to(p) < h.global_position.distance_to(p): h = q
		cam.global_position = h.global_position + h.global_basis.z * 3.4 + Vector3(.6, 1.5, 0); cam.look_at(h.global_position + Vector3(0, 1.0, 0)); cam.make_current(); await shot("fussgaenger %d" % T.peds.size())
	m.wanted(3); await get_tree().create_timer(6.5).timeout; var U: Array = m.police.units; print("streifen ", U.size())
	if U.size(): var u: Vehicle = U[0]; print("dist ", u.global_position.distance_to(P.global_position), " v ", u.v); cam.global_position = u.global_transform * Vector3(-3.4, 1.7, 6); cam.look_at(u.global_transform * Vector3(0, .8, 0)); cam.make_current(); await shot("polizei")
	G.playing = false; OS.kill(OS.get_process_id())
func _gl(m, P: Player) -> void:
	var c := Vector3(3085, 0, -533); c.y = m.world.height(c.x, c.z); P.place(c + Vector3(0, .5, 0), -PI / 2); await m._ready_world(); await shot("merkur"); m.para(Transform3D(Basis(Vector3.UP, -PI / 2), c + Vector3(-14, 1, 0))); await get_tree().create_timer(4).timeout; await shot("gleiter innen"); var g: Glider = null
	for x in m.get_children(): if x is Glider: g = x
	if g: g.fp = false; g.h.head(true); await get_tree().create_timer(4).timeout; await shot("gleiter aussen"); print(g.global_position, " vy ", g.vy, " lift ", g.lift); await get_tree().create_timer(6).timeout; await shot("spaeter")
	G.playing = false; OS.kill(OS.get_process_id())
