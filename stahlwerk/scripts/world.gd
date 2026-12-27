class_name World extends Node3D
## Laedt die Karte in 512-m-Stuecken rund um den Spieler, alles in Hintergrund-Threads.
const CS := 512.0
var region := ""
var dir := ""
var focus: Node3D
var chunks := {}      # Vector2i -> Chunk
var near_r := 1
var mid_r := 4
var _t := 0.0
var _busy := 0
var _done: Array = []
var _mx := Mutex.new()
var mat_b: ShaderMaterial
var mat_mark: StandardMaterial3D
var mat_br: ShaderMaterial
var sh_ter: Shader
var g_full: ArrayMesh
var g_lod: ArrayMesh
var nz: Texture2D
var grass_t: Texture2D
var over: Texture2D
var far_n: Node3D
var loaded_img: Image
var loaded_tex: ImageTexture
var far_mat: ShaderMaterial
var portals: Array = []
var flora: Flora
var ready_near := false
var gen := 0
signal chunk_near(c)
signal chunk_gone(c)

class Chunk:
	var k: Vector2i
	var node: Node3D
	var mid := false
	var near := false
	var want_near := false
	var load_mid := false
	var load_near := false
	var h: PackedFloat32Array
	var lc: PackedByteArray
	var hs_img: Texture2D
	var lc_tex: Texture2D
	var ter: MeshInstance3D
	var bld_faces: PackedVector3Array
	var bmi: MeshInstance3D
	var far_mesh: Mesh
	var nn: Node3D
	var graph: Array = []
	var roads := {}
	var pois: Array = []
	var names: Array = []
	var addr: Array = []
	var sites: Array = []
	var trees: PackedFloat32Array   # x,y,z,scale,type
	var cells := {}
	var mapb: PackedByteArray

var sboxes: Array = []
var keller: Array = []   # Kellertreppe: [Mitte und Richtung, halbe Groesse]
func _init() -> void:
	name = "World"; flora = Flora.new()
func setup(reg: String, f: Node3D) -> void:
	clear(); region = reg; dir = "res://data/" + reg + "/"; focus = f; gen += 1
	if not mat_b:
		nz = load_tex("res://assets/noise.png"); grass_t = load_tex("res://assets/grass.png")
		mat_b = ShaderMaterial.new(); mat_b.shader = load("res://shaders/building.gdshader"); mat_b.set_shader_parameter("nz", nz)
		mat_br = ShaderMaterial.new(); mat_br.shader = load("res://shaders/bridge.gdshader"); mat_br.set_shader_parameter("nz", nz)
		sh_ter = load("res://shaders/terrain.gdshader")
		mat_mark = StandardMaterial3D.new(); mat_mark.albedo_color = Color(.72, .72, .70); mat_mark.roughness = .8; mat_mark.cull_mode = BaseMaterial3D.CULL_DISABLED
		g_full = _grid(128, 1); g_lod = _grid(32, 4)
	over = load_tex(dir + "over.wtx")
	sboxes = Facade.boxes(JSON.parse_string(FileAccess.get_file_as_string(dir + "sites.json"))) if FileAccess.file_exists(dir + "sites.json") else []
	keller = []
	if region == "bb":
		for s in JSON.parse_string(FileAccess.get_file_as_string(dir + "sites.json")).sites:
			if s.n == "gym": var gc := Sites.frame(s) * Vector3((s.box[0] + s.box[1]) / 2, 0, -s.box[2] / 2); keller.append_array([Vector4(gc.x, gc.z, s.d[1], -s.d[0]), Vector3((s.box[1] - s.box[0]) / 2 + 2.3, s.box[2] / 2 + .4, s.o[1] + s.h + .02)])
			if s.n == "gymtor": var kc := Sites.frame(s) * Vector3(.35, 0, -.93); keller = [Vector4(kc.x, kc.z, s.d[1], -s.d[0]), Vector2(3.0, .74)] + keller; var tc := Sites.frame(s) * Vector3(-.99, 0, -.2); Facade.tor = [Vector4(tc.x, tc.z, s.d[1], -s.d[0]), Vector4(1.03, .42, s.o[1] - .6, s.o[1] + 3.22), keller[2], keller[3]]; for i in 4: mat_b.set_shader_parameter(["tora", "torb", "kelc", "keld"][i], Facade.tor[i])
	var sa := PackedVector4Array(); var sb := PackedVector4Array(); for b in sboxes.slice(0, 32): sa.append(b[0]); sb.append(b[1])
	mat_b.set_shader_parameter("nsb", sa.size()); while sa.size() < 32: sa.append(Vector4.ZERO); sb.append(Vector4.ZERO)
	mat_b.set_shader_parameter("sba", sa); mat_b.set_shader_parameter("sbb", sb)
	portals = []
	if FileAccess.file_exists(dir + "portals.json"): portals = JSON.parse_string(FileAccess.get_file_as_string(dir + "portals.json"))
	flora.setup(self)
	if not flora.get_parent(): add_child(flora)
	_far()
