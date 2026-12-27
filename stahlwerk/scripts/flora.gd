class_name Flora extends Node3D
## Waelder: Billboards fuer die Ferne, echte Baum-Meshes in der Naehe
var w: World
var bill_mat: ShaderMaterial
var bill_mat_near: ShaderMaterial
var quad: QuadMesh
var kinds: Array[ArrayMesh] = []
var mm: Array[MultiMeshInstance3D] = []
var grass: MultiMeshInstance3D
var _last := Vector3(1e9, 0, 0)
var _lastc := Vector3(1e9, 0, 0)
var cols: Array[StaticBody3D] = []
const R := 85.0
static var H: Array = Baum.H
func setup(world: World) -> void:
	w = world; _last = Vector3(1e9, 0, 0)
	if kinds.size(): return
	var lm := ShaderMaterial.new(); lm.shader = load("res://shaders/leaf.gdshader"); lm.set_shader_parameter("tex", World.load_tex("res://assets/flora.png"))
	kinds = Baum.einzeln()
	quad = QuadMesh.new(); quad.size = Vector2(1, 1); quad.center_offset = Vector3(0, .5, 0)
	bill_mat = ShaderMaterial.new(); bill_mat.shader = load("res://shaders/bill2.gdshader"); bill_mat.set_shader_parameter("tex", World.load_tex("res://assets/trees2.png"))
	bill_mat_near = bill_mat.duplicate(); bill_mat_near.set_shader_parameter("ein", Vector2(79, 85))
	mm = Baum.knoten(self)
	for i in 26:
		var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = .3; s.height = 6; c.shape = s; b.add_child(c); b.position = Vector3(0, -999, 0); add_child(b); cols.append(b)
	var gm := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array(); var n := PackedVector3Array(); var c := PackedColorArray()
	for k in 3:
		var a := PI * k / 3.0; var d := Vector3(cos(a), 0, sin(a)) * .55
		for p in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]: v.append(d * p[0] + Vector3(0, p[1] * .55, 0)); u.append(Vector2(.5 + (p[0] * .5 + .5) * .5, 1.0 - p[1] * .47)); n.append(Vector3.UP); c.append(Color(.40, .44, .34, p[1] * .9 + .1))
	ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_COLOR] = c; gm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); gm.surface_set_material(0, lm)
	grass = MultiMeshInstance3D.new(); grass.multimesh = MultiMesh.new(); grass.multimesh.transform_format = MultiMesh.TRANSFORM_3D; grass.multimesh.mesh = gm; grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; grass.custom_aabb = AABB(Vector3(-20000, -100, -20000), Vector3(40000, 2000, 40000)); add_child(grass)
