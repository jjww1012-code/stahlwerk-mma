class_name MB
## Kleiner Mesh-Baukasten: Quader, Zylinder usw. mit Vertexfarben -> eine Oberflaeche pro Material
var s := {}   # mat -> [v,n,c,uv]
var xf := Transform3D()
func _q(m: String) -> Array:
	if not s.has(m): s[m] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array()]
	return s[m]
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, m := "std", uv := Rect2(0, 0, 1, 1)) -> void:
	# a,b,c,d gegen den Uhrzeigersinn von aussen gesehen
	a = xf * a; b = xf * b; c = xf * c; d = xf * d
	var n := (b - a).cross(d - a); if n.length_squared() < 1e-12: n = (c - b).cross(d - c)
	n = n.normalized(); var q := _q(m)
	for p in [[a, Vector2(uv.position.x, uv.end.y)], [c, Vector2(uv.end.x, uv.position.y)], [b, uv.end], [a, Vector2(uv.position.x, uv.end.y)], [d, uv.position], [c, Vector2(uv.end.x, uv.position.y)]]:
		q[0].append(p[0]); q[1].append(n); q[2].append(col); q[3].append(p[1])
func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, m := "std") -> void:
	a = xf * a; b = xf * b; c = xf * c; var n := (b - a).cross(c - a).normalized(); var q := _q(m)
	for p in [a, c, b]: q[0].append(p); q[1].append(n); q[2].append(col); q[3].append(Vector2(p.x, p.z))
func box(c: Vector3, sz: Vector3, col: Color, m := "std", skip := "") -> void:
	var h := sz * .5; var x0 := c.x - h.x; var x1 := c.x + h.x; var y0 := c.y - h.y; var y1 := c.y + h.y; var z0 := c.z - h.z; var z1 := c.z + h.z
	var u := func(a: float, b: float) -> Rect2: return Rect2(0, 0, a, b)
	if not "f" in skip: quad(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), col, m, u.call(sz.x, sz.y))
	if not "b" in skip: quad(Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x1, y1, z0), col, m, u.call(sz.x, sz.y))
	if not "r" in skip: quad(Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), col, m, u.call(sz.z, sz.y))
	if not "l" in skip: quad(Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), col, m, u.call(sz.z, sz.y))
	if not "t" in skip: quad(Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x0, y1, z0), col, m, u.call(sz.x, sz.z))
	if not "d" in skip: quad(Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1), col, m, u.call(sz.x, sz.z))
func vert(q: Array, p: Vector3, n: Vector3, col: Color, uv := Vector2.ZERO) -> void:
	q[0].append(xf * p); q[1].append((xf.basis * n).normalized()); q[2].append(col); q[3].append(uv)
## Rotationskoerper: Profil [(radius,y),...], glatt
func lathe(c: Vector3, prof: Array, col: Color, seg := 12, m := "std", ax := Basis()) -> void:
	var q := _q(m)
	for i in prof.size() - 1:
		var a: Vector2 = prof[i]; var b: Vector2 = prof[i + 1]; var d := b - a
		if d.length() < 1e-6: continue
		var nn := Vector2(d.y, -d.x).normalized()
		for k in seg:
			var t0 := TAU * k / seg; var t1 := TAU * (k + 1) / seg; var e0 := Vector3(cos(t0), 0, sin(t0)); var e1 := Vector3(cos(t1), 0, sin(t1))
			var p := [e0 * a.x + Vector3(0, a.y, 0), e1 * a.x + Vector3(0, a.y, 0), e1 * b.x + Vector3(0, b.y, 0), e0 * b.x + Vector3(0, b.y, 0)]; var n := [e0 * nn.x + Vector3(0, nn.y, 0), e1 * nn.x + Vector3(0, nn.y, 0)]
			for j in [[0, 0], [1, 1], [2, 1], [0, 0], [2, 1], [3, 0]]: vert(q, c + ax * p[j[0]], ax * n[j[1]], col, Vector2(float(k + j[1]) / seg, p[j[0]].y))
func cyl(c: Vector3, r: float, h: float, col: Color, seg := 12, m := "std", r2 := -1.0) -> void:
	if r2 < 0: r2 = r
	lathe(c, [Vector2(0, 0), Vector2(r, 0), Vector2(r, 0.0001), Vector2(r2, h), Vector2(r2, h + .0001), Vector2(0, h)], col, seg, m)
func rod(a: Vector3, b: Vector3, r: float, col: Color, seg := 8, m := "std", r2 := -1.0) -> void:
	var d := b - a; var l := d.length(); if l < 1e-5: return
	var y := d / l; var x := (Vector3.RIGHT if absf(y.x) < .9 else Vector3.UP).cross(y).normalized(); var bs := Basis(x, y, x.cross(y)); if r2 < 0: r2 = r
	lathe(a, [Vector2(0, 0), Vector2(r, 0), Vector2(r2, l), Vector2(0, l)], col, seg, m, bs)
func ball(c: Vector3, r: float, col: Color, seg := 12, m := "std", sc := Vector3.ONE) -> void:
	var p := []; for i in seg / 2 + 1: var a := -PI / 2 + PI * i / (seg / 2); p.append(Vector2(cos(a) * r, sin(a) * r))
	lathe(c, p, col, seg, m, Basis.from_scale(sc))