func clear() -> void:
	for k in chunks.keys(): _drop(k)
	chunks.clear(); ready_near = false
	if far_n: far_n.queue_free(); far_n = null
static var texs := {}
static var tmx := Mutex.new()
## Jede Textur liegt nur EINMAL im Speicher, egal wie viele Figuren sie benutzen
static func load_tex(p: String) -> Texture2D:
	tmx.lock(); var t: Texture2D = texs.get(p); tmx.unlock()
	if t: return t
	t = _load_tex(p)
	if not t: return null
	tmx.lock()
	if texs.has(p): t = texs[p]
	else: texs[p] = t
	tmx.unlock(); return t
static var bc := OS.has_feature("windows") or OS.has_feature("linux") or "--bc" in OS.get_cmdline_user_args()
static func _load_tex(p: String) -> Texture2D:
	if ResourceLoader.exists(p): return load(p)
	if not FileAccess.file_exists(p): return null
	# Mac: ASTC, Windows: BC. Fehlt das Format, wird das Bild normal geladen
	var cp := p.get_basename() + (".bc.bin" if bc else ".astc.bin")
	if FileAccess.file_exists(cp) and (bc or OS.has_feature("arm64")):
		var b := FileAccess.get_file_as_bytes(cp); var w := b.decode_u32(0); var h := b.decode_u32(4); var ci := Image.create_from_data(w, h, true, b.decode_u32(8) as Image.Format, b.slice(16).decompress(b.decode_u32(12), FileAccess.COMPRESSION_ZSTD))
		return ImageTexture.create_from_image(ci)
	var im := Image.new()
	if p.ends_with(".wtx"): im.load_webp_from_buffer(FileAccess.get_file_as_bytes(p))
	else: im = Image.load_from_file(p)
	if im == null or im.is_empty(): return null
	im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func _grid(n: int, s: int) -> ArrayMesh:
	var v := PackedVector3Array(); var idx := PackedInt32Array(); var w := n + 1
	for j in w: for i in w: v.append(Vector3(i * 4 * s, 0, j * 4 * s))
	for j in n: for i in n:
		var a := j * w + i
		idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	# Schuerzen gegen Ritzen zwischen den Detailstufen
	for e in 4:
		var b := v.size()
		for i in w:
			var p: Vector3 = [Vector3(i, 0, 0), Vector3(n, 0, i), Vector3(n - i, 0, n), Vector3(0, 0, n - i)][e] * 4.0 * s
			v.append(p); v.append(p + Vector3(0, -14.0, 0))
		for i in n:
			var a := b + i * 2; idx.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
	var m := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = idx
	var nn := PackedVector3Array(); nn.resize(v.size()); nn.fill(Vector3.UP); ar[Mesh.ARRAY_NORMAL] = nn
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
func _far() -> void:
	far_n = Node3D.new(); add_child(far_n)
	if not FileAccess.file_exists(dir + "far.bin"): return
	var p := Pack.open(dir + "far.bin")
	var hi := Image.create_from_data(481, 481, false, Image.FORMAT_RF, p.raw("h"))
	loaded_img = Image.create(60, 60, false, Image.FORMAT_R8); loaded_tex = ImageTexture.create_from_image(loaded_img)
	far_mat = ShaderMaterial.new(); far_mat.shader = load("res://shaders/far.gdshader")
	far_mat.set_shader_parameter("hmap", ImageTexture.create_from_image(hi)); far_mat.set_shader_parameter("over", over); far_mat.set_shader_parameter("loaded", loaded_tex); far_mat.set_shader_parameter("nz", nz)
	for tz in 10: for tx in 10:
		var v := PackedVector3Array(); var idx := PackedInt32Array()
		for j in 49: for i in 49: v.append(Vector3(-15360 + (tx * 48 + i) * 64, 0, -15360 + (tz * 48 + j) * 64))
		for j in 48: for i in 48:
			var a := j * 49 + i; idx.append_array([a, a + 1, a + 49, a + 1, a + 50, a + 49])
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
		var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = far_mat; mi.custom_aabb = AABB(Vector3(-15360 + tx * 3072, 0, -15360 + tz * 3072), Vector3(3072, 1200, 3072)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		far_n.add_child(mi)
func _process(dt: float) -> void:
	RenderingServer.global_shader_parameter_set("wind_t", fmod(Time.get_ticks_msec() * .001, 1000.0))
	if region == "" or not is_instance_valid(focus): return
	_t -= dt
	if _t <= 0.0: _t = .25; _want()
	_mx.lock(); var job = _done.pop_front() if _done.size() else null; _mx.unlock()
	if job != null:
		_busy -= 1
		if job[0] == gen: job[1].call()
	flora.update(focus.global_position)
func key(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / CS), floori(p.z / CS))
func _want() -> void:
	var c := key(focus.global_position); var want := []
	for dz in range(-mid_r, mid_r + 1): for dx in range(-mid_r, mid_r + 1):
		if Vector2(dx, dz).length() <= mid_r + .5: want.append([Vector2(dx, dz).length(), Vector2i(dx, dz) + c])
	want.sort_custom(func(a, b): return a[0] < b[0])
	var allnear := true
	for w in want:
		var k: Vector2i = w[1]; var nr: bool = maxi(absi(k.x - c.x), absi(k.y - c.y)) <= near_r
		if not chunks.has(k):
			var ch := Chunk.new(); ch.k = k; chunks[k] = ch
		var q: Chunk = chunks[k]; q.want_near = nr
		if not q.mid and not q.load_mid and _busy < 6: q.load_mid = true; _task(_load_mid.bind(q, gen))
		if nr and q.mid and not q.near and not q.load_near and _busy < 7: q.load_near = true; _task(_load_near.bind(q, gen))
		if nr and not q.near: allnear = false
	ready_near = allnear
	for k in chunks.keys():
		var d := Vector2(k - c).length()
		if d > mid_r + 1.6: _drop(k); chunks.erase(k)
		else:
			var q: Chunk = chunks[k]
			if q.near and maxi(absi(k.x - c.x), absi(k.y - c.y)) > near_r + 1: _drop_near(q)
			if q.node and q.mid: flora.lod(q, d)