## 0 Fichte, 1 Buche, 2 Stadtbaum/Linde, 3 Busch
static func tree_mesh(t: int) -> ArrayMesh:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var rn := RandomNumberGenerator.new(); rn.seed = 7 + t; var h: float = H[t]
	var card := func(o: Vector3, x: Vector3, y: Vector3, uv: Rect2, nr: Vector3, col: Color) -> void:
		for p in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: v.append(o + x * (p[0] - .5) + y * p[1]); u.append(uv.position + Vector2(p[0], 1.0 - p[1]) * uv.size); n.append(nr); c.append(col)
	var bark := Rect2(.02, .52, .46, .46)
	var trunk := func(a: Vector3, b: Vector3, r0: float, r1: float) -> void:
		var d := (b - a).normalized(); var x := d.cross(Vector3(.3, .1, 1)).normalized(); var z := x.cross(d)
		for k in 7: 
			var p0 := x * cos(TAU * k / 7.0) + z * sin(TAU * k / 7.0); var p1 := x * cos(TAU * (k + 1) / 7.0) + z * sin(TAU * (k + 1) / 7.0)
			for q in [[p0, 0], [p1, 0], [p1, 1], [p0, 0], [p1, 1], [p0, 1]]: v.append((a if q[1] == 0 else b) + q[0] * (r0 if q[1] == 0 else r1)); n.append(q[0]); u.append(bark.position + Vector2(fposmod(k * .14, .4), q[1] * .4)); c.append(Color(.9, .85, .8, 0))
	if t == 0:
		trunk.call(Vector3.ZERO, Vector3(0, h * .97, 0), .24, .03)
		for i in 15:
			var f := i / 14.0; var y := lerpf(2.4, h - 1.3, f); var L := lerpf(4.0, .8, pow(f, .85)); var cnt := 7 if i < 8 else 5
			for k in cnt:
				var a := TAU * k / cnt + i * 1.3; var d := Vector3(cos(a), -.30 + f * .35, sin(a)).normalized(); var sd := Vector3(-sin(a), 0, cos(a)); var nr := (Vector3(cos(a), .75, sin(a))).normalized()
				card.call(Vector3(0, y, 0), sd * L * .95, d * L, Rect2(.5, 0, .5, .5), nr, Color.WHITE * lerpf(.62, 1.05, f) + Color(0, 0, 0, 1))
		for k in 3: var a := PI * k / 3; card.call(Vector3(0, h - 2.6, 0), Vector3(cos(a), 0, sin(a)) * 1.3, Vector3(0, 2.8, 0), Rect2(.5, 0, .5, .5), Vector3.UP, Color.WHITE)
	elif t < 3:
		var cr := Vector3(4.0, 5.6, 4.0) if t == 1 else Vector3(3.9, 4.4, 3.9); var cy := h - cr.y * .98; trunk.call(Vector3.ZERO, Vector3(.1, cy, 0), .30, .17)
		for k in 6: var a := TAU * k / 6 + .4; trunk.call(Vector3(.05, cy - cr.y * .55 + k * .25, 0), Vector3(cos(a) * cr.x * .6, cy + cr.y * (.1 + .1 * (k % 3)), sin(a) * cr.z * .6), .11, .03)
		for i in 74:
			var d := Vector3(rn.randfn(), rn.randfn(), rn.randfn()).normalized(); var r := rn.randf_range(.45, .92); var p := Vector3(0, cy, 0) + d * r * cr; if p.y < cy - cr.y * .75: p.y = cy - cr.y * .75
			var up := Vector3(rn.randfn(), rn.randfn(), rn.randfn()).normalized(); var x := up.cross(d).normalized(); var sz := rn.randf_range(2.1, 3.1); var sh := lerpf(.55, 1.08, clampf((p.y - cy + cr.y) / (2 * cr.y), 0, 1)) * lerpf(.75, 1.0, r)
			card.call(p - up * sz * .5, x * sz, up * sz, Rect2(0, 0, .5, .5), (d + Vector3(0, .35, 0)).normalized(), Color(sh, sh, sh * .95, 1))
	else:
		for i in 30:
			var d := Vector3(rn.randfn(), absf(rn.randfn()), rn.randfn()).normalized(); var p := d * Vector3(.8, .75, .8) * rn.randf_range(.5, 1) + Vector3(0, .35, 0); var up := Vector3(rn.randfn(), rn.randfn(), rn.randfn()).normalized(); var x := up.cross(d).normalized(); card.call(p - up * .5, x, up, Rect2(0, 0, .5, .5), d, Color(.8, .85, .8, 1))
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_COLOR] = c; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
## im Thread: Baeume wuerfeln -> Instanzpuffer
func scatter(q: World.Chunk) -> PackedFloat32Array:
	var r := RandomNumberGenerator.new(); r.seed = q.k.x * 7919 + q.k.y * 104729; var t := PackedFloat32Array(); var ox := q.k.x * World.CS; var oz := q.k.y * World.CS; var st := 7.4; var n := int(World.CS / st); var any := false
	for i in range(0, q.lc.size(), 64):
		if q.lc[i] > 60: any = true; break
	if any:
		var mp := PackedByteArray(); var pk := Pack.open("%sn_%d_%d.bin" % [w.dir, q.k.x, q.k.y])
		if pk: mp = pk.raw("map")
		var od := range(n * n)
		for i in range(n * n - 1, 0, -1): var j := r.randi_range(0, i); var a: int = od[i]; od[i] = od[j]; od[j] = a
		for o in od:
			var x: float = (o % n + r.randf()) * st; var z: float = (o / n + r.randf()) * st; var li := (int((z + 2) / 4 + .5) * 130 + int((x + 2) / 4 + .5)) * 4; var fo := q.lc[li]
			if fo < 150: continue
			if on_way(mp, x, z, .8): continue
			var y := World.hsamp(q.h, x, z); var pc := clampf((y - 220) / 500.0, .22, .8) + sin((x + ox) * .011) * cos((z + oz) * .013) * .35
			t.append_array([ox + x, y, oz + z, r.randf_range(.72, 1.28), float(Baum.wald(ox + x, oz + z, y, r.randf() < pc))])
	q.trees = t; return _buf(t)