func torus(c: Vector3, R: float, r: float, col: Color, seg := 24, m := "std", ax := Basis(), arc := TAU) -> void:
	var q := _q(m); var k := 8
	for i in seg: for j in k:
		var P := []; for o in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]:
			var u: float = arc * (i + o[0]) / seg; var v: float = TAU * (j + o[1]) / k; var e := Vector3(cos(u), 0, sin(u)); var n := e * cos(v) + Vector3(0, sin(v), 0); vert(q, c + ax * (e * R + n * r), ax * n, col, Vector2(u, v))
## Halbrund-Bogenfeld (Wandstueck mit Rundbogen-Oeffnung), Ebene xy, z vorn
func arch_wall(x0: float, x1: float, y0: float, y1: float, z: float, r: float, spring: float, dep: float, col: Color, m := "stone", seg := 10) -> void:
	var cx := (x0 + x1) * .5
	quad(Vector3(x0, y0, z), Vector3(cx - r, y0, z), Vector3(cx - r, spring, z), Vector3(x0, spring, z), col, m); quad(Vector3(cx + r, y0, z), Vector3(x1, y0, z), Vector3(x1, spring, z), Vector3(cx + r, spring, z), col, m)
	quad(Vector3(cx - r, y0, z), Vector3(cx - r, y0, z - dep), Vector3(cx - r, spring, z - dep), Vector3(cx - r, spring, z), col.darkened(.12), m); quad(Vector3(cx + r, y0, z - dep), Vector3(cx + r, y0, z), Vector3(cx + r, spring, z), Vector3(cx + r, spring, z - dep), col.darkened(.12), m)
	for i in seg:
		var a := PI - PI * i / seg; var b := PI - PI * (i + 1) / seg; var p := Vector3(cx + cos(a) * r, spring + sin(a) * r, z); var q := Vector3(cx + cos(b) * r, spring + sin(b) * r, z)
		var tp := Vector3(lerpf(x0, x1, float(i) / seg), y1, z); var tq := Vector3(lerpf(x0, x1, float(i + 1) / seg), y1, z)
		if i == 0: tri(Vector3(x0, spring, z), p, tp, col, m)
		if i == seg - 1: tri(q, Vector3(x1, spring, z), tq, col, m)
		quad(p, q, tq, tp, col, m); quad(q, p, p - Vector3(0, 0, dep), q - Vector3(0, 0, dep), col.darkened(.2), m)
static var mats := {}
static var _mx := Mutex.new() # wird auch aus Hintergrund-Threads gerufen
static func mat(n: String) -> Material: _mx.lock(); var m := _mat(n); _mx.unlock(); return m
static func _mat(n: String) -> Material:
	if mats.has(n): return mats[n]
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = .75
	var nz: Texture2D = World.load_tex("res://assets/noise.png")
	match n:
		"metal": m.metallic = .85; m.roughness = .35
		"chrome": m.metallic = 1.0; m.roughness = .12
		"paint": m.metallic = .35; m.roughness = .28; m.clearcoat_enabled = true; m.clearcoat = 1.0; m.clearcoat_roughness = .04
		"glass": m.albedo_color = Color(1, 1, 1, .32); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = .03; m.metallic = .4; m.metallic_specular = .9
		"dglass": m.roughness = .05; m.metallic = .5; m.metallic_specular = .9
		"zinc": m.metallic = .25; m.roughness = .62
		"rubber": m.roughness = .92; m.metallic_specular = .15
		"emit": mats[n] = _emit(1.6); return mats[n]
		"emit3": mats[n] = _emit(5.0); return mats[n]
		"two": m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"leather": m.roughness = .42; m.metallic_specular = .5
		"water": return _shader("water")
		"kglas": return _shader("kglas")
		"stone", "wood", "tile", "floor", "carpet", "plaster", "brick", "mat":
			var s := ShaderMaterial.new(); s.shader = load("res://shaders/surf.gdshader"); s.set_shader_parameter("nz", nz); s.set_shader_parameter("kind", ["stone", "wood", "tile", "floor", "carpet", "plaster", "brick", "mat"].find(n)); mats[n] = s; return s
	mats[n] = m; return m
static func _emit(e: float) -> Material:
	var s := ShaderMaterial.new(); s.shader = load("res://shaders/emit.gdshader"); s.set_shader_parameter("e", e); return s
static func _shader(n: String) -> Material:
	var s := ShaderMaterial.new(); s.shader = load("res://shaders/%s.gdshader" % n); s.set_shader_parameter("nz", World.load_tex("res://assets/noise.png")); mats[n] = s; return s
func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	for k in s:
		var q: Array = s[k]; if q[0].size() == 0: continue
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = q[0]; ar[Mesh.ARRAY_NORMAL] = q[1]; ar[Mesh.ARRAY_COLOR] = q[2]; ar[Mesh.ARRAY_TEX_UV] = q[3]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); m.surface_set_material(m.get_surface_count() - 1, mat(k))
	return m
func node(collide := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh()
	if collide: mi.add_child(body(mi.mesh))
	return mi
static func body(m: Mesh) -> StaticBody3D:
	var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var sh := m.create_trimesh_shape(); if sh: sh.backface_collision = true
	c.shape = sh; b.add_child(c); return b