func _task(f: Callable) -> void: _busy += 1; WorkerThreadPool.add_task(f)
func _post(g: int, f: Callable) -> void: _mx.lock(); _done.append([g, f]); _mx.unlock()
func _drop(k: Vector2i) -> void:
	var q: Chunk = chunks[k]
	if q.near: _drop_near(q)
	flora.remove(q)
	if q.node: q.node.queue_free()
	_mark(k, false)
func _drop_near(q: Chunk) -> void:
	q.near = false; q.load_near = false; chunk_gone.emit(q)
	if q.nn: q.nn.queue_free(); q.nn = null
	if q.bmi:
		q.bmi.set_instance_shader_parameter("d3", 0.0)
		if q.far_mesh: q.bmi.mesh = q.far_mesh; q.far_mesh = null
	if q.ter: q.ter.mesh = g_lod; var m: ShaderMaterial = q.ter.material_override; m.set_shader_parameter("has_map", 0.0); m.set_shader_parameter("map", null); m.set_shader_parameter("canopy", 1.0)
	q.graph = []; q.roads = {}
func _mark(k: Vector2i, on: bool) -> void:
	if loaded_img and k.x >= -30 and k.x < 30 and k.y >= -30 and k.y < 30:
		loaded_img.set_pixel(k.x + 30, k.y + 30, Color(1 if on else 0, 0, 0)); loaded_tex.update(loaded_img)