## steht dieser Punkt (Kachel-Koordinaten) auf Strasse, Weg oder im Wasser? pad = Abstand in m. Stadtbaeume duerfen auf Plaetzen stehen.
static func on_way(mp: PackedByteArray, x: float, z: float, pad: float, city := false) -> bool:
	if mp.size() < 514 * 514 * 4: return false
	var i := (clampi(int(z + 1.0), 0, 513) * 514 + clampi(int(x + 1.0), 0, 513)) * 4
	var st := (127.5 - mp[i]) / 20.0; var pl := (127.5 - mp[i + 1]) / 20.0; var pa := (127.5 - mp[i + 2]) / 20.0; var wa := (127.5 - mp[i + 3]) / 20.0
	if st < pad + .9 or wa < pad: return true
	return not city and (pl < pad or pa < pad)
func _buf(t: PackedFloat32Array) -> PackedFloat32Array:
	var b := PackedFloat32Array(); var n := t.size() / 5; b.resize(n * 16); b.fill(0)
	for i in n:
		var a := i * 5; var o := i * 16; var ty := int(t[a + 4]); var s: float = t[a + 3] * H[ty]
		b[o] = s; b[o + 5] = s; b[o + 10] = s; b[o + 3] = t[a]; b[o + 7] = t[a + 1] - .1; b[o + 11] = t[a + 2]; b[o + 12] = (ty + .5) / 8.0; b[o + 13] = fposmod(t[a] * .37 + t[a + 2] * .61, 1.0)
	return b
func _mmi(b: PackedFloat32Array, q: World.Chunk, mat: Material) -> MultiMeshInstance3D:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.mesh = quad; m.instance_count = b.size() / 16; m.buffer = b
	var i := MultiMeshInstance3D.new(); i.multimesh = m; i.material_override = mat; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3(q.k.x * 512.0 - 15, 0, q.k.y * 512.0 - 15), Vector3(545, 1100, 545)); return i
func add(q: World.Chunk, b: PackedFloat32Array) -> void:
	if b.size(): var i := _mmi(b, q, bill_mat); i.name = "bill"; q.node.add_child(i)
func lod(q: World.Chunk, d: float) -> void:
	var i := q.node.get_node_or_null("bill") as MultiMeshInstance3D
	if i: i.multimesh.visible_instance_count = -1 if d < 2.3 else int(i.multimesh.instance_count * (.55 if d < 3.5 else .33))
func remove(_q) -> void: pass
func extra(q: World.Chunk, tr: PackedFloat32Array) -> void:
	# einzelne Stadtbaeume aus OSM + Raster fuer schnelle Nahsuche
	var t := PackedFloat32Array()
	for i in range(0, tr.size(), 4):
		if G.world.region == "bb" and Vector2(tr[i] - 156.0, tr[i + 2] - 5.0).length() < 2.0: continue # steht im neuen Augustabrunnen
		if on_way(q.mapb, tr[i] - q.k.x * World.CS, tr[i + 2] - q.k.y * World.CS, -.1, true): continue
		t.append_array([tr[i], tr[i + 1], tr[i + 2], .62 + fposmod(tr[i] * .71 + tr[i + 2] * .37, .45), float(Baum.stadt(tr[i], tr[i + 2], tr[i + 3] > .5))])
	q.cells = {}; q.cells["x"] = _buf(t)
	for src in [q.trees, t]:
		for i in range(0, src.size(), 5):
			var k := Vector2i(floori(src[i] / 32.0), floori(src[i + 2] / 32.0)); if not q.cells.has(k): q.cells[k] = PackedFloat32Array()
			q.cells[k].append_array(src.slice(i, i + 5))
func near_ready(q: World.Chunk) -> void:
	var b: PackedFloat32Array = q.cells["x"]
	if b.size(): q.nn.add_child(_mmi(b, q, bill_mat_near))
	var i := q.node.get_node_or_null("bill"); if i: i.material_override = bill_mat_near
	_last = Vector3(1e9, 0, 0)