static func arrays(p: Pack, pre: String) -> Array:
	var ar := []; ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = p.v3(pre + "v"); ar[Mesh.ARRAY_NORMAL] = p.v3(pre + "n"); ar[Mesh.ARRAY_TEX_UV] = p.v2(pre + "u"); ar[Mesh.ARRAY_TEX_UV2] = p.v2(pre + "w"); ar[Mesh.ARRAY_CUSTOM0] = p.raw(pre + "c"); ar[Mesh.ARRAY_INDEX] = p.i32(pre + "i"); return ar
static func faces(ar: Array) -> PackedVector3Array:
	var f := PackedVector3Array(); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; f.resize(ix.size())
	for i in ix.size(): f[i] = v[ix[i]]
	return f
func _load_mid(q: Chunk, g: int) -> void:
	var p := Pack.open("%sm_%d_%d.bin" % [dir, q.k.x, q.k.y])
	if p == null: _post(g, func(): q.mid = false); return
	q.h = p.f32("h"); q.lc = p.raw("lc"); q.pois = p.meta["pois"]; q.names = p.meta["names"]
	var ht := ImageTexture.create_from_image(Image.create_from_data(129, 129, false, Image.FORMAT_RF, p.raw("h")))
	var lt := ImageTexture.create_from_image(Image.create_from_data(130, 130, false, Image.FORMAT_RGBA8, q.lc))
	var m := ShaderMaterial.new(); m.shader = sh_ter
	for a in [["hmap", ht], ["lc", lt], ["over", over], ["nz", nz], ["grass_t", grass_t], ["has_map", 0.0], ["canopy", 1.0]]: m.set_shader_parameter(a[0], a[1])
	var o := Vector3(q.k.x * CS, 0, q.k.y * CS); var pp := PackedVector4Array(); var pd := PackedVector4Array()
	for t in portals:
		if t[0] > o.x - 40 and t[0] < o.x + CS + 40 and t[2] > o.z - 40 and t[2] < o.z + CS + 40 and pp.size() < 8: pp.append(Vector4(t[0], t[1], t[2], 0)); pd.append(Vector4(t[3], t[4], t[5] + .9, .3))
	m.set_shader_parameter("nport", pp.size())
	if pp.size():
		while pp.size() < 8: pp.append(Vector4.ZERO); pd.append(Vector4.ZERO)
		m.set_shader_parameter("portals", pp); m.set_shader_parameter("portald", pd)
	if keller.size() == 4 and q.k.y == -1 and (q.k.x == 0 or q.k.x == -1): for i in 4: m.set_shader_parameter(["kela", "kelb", "kelc", "keld"][i], keller[i])
	var mesh: ArrayMesh = null
	if p.has("bv") and p.i32("bi").size():
		var ar := arrays(p, "b")
		if region == "bb": Facade.town(ar)
		mesh = ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); q.bld_faces = faces(ar)
	var lo := 1e9; var hi := -1e9
	for v in q.h: lo = minf(lo, v); hi = maxf(hi, v)
	var tb := flora.scatter(q)
	_post(g, func():
		if not chunks.has(q.k) or chunks[q.k] != q: return
		q.node = Node3D.new(); add_child(q.node); q.hs_img = ht; q.lc_tex = lt
		q.ter = MeshInstance3D.new(); q.ter.mesh = g_lod; q.ter.material_override = m; q.ter.position = o; q.ter.custom_aabb = AABB(Vector3(0, lo - 16, 0), Vector3(CS, hi - lo + 40, CS)); q.node.add_child(q.ter)
		if mesh: var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat_b; q.node.add_child(mi); q.bmi = mi
		q.mid = true; flora.add(q, tb); _mark(q.k, true))
func _load_near(q: Chunk, g: int) -> void:
	var p := Pack.open("%sn_%d_%d.bin" % [dir, q.k.x, q.k.y])
	if p == null: _post(g, func(): q.near = true); return
	q.mapb = p.raw("map"); var mt := ImageTexture.create_from_image(Image.create_from_data(514, 514, false, Image.FORMAT_RGBA8, q.mapb))
	var n := Node3D.new(); var body := StaticBody3D.new(); body.collision_layer = 1; n.add_child(body); var o := Vector3(q.k.x * CS, 0, q.k.y * CS)
	var hs := HeightMapShape3D.new(); hs.map_width = 129; hs.map_depth = 129; var hd := q.h.duplicate()
	for t in portals: # Loecher an Tunnelportalen
		if t[0] < o.x - 30 or t[0] > o.x + CS + 30 or t[2] < o.z - 30 or t[2] > o.z + CS + 30: continue
		for j in 129: for i in 129:
			var d: Vector2 = Vector2(o.x + i * 4 - t[0], o.z + j * 4 - t[2]); var a: float = d.x * t[3] + d.y * t[4]; var b: float = absf(-d.x * t[4] + d.y * t[3])
			if a > -3 and a < 26 and b < t[5] + 1.5 and hd[j * 129 + i] < t[1] + 9.0 and hd[j * 129 + i] > t[1] + .35: hd[j * 129 + i] = NAN
	hs.map_data = hd
	var cs := CollisionShape3D.new(); cs.shape = hs; cs.scale = Vector3(4, 1, 4); cs.position = o + Vector3(CS / 2, 0, CS / 2); var bo := StaticBody3D.new(); bo.collision_layer = 1; bo.name = "Boden"; bo.add_child(cs); n.add_child(bo); n.set_meta("boden", bo)
	if q.bld_faces.size(): var ps := ConcavePolygonShape3D.new(); ps.set_faces(q.bld_faces); ps.backface_collision = true; var c2 := CollisionShape3D.new(); c2.shape = ps; body.add_child(c2)
	if p.has("rv"):
		var ar := arrays(p, "r"); var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = mat_br; n.add_child(mi)
		var ps := ConcavePolygonShape3D.new(); ps.set_faces(faces(ar)); ps.backface_collision = true; var c2 := CollisionShape3D.new(); c2.shape = ps; body.add_child(c2)
	if p.has("kv"):
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = p.v3("kv"); ar[Mesh.ARRAY_INDEX] = p.i32("ki"); var nn := PackedVector3Array(); nn.resize(ar[0].size()); nn.fill(Vector3.UP); ar[Mesh.ARRAY_NORMAL] = nn
		var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = mat_mark; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 350; mi.visibility_range_end_margin = 20; n.add_child(mi)
	for t in portals:
		if t[0] >= o.x and t[0] < o.x + CS and t[2] >= o.z and t[2] < o.z + CS: Props.portal(n, body, t)
	q.graph = p.meta["g"]; q.roads = Roads.prep(q.graph); Props.place(n, body, Props.clean(p.f32("pr"), q.roads, q.h, o), o); q.addr = p.meta["ad"]; q.sites = p.meta.get("sites", [])
	if region == "bb" and p.has("hk"): Garten.hecken(n, p.f32("hk"), q.h, o)
	var tr := p.f32("tr"); flora.extra(q, tr); var fac: Node3D = null; var bm: ArrayMesh = null
	if q.bld_faces.size():
		var mp := Pack.open("%sm_%d_%d.bin" % [dir, q.k.x, q.k.y]); var ar := arrays(mp, "b")
		if region == "bb": Facade.town(ar)
		var wl := Facade.walls(ar); var hp := Pack.open("%sh_%d_%d.bin" % [dir, q.k.x, q.k.y]); fac = Facade.build(wl, o, sboxes, q.pois.filter(func(x): return x.has("n") and x.n != "" and x.k != "stop"), hp)
		bm = ArrayMesh.new(); var ka: Array = Facade.keep(ar, hp) if hp else ar
		if (ka[Mesh.ARRAY_INDEX] as PackedInt32Array).size(): bm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ka, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT);
		n.add_child(fac); n.set_meta("fac", fac)
		if hp: for c in Facade.cells(hp, mat_b): n.add_child(c)
		var oc := ArrayOccluder3D.new(); oc.set_arrays(Facade.inset(ar), ar[Mesh.ARRAY_INDEX]); var oi := OccluderInstance3D.new(); oi.occluder = oc; n.add_child(oi) # Haeuser verdecken, was dahinter liegt
	_post(g, func():
		if not chunks.has(q.k) or chunks[q.k] != q or not q.node: n.queue_free(); return
		if bm and q.bmi: q.far_mesh = q.bmi.mesh; q.bmi.mesh = bm; q.bmi.set_instance_shader_parameter("d3", 1.0)
		q.nn = n; q.node.add_child(n); q.near = true; q.ter.mesh = g_full; var m: ShaderMaterial = q.ter.material_override; m.set_shader_parameter("map", mt); m.set_shader_parameter("has_map", 1.0); m.set_shader_parameter("canopy", 0.0)
		flora.near_ready(q); chunk_near.emit(q))