var _lastf := Vector3.ZERO
func update(p: Vector3) -> void:
	if p.distance_to(_lastc) > (2.5 if p.distance_to(_lastf) < .5 else 5.5): _lastc = p; _coll(p); _grass(p)
	_lastf = p
	if p.distance_to(_last) < 7: return
	_last = p; var L := []; var rc := ceili(Baum.R_FERN / 32.0); var c := Vector2i(floori(p.x / 32), floori(p.z / 32))
	for dz in range(-rc, rc + 1): for dx in range(-rc, rc + 1): L.append(_cell(c + Vector2i(dx, dz)))
	Baum.verteile(mm, L, p)
func _cell(k: Vector2i) -> PackedFloat32Array:
	var ck := Vector2i(floori(k.x / 16.0), floori(k.y / 16.0))
	if not w.chunks.has(ck) or not w.chunks[ck].near or not w.chunks[ck].cells.has(k): return PackedFloat32Array()
	return w.chunks[ck].cells[k]
func _coll(p: Vector3) -> void:
	var c := Vector2i(floori(p.x / 32), floori(p.z / 32)); var L := []
	for dz in range(-1, 2): for dx in range(-1, 2):
		var cell := _cell(c + Vector2i(dx, dz))
		for i in range(0, cell.size(), 5): L.append([Vector2(cell[i] - p.x, cell[i + 2] - p.z).length_squared(), Vector3(cell[i], cell[i + 1] + 2.8, cell[i + 2])])
	L.sort_custom(func(a, b): return a[0] < b[0])
	for i in cols.size(): cols[i].position = L[i][1] if i < L.size() else Vector3(0, -999, 0)
## Grundrisse der von Hand gebauten Haeuser: dort waechst kein Gras durch den Boden
static var grund := {}
static var grund_da := false
static var _mx := Mutex.new() # wird auch aus Hintergrund-Threads gerufen
static func im_haus(x: float, z: float) -> bool:
	if not grund_da: _mx.lock(); _grund(); _mx.unlock()
	return _drin(x, z)
static func _grund() -> void:
	if not grund_da:
		var l: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/bb/fass.json"))
		if l is Array:
			for q: Dictionary in l:
				if not q.get("hide", false): continue
				var pg := PackedVector2Array(); var r := Rect2(q.p[0][0], q.p[0][1], 0, 0)
				for v: Array in q.p: pg.append(Vector2(v[0], v[1])); r = r.expand(pg[-1])
				for i in range(floori(r.position.x / 64), floori(r.end.x / 64) + 1): for j in range(floori(r.position.y / 64), floori(r.end.y / 64) + 1):
					var kk := Vector2i(i, j)
					if not grund.has(kk): grund[kk] = []
					grund[kk].append(pg)
	grund_da = true
static func _drin(x: float, z: float) -> bool:
	if G.world.region != "bb": return false
	for pg: PackedVector2Array in grund.get(Vector2i(floori(x / 64), floori(z / 64)), []):
		if Geometry2D.is_point_in_polygon(Vector2(x, z), pg): return true
	return false
func _grass(p: Vector3) -> void:
	var b := PackedFloat32Array(); var st := .85; var c := Vector2i(floori(p.x / st), floori(p.z / st)); var rr := 19
	for dz in range(-rr, rr + 1): for dx in range(-rr, rr + 1):
		if dx * dx + dz * dz > rr * rr: continue
		var g := c + Vector2i(dx, dz); var h := fposmod(sin(g.x * 127.1 + g.y * 311.7) * 43758.5, 1.0); var h2 := fposmod(h * 91.7, 1.0); var x := (g.x + h) * st; var z := (g.y + h2) * st
		var k := Vector2i(floori(x / 512), floori(z / 512)); if not w.chunks.has(k) or not w.chunks[k].near or not w.grass_ok(w.chunks[k], x, z) or im_haus(x, z): continue
		var s := .3 + h * .42; b.append_array([cos(h * 6.3) * s, 0, sin(h * 6.3) * s, x, 0, s, 0, w.height(x, z) - .03, -sin(h * 6.3) * s, 0, cos(h * 6.3) * s, z])
	var n := b.size() / 12; var m := grass.multimesh
	if m.instance_count < n: m.instance_count = 1300
	if n: b.resize(m.instance_count * 12); m.buffer = b
	m.visible_instance_count = n