func height(x: float, z: float) -> float:
	var k := Vector2i(floori(x / CS), floori(z / CS))
	if not chunks.has(k) or chunks[k].h.size() == 0: return far_height(x, z)
	return hsamp(chunks[k].h, x - k.x * CS, z - k.y * CS)
static func hsamp(h: PackedFloat32Array, lx: float, lz: float) -> float:
	var fx := clampf(lx / 4.0, 0, 127.999); var fz := clampf(lz / 4.0, 0, 127.999); var i := int(fx); var j := int(fz); fx -= i; fz -= j; var a := j * 129 + i
	return lerpf(lerpf(h[a], h[a + 1], fx), lerpf(h[a + 129], h[a + 130], fx), fz)
func far_height(x: float, z: float) -> float:
	var p := Pack.open("%sm_%d_%d.bin" % [dir, floori(x / CS), floori(z / CS)])
	return hsamp(p.f32("h"), fposmod(x, CS), fposmod(z, CS)) if p else 160.0
## Abstand zu Strasse/Platz/Weg/Wasser in m (negativ = drauf)
func sdf(q: Chunk, x: float, z: float) -> Vector4:
	var i := (clampi(int(z - q.k.y * CS + 1.0), 0, 513) * 514 + clampi(int(x - q.k.x * CS + 1.0), 0, 513)) * 4
	return Vector4(127.5 - q.mapb[i], 127.5 - q.mapb[i + 1], 127.5 - q.mapb[i + 2], 127.5 - q.mapb[i + 3]) / 20.0
func grass_ok(q: Chunk, x: float, z: float) -> bool:
	if q.mapb.size() == 0: return false
	var s := sdf(q, x, z); if minf(minf(s.x, s.y), minf(s.z, s.w)) < .5: return false
	var li := (int((z - q.k.y * CS + 2) / 4 + .5) * 130 + int((x - q.k.x * CS + 2) / 4 + .5)) * 4
	return q.lc[li + 2] < 120 and q.lc[li + 1] < 120

## Im Kampf und beim Training sieht man die Stadt nicht: Fassaden, Baeume und Stadtmoebel solange ausblenden
var calm_ := false
func calm(b: bool) -> void:
	if b == calm_: return
	calm_ = b
	for k in chunks:
		var q: Chunk = chunks[k]
		if not q.node: continue
		var f = q.nn.get_meta("fac") if is_instance_valid(q.nn) and q.nn.has_meta("fac") else null
		if f and is_instance_valid(f): f.visible = not b; q.bmi.set_instance_shader_parameter("d3", 0.0 if b else 1.0)
		for z in [q.node, q.nn]:
			if is_instance_valid(z): for c in z.get_children(): if c is MultiMeshInstance3D: c.visible = not b
