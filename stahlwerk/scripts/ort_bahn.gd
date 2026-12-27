class_name OrtBahn
## Merkur-Bergbahn (Standseilbahn, 1000 mm, 23 bis 54 %): Strecke, Abtsche Ausweiche, Tunnel, Bruecken,
## Talstation "Bahnhof Merkurwald", Bergstation, Merkurstueble und zwei fahrende Wagen zum Mitfahren.
## Nach freien Fotos (Wikimedia Commons, Quellen: orte/quellen_bahn.txt), Verlauf und Umrisse aus OSM.
const HIDE := [601774243, 1486899625, 138999095, 799044065]
const KACHELN := [Vector2i(3, -1), Vector2i(4, -1), Vector2i(4, -2), Vector2i(5, -2)]
## Gleisachse alle 8 m ab s = -24: x, y (Oberkante Betonplatte), z. Aus der Kartenhoehe geglaettet
const PROFIL := [1940.12, 282.10, -362.38, 1947.46, 284.10, -365.01, 1954.97, 286.10, -367.70, 1962.50, 288.10, -370.40, 1970.03, 289.97, -373.10, 1977.56, 291.67, -375.80, 1985.09, 293.54, -378.49, 1992.63, 295.50, -381.19, 2000.16, 297.43, -383.89, 2007.69, 299.31, -386.59, 2015.22, 301.15, -389.28, 2022.75, 303.00, -391.98, 2030.28, 304.86, -394.68, 2037.81, 306.73, -397.38, 2045.35, 308.60, -400.08, 2052.88, 310.49, -402.77, 2060.41, 312.40, -405.47, 2067.94, 314.32, -408.17, 2075.47, 316.26, -410.87, 2083.00, 318.23, -413.57, 2090.53, 320.25, -416.26, 2098.06, 322.30, -418.96, 2105.60, 324.39, -421.66, 2113.13, 326.48, -424.36, 2120.66, 328.57, -427.05, 2128.19, 330.62, -429.75, 2135.72, 332.65, -432.45, 2143.25, 334.61, -435.15, 2150.78, 336.48, -437.85, 2158.32, 338.28, -440.54, 2165.85, 340.07, -443.24, 2173.38, 341.90, -445.94, 2180.91, 343.74, -448.64, 2188.44, 345.58, -451.34, 2195.97, 347.41, -454.03, 2203.50, 349.22, -456.73, 2211.04, 351.03, -459.43, 2218.57, 352.84, -462.13, 2226.10, 354.64, -464.82, 2233.63, 356.44, -467.52, 2241.16, 358.23, -470.22, 2248.69, 360.02, -472.92, 2256.22, 361.85, -475.62, 2263.75, 363.70, -478.31, 2271.29, 365.55, -481.01, 2278.82, 367.41, -483.71, 2286.35, 369.26, -486.41, 2293.88, 371.13, -489.11, 2301.41, 373.00, -491.80, 2308.94, 374.86, -494.50, 2316.47, 376.71, -497.20, 2324.01, 378.55, -499.90, 2331.54, 380.41, -502.59, 2339.07, 382.28, -505.29, 2346.60, 384.15, -507.99, 2354.13, 386.03, -510.69, 2361.66, 387.94, -513.39, 2369.19, 389.89, -516.08, 2376.73, 391.86, -518.78, 2384.26, 393.85, -521.48, 2391.79, 395.88, -524.18, 2399.32, 397.94, -526.88, 2406.85, 400.04, -529.57, 2414.38, 402.17, -532.27, 2421.91, 404.34, -534.97, 2429.45, 406.54, -537.66, 2437.00, 408.75, -540.29, 2444.59, 410.98, -542.76, 2452.27, 413.20, -544.91, 2460.05, 415.43, -546.73, 2467.87, 417.72, -548.36, 2475.72, 420.13, -549.93, 2483.57, 422.62, -551.48, 2491.41, 425.02, -553.03, 2499.26, 427.37, -554.59, 2507.11, 429.82, -556.13, 2514.96, 432.34, -557.65, 2522.83, 434.72, -559.08, 2530.73, 437.02, -560.29, 2538.66, 439.59, -561.24, 2546.62, 442.34, -561.98, 2554.60, 445.10, -562.62, 2562.57, 447.86, -563.22, 2570.55, 450.57, -563.80, 2578.53, 452.95, -564.37, 2586.51, 454.79, -564.92, 2594.50, 456.65, -565.47, 2602.48, 458.82, -566.02, 2610.46, 461.23, -566.57, 2618.44, 463.79, -567.12, 2626.42, 466.41, -567.67, 2634.40, 469.06, -568.21, 2642.38, 471.76, -568.76, 2650.36, 474.54, -569.31, 2658.34, 477.32, -569.86, 2666.33, 480.04, -570.41, 2674.31, 482.73, -570.96, 2682.29, 485.45, -571.50, 2690.27, 488.25, -572.05, 2698.25, 491.12, -572.60, 2706.23, 494.02, -573.15, 2714.21, 496.96, -573.70, 2722.19, 499.95, -574.25, 2730.18, 502.99, -574.79, 2738.16, 506.07, -575.34, 2746.14, 509.18, -575.89, 2754.12, 512.31, -576.44, 2762.10, 515.49, -576.99, 2770.08, 518.71, -577.54, 2778.06, 521.97, -578.08, 2786.04, 525.27, -578.63, 2794.02, 528.59, -579.18, 2802.01, 531.93, -579.73, 2809.99, 535.28, -580.28, 2817.97, 538.68, -580.82, 2825.95, 542.16, -581.37, 2833.93, 545.76, -581.92, 2841.91, 549.46, -582.47, 2849.89, 553.20, -583.02, 2857.87, 556.91, -583.57, 2865.86, 560.63, -584.11, 2873.84, 564.50, -584.66, 2881.82, 568.50, -585.21, 2889.80, 572.56, -585.76, 2897.78, 576.61, -586.31, 2905.76, 580.66, -586.86, 2913.74, 584.59, -587.40, 2921.72, 588.45, -587.95, 2929.70, 592.48, -588.50, 2937.69, 596.72, -589.05, 2945.67, 601.01, -589.60, 2953.65, 605.26, -590.15, 2961.63, 609.50, -590.69, 2969.61, 613.74, -591.24, 2977.59, 618.03, -591.79, 2985.57, 622.40, -592.34, 2993.55, 626.84, -592.89, 3001.54, 631.21, -593.44, 3009.52, 635.29, -593.98, 3017.50, 639.11, -594.53, 3025.48, 642.91, -595.08, 3033.46, 646.71, -595.63, 3041.44, 650.51, -596.18, 3049.42, 654.31, -596.73, 3057.34, 658.11, -597.27, 3064.93, 661.91, -597.79]
const S0 := 1.0            # Wagenmitte im Tal
const S1 := 1109.0         # Wagenmitte am Berg
const VM := 6.0            # m/s
const AC := .5
const HALT := 30.0         # Sekunden Aufenthalt
const FAHRT := (S1 - S0) / VM + VM / AC
const TY := 286.95         # Boden Talstation
const BY := 657.25         # Boden Bergstation
const PREIS := 2.0
const BEI := Color(.80, .74, .62); const SOCK := Color(.86, .84, .79); const GEW := Color(.74, .69, .60); const LAD := Color(.12, .34, .24); const DACH := Color(.47, .33, .26); const ZIE := Color(.60, .30, .21)
const BET := Color(.56, .50, .45); const MOOS := Color(.38, .42, .24); const FELS := Color(.60, .43, .37); const SCH := Color(.40, .38, .36); const DUN := Color(.10, .105, .115); const GRA := Color(.27, .285, .30); const HOLZ := Color(.55, .31, .16); const CRE := Color(.90, .88, .80); const EIS := Color(.09, .10, .10); const GLA := Color(.15, .19, .22); const WEI := Color(.91, .91, .88); const SLA := Color(.17, .175, .19); const VERZ := Color(.55, .57, .58)
static var _t := PackedVector3Array()
static var zug: Node3D = null
static var tafeln: Array = []

# ---- Gleisachse
static func _tab() -> void:
	if _t.size() > 0: return
	var p := PackedVector3Array()
	for i in PROFIL.size() / 3: p.append(Vector3(PROFIL[i * 3], PROFIL[i * 3 + 1], PROFIL[i * 3 + 2]))
	var o := PackedVector3Array(); var n := p.size()
	for i in n - 1:
		for j in 8: o.append(p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, n - 1)], j / 8.0))
	_t = o
static func gl(s: float) -> Vector3:
	var f := clampf(s + 24.0, 0.0, _t.size() - 1.001); var i := int(f); return _t[i].lerp(_t[i + 1], f - i)
## waagrecht nach Sueden (bergauf gesehen rechts)
static func rt(s: float) -> Vector3:
	var d := gl(s + 1.0) - gl(s - 1.0); return Vector3(-d.z, 0, d.x).normalized()
static func at(s: float, o: float, y := 0.0) -> Vector3: return gl(s) + rt(s) * o + Vector3(0, y, 0)
## Versatz des noerdlichen Gleises in der Ausweiche
static func ab(s: float) -> float:
	if s <= 517.0 or s >= 596.0: return 0.0
	return -4.2 * minf(smoothstep(517.0, 547.0, s), 1.0 - smoothstep(572.0, 596.0, s))
## Stelle auf der Achse, die diesem Punkt am naechsten liegt
static func nah(x: float, z: float) -> float:
	var a := 0; var e := _t.size() - 1
	while e - a > 1:
		var m := (a + e) / 2
		if _t[m].x <= x: a = m
		else: e = m
	var s := a - 24.0
	for i in 3:
		var g := gl(s); var d := gl(s + 1.0) - gl(s - 1.0); d.y = 0.0; s += ((x - g.x) * d.x + (z - g.z) * d.z) / maxf(d.length(), .1)
	return s
## Trittstufen neben dem Wagen in den Stationen
static func st(s: float) -> float: return gl(s).y + .77
static func kachel(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / 512.0), floori(p.z / 512.0))

# ---- Fahrplan: alles haengt nur an der Uhr
static var vor := 0.0 # Versatz der Bahnuhr (Test)
static func jetzt() -> float: return fmod(Net.zeit(), 1.0e7) + vor
static func _weg(u: float) -> float:
	var ta := VM / AC
	if u < ta: return .5 * AC * u * u
	if u < FAHRT - ta: return .5 * AC * ta * ta + VM * (u - ta)
	return S1 - S0 - .5 * AC * (FAHRT - u) * (FAHRT - u)
## [Stelle Wagen 1, Tempo Wagen 1 (+ bergauf), haelt, Sekunden bis zur Abfahrt]. Wagen 2 steht bei S0 + S1 - Stelle
static func lage(t: float) -> Array:
	var T := HALT + FAHRT; var k := floori(t / T); var r := t - k * T; var d := 0.0; var v := 0.0; var auf := k % 2 == 0
	if r > HALT:
		var u := r - HALT; d = _weg(u); v = minf(VM, AC * minf(u, FAHRT - u))
	return [S0 + d if auf else S1 - d, v if auf else -v, r <= HALT, HALT - r if r <= HALT else T - r + HALT]
## Lage des Wagens: z bergauf, y senkrecht zum Gleis. i = 0 suedliches, 1 noerdliches Gleis
static func lager(s: float, i: int) -> Transform3D:
	var a := at(s - 3.0, ab(s - 3.0) if i == 1 else 0.0, .15); var b := at(s + 3.0, ab(s + 3.0) if i == 1 else 0.0, .15); var z := (b - a).normalized(); var x := Vector3.UP.cross(z).normalized()
	return Transform3D(Basis(x, z.cross(x), z), (a + b) * .5)

# ---- Aufbau
static func build_k(S: Sites, n: Node3D, k: Vector2i) -> void:
	_tab(); _mats(); _gelaende(k); _baeume(k); _tunnelloch(k); _altbruecken(k); _bahn()
	if k == Vector2i(3, -1): _tal(n)
	if k == Vector2i(5, -2): _berg(n)
	await (Engine.get_main_loop() as SceneTree).process_frame
	if not is_instance_valid(n): return
	if k == Vector2i(3, -1): _talplatz(n)
	if k == Vector2i(5, -2): _gast(n)
	await (Engine.get_main_loop() as SceneTree).process_frame
	if not is_instance_valid(n): return
	if k == Vector2i(4, -2): _tunnel(n); _bruecke(n, 557.0, 3.4, -7.6, 3.5)
	if k == Vector2i(5, -2): _bruecke(n, 955.0, 4.0, -3.2, 3.5); _bruecke(n, 1012.0, 4.4, -3.2, 3.5); _terrasse(n)
	for i in 36:
		if kachel(gl(minf(11.0 + i * 32.0, 1116.0))) != k: continue
		_strecke(n, i)
		await (Engine.get_main_loop() as SceneTree).process_frame
		if not is_instance_valid(n): return
## Wagen, Seile und Fernansicht: ein einziger Knoten, der stehen bleibt, solange die Karte von Baden-Baden da ist
static func _bahn() -> void:
	if is_instance_valid(zug) and not zug.is_queued_for_deletion(): return
	zug = Zug.new(); zug.name = "Merkurbahn"; G.world.add_child(zug)

# ---- Karte anpassen (nur im Speicher)
## hoechste erlaubte Gelaendehoehe, damit Gleis und Treppe frei liegen
static func _soll(x: float, z: float) -> float:
	var s := nah(x, z)
	if s < -22.0 or s > 1127.0 or (s > 606.5 and s < 637.5): return 1e9
	var g := gl(s); var r := rt(s); var o := (x - g.x) * r.x + (z - g.z) * r.z
	if s < -7.0: return TY - .16 if absf(o) < 6.0 else 1e9
	var d := maxf(maxf(ab(s) - 2.6 - o, o - 4.0), 0.0); return g.y - .45 + d * 1.1
static func _gelaende(k: Vector2i) -> void:
	var c: World.Chunk = G.world.chunks.get(k)
	if c == null or c.ter == null or c.nn == null or c.h.size() != 129 * 129: return
	var h := c.h.duplicate(); var neu := {}; var ox := k.x * 512.0; var oz := k.y * 512.0
	for i in 129:
		var x := ox + i * 4.0
		if x < 1938.0 or x > 3060.0: continue
		var zc := gl(nah(x, -540.0)).z
		for q in 3: zc = gl(nah(x, zc)).z
		for j in range(maxi(0, floori((zc - 14.0 - oz) / 4.0)), mini(128, ceili((zc + 14.0 - oz) / 4.0)) + 1):
			var y := _soll(x, oz + j * 4.0); var q := j * 129 + i
			if y < h[q]: h[q] = y
			if y < 1e8: neu[q] = y
	if neu.is_empty(): return
	c.h = h; var t := ImageTexture.create_from_image(Image.create_from_data(129, 129, false, Image.FORMAT_RF, h.to_byte_array())); c.hs_img = t
	var m: ShaderMaterial = c.ter.material_override; m.set_shader_parameter("hmap", t)
	for b in c.nn.get_children():
		if not b is StaticBody3D: continue
		for q in b.get_children():
			if not (q is CollisionShape3D and q.shape is HeightMapShape3D): continue
			var hs: HeightMapShape3D = q.shape; var d := hs.map_data
			for i: int in neu:
				var y: float = neu[i]
				if d[i] > y: d[i] = y
			hs.map_data = d
## muss der Baum weg? (Gleis, Stationen, Terrasse)
static func _weg_da(x: float, z: float) -> bool:
	if x < 1934.0 or x > 3088.0: return false
	if x < 1984.0 and z > -386.0 and z < -342.0: return true
	if x > 3026.0 and z > -613.0 and z < -572.0: return true
	var s := nah(x, z)
	if s > 1118.0: return false
	var g := gl(s); var r := rt(s); var o := (x - g.x) * r.x + (z - g.z) * r.z
	if s > 611.0 and s < 634.0: return absf(o) < 3.6
	return o > ab(s) - 5.5 and o < 6.5
static func _ohne(a: PackedFloat32Array) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for i in range(0, a.size(), 5):
		if not _weg_da(a[i], a[i + 2]): o.append_array(a.slice(i, i + 5))
	return o
static func _baeume(k: Vector2i) -> void:
	var c: World.Chunk = G.world.chunks.get(k)
	if c == null or c.node == null: return
	var bs: Array[MultiMeshInstance3D] = []; var bi := c.node.get_node_or_null("bill") as MultiMeshInstance3D
	if bi: bs.append(bi)
	if c.nn:
		for q in c.nn.get_children():
			if bi and q is MultiMeshInstance3D and q.material_override == bi.material_override: bs.append(q)
	for bild in bs:
		if bild.multimesh == null: continue
		var b := bild.multimesh.buffer; var treffer := false
		for i in range(0, b.size() - 15, 16):
			if b[i] != 0.0 and _weg_da(b[i + 3], b[i + 11]): b[i] = 0.0; b[i + 5] = 0.0; b[i + 10] = 0.0; treffer = true
		if treffer: bild.multimesh.buffer = b
	c.trees = _ohne(c.trees)
	for q: Variant in c.cells.keys():
		if q is Vector2i: c.cells[q] = _ohne(c.cells[q])
## Oeffnung im Gelaende fuer den Tunnel (gleiches Verfahren wie bei den Strassentunneln)
static func _tunnelloch(k: Vector2i) -> void:
	if not k in [Vector2i(4, -2), Vector2i(5, -2)]: return
	var c: World.Chunk = G.world.chunks.get(k)
	if c == null or c.ter == null: return
	var a := gl(604.5); var b := gl(640.0); var u := (b - a); u.y = 0.0; u = u.normalized(); var m: ShaderMaterial = c.ter.material_override
	var pp := PackedVector4Array([Vector4(a.x, a.y, a.z, 0), Vector4(b.x, 452.0, b.z, 0)]); var pd := PackedVector4Array([Vector4(u.x, u.z, 2.5, .3), Vector4(-u.x, -u.z, 2.5, 3.5)])
	while pp.size() < 8: pp.append(Vector4.ZERO); pd.append(Vector4.ZERO)
	m.set_shader_parameter("portals", pp); m.set_shader_parameter("portald", pd); m.set_shader_parameter("nport", 2)
## die drei flachen Kartenbruecken ueber dem Gleis entfernen, sie liegen zu tief fuer den Wagen
static func _bz(p: Vector3) -> bool:
	if p.x < 2470.0 or p.x > 2960.0: return false
	var s := nah(p.x, p.z); var q := false
	for m: float in [557.0, 955.0, 1012.0]:
		if absf(s - m) < 6.5: q = true
	return q and Vector2(p.x - gl(s).x, p.z - gl(s).z).length() < 16.0
static func _altbruecken(k: Vector2i) -> void:
	if not k in [Vector2i(4, -2), Vector2i(5, -2)]: return
	var c: World.Chunk = G.world.chunks.get(k)
	if c == null or c.nn == null: return
	for m in c.nn.get_children():
		if m is MeshInstance3D and m.material_override == G.world.mat_br and m.mesh is ArrayMesh:
			var ar: Array = m.mesh.surface_get_arrays(0); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; var o := PackedInt32Array()
			for i in range(0, ix.size() - 2, 3):
				if not _bz((v[ix[i]] + v[ix[i + 1]] + v[ix[i + 2]]) / 3.0): o.append(ix[i]); o.append(ix[i + 1]); o.append(ix[i + 2])
			if o.size() == ix.size(): continue
			if o.is_empty(): m.visible = false; continue
			ar[Mesh.ARRAY_INDEX] = o; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.mesh = me
		elif m is StaticBody3D:
			for q in m.get_children():
				if not (q is CollisionShape3D and q.shape is ConcavePolygonShape3D): continue
				var cs: ConcavePolygonShape3D = q.shape; var f := cs.get_faces(); var o := PackedVector3Array()
				for i in range(0, f.size() - 2, 3):
					if not _bz((f[i] + f[i + 1] + f[i + 2]) / 3.0): o.append(f[i]); o.append(f[i + 1]); o.append(f[i + 2])
				if o.size() == f.size(): continue
				if o.is_empty(): q.disabled = true
				else: cs.set_faces(o)

# ---- Materialien
static func _mats() -> void:
	if MB.mats.has("bahn_dach"): return
	var a := Shader.new(); a.code = DACH_SH; var m := ShaderMaterial.new(); m.shader = a; MB.mats["bahn_dach"] = m
const DACH_SH := """shader_type spatial;
varying vec3 p; varying vec3 wn; varying vec3 vc;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); vc = COLOR.rgb; }
float h2(vec2 a){ return fract(sin(dot(a, vec2(127.1, 311.7))) * 43758.5453); }
void fragment(){
	vec2 t = normalize(vec2(-wn.z, wn.x) + 1e-5); float sl = sqrt(max(1.0 - wn.y * wn.y, 0.02));
	vec2 q = vec2(dot(p.xz, t) / 0.18, p.y / sl / 0.15); float row = floor(q.y); q.x += 0.5 * mod(row, 2.0); vec2 f = fract(q); float id = h2(vec2(floor(q.x), row));
	float aa = max(fwidth(q.x), fwidth(q.y)); float fd = 1.0 - smoothstep(0.35, 1.3, aa);
	float sh = mix(0.5, 1.0, smoothstep(0.0, 0.3, f.y)) * mix(0.72, 1.0, smoothstep(0.0, 0.1, min(f.x, 1.0 - f.x)));
	vec3 c = vc * vc; float gr = h2(floor(p.xz * 0.35)); vec3 k = mix(c * (0.7 + 0.6 * id), c * vec3(1.5, 0.75, 0.6), step(0.88, id)); k = mix(k, vec3(0.10, 0.10, 0.05), step(0.7, fract(id * 7.3)) * 0.35 * gr);
	ALBEDO = mix(c * 0.92, k * sh, fd); ROUGHNESS = 0.9; SPECULAR = 0.2;
}
"""
const SEIL_SH := """shader_type spatial;
uniform float s0 = 0.0; varying float d;
void vertex(){ d = UV.x; }
void fragment(){
	if (d < s0) discard;
	float w = (d - s0) * 70.0 + UV.y * 6.283; float a = 1.0 - smoothstep(0.6, 2.5, fwidth(w));
	ALBEDO = vec3(0.17) + 0.07 * sin(w) * a; METALLIC = 0.7; ROUGHNESS = 0.45;
}
"""

# ---- kleine Helfer
static func _add(n: Node3D, b: MB, weit: float, fest := true, schatten := true) -> MeshInstance3D:
	var m := b.node(fest); m.visibility_range_end = weit
	if not schatten: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m); return m
static func _mm(n: Node3D, b: MB, xs: Array, weit: float, schatten := false) -> void:
	if xs.is_empty(): return
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = b.mesh(); m.instance_count = xs.size()
	for i in xs.size():
		var t: Transform3D = xs[i]; m.set_instance_transform(i, t)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.visibility_range_end = weit
	if not schatten: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
## Wandebene von (ax, az) nach (bx, bz): x entlang, z nach aussen (von aussen gesehen links -> rechts)
static func _sd(t: Transform3D, ax: float, az: float, bx: float, bz: float) -> Transform3D:
	var d := Vector3(bx - ax, 0, bz - az).normalized(); return t * Transform3D(Basis(d, Vector3.UP, d.cross(Vector3.UP)), Vector3(ax, 0, az))
static func _fq(b: MB, x0: float, y0: float, x1: float, y1: float, z: float, c: Color, m := "std") -> void: b.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), c, m)
static func _bx(b: MB, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, c: Color, m := "std", skip := "") -> void: b.box(Vector3((x0 + x1) * .5, (y0 + y1) * .5, (z0 + z1) * .5), Vector3(x1 - x0, y1 - y0, z1 - z0), c, m, skip)
## Laibung einer Oeffnung
static func _lb(b: MB, a: float, e: float, y: float, g: float, r: float, c: Color, m := "plaster") -> void:
	b.quad(Vector3(a, y, 0), Vector3(a, y, -r), Vector3(a, g, -r), Vector3(a, g, 0), c, m); b.quad(Vector3(e, y, -r), Vector3(e, y, 0), Vector3(e, g, 0), Vector3(e, g, -r), c, m)
	b.quad(Vector3(a, g, -r), Vector3(e, g, -r), Vector3(e, g, 0), Vector3(a, g, 0), c, m); b.quad(Vector3(a, y, 0), Vector3(e, y, 0), Vector3(e, y, -r), Vector3(a, y, -r), c, m)
## Sprossenfenster in der Laibung, mit oder ohne Klapplaeden
static func _fen(b: MB, x: float, y: float, w: float, h: float, laden: bool, wc: Color) -> void:
	var a := x - w * .5; var e := x + w * .5; var g := y + h; _lb(b, a, e, y, g, .16, wc.darkened(.1)); _fq(b, a, y, e, g, -.15, GLA, "dglass"); var z := -.12; var f := .07
	_fq(b, a, y, a + f, g, z, WEI); _fq(b, e - f, y, e, g, z, WEI); _fq(b, a + f, y, e - f, y + f, z, WEI); _fq(b, a + f, g - f, e - f, g, z, WEI); _fq(b, x - .035, y + f, x + .035, g - f, z + .004, WEI)
	for i in 2: _fq(b, a + f, y + h * (i + 1) / 3.0 - .015, e - f, y + h * (i + 1) / 3.0 + .015, z + .002, WEI)
	b.box(Vector3(x, y - .05, .05), Vector3(w + .2, .09, .14), wc.lightened(.1), "plaster", "b")
	if not laden: return
	for s: float in [-1.0, 1.0]:
		var c := x + s * (w * .75 + .03); b.box(Vector3(c, y + h * .5, .035), Vector3(w * .48, h + .04, .05), LAD, "std", "b")
		for i in 7: _fq(b, c - w * .19, y + .09 + i * h / 7.4, c + w * .19, y + .09 + i * h / 7.4 + h * .045, .063, LAD.darkened(.35))
## Wand mit Fenstern: fs = [x, y, b, h, Laden]
static func _wand(b: MB, x0: float, x1: float, y0: float, y1: float, fs: Array, c: Color, m := "plaster") -> void:
	var ho := []
	for f: Array in fs:
		var x: float = f[0]; var y: float = f[1]; var w: float = f[2]; var h: float = f[3]; ho.append([x - w * .5, x + w * .5, y, y + h])
	Furn.wall(b, x0, x1, y0, y1, 0, 1, ho, c, m)
	for f: Array in fs:
		var l: bool = f[4]; _fen(b, f[0], f[1], f[2], f[3], l, c)
## Walmdach: Traufe x0..x1, z0..z1 in Hoehe y, First von rx0 bis rx1 bei rz
static func _walm(b: MB, x0: float, x1: float, z0: float, z1: float, y: float, h: float, rx0: float, rx1: float, rz: float, c: Color, grat: Color, fc := GRA) -> void:
	var p := [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]; var r := Vector3(rx0, y + h, rz); var q := Vector3(rx1, y + h, rz); var m := "bahn_dach"
	if rx1 - rx0 < .05: b.tri(p[3], p[2], r, c, m); b.tri(p[1], p[0], r, c, m)
	else: b.quad(p[3], p[2], q, r, c, m); b.quad(p[1], p[0], r, q, c, m); b.rod(r, q, .09, grat, 5)
	b.tri(p[0], p[3], r, c, m); b.tri(p[2], p[1], q, c, m)
	b.rod(p[0], r, .08, grat, 5); b.rod(p[3], r, .08, grat, 5); b.rod(p[1], q, .08, grat, 5); b.rod(p[2], q, .08, grat, 5)
	b.box(Vector3((x0 + x1) * .5, y - .09, (z0 + z1) * .5), Vector3(x1 - x0, .17, z1 - z0), fc, "std", "t"); _rinne(b, x0, x1, z0, z1, y)
## Fluegeldach, das an die Hallenwand (z = zw) stoesst und darueber ins Hauptdach laeuft; Spitze bei (ax, az), az < zw
static func _fluegel(b: MB, x0: float, x1: float, zw: float, z1: float, y: float, h: float, ax: float, az: float, c: Color, grat: Color, fc: Color) -> void:
	var m := "bahn_dach"; var a := Vector3(x0, y, z1); var e := Vector3(x1, y, z1); var r := Vector3(ax, y + h, az); var t := (z1 - zw) / (z1 - az); var k := 2.45 / h
	b.tri(a, e, r, c, m)
	for s: float in [0.0, 1.0]:
		var p := a if s < .5 else e; var q := p.lerp(r, t); var w := Vector3(p.x, y, zw); var u := Vector3(lerpf(p.x, ax, k), y + 2.45, zw); var v := Vector3(u.x, u.y, minf(zw, maxf(az, 2.6)))
		if s < .5: b.tri(w, p, q, c, m); b.quad(v, u, q, r, c, m)
		else: b.tri(p, w, q, c, m); b.quad(u, v, r, q, c, m)
		b.rod(p, q, .08, grat, 5); b.rod(Vector3(p.x + (s - .5) * .1, y - .03, zw), Vector3(p.x + (s - .5) * .1, y - .03, z1), .065, VERZ, 6, "zinc")
	b.box(Vector3((x0 + x1) * .5, y - .09, (zw + z1) * .5), Vector3(x1 - x0, .17, z1 - zw), fc, "std", "t"); b.rod(Vector3(x0, y - .03, z1 + .05), Vector3(x1, y - .03, z1 + .05), .065, VERZ, 6, "zinc")
## Dachrinne ringsum und Schneefang vorn
static func _rinne(b: MB, x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	for z: float in [z0 - .05, z1 + .05]: b.rod(Vector3(x0, y - .03, z), Vector3(x1, y - .03, z), .065, VERZ, 6, "zinc")
	for x: float in [x0 - .05, x1 + .05]: b.rod(Vector3(x, y - .03, z0), Vector3(x, y - .03, z1), .065, VERZ, 6, "zinc")
## Rundbogenwand: Oeffnung in der Mitte, Bruestung bis y0, Fenster oder offen
static func _bogen(b: MB, x0: float, x1: float, yb: float, y0: float, y1: float, r: float, sp: float, c: Color, fuell: int, m := "plaster") -> void:
	var x := (x0 + x1) * .5; b.arch_wall(x0, x1, y0, y1, 0, r, sp, .3, c, m, 12)
	if y0 > yb: _fq(b, x0, yb, x1, y0, 0, c, m); b.box(Vector3(x, y0 - .04, .0), Vector3(r * 2.0 + .24, .09, .5), c.lightened(.12), "plaster")
	for i in 12:
		var a := PI - PI * i / 12.0; var e := PI - PI * (i + 1) / 12.0; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0); var o := Vector3(x, sp, .05); b.quad(o + p * r, o + q * r, o + q * (r + .2), o + p * (r + .2), c.lightened(.1), "plaster")
		if fuell == 1: b.tri(Vector3(x, sp, -.22), Vector3(x, sp, -.22) + q * r, Vector3(x, sp, -.22) + p * r, GLA, "dglass")
	b.box(Vector3(x, sp + r + .12, .04), Vector3(.26, .40, .14), c.lightened(.16), "plaster", "b")
	if fuell != 1: return
	_fq(b, x - r, y0, x + r, sp, -.22, GLA, "dglass"); var z := -.18
	for s: float in [-1.0, -.33, .33, 1.0]: b.box(Vector3(x + s * (r - .03), (y0 + sp) * .5, z), Vector3(.06, sp - y0, .05), DUN)
	b.box(Vector3(x, sp, z), Vector3(r * 2.0, .07, .05), DUN); b.box(Vector3(x, y0 + .04, z), Vector3(r * 2.0, .08, .05), DUN)
	for s: float in [-.33, .33]: b.box(Vector3(x + s * r, sp + r * .47, z), Vector3(.05, r * .94, .05), DUN)
## Laengsprofil entlang der Achse: A, B = [[quer, hoch], ...] von Nord nach Sued bei s0 und s1
static func _band(b: MB, s0: float, s1: float, A: Array, B: Array, cs: Array, m := "std") -> void:
	var g := gl(s0); var h := gl(s1); var r := rt(s0); var q := rt(s1)
	for i in A.size() - 1:
		var a: Array = A[i]; var e: Array = A[i + 1]; var c: Array = B[i]; var d: Array = B[i + 1]; var col: Color = cs[i % cs.size()]; var y0: float = a[1]; var y1: float = e[1]; var y2: float = c[1]; var y3: float = d[1]
		b.quad(g + r * float(e[0]) + Vector3(0, y1, 0), h + q * float(d[0]) + Vector3(0, y3, 0), h + q * float(c[0]) + Vector3(0, y2, 0), g + r * float(a[0]) + Vector3(0, y0, 0), col, m, Rect2(s0, 0, s1 - s0, 1))
## Lage quer zum Gleis: x bergauf entlang der Schiene, z nach Sueden
static func _quer(s: float, o: float, y: float, neig := true) -> Transform3D:
	var d := gl(s + .5) - gl(s - .5)
	if not neig: d.y = 0.0
	d = d.normalized(); var z := rt(s); return Transform3D(Basis(d, z.cross(d), z), at(s, o, y))

# ---- Strecke
static func _schiene(b: MB, a: float, e: float, o: float, p: float) -> void:
	var f := func(x: float) -> Array: return [[x - .055, .0], [x - .014, .03], [x - .014, .11], [x - .034, .12], [x - .034, .15], [x + .034, .15], [x + .034, .12], [x + .014, .11], [x + .014, .03], [x + .055, .0]]
	_band(b, a, e, f.call(o), f.call(p), [SCH, SCH, SCH, SCH, Color(.70, .69, .67), SCH, SCH, SCH, SCH], "metal")
static func _lager_mb() -> MB:
	var b := MB.new(); b.box(Vector3(0, .008, 0), Vector3(.22, .03, 1.9), BET.darkened(.14), "std", "d")
	for o: float in [-.5, .5]:
		b.box(Vector3(0, .02, o), Vector3(.17, .03, .30), DUN, "std", "d")
		for s: float in [-1.0, 1.0]: b.box(Vector3(0, .055, o + s * .10), Vector3(.10, .05, .07), DUN, "std", "d"); b.box(Vector3(0, .10, o + s * .115), Vector3(.035, .05, .035), Color(.2, .16, .13), "std", "d")
	return b
static func _rolle_mb() -> MB:
	var b := MB.new(); b.box(Vector3(0, .05, 0), Vector3(.10, .05, .86), VERZ, "metal"); b.box(Vector3(0, .10, 0), Vector3(.05, .07, .60), VERZ, "metal")
	for o: float in [-.12, .12]:
		for s: float in [-.07, .07]: b.box(Vector3(0, .17, o + s), Vector3(.09, .16, .012), VERZ.darkened(.15), "metal")
		b.lathe(Vector3(0, .18, o - .05), [Vector2(0, 0), Vector2(.085, 0), Vector2(.06, .05), Vector2(.085, .10), Vector2(0, .10)], DUN, 10, "metal", Basis(Vector3.RIGHT, PI / 2))
	return b
static func _mast_mb() -> MB:
	var b := MB.new(); b.box(Vector3(0, -.2, 0), Vector3(.5, .7, .5), BET); b.cyl(Vector3(0, .1, 0), .055, 4.6, VERZ, 7, "zinc", .045); b.rod(Vector3(0, 4.55, 0), Vector3(0, 4.62, .45), .025, VERZ, 5, "zinc")
	b.lathe(Vector3(0, 4.52, .75), [Vector2(0, 0), Vector2(.36, .02), Vector2(.40, .07), Vector2(.24, .16), Vector2(0, .19)], Color(.62, .66, .70), 14, "zinc"); b.cyl(Vector3(0, 4.495, .75), .22, .03, Color(1, .96, .86), 12, "emit"); return b
static func _stufe_mb() -> MB:
	var b := MB.new(); b.box(Vector3(0, -.17, 0), Vector3(.53, .34, 1.32), Color(.60, .53, .48), "stone", "dr"); return b
static func _schild(n: Node3D, s: float, o: float) -> void:
	var b := MB.new(); var g := at(s, o); b.xf = Transform3D(_quer(s, o, 0, false).basis * Basis(Vector3.UP, -PI / 2), Vector3(g.x, G.world.height(g.x, g.z), g.z)); b.cyl(Vector3(0, -.3, 0), .03, 2.2, VERZ, 6, "zinc"); b.box(Vector3(0, 1.75, .04), Vector3(.62, .40, .02), WEI); b.box(Vector3(0, 1.75, .035), Vector3(.66, .44, .018), Color(.10, .13, .35)); _add(n, b, 120, false)
	var l := Sites.sign_(n, Vector3.ZERO, "Betreten der\nBahnanlage\nverboten", .085, Color(.08, .1, .3), 0, false); l.transform = b.xf * Transform3D(Basis(), Vector3(0, 1.75, .056)); l.visibility_range_end = 40
static func _strecke(n: Node3D, i: int) -> void:
	var a := -5.0 + i * 32.0; var e := minf(a + 32.0, 1116.0); var b := MB.new(); var r := MB.new(); var k := roundi((e - a) / 2.0); var tun := func(x: float) -> bool: return x > 600.0 and x < 646.5
	var weg := func(x: float) -> bool: return x > 8.0 and x < 1101.0 and not (x > 598.0 and x < 646.0)
	for j in k:
		var s := lerpf(a, e, float(j) / k); var t := lerpf(a, e, float(j + 1) / k); var m := (s + t) * .5; var mo := clampf(.75 - m / 900.0, .05, .6) * (.55 + .45 * sin(m * .37) * sin(m * .113)); var c := BET.lerp(MOOS, clampf(mo, 0, .6)); var d := c.darkened(.18); var w := 2.6 if tun.call(m) else 1.05
		var x := ab(s); var y := ab(t); var no := [[x - w - .85, -1.7], [x - w - .85, .22], [x - w - .04, -.34], [x - w, -.34], [x - w, 0.0]]; var nn := [[y - w - .85, -1.7], [y - w - .85, .22], [y - w - .04, -.34], [y - w, -.34], [y - w, 0.0]]
		if w > 2.0 or m < 7.0 or m > 1102.0: no = [[x - w, -1.7], [x - w, 0.0]]; nn = [[y - w, -1.7], [y - w, 0.0]]
		_band(b, s, t, no, nn, [d, FELS.lerp(MOOS, .35), d, d], "stone")
		_band(b, s, t, [[x - w, 0.0], [w, 0.0]], [[y - w, 0.0], [w, 0.0]], [c], "plaster")
		if x < -2.7 and y < -2.7: _band(b, s, t, [[x + 1.05, .0], [x + 1.2, .07], [-1.2, .07], [-1.05, .0]], [[y + 1.05, .0], [y + 1.2, .07], [-1.2, .07], [-1.05, .0]], [Color(.62, .61, .58)], "stone")
		if weg.call(m): _band(b, s, t, [[1.05, 0.0], [1.05, -.16], [2.38, -.16], [2.38, .04], [2.58, .04], [2.58, -1.9]], [[1.05, 0.0], [1.05, -.16], [2.38, -.16], [2.38, .04], [2.58, .04], [2.58, -1.9]], [d, d, FELS, FELS, d], "stone")
		else: _band(b, s, t, [[w, 0.0], [w, -1.7]], [[w, 0.0], [w, -1.7]], [d], "stone")
		for o: float in [-.5, .5]:
			_schiene(r, s, t, o, o)
			if x < -.06 or y < -.06: _schiene(r, s, t, x + o, y + o)
		if m > 646.0 and m < 1101.0:
			for q: float in [0.0, .17]: _band(r, s, t, [[x - 1.32 - q, -.12], [x - 1.29 - q, -.05], [x - 1.23 - q, -.05], [x - 1.20 - q, -.12]], [[y - 1.32 - q, -.12], [y - 1.29 - q, -.05], [y - 1.23 - q, -.05], [y - 1.20 - q, -.12]], [DUN], "rubber")
		if weg.call(m) and (m < 210.0 or m > 646.0):
			_band(r, s, t, [[2.45, .97], [2.45, 1.02], [2.51, 1.02], [2.51, .97]], [[2.45, .97], [2.45, 1.02], [2.51, 1.02], [2.51, .97]], [Color(.42, .47, .42)], "zinc"); r.box(at(m, 2.48, .5), Vector3(.045, 1.0, .045), Color(.42, .47, .42), "zinc", "td")
	for q: float in [601.0, 647.0]:
		if q > a - .01 and q < e: b.xf = _quer(q, 0, 0, false); b.box(Vector3(.0, -.88, 0), Vector3(.12, 1.7, 5.2), BET.darkened(.15), "stone"); b.xf = Transform3D()
	_add(n, b, 900); _add(n, r, 320, false, false)
	var L := []; var R := []; var T := []; var M := []; var s := a + .4
	while s < e:
		L.append(_quer(s, 0, 0))
		if ab(s) < -.2: L.append(_quer(s, ab(s), 0))
		s += .75
	for j in range(ceili(a / 12.0), floori((e - .01) / 12.0) + 1):
		R.append(_quer(j * 12.0, 0, .03))
		if ab(j * 12.0) < -.4: R.append(_quer(j * 12.0, ab(j * 12.0), .03))
	s = a + .25
	while s < e:
		if weg.call(s): T.append(_quer(s, 1.72, .02, false))
		s += .5
	for j in range(ceili(a / 17.0), floori((e - .01) / 17.0) + 1):
		var q := j * 17.0
		if q < 12.0 or q > 1096.0 or (q > 596.0 and q < 648.0): continue
		if absf(q - 557.0) < 6.0 or absf(q - 955.0) < 6.0 or absf(q - 1012.0) < 6.0: continue
		var so := 3.3 if j % 2 == 0 else ab(q) - 3.3; var p := at(q, so); p.y = maxf(p.y - .5, minf(G.world.height(p.x, p.z), p.y + 1.6)); var x := rt(q) * (1.0 if so < 0.0 else -1.0); M.append(Transform3D(Basis(Vector3.UP.cross(x), Vector3.UP, x), p))
	_mm(n, _lager_mb(), L, 75); _mm(n, _rolle_mb(), R, 130); _mm(n, _stufe_mb(), T, 170); _mm(n, _mast_mb(), M, 420, true)
	if i in [1, 4, 19, 21, 31]: _schild(n, a + 9.0, 3.4); _schild(n, a + 6.0, ab(a + 6.0) - 3.2)
## Weg ueber das Gleis: Betonplatte auf Widerlagern, Eisengelaender, Rampen zum Gelaende
static func _bruecke(n: Node3D, s: float, w: float, o0: float, o1: float) -> void:
	var g := gl(s); var u := gl(s + 1.0) - gl(s - 1.0); u.y = 0.0; u = u.normalized(); var y := gl(s + w * .5 + .3).y + 3.75; var top := y + .42; var b := MB.new(); var e := MB.new(); var t := Transform3D(Basis(rt(s), Vector3.UP, -u), Vector3(g.x, 0, g.z)); b.xf = t; e.xf = t; var h := w * .5
	_bx(b, o0 - .8, o1 + .8, y, top, -h, h, BET, "plaster"); _bx(b, o0 - .85, o1 + .85, y + .12, top + .06, h, h + .14, BET.darkened(.12), "plaster"); _bx(b, o0 - .85, o1 + .85, y + .12, top + .06, -h - .14, -h, BET.darkened(.12), "plaster")
	for i in 3: _bx(b, o0 - .4, o1 + .4, y - .22, y, -h + .2 + i * (w - .7) / 2.0, -h + .5 + i * (w - .7) / 2.0, Color(.22, .15, .11), "metal", "t")
	for x: float in [o0 - .45, o1 + .45]: _bx(b, x - .45, x + .45, g.y - 3.2, y, -h - .1, h + .1, FELS.darkened(.1), "stone")
	for q: float in [-1.0, 1.0]:
		var x0 := o0 - .8 if q < 0.0 else o1 + .8; var x1 := x0 + q * 6.5; var p := t * Vector3(x1, 0, 0); var ye := G.world.height(p.x, p.z) + .02; var a := Vector3(x0, top, 0); var c := Vector3(x1, ye, 0); var z := Vector3(0, 0, h); var dn := Vector3(0, -3.0, 0); var kc := Color(.62, .54, .46)
		if q > 0.0: b.quad(a + z, c + z, c - z, a - z, kc, "stone"); b.quad(a + z + dn, c + z + dn, c + z, a + z, FELS, "stone"); b.quad(c - z + dn, a - z + dn, a - z, c - z, FELS, "stone")
		else: b.quad(c + z, a + z, a - z, c - z, kc, "stone"); b.quad(c + z + dn, a + z + dn, a + z, c + z, FELS, "stone"); b.quad(a - z + dn, c - z + dn, c - z, a - z, FELS, "stone")
	for z: float in [-h - .05, h + .05]:
		var x0 := o0 - 1.6; var x1 := o1 + 1.6; var k := ceili((x1 - x0) / 1.7)
		for y1: float in [.12, 1.08]: _bx(e, x0, x1, top + y1, top + y1 + .045, z - .022, z + .022, EIS)
		for i in k + 1: b.box(Vector3(lerpf(x0, x1, float(i) / k), top + .5, z), Vector3(.05, 1.2, .05), EIS, "std", "d")
		for i in int((x1 - x0) / .13): _fq(e, x0 + i * .13, top + .16, x0 + i * .13 + .018, top + 1.08, z, EIS, "two")
	_add(n, b, 700); _add(n, e, 160, false)
static func _tunnel(n: Node3D) -> void:
	var b := MB.new(); var s0 := 607.0; var s1 := 637.0; var bc := Color(.58, .55, .50); var g := gl(s0); var h := gl(s1); var bo := []
	bo.append([2.05, -.1]); bo.append([2.05, 2.4])
	for i in 9: bo.append([cos(PI * (i + 1) / 10.0) * 2.05, 2.4 + sin(PI * (i + 1) / 10.0) * 2.05])
	bo.append([-2.05, 2.4]); bo.append([-2.05, -.1])
	for i in 10: _band(b, lerpf(s0, s1, i / 10.0) - .02, lerpf(s0, s1, (i + 1) / 10.0), bo, bo, [bc.darkened(.35), bc.darkened(.45)], "stone")
	b.xf = _sd(Transform3D(Basis(), g), rt(s0).x * -6.5, rt(s0).z * -6.5, rt(s0).x * 6.5, rt(s0).z * 6.5); b.arch_wall(3.6, 9.4, -1.5, 6.3, 0, 2.05, 2.4, .6, bc, "stone", 12)
	for q: float in [0.0, 1.0]:
		var x0 := 0.0 if q < .5 else 9.4; var x1 := 3.6 if q < .5 else 13.0; var ya := 4.4 if q < .5 else 6.3; var ye := 6.3 if q < .5 else 4.4
		b.quad(Vector3(x0, -2, 0), Vector3(x1, -2, 0), Vector3(x1, ye, 0), Vector3(x0, ya, 0), bc, "stone"); b.quad(Vector3(x0, ya, .12), Vector3(x1, ye, .12), Vector3(x1, ye, -.7), Vector3(x0, ya, -.7), bc.lightened(.1), "stone"); b.quad(Vector3(x0, ya - .3, .12), Vector3(x1, ye - .3, .12), Vector3(x1, ye, .12), Vector3(x0, ya, .12), bc.lightened(.05), "stone")
	b.box(Vector3(6.5, 6.27, -.25), Vector3(5.8, .32, .8), bc.lightened(.08), "stone")
	b.xf = _sd(Transform3D(Basis(), h), rt(s1).x * 5.0, rt(s1).z * 5.0, rt(s1).x * -5.0, rt(s1).z * -5.0); b.arch_wall(1.2, 8.8, -1.5, 5.5, 0, 2.05, 2.4, .6, bc, "stone", 12); b.box(Vector3(5, 5.45, -.2), Vector3(8.2, .3, .8), bc.lightened(.08), "stone")
	for x: float in [.6, 9.4]: b.box(Vector3(x, 1.6, -.1), Vector3(1.2, 7.4, .9), bc.darkened(.08), "stone")
	b.xf = Transform3D()
	# Erddecke ueber der Roehre, wo das Gelaende dafuer offen ist
	var P := []
	for i in 13:
		var s := lerpf(607.4, s1 - .3, i / 12.0); var y := []
		for o: float in [-3.3, -1.65, 0.0, 1.65, 3.3]:
			var p := at(s, o); y.append([o, maxf(G.world.height(p.x, p.z) + .14, p.y + 4.95) - p.y])
		y.push_front([-3.6, float(y[0][1]) - 2.5]); y.append([3.6, float(y[5][1]) - 2.5]); P.append([s, y])
	for i in 12:
		var s: float = P[i][0]; var t: float = P[i + 1][0]; var y: Array = P[i][1]; var z: Array = P[i + 1][1]; _band(b, s, t, y, z, [Color(.36, .37, .21)], "stone")
	# Fluegelmauern vor beiden Portalen
	for e: Array in [[602.4, 607.2], [636.8, 643.2]]:
		for o: float in [-2.6, 2.6]:
			for i in 6:
				var s := lerpf(e[0], e[1], i / 6.0); var t := lerpf(e[0], e[1], (i + 1) / 6.0); var p := at(s, o * 1.08); var q := at(t, o * 1.08); var y := clampf(G.world.height(p.x, p.z) - p.y + .2, .12, 6.0); var z := clampf(G.world.height(q.x, q.z) - q.y + .2, .12, 6.0)
				_band(b, s, t, [[o - .17, -1.2], [o - .17, y], [o + .17, y], [o + .17, -1.2]], [[o - .17, -1.2], [o - .17, z], [o + .17, z], [o + .17, -1.2]], [bc.darkened(.1), bc.lightened(.08), bc.darkened(.1)], "stone")
	_add(n, b, 700)
	for s: float in [612.0, 622.0, 632.0]: Sites.lamp(n, at(s, 1.2, 3.4), .7, 7.0, Color(1, .86, .62))

# ---- Talstation "Bahnhof Merkurwald"
static func _tt() -> Transform3D: return Transform3D(Basis(Vector3(.9243, 0, -.3817), Vector3.UP, Vector3(.3817, 0, .9243)), Vector3(1962.5, TY, -370.4))
static func _tal(n: Node3D) -> void:
	var t := _tt(); var b := MB.new(); var d := MB.new(); var EV := 5.9
	# Giebelfront nach Westen mit Rundbogen und Pfeilern
	b.xf = _sd(t, -20.85, -3.7, -20.85, 3.6); d.xf = b.xf; b.arch_wall(1.75, 5.55, 0, EV, 0, 1.62, 2.95, .5, BEI, "plaster", 16)
	for q: float in [0.0, 5.55]:
		var ho := [[q + .30, q + .78, 1.15, 2.78], [q + 1.0, q + 1.48, 1.15, 2.78]]; Furn.wall(b, q, q + 1.75, 0, EV, 0, 1, ho, BEI, "plaster"); Furn.wall(b, q, q + 1.75, 0, EV, -.4, -1, ho, BEI, "plaster")
		for h: Array in ho: _lb(b, h[0], h[1], h[2], h[3], .4, GEW)
		_bx(d, q, q + 1.75, 0, 1.08, 0, .05, SOCK, "stone", "b"); _bx(d, q - .03, q + 1.78, 1.06, 1.17, -.42, .09, GEW, "plaster"); _bx(d, q - .03, q + 1.78, 2.78, 3.02, -.02, .10, GEW, "plaster", "b"); _bx(d, q - .06, q + 1.81, 3.0, 3.09, -.02, .15, GEW.lightened(.1), "plaster", "b")
		for x: float in [.15, .89, 1.62]: _bx(d, q + x - .11, q + x + .11, 1.17, 2.68, -.02, .07, GEW, "plaster", "b"); _bx(d, q + x - .15, q + x + .15, 2.64, 2.78, -.02, .11, GEW.lightened(.08), "plaster", "b")
	for i in 16:
		var a := PI - PI * i / 16.0; var e := PI - PI * (i + 1) / 16.0; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0); var o := Vector3(3.65, 2.95, .07); d.quad(o + p * 1.62, o + q * 1.62, o + q * 1.92, o + p * 1.92, GEW.lightened(.06), "plaster"); d.quad(o + p * 1.92, o + q * 1.92, o + q * 1.92 - Vector3(0, 0, .07), o + p * 1.92 - Vector3(0, 0, .07), GEW, "plaster")
		if i % 2 == 0: d.rod(o + p * .1 - Vector3(0, 0, .3), o + p * 1.6 - Vector3(0, 0, .3), .014, EIS, 4)
	for r: float in [.5, .85, 1.2, 1.55]: d.torus(Vector3(3.65, 2.95, -.23), r, .013, EIS, 16, "std", Basis(Vector3.RIGHT, -PI / 2), PI)
	_bx(d, 2.03, 5.27, 2.92, 2.99, -.27, -.19, EIS); _bx(d, 3.5, 3.8, 4.52, 4.98, -.02, .16, GEW.lightened(.12), "plaster", "b")
	d.box(Vector3(3.65, 4.62, .34), Vector3(.16, .26, .16), Color(1, .84, .55), "emit"); d.box(Vector3(3.65, 4.79, .34), Vector3(.24, .06, .24), EIS); d.box(Vector3(3.65, 4.47, .34), Vector3(.10, .05, .10), EIS); d.rod(Vector3(3.65, 4.83, .34), Vector3(3.65, 4.95, .05), .015, EIS, 4)
	b.tri(Vector3(-.2, EV, 0), Vector3(7.5, EV, 0), Vector3(3.65, 10.42, 0), BEI, "plaster"); _bx(d, -.12, 7.42, EV - .10, EV + .08, -.02, .16, GEW, "plaster", "b"); _bx(d, -.06, 7.36, EV - .2, EV - .10, -.02, .09, GEW.darkened(.06), "plaster", "b")
	# aufgesetztes Giebeldreieck, Fensterchen und Merkurzeichen
	for s: Array in [[1.35, 6.35, 5.95, 6.35], [5.95, 6.35, 3.65, 9.05], [3.65, 9.05, 1.35, 6.35]]:
		var p := Vector3(s[0], s[1], .04); var q := Vector3(s[2], s[3], .04); var o := (q - p).normalized().cross(Vector3(0, 0, 1)) * .10; d.quad(p + o, q + o, q, p, GEW, "plaster")
	_fq(d, 3.5, 7.75, 3.8, 8.4, .05, DUN); _fq(d, 3.38, 8.4, 3.92, 8.5, .055, WEI); _fq(d, 3.38, 7.64, 3.92, 7.74, .055, WEI)
	for x: float in [2.72, 4.58]:
		_fq(d, x - .035, 6.75, x + .035, 7.25, .05, WEI)
		for s: float in [-1.0, 1.0]:
			for i in 3: d.box(Vector3(x + s * (.17 + i * .03), 7.2 - i * .075, .05), Vector3(.26 - i * .05, .04, .02), WEI)
	# Laengswaende: Vorhalle Sued mit Tuer, dahinter geschlossen
	b.xf = _sd(t, -20.85, 3.6, -15.68, 3.6); d.xf = b.xf; var hs := [[.35, .9, 1.15, 2.78], [1.2, 1.75, 1.15, 2.78], [2.35, 3.85, 0, 2.78], [4.2, 4.75, 1.15, 2.78]]
	Furn.wall(b, 0, 5.17, 0, EV, 0, 1, hs, BEI, "plaster"); Furn.wall(b, 0, 5.17, 0, EV, -.4, -1, hs, BEI, "plaster")
	for h: Array in hs: _lb(b, h[0], h[1], h[2], h[3], .4, GEW)
	for q: Array in [[0.0, 2.35], [3.85, 5.17]]: _bx(d, q[0], q[1], 0, 1.08, 0, .05, SOCK, "stone", "b"); _bx(d, q[0], q[1], 1.06, 1.17, -.42, .09, GEW, "plaster")
	_bx(d, 0, 5.17, 2.78, 3.02, -.02, .10, GEW, "plaster", "b"); _bx(d, 0, 5.17, 3.0, 3.09, -.02, .15, GEW.lightened(.1), "plaster", "b")
	for x: float in [2.42, 3.78]: _bx(d, x - .08, x + .08, 0, 2.78, -.06, .02, Color(.13, .17, .23))
	b.xf = _sd(t, -15.68, 3.62, 1.88, 3.79); Furn.wall(b, 0, 17.56, 0, EV, 0, 1, [], BEI, "plaster"); Furn.wall(b, 0, 17.4, 0, EV, -.35, -1, [], BEI, "plaster")
	b.xf = _sd(t, 1.88, -3.5, -20.85, -3.7); Furn.wall(b, 0, 22.73, 0, EV, 0, 1, [], BEI, "plaster"); Furn.wall(b, .1, 22.6, 0, EV, -.35, -1, [], BEI, "plaster")
	b.xf = t; _bx(b, -15.8, -15.6, 0, EV, 3.17, 3.61, BEI, "plaster")
	# Rueckwand mit grossem Bogen ueber dem Gleis
	b.xf = _sd(t, 1.88, 3.79, 1.88, -3.5); b.arch_wall(.05, 7.24, -1, 6.5, 0, 2.72, 3.55, .5, BEI, "two", 16); b.tri(Vector3(.15, 6.5, 0), Vector3(7.15, 6.5, 0), Vector3(3.65, 10.44, 0), BEI, "two")
	# Dach: durchgehendes Satteldach mit dunkler Untersicht
	b.xf = t; var f := 10.62; var tr := 5.92; var hz := 4.12
	b.quad(Vector3(-21.35, tr, hz), Vector3(2.4, tr, hz), Vector3(2.4, f, .0), Vector3(-21.35, f, .0), DACH, "bahn_dach"); b.quad(Vector3(2.4, tr, -hz), Vector3(-21.35, tr, -hz), Vector3(-21.35, f, .0), Vector3(2.4, f, .0), DACH, "bahn_dach"); b.rod(Vector3(-21.35, f, 0), Vector3(2.4, f, 0), .10, DACH.darkened(.15), 6)
	for s: float in [-1.0, 1.0]:
		d.xf = t; var k := Vector3(0, -.20, 0); var p := Vector3(-21.35, tr, s * hz); var q := Vector3(2.4, tr, s * hz); var fa := Vector3(-21.35, f, 0); var fb := Vector3(2.4, f, 0); d.quad(p + k, q + k, fb + k, fa + k, Color(.34, .24, .17), "two"); d.quad(p + k, fa + k, fa, p, GEW, "two"); d.quad(q + k, fb + k, fb, q, GEW, "two"); d.quad(p + k, q + k, q, p, GEW, "two")
		d.rod(p + Vector3(0, -.04, s * .06), q + Vector3(0, -.04, s * .06), .065, VERZ, 6, "zinc")
	d.rod(Vector3(-15.95, 5.8, 3.72), Vector3(-15.95, 0, 3.72), .045, VERZ, 6, "zinc")
	# Suedfluegel mit Klapplaeden und Fledermausgaube
	b.xf = _sd(t, -15.68, 3.6, -15.68, 9.54); _wand(b, 0, 5.94, 0, 3.3, [[1.2, 1.5, .75, 1.15, true], [2.95, 1.5, .75, 1.15, true], [4.7, 1.5, .75, 1.15, true]], BEI)
	b.xf = _sd(t, -15.68, 9.54, -5.4, 9.54); _wand(b, 0, 10.28, 0, 3.3, [[2.6, 1.5, .8, 1.15, true], [5.0, 1.5, .8, 1.15, true], [7.6, 1.5, .8, 1.15, true]], BEI)
	b.xf = _sd(t, -5.4, 9.54, -5.4, 3.6); _wand(b, 0, 5.94, 0, 3.3, [[3.0, 1.5, .8, 1.15, false]], BEI); b.xf = t; d.xf = t
	_bx(d, -15.74, -5.34, -.4, 1.1, 9.5, 9.60, SOCK, "stone"); _bx(d, -15.74, -15.64, -.4, 1.1, 3.65, 9.60, SOCK, "stone"); _bx(d, -15.75, -5.33, 1.1, 1.17, 9.5, 9.64, GEW, "plaster"); _bx(d, -15.78, -15.64, 1.1, 1.17, 3.65, 9.64, GEW, "plaster")
	d.rod(Vector3(-15.86, .95, 3.9), Vector3(-15.86, .95, 9.3), .025, EIS, 5); _fluegel(b, -16.2, -4.9, 3.62, 10.05, 3.42, 4.7, -10.55, 2.0, DACH, DACH.lightened(.1), GEW)
	var az := 7.6; var ay := 3.42 + 4.7 * (10.05 - az) / 8.05
	for i in 8:
		var a := PI * i / 8.0; var e := PI * (i + 1) / 8.0; var p := Vector3(-10.55 - cos(a) * 1.15, ay + sin(a) * .62, az + .25); var q := Vector3(-10.55 - cos(e) * 1.15, ay + sin(e) * .62, az + .25); var o := Vector3(-10.55, ay, az + .25)
		b.quad(p, q, Vector3(q.x, q.y + .1, az - 1.6), Vector3(p.x, p.y + .1, az - 1.6), DACH, "two"); d.tri(o, q, p, GEW, "two"); var vz := Vector3(0, 0, .02); d.tri(o + vz, o + vz + (q - o) * .78, o + vz + (p - o) * .78, GLA, "two")
	for x: float in [-.38, 0.0, .38]: _bx(d, -10.55 + x - .02, -10.55 + x + .02, ay, ay + .42, az + .27, az + .30, WEI)
	# Nordfluegel
	b.xf = _sd(t, -19.28, -7.0, -19.28, -3.7); _wand(b, 0, 3.3, 0, 3.3, [[1.65, 1.5, .8, 1.15, true]], BEI); b.xf = _sd(t, -14.58, -7.0, -19.28, -7.0); _wand(b, 0, 4.7, 0, 3.3, [[1.4, 1.5, .8, 1.15, true], [3.3, 1.5, .8, 1.15, true]], BEI)
	b.xf = _sd(t, -14.58, -9.37, -14.58, -7.0); _wand(b, 0, 2.37, 0, 3.3, [], BEI); b.xf = _sd(t, -8.5, -9.37, -14.58, -9.37); _wand(b, 0, 6.08, 0, 3.3, [[1.6, 1.6, .8, 1.0, false], [4.3, 1.6, .8, 1.0, false]], BEI); b.xf = _sd(t, -8.5, -3.5, -8.5, -9.37); _wand(b, 0, 5.87, 0, 3.3, [], BEI); b.xf = t
	_bx(d, -19.34, -14.6, -.4, 1.1, -7.06, -6.96, SOCK, "stone"); _bx(d, -19.34, -19.24, -.4, 1.1, -7.06, -3.7, SOCK, "stone"); b.xf = t * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); _fluegel(b, 8.05, 19.75, 3.72, 7.45, 3.42, 3.5, 14.0, 2.2, DACH, DACH.lightened(.1), GEW); b.xf = t; _walm(b, -15.0, -8.05, -9.85, -4.0, 3.41, 2.5, -11.5, -11.5, -5.0, DACH, DACH.lightened(.1), GEW)
	_bx(d, -18.35, -18.19, 3.95, 4.25, 3.62, 3.80, Color(1, .84, .55), "emit"); _bx(d, -18.40, -18.14, 4.25, 4.32, 3.60, 3.85, EIS); _bx(d, -18.30, -18.24, 3.6, 3.95, 3.60, 3.68, EIS)
	_add(n, b, 900); _add(n, d, 320, false)
	var l := Sites.sign_(n, Vector3.ZERO, "BAHNHOF  MERKURWALD", .40, WEI, 0, false, 500); l.transform = _sd(t, -20.85, -3.7, -20.85, 3.6) * Transform3D(Basis(), Vector3(3.65, 5.42, .02)); l.visibility_range_end = 160
	_talhalle(n, t)
## Halle innen: Boden, Glaswand, Stufen beiderseits des Wagens
static func _talhalle(n: Node3D, t: Transform3D) -> void:
	var b := MB.new(); var g := MB.new(); var r := MB.new(); b.xf = t; g.xf = t; r.xf = t
	_bx(b, -22.3, -20.8, -.4, -.04, -4.2, 4.2, Color(.66, .64, .60), "stone"); _bx(b, -20.85, -5.0, -.4, .0, -3.6, 3.6, Color(.55, .36, .28), "tile"); _bx(b, -20.4, -8.4, 5.1, 5.25, -3.4, 3.4, Color(.86, .82, .72), "plaster")
	for x: float in [-19.0, -16.0, -13.0, -10.0]: _bx(b, x - .12, x + .12, 4.85, 5.1, -3.35, 3.35, Color(.36, .25, .17), "wood")
	var sx := -8.0; var k := 23
	for s: float in [-1.0, 1.0]:
		for i in k:
			var x := sx + i * .6; var y := maxf(.03, st(x + .3) - TY); _bx(b, x, x + .6, y - .5 if x < 2.0 else y - .12, y, minf(s * 1.36, s * 3.32), maxf(s * 1.36, s * 3.32), Color(.62, .59, .55) if x < 2.0 else Color(.45, .47, .48), "stone" if x < 2.0 else "metal")
		var z0 := minf(s * 1.34, s * 3.34); var z1 := maxf(s * 1.34, s * 3.34); r.quad(Vector3(sx - .3, 0, z1), Vector3(5.8, st(5.8) - TY, z1), Vector3(5.8, st(5.8) - TY, z0), Vector3(sx - .3, 0, z0), DUN)
		for i in 7:
			var x := 2.3 + i * .58; var y := st(x) - TY; g.rod(Vector3(x, y, s * 3.28), Vector3(x, y + 1.0, s * 3.28), .022, VERZ, 5, "metal")
			if i < 6: g.rod(Vector3(x, y + 1.0, s * 3.28), Vector3(x + .58, st(x + .58) - TY + 1.0, s * 3.28), .025, VERZ, 5, "metal")
		g.rod(Vector3(5.75, st(5.8) - TY + 1.0, s * 1.4), Vector3(5.75, st(5.8) - TY + 1.0, s * 3.28), .025, VERZ, 5, "metal"); g.rod(Vector3(5.75, st(5.8) - TY + .5, s * 1.4), Vector3(5.75, st(5.8) - TY + .5, s * 3.28), .02, VERZ, 5, "metal")
		# Glaswand mit offener Tuer
		for z: float in [1.30, 2.75, 3.25]: _bx(g, -8.45, -8.35, 0, 3.0, s * z - .05, s * z + .05, DUN)
		_bx(g, -8.45, -8.35, 2.3, 2.42, minf(s * 1.3, s * 3.3), maxf(s * 1.3, s * 3.3), DUN); _bx(g, -8.42, -8.40, 2.42, 3.0, minf(s * 1.3, s * 3.3), maxf(s * 1.3, s * 3.3), Color(.7, .8, .8), "glass"); _bx(g, -8.35, -7.1, .05, 2.25, s * 2.72 - .02, s * 2.72 + .02, Color(.7, .8, .8), "glass")
		_bx(b, -15.0 - s * 1.2, -13.0 - s * 1.2, .42, .48, s * 3.0 - .2, s * 3.0 + .2, HOLZ, "wood"); _bx(b, -14.8 - s * 1.2, -14.7 - s * 1.2, 0, .42, s * 3.0 - .17, s * 3.0 + .17, DUN); _bx(b, -13.3 - s * 1.2, -13.2 - s * 1.2, 0, .42, s * 3.0 - .17, s * 3.0 + .17, DUN)
	_bx(g, -8.45, -8.35, .0, .12, -1.3, 1.3, DUN); _bx(g, -8.45, -8.35, 2.95, 3.07, -3.3, 3.3, DUN); _bx(g, -8.42, -8.40, .12, 2.95, -1.3, 1.3, Color(.7, .8, .8), "glass"); _bx(g, -8.45, -8.35, 1.05, 1.11, -1.3, 1.3, DUN)
	# Fahrkartenautomat, Aushang, Prellbock
	_bx(b, -12.2, -11.4, 0, 1.75, 2.75, 3.25, Color(.55, .10, .12), "paint"); _bx(g, -12.05, -11.75, 1.1, 1.45, 2.73, 2.75, Color(.45, .65, .85), "emit"); _bx(b, -18.6, -17.2, 1.1, 2.1, -3.35, -3.28, WEI); _bx(b, -18.65, -17.15, 1.05, 2.15, -3.36, -3.30, DUN)
	_bx(b, -6.2, -5.9, 0, .75, -1.0, 1.0, Color(.30, .31, .33), "metal"); _bx(b, -5.9, -5.75, .4, .7, -.75, -.45, DUN, "rubber"); _bx(b, -5.9, -5.75, .4, .7, .45, .75, DUN, "rubber")
	_add(n, b, 160); _add(n, g, 120, true, false); n.add_child(MB.body(r.mesh()))
	for x: float in [-17.5, -12.0, -5.5]: Sites.lamp(n, t * Vector3(x, 4.4, 0), 1.3, 9.0, Color(1, .88, .68))
	_tafel(n, t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-8.52, 2.68, 0)), "TALSTATION")
	Sites.act(n, t * Vector3(-11.8, 1.1, 2.7), Vector3(1.0, 1.6, .8), "Fahrplan der Merkur-Bergbahn", func(): _auskunft())
static func _auskunft() -> void:
	var z := lage(jetzt()); var r: float = z[3]
	G.toast.emit("Die Bahn steht, Abfahrt in %d Sekunden. Einsteigen mit E am Wagen." % int(r) if z[2] else "Nächste Abfahrt in %d:%02d. Es fährt immer ein Wagen hinauf und einer herunter." % [int(r) / 60, int(r) % 60])
## Abfahrtsanzeige, der Text kommt vom Bahn-Knoten
static func _tafel(n: Node3D, t: Transform3D, s: String) -> void:
	var b := MB.new(); b.xf = t; b.box(Vector3(0, 0, -.03), Vector3(2.3, .56, .06), DUN); _add(n, b, 90, false); var l := Sites.sign_(n, Vector3.ZERO, s, .13, Color(1, .72, .2)); l.transform = t * Transform3D(Basis(), Vector3(0, .13, .01)); l.visibility_range_end = 60
	var a := Sites.sign_(n, Vector3.ZERO, "", .15, Color(1, .72, .2)); a.transform = t * Transform3D(Basis(), Vector3(0, -.12, .01)); a.visibility_range_end = 60; tafeln.append(a)
## Vorplatz: altes Antriebsrad, Merkurbrunnen, roter Schuppen, Gittermast, Laterne, Fahnen
static func _talplatz(n: Node3D) -> void:
	var t := _tt(); var b := MB.new(); var rb := Color(.40, .17, .12); var hy := G.world.height(1936.5, -329.7); var rad := Basis(Vector3.UP, -.55) * Basis(Vector3.RIGHT, PI / 2); b.xf = Transform3D(rad, Vector3(1936.5, hy + 2.12, -329.7))
	b.lathe(Vector3.ZERO, [Vector2(1.66, -.10), Vector2(1.95, -.10), Vector2(1.95, .10), Vector2(1.66, .10), Vector2(1.66, -.10)], rb, 48); b.lathe(Vector3.ZERO, [Vector2(0, -.26), Vector2(.30, -.26), Vector2(.30, .26), Vector2(0, .26)], rb.darkened(.1), 20); b.lathe(Vector3.ZERO, [Vector2(0, -.34), Vector2(.12, -.34), Vector2(.12, .34), Vector2(0, .34)], DUN, 12)
	var o := b.xf
	for i in 72:
		b.xf = o * Transform3D(Basis(Vector3.UP, TAU * i / 72.0), Vector3.ZERO); b.box(Vector3(1.99, 0, 0), Vector3(.10, .18, .085), rb.darkened(.12), "std", "l")
		if i % 9 == 0: b.box(Vector3(.98, .07, .055), Vector3(1.40, .035, .05), rb); b.box(Vector3(.98, -.07, .055), Vector3(1.40, .035, .05), rb); b.box(Vector3(.98, 0, -.03), Vector3(1.40, .15, .03), rb.lightened(.05))
	b.xf = Transform3D(Basis(Vector3.UP, -.55), Vector3(1936.5, hy, -329.7)); b.box(Vector3(0, .05, 0), Vector3(1.6, .34, .8), Color(.6, .58, .54), "stone"); b.cyl(Vector3(-2.7, 0, 0), .10, 1.7, rb, 10); b.lathe(Vector3(-2.7, 1.45, -.2), [Vector2(0, 0), Vector2(.26, 0), Vector2(.26, .4), Vector2(0, .4)], rb, 14, "std", Basis(Vector3.RIGHT, PI / 2))
	# Brunnenwand (halbrund) hinter dem Becken
	var w := Color(.72, .69, .63); b.xf = Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(1958.75, 286.9, -348.9)); b.box(Vector3(0, -.1, -.3), Vector3(4.0, 1.0, .6), w, "stone")
	for i in 14:
		var a := PI - PI * i / 14.0; var e := PI - PI * (i + 1) / 14.0; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0); var c := Vector3(0, .4, 0); var z := Vector3(0, 0, -.6)
		b.tri(c + Vector3(0, 0, -.12), c + q * 1.55 + Vector3(0, 0, -.12), c + p * 1.55 + Vector3(0, 0, -.12), w.lightened(.1), "plaster"); b.quad(c + p * 1.55, c + q * 1.55, c + q * 1.95, c + p * 1.95, w, "stone"); b.quad(c + p * 1.95, c + q * 1.95, c + q * 1.95 + z, c + p * 1.95 + z, w.lightened(.05), "stone"); b.quad(c + q * 1.55, c + p * 1.55, c + p * 1.55 + Vector3(0, 0, -.12), c + q * 1.55 + Vector3(0, 0, -.12), w, "stone")
	for i in 5:
		var a := PI * (i + 1) / 6.0; b.rod(Vector3(cos(a) * .35, .4 + sin(a) * .35, -.1), Vector3(cos(a) * 1.5, .4 + sin(a) * 1.5, -.1), .02, w.darkened(.15), 4)
	b.ball(Vector3(0, .95, -.05), .20, w.lightened(.1), 10); b.rod(Vector3(0, .72, 0), Vector3(0, .68, .28), .025, Color(.45, .35, .2), 6, "metal")
	for x: float in [-3.4, 3.4]: b.box(Vector3(x, .2, .1), Vector3(2.6, 1.0, .5), w, "stone"); b.box(Vector3(x, .73, .1), Vector3(2.7, .10, .6), w.lightened(.08), "stone"); b.ball(Vector3(x * .72, .98, .1), .22, w, 10)
	# Laterne mit Kandelaber
	for q: Array in [[1949.5, -338.6], [1936.6, -352.4]]:
		var x: float = q[0]; var z: float = q[1]; b.xf = Transform3D(Basis(), Vector3(x, G.world.height(x, z), z)); b.lathe(Vector3.ZERO, [Vector2(.20, 0), Vector2(.20, .25), Vector2(.13, .35), Vector2(.12, .8), Vector2(.06, .95), Vector2(.045, 3.0), Vector2(.09, 3.05), Vector2(.05, 3.15)], EIS, 12); b.lathe(Vector3(0, 3.15, 0), [Vector2(.10, 0), Vector2(.19, .48), Vector2(.0, .48)], Color(1, .9, .7), 6, "emit"); b.lathe(Vector3(0, 3.63, 0), [Vector2(.23, 0), Vector2(.08, .2), Vector2(.03, .34), Vector2(0, .36)], EIS, 6); Sites.lamp(n, Vector3(x, G.world.height(x, z) + 3.4, z), 1.2, 12.0, Color(1, .88, .66))
	# Fahnenmasten
	for i in 3:
		var x := 1940.4 + i * 1.7; var z := -327.0 - i * .9; b.xf = Transform3D(Basis(Vector3.UP, .4), Vector3(x, G.world.height(x, z), z)); b.cyl(Vector3.ZERO, .05, 7.2, WEI, 7, "std", .03); var c: Color = [Color(.70, .12, .45), Color(.20, .48, .22), Color(.93, .78, .18)][i]
		for j in 6: b.quad(Vector3(.05 + sin(j * .9) * .03, 3.4 + j * .6, sin(j * .9) * .06), Vector3(1.15, 3.4 + j * .6, sin(j * .9 + 1.0) * .12), Vector3(1.15, 4.0 + j * .6, sin(j * .9 + 1.9) * .12), Vector3(.05 + sin(j * .9 + .9) * .03, 4.0 + j * .6, sin(j * .9 + .9) * .06), WEI if j == 2 or j == 3 else c, "two")
	# roter Holzschuppen suedlich des Gleises
	b.xf = t; var sy := gl(8.0).y - TY + .1; var rot := Color(.40, .13, .10); _bx(b, 4.0, 12.1, sy - 2.5, sy, 4.2, 11.3, FELS, "stone"); _bx(b, 4.05, 12.05, sy, sy + 2.9, 4.25, 11.25, rot, "wood"); _fq(b, 5.2, sy + .05, 6.6, sy + 2.2, 11.27, rot.darkened(.3), "wood")
	for x: float in [4.1, 6.7, 9.4, 12.0]: _bx(b, x - .07, x + .07, sy, sy + 2.9, 4.18, 4.26, rot.darkened(.35)); _bx(b, x - .07, x + .07, sy, sy + 2.9, 11.24, 11.32, rot.darkened(.35))
	b.tri(Vector3(4.05, sy + 2.9, 4.25), Vector3(4.05, sy + 2.9, 11.25), Vector3(4.05, sy + 5.0, 7.75), rot, "wood"); b.tri(Vector3(12.05, sy + 2.9, 11.25), Vector3(12.05, sy + 2.9, 4.25), Vector3(12.05, sy + 5.0, 7.75), rot, "wood")
	b.quad(Vector3(3.4, sy + 2.6, 11.85), Vector3(12.7, sy + 2.6, 11.85), Vector3(12.7, sy + 5.1, 7.75), Vector3(3.4, sy + 5.1, 7.75), DACH, "bahn_dach"); b.quad(Vector3(12.7, sy + 2.6, 3.65), Vector3(3.4, sy + 2.6, 3.65), Vector3(3.4, sy + 5.1, 7.75), Vector3(12.7, sy + 5.1, 7.75), DACH, "bahn_dach")
	for s: float in [-1.0, 1.0]: b.quad(Vector3(3.4, sy + 2.5, 7.75 + s * 4.1), Vector3(12.7, sy + 2.5, 7.75 + s * 4.1), Vector3(12.7, sy + 5.0, 7.75), Vector3(3.4, sy + 5.0, 7.75), rot.darkened(.4), "two")
	# Gittermast links vom Gleis
	var gx := 7.5; var gz := -3.9; var gy := gl(7.5).y - TY
	for x: float in [-.45, .45]:
		for z: float in [-.45, .45]: _bx(b, gx + x - .035, gx + x + .035, gy - 1.0, gy + 7.0, gz + z - .035, gz + z + .035, VERZ, "zinc", "td")
	for i in 7:
		for z: float in [-.45, .45]: b.rod(Vector3(gx - .45, gy + i, gz + z), Vector3(gx + .45, gy + i + 1.0, gz + z), .02, VERZ, 4, "zinc"); b.rod(Vector3(gx + z, gy + i, gz + .45), Vector3(gx + z, gy + i + 1.0, gz - .45), .02, VERZ, 4, "zinc")
	_bx(b, gx - .7, gx + .7, gy + 7.0, gy + 7.08, gz - .7, gz + .7, VERZ, "zinc"); _add(n, b, 420)

# ---- Bergstation: Wagenhalle am Hang, darueber Empfangsraum und Merkurstueble
static func _bt() -> Transform3D: return Transform3D(Basis(Vector3(.99765, 0, -.0685), Vector3.UP, Vector3(.0685, 0, .99765)), Vector3(3032.1, BY, -595.5))
## Schienenhoehe in Koordinaten der Bergstation
static func _br(x: float) -> float: return gl(1102.6 + x).y - BY
static func _berg(n: Node3D) -> void:
	var t := _bt(); var b := MB.new(); var d := MB.new(); var g := MB.new(); var r := MB.new(); b.xf = t; d.xf = t; g.xf = t; r.xf = t; var y0 := _br(0.0); var yk := y0 + 5.0; var yh := 2.75; var PF := Color(.50, .48, .44)
	# Westportal: Sandsteinsockel, geriffelte Pfeiler, Sturz
	for s: float in [-1.0, 1.0]:
		var za := minf(s * 1.72, s * 3.72); var ze := maxf(s * 1.72, s * 3.72); _bx(b, -.35, .45, y0 - 3.0, y0 + 2.0, za, ze, FELS, "stone"); _bx(b, -.42, .50, y0 + 1.95, y0 + 2.08, za - .05, ze + .05, FELS.lightened(.1), "stone")
		for i in 3: _bx(b, -.25, .35, y0 + 2.08, y0 + 4.5, s * (2.02 + i * .68) - .23, s * (2.02 + i * .68) + .23, PF, "stone"); _bx(b, -.12, .22, y0 + 2.08, y0 + 4.5, s * (2.02 + i * .68) - .33, s * (2.02 + i * .68) + .33, PF.darkened(.45), "stone")
		_bx(b, .46, .50, y0 + .5, y0 + 1.9, za + .15, ze - .15, Color(.17, .33, .37), "tile")
	_bx(b, -.35, .45, y0 + 4.5, yk + .05, -3.75, 3.75, BEI, "plaster"); _bx(d, -.38, -.34, y0 + 4.62, y0 + 4.95, -1.7, 1.7, Color(.36, .45, .38)); d.rod(Vector3(-.62, yk + .02, -4.0), Vector3(-.62, yk + .02, 4.0), .08, VERZ, 6, "zinc"); d.rod(Vector3(-.5, yk, 3.95), Vector3(-.5, y0 - .5, 3.95), .05, VERZ, 6, "zinc")
	# Seitenwaende mit Bogenfenstern, die mit der Treppe steigen
	for i in 4:
		var xa := i * 3.3; var xe := xa + 3.3; var yb := _br(xa + 1.65) + .77; var ob := lerpf(yk, yh, xa / 13.2) - .1; var oe := lerpf(yk, yh, xe / 13.2) - .1; var y1 := yb + 3.15
		for s: float in [1.0, -1.0]:
			b.xf = _sd(t, xa, 3.7, xe, 3.7) if s > 0.0 else _sd(t, xe, -3.7, xa, -3.7); b.arch_wall(0, 3.3, yb + .9, y1, 0, 1.12, yb + 1.95, .3, BEI, "two", 10); b.box(Vector3(1.65, yb - 1.6, -.15), Vector3(3.3, 5.0, .34), FELS, "stone"); b.box(Vector3(1.65, yb + .93, -.12), Vector3(2.5, .09, .5), BEI.lightened(.12), "plaster")
			var l := ob if s > 0.0 else oe; var q := oe if s > 0.0 else ob; b.quad(Vector3(0, y1, 0), Vector3(3.3, y1, 0), Vector3(3.3, q, 0), Vector3(0, l, 0), BEI, "two"); g.xf = b.xf; _bx(g, 1.62, 1.68, yb + .95, yb + 3.05, -.2, -.15, DUN); _bx(g, .55, 2.75, yb + 1.92, yb + 1.98, -.2, -.15, DUN)
	b.xf = t; g.xf = t
	# Hallendach faellt mit dem Gleis
	b.quad(Vector3(-.75, yk + .1, 4.05), Vector3(13.2, yh + .1, 4.05), Vector3(13.2, yh + .1, -4.05), Vector3(-.75, yk + .1, -4.05), VERZ.darkened(.1), "zinc"); b.quad(Vector3(13.2, yh - .12, 4.05), Vector3(-.75, yk - .12, 4.05), Vector3(-.75, yk - .12, -4.05), Vector3(13.2, yh - .12, -4.05), Color(.62, .47, .32), "wood")
	for s: float in [-1.0, 1.0]: b.quad(Vector3(-.75, yk - .14, s * 4.05), Vector3(13.2, yh - .14, s * 4.05), Vector3(13.2, yh + .1, s * 4.05), Vector3(-.75, yk + .1, s * 4.05), BEI.darkened(.1), "two")
	# Treppe suedlich bis auf den Boden, Dienststufen noerdlich
	var x := .5; var xe := .5; var STU := Color(.68, .65, .59)
	while x < 23.0:
		var y := minf(st(1102.6 + x + .25) - BY, 0.0); xe = x
		if y > -.02: break
		_bx(b, x, x + .5, y - .6, y, 1.36, 3.42, STU, "stone", "db")
		if x < 12.7: _bx(b, x, x + .5, y - .6, y, -3.42, -1.36, STU.darkened(.12), "stone", "df")
		x += .5
	var h0 := st(1103.1) - BY; r.quad(Vector3(.5, h0, 3.5), Vector3(xe + .1, .0, 3.5), Vector3(xe + .1, .0, 1.3), Vector3(.5, h0, 1.3), DUN); r.quad(Vector3(.5, h0, -1.3), Vector3(12.9, st(1115.5) - BY, -1.3), Vector3(12.9, st(1115.5) - BY, -3.5), Vector3(.5, h0, -3.5), DUN)
	for i in 21:
		var a := .7 + i * 1.0; var y := st(1102.6 + a) - BY
		if a > xe - .2: break
		g.rod(Vector3(a, y - .1, 3.36), Vector3(a, y + .95, 3.36), .02, VERZ, 5, "metal"); g.rod(Vector3(a, y + .95, 3.36), Vector3(a + 1.0, st(1103.6 + a) - BY + .95, 3.36), .024, VERZ, 5, "metal")
		if a > 10.5: g.rod(Vector3(a, y - .1, 1.42), Vector3(a, y + .95, 1.42), .02, VERZ, 5, "metal"); g.rod(Vector3(a, y + .95, 1.42), Vector3(a + 1.0, st(1103.6 + a) - BY + .95, 1.42), .024, VERZ, 5, "metal")
	# Prellbock und Schachtwand
	_bx(b, 13.5, 13.9, _br(13.2) - 1.0, .0, -3.7, 1.3, BET, "plaster"); _bx(b, 13.0, 13.4, _br(13.0) - .2, _br(13.0) + 1.0, -1.0, 1.0, Color(.30, .31, .33), "metal"); _bx(b, 12.85, 13.0, _br(13.0) + .45, _br(13.0) + .8, -.75, -.4, DUN, "rubber"); _bx(b, 12.85, 13.0, _br(13.0) + .45, _br(13.0) + .8, .4, .75, DUN, "rubber")
	_bx(b, 13.9, 23.0, -4.5, -.3, 1.0, 1.3, BET, "plaster"); _bx(b, 13.2, 23.0, -5.2, -.3, 3.5, 3.75, BET, "plaster")
	# Boden des Empfangsraums, Oeffnung ueber der Treppe
	var FB := Color(.60, .46, .36); _bx(b, 13.1, 33.6, -.35, .0, -7.45, -1.4, FB, "tile"); _bx(b, 13.9, 33.6, -.35, .0, -1.4, 1.3, FB, "tile"); _bx(b, xe, 33.6, -.35, .0, 1.3, 3.75, FB, "tile"); _bx(b, 12.9, 23.7, -.35, .0, 3.75, 10.2, FB, "tile"); _bx(b, 23.7, 33.6, -.35, .0, 3.75, 7.2, FB, "tile")
	for q: Array in [[13.9, 1.27, xe - .05, 1.33], [13.3, 3.60, xe - .9, 3.66], [13.15, -3.6, 13.21, 1.3]]: _bx(g, q[0], q[2], .06, 1.02, q[1], q[3], Color(.7, .8, .8), "glass"); _bx(g, float(q[0]) - .02, float(q[2]) + .02, 1.02, 1.08, float(q[1]) - .02, float(q[3]) + .02, VERZ, "metal"); _bx(g, float(q[0]) - .02, float(q[2]) + .02, .0, .06, float(q[1]) - .02, float(q[3]) + .02, VERZ, "metal")
	_bx(b, 13.0, 33.6, 3.25, 3.38, -7.4, 7.2, Color(.88, .84, .74), "plaster", "t"); _bx(b, 13.0, 23.7, 3.25, 3.38, 7.2, 10.2, Color(.88, .84, .74), "plaster", "t")
	# Aussenwaende: Sockel aus Sandstein, darueber Putz
	b.xf = _sd(t, 13.05, -7.45, 13.05, -3.7); _wand(b, 0, 3.75, 0, 3.4, [[1.7, 1.1, 1.0, 1.4, false]], BEI); _fq(b, 0, -7, 3.75, 0, .03, FELS, "stone")
	b.xf = _sd(t, 13.05, -3.7, 13.05, 3.7); _fq(b, 0, yh, 7.4, 3.4, 0, BEI, "two")
	b.xf = _sd(t, 13.05, 3.7, 12.95, 10.2); _fq(b, 0, -7, 6.5, 0, .03, FELS, "stone"); _bogen(b, 0, 3.25, 0, .75, 3.4, 1.12, 1.75, BEI, 1); _bogen(b, 3.25, 6.5, 0, .75, 3.4, 1.12, 1.75, BEI, 1)
	b.xf = _sd(t, 12.95, 10.2, 23.7, 10.3); _fq(b, 0, -5, 10.75, 0, .03, FELS, "stone"); _bogen(b, 0, 3.55, 0, .75, 3.4, 1.22, 1.75, BEI, 1); _bogen(b, 3.55, 7.2, -.0, .0, 3.4, 1.22, 1.75, BEI, 0); _bogen(b, 7.2, 10.75, 0, .75, 3.4, 1.22, 1.75, BEI, 1)
	g.xf = b.xf
	for s: float in [-1.0, 1.0]: _bx(g, 5.375 + s * 1.17 - .04, 5.375 + s * 1.17 + .04, 0, 1.8, -.24, -.16, DUN); _bx(g, 5.375 + s * .62 - .03, 5.375 + s * .62 + .03, 0, 2.3, -.24, -.16, DUN); _bx(g, minf(5.375 + s * 1.15, 5.375 + s * .62), maxf(5.375 + s * 1.15, 5.375 + s * .62), .05, 1.8, -.21, -.19, Color(.7, .8, .8), "glass")
	_bx(g, 4.2, 6.55, 2.28, 2.36, -.24, -.16, DUN)
	for q: float in [0.1, 3.55, 7.2, 10.65]: d.xf = b.xf; _bx(d, q - .07, q + .07, 2.0, 2.35, .05, .22, Color(1, .86, .6), "emit"); _bx(d, q - .10, q + .10, 2.35, 2.42, .02, .25, EIS); _bx(d, q - .03, q + .03, 1.75, 2.0, .05, .12, EIS)
	b.xf = _sd(t, 23.7, 10.3, 23.7, 7.2); _wand(b, 0, 3.1, 0, 3.4, [], BEI); _fq(b, 0, -3, 3.1, 0, .02, FELS, "stone")
	b.xf = _sd(t, 23.7, 7.2, 33.6, 7.2); _wand(b, 0, 9.9, 0, 3.4, [[1.4, .9, .9, 1.4, true], [3.9, 0.05, 1.1, 2.25, false], [6.4, .9, .9, 1.4, true], [8.6, .9, .9, 1.4, true]], BEI); _fq(b, 0, -2, 9.9, .35, .025, FELS, "stone")
	b.xf = _sd(t, 33.6, 7.2, 33.6, -7.3); _wand(b, 0, 14.5, 0, 3.4, [], BEI); _fq(b, 0, -2, 14.5, .35, .02, FELS, "stone")
	b.xf = _sd(t, 33.6, -7.3, 13.05, -7.45); _wand(b, 0, 20.55, 0, 3.4, [[2.2, 1.0, .9, 1.35, false], [5.6, 1.0, .9, 1.35, false], [9.0, 1.0, .9, 1.35, false], [12.4, 1.0, .9, 1.35, false], [15.8, 1.0, .9, 1.35, false]], BEI); _fq(b, 0, -6, 20.55, .35, .025, FELS, "stone")
	# innen: Trennwand zur Gaststube, Innenputz
	b.xf = _sd(t, 23.75, -7.3, 23.75, 7.2); Furn.wall(b, 0, 14.5, 0, 3.3, 0, 1, [], Color(.86, .81, .70), "plaster"); b.xf = _sd(t, 13.35, 3.7, 13.35, -7.3); Furn.wall(b, 0, 11, 0, 3.3, 0, 1, [[8.9, 10.0, 1.0, 2.4]], Color(.86, .81, .70), "plaster"); b.xf = _sd(t, 13.05, -7.15, 23.7, -7.15); Furn.wall(b, 0, 10.65, 0, 3.3, 0, 1, [[4.25, 5.25, .9, 2.25], [7.65, 8.65, .9, 2.25]], Color(.86, .81, .70), "plaster")
	for q: float in [4.25, 7.65]: _lb(b, q, q + 1.0, .9, 2.25, .15, Color(.86, .81, .70))
	# Pavillon von innen
	var IP := Color(.86, .81, .70); b.xf = _sd(t, 23.7, 9.96, 12.95, 9.86); _iw(b, 0, 3.55, .75, 1.22); _iw(b, 3.55, 7.2, -.0, 1.22); _iw(b, 7.2, 10.75, .75, 1.22); b.xf = _sd(t, 13.27, 10.2, 13.37, 3.7); _iw(b, 0, 3.25, .75, 1.12); _iw(b, 3.25, 6.5, .75, 1.12); b.xf = _sd(t, 23.6, 7.0, 23.6, 10.2); _fq(b, 0, 0, 3.2, 3.3, 0, IP, "plaster"); b.xf = t; d.xf = t; _bx(b, 13.02, 13.45, .0, 3.3, 3.60, 3.80, IP, "plaster"); _bx(b, 23.5, 23.8, .0, 3.3, 6.95, 7.25, IP, "plaster")
	# Schalter, Baenke und Tuer zur Gaststube
	_bx(b, 15.0, 17.6, 0, 1.05, -6.9, -6.2, HOLZ.darkened(.2), "wood"); _bx(b, 14.9, 17.7, 1.05, 1.11, -7.0, -6.1, HOLZ.lightened(.1), "wood"); _bx(b, 19.4, 22.0, .42, .48, -7.05, -6.6, HOLZ, "wood"); _bx(b, 19.6, 19.7, 0, .42, -7.0, -6.65, DUN); _bx(b, 21.7, 21.8, 0, .42, -7.0, -6.65, DUN)
	_bx(b, 23.58, 23.74, 0, 2.3, -4.0, -2.0, HOLZ.darkened(.35), "wood"); _bx(b, 23.54, 23.58, .1, 2.2, -3.92, -3.03, HOLZ, "wood"); _bx(b, 23.54, 23.58, .1, 2.2, -2.97, -2.08, HOLZ, "wood")
	for q: float in [-3.475, -2.525]: _bx(b, 23.52, 23.54, 1.0, 2.0, q - .3, q + .3, GLA, "dglass"); _bx(b, 23.48, 23.54, .95, 1.0, q + (.3 if q < -3.0 else -.42), q + (.42 if q < -3.0 else -.3), VERZ, "chrome")
	_dach_berg(b, d)
	_add(n, b, 1200); _add(n, d, 400, false); _add(n, g, 200, true, false); n.add_child(MB.body(r.mesh()))
	for q: Array in [[3.0, -4.6], [9.0, -1.6], [18.0, 2.9]]: Sites.lamp(n, t * Vector3(q[0], q[1], 0), 1.3, 11.0, Color(1, .88, .68))
	Sites.lamp(n, t * Vector3(18.3, 2.8, 7.0), 1.2, 9.0, Color(1, .88, .68)); _tafel(n, t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(23.68, 2.3, 2.4)), "MERKUR-BERGSTATION")
	Sites.act(n, t * Vector3(23.5, 1.2, -3.0), Vector3(.5, 2.2, 2.0), "Merkurstüble: Speisekarte", func(): Story.menu()); var ms := Sites.sign_(n, Vector3.ZERO, "Merkurstüble", .24, Color(.25, .15, .08), 0, false); ms.transform = t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(23.72, 2.62, -3.0)); ms.visibility_range_end = 40
	Sites.act(n, t * Vector3(23.5, 2.2, 2.4), Vector3(.4, 1.6, 2.2), "Fahrplan der Merkur-Bergbahn", func(): _auskunft())
static func _iw(b: MB, x0: float, x1: float, y0: float, r: float) -> void:
	var c := Color(.86, .81, .70); b.arch_wall(x0, x1, y0, 3.3, 0, r, 1.75, .06, c, "plaster", 12)
	if y0 > .1: _fq(b, x0, 0, x1, y0, 0, c, "plaster")
static func _dach_berg(b: MB, d: MB) -> void:
	var GR := Color(.55, .22, .17); var TR := Color(.66, .66, .58)
	# Hauptdach bis zum Schiefergeschoss, darueber zweites Walmdach
	var P := [Vector3(12.4, 3.5, -8.1), Vector3(34.3, 3.5, -8.1), Vector3(34.3, 3.5, 7.8), Vector3(12.4, 3.5, 7.8)]; var Q := [Vector3(14.6, 4.75, -5.0), Vector3(32.2, 4.75, -5.0), Vector3(32.2, 4.75, 5.4), Vector3(14.6, 4.75, 5.4)]
	for i in 4:
		var j := (i + 1) % 4; b.quad(P[j], P[i], Q[i], Q[j], DACH, "bahn_dach"); b.rod(P[i], Q[i], .08, GR, 5)
	b.box(Vector3(23.35, 3.41, -.15), Vector3(21.9, .17, 15.9), TR, "std", "t"); _rinne(d, 12.4, 34.3, -8.1, 7.8, 3.5); var o := b.xf
	b.xf = _sd(o, 14.6, -4.6, 14.6, 5.0); _wand(b, 0, 9.6, 4.3, 7.0, [[2.6, 5.15, 1.1, 1.15, false], [4.8, 5.15, 1.1, 1.15, false], [7.0, 5.15, 1.1, 1.15, false]], SLA, "brick")
	b.xf = _sd(o, 14.6, 5.0, 32.2, 5.0); _wand(b, 0, 17.6, 4.3, 7.0, [[8.2, 5.15, 1.1, 1.2, false], [10.4, 5.15, 1.1, 1.2, false], [12.6, 5.15, 1.1, 1.2, false], [15.6, 5.15, .8, 1.2, false]], SLA, "brick")
	b.xf = _sd(o, 32.2, 5.0, 32.2, -4.6); _wand(b, 0, 9.6, 4.3, 7.0, [[3.0, 5.15, 1.0, 1.15, false], [6.6, 5.15, 1.0, 1.15, false]], SLA, "brick"); b.xf = _sd(o, 32.2, -4.6, 14.6, -4.6); _wand(b, 0, 17.6, 4.3, 7.0, [[4.0, 5.15, 1.0, 1.15, false], [8.8, 5.15, 1.0, 1.15, false], [13.6, 5.15, 1.0, 1.15, false]], SLA, "brick"); b.xf = o
	_walm(b, 13.9, 32.9, -5.4, 5.8, 7.1, 3.7, 19.8, 27.0, .2, DACH, GR, TR)
	# Pavillon mit Zeltdach und kleiner Gaube
	_walm(b, 12.3, 24.35, 1.4, 10.95, 3.52, 4.6, 18.3, 18.3, 3.6, DACH, GR, TR); _bx(b, 17.7, 18.9, 4.7, 5.75, 6.6, 8.6, DACH.darkened(.2), "stone"); _fq(b, 17.95, 4.95, 18.65, 5.55, 8.62, WEI); _fq(b, 18.03, 5.03, 18.57, 5.47, 8.63, GLA, "dglass")
	b.quad(Vector3(17.5, 5.7, 8.85), Vector3(18.3, 6.25, 8.85), Vector3(18.3, 6.25, 5.6), Vector3(17.5, 5.7, 5.6), DACH, "two"); b.quad(Vector3(18.3, 6.25, 8.85), Vector3(19.1, 5.7, 8.85), Vector3(19.1, 5.7, 5.6), Vector3(18.3, 6.25, 5.6), DACH, "two"); b.tri(Vector3(17.7, 5.75, 8.6), Vector3(18.9, 5.75, 8.6), Vector3(18.3, 6.2, 8.6), DACH.darkened(.2), "stone")
	# rote Kugel und Antenne auf dem First
	d.cyl(Vector3(24.5, 10.75, .2), .03, .5, VERZ, 6, "zinc"); d.ball(Vector3(24.5, 11.5, .2), .42, Color(.78, .16, .10), 14); d.torus(Vector3(24.5, 11.5, .2), .42, .035, WEI, 18); d.cyl(Vector3(23.4, 10.7, .2), .02, 2.6, VERZ, 5, "zinc")
	_bx(b, 30.4, 31.2, 7.4, 11.0, -2.4, -1.6, Color(.60, .30, .23), "brick"); _bx(b, 30.3, 31.3, 11.0, 11.12, -2.5, -1.5, BET)
## Merkurstueble: Anbau aus Holz, Glasdach ueber der Terrasse
static func _gast(n: Node3D) -> void:
	var t := _bt(); var b := MB.new(); var d := MB.new(); b.xf = t; d.xf = t; var hb := Color(.36, .22, .14); var rd := Color(.50, .27, .20)
	_bx(b, 33.6, 35.6, -2.0, 3.0, -.2, 3.7, BEI, "plaster"); _bx(b, 33.4, 35.8, 3.0, 3.15, -.5, 4.0, rd, "zinc")
	b.xf = _sd(t, 35.55, -8.05, 35.55, 11.1); _wand(b, 0, 19.15, -.4, 2.9, [[3.0, 1.0, 1.1, 1.2, false], [14.6, .9, 1.2, 1.4, false], [17.0, .9, 1.2, 1.4, false]], hb, "wood")
	b.xf = _sd(t, 35.55, 11.1, 43.85, 11.3); _wand(b, 0, 8.3, -.4, 2.9, [[1.5, .9, 1.5, 1.5, false], [4.0, .05, 1.1, 2.2, false], [6.6, .9, 1.5, 1.5, false]], hb, "wood")
	b.xf = _sd(t, 43.85, 11.3, 43.85, -8.0); _wand(b, 0, 19.3, -.4, 2.9, [[16.0, 1.0, 1.0, 1.2, false]], hb, "wood"); b.xf = _sd(t, 43.85, -8.0, 35.55, -8.05); _wand(b, 0, 8.3, -.4, 2.9, [[2.2, 1.2, .9, 1.0, false], [6.0, 1.2, .9, 1.0, false]], hb, "wood")
	b.xf = _sd(t, 43.8, 9.8, 48.3, 9.8); _wand(b, 0, 4.5, -.4, 2.6, [[2.2, 1.1, .9, 1.0, false]], BEI); b.xf = _sd(t, 48.3, 9.8, 48.3, -.15); _wand(b, 0, 9.95, -.4, 2.6, [[2.5, 1.4, .7, .7, false], [7.0, 1.4, .7, .7, false]], BEI); b.xf = _sd(t, 48.3, -.15, 43.8, -.15); _wand(b, 0, 4.5, -.4, 2.6, [], BEI); b.xf = t
	_walm(b, 34.8, 44.6, -8.8, 12.0, 3.0, 2.7, 39.7, 39.7, 1.6, rd, rd.lightened(.1), hb); b.quad(Vector3(43.5, 3.1, 10.4), Vector3(48.9, 2.6, 10.4), Vector3(48.9, 2.6, -.75), Vector3(43.5, 3.1, -.75), rd, "zinc"); b.quad(Vector3(48.9, 2.55, 10.4), Vector3(43.5, 2.9, 10.4), Vector3(43.5, 2.9, -.75), Vector3(48.9, 2.55, -.75), hb); _bx(b, 48.2, 48.4, 2.5, 2.62, -.4, 10.1, rd)
	# Stahl-Glas-Vordach
	for i in 7:
		var x := 24.2 + i * 1.5; d.rod(Vector3(x, 3.2, 7.25), Vector3(x, 2.5, 10.4), .035, VERZ, 5, "zinc")
		if i % 2 == 0: d.rod(Vector3(x, -.1, 10.3), Vector3(x, 2.5, 10.3), .045, VERZ, 6, "zinc")
	d.rod(Vector3(24.0, 2.5, 10.4), Vector3(33.4, 2.5, 10.4), .05, VERZ, 6, "zinc"); d.quad(Vector3(24.0, 2.56, 10.6), Vector3(33.4, 2.56, 10.6), Vector3(33.4, 3.27, 7.25), Vector3(24.0, 3.27, 7.25), Color(.75, .85, .85), "glass")
	_add(n, b, 900); _add(n, d, 260, false)
	var l := Sites.sign_(n, Vector3.ZERO, "MERKURSTÜBLE", .34, Color(.20, .13, .08), 0, false); l.transform = _sd(t, 35.55, 11.1, 43.85, 11.3) * Transform3D(Basis(), Vector3(4.1, 2.58, .05)); l.visibility_range_end = 120
static func _garnitur_mb() -> MB:
	var b := MB.new(); var h := Color(.42, .23, .13)
	for i in 3: b.box(Vector3(0, .74, -.24 + i * .24), Vector3(1.9, .035, .22), h, "std")
	for s: float in [-1.0, 1.0]:
		for i in 2: b.box(Vector3(0, .45, s * (.62 + i * .16)), Vector3(1.9, .03, .14), h); b.box(Vector3(0, .66 + i * .16, s * (.86 + i * .03)), Vector3(1.9, .12, .025), h)
		for x: float in [-.75, .75]: b.box(Vector3(x, .22, s * .72), Vector3(.04, .45, .28), EIS); b.box(Vector3(x, .65, s * .86), Vector3(.03, .45, .03), EIS); b.box(Vector3(x, .37, s * .2), Vector3(.04, .73, .04), EIS)
	return b
static func _schirm_mb(c: Color) -> MB:
	var b := MB.new(); b.cyl(Vector3.ZERO, .35, .10, Color(.5, .5, .5), 12); b.cyl(Vector3.ZERO, .035, 2.95, VERZ, 7, "zinc"); var r := 2.0
	for i in 4:
		var a := PI / 4 + PI / 2 * i; var e := a + PI / 2; var p := Vector3(cos(a) * r, 2.35, sin(a) * r); var q := Vector3(cos(e) * r, 2.35, sin(e) * r); b.tri(q, p, Vector3(0, 2.98, 0), c, "two"); b.quad(q - Vector3(0, .2, 0), p - Vector3(0, .2, 0), p, q, c.darkened(.08), "two")
	return b
static func _kuebel_mb() -> MB:
	var b := MB.new(); b.lathe(Vector3.ZERO, [Vector2(0, 0), Vector2(.20, 0), Vector2(.27, .48), Vector2(.23, .48), Vector2(0, .42)], Color(.28, .29, .31), 12)
	for i in 3: b.ball(Vector3(sin(i * 2.1) * .12, .72 + i * .13, cos(i * 2.1) * .12), .30 - i * .04, Color(.15, .27, .10).lightened(i * .05), 8, "std", Vector3(1, .9, 1))
	return b
## Aussichtsterrasse mit Stuetzmauer, Gelaender und Weg zum Merkurturm
static func _terrasse(n: Node3D) -> void:
	var t := _bt(); var b := MB.new(); var e := MB.new(); b.xf = t; e.xf = t; var KI := Color(.66, .57, .49); var X0 := 12.95; var X1 := 26.5; var Z0 := 10.3; var Z1 := 22.0
	_bx(b, X0, X1, -.5, -.03, Z0, Z1, KI, "stone"); _bx(b, 23.7, 33.6, -.5, -.03, 7.2, Z0, KI, "stone"); _bx(b, X0 - .4, X0, -8.0, .12, Z0 - .16, Z1 + .4, FELS, "stone"); _bx(b, X0 - .4, 21.0, -7.0, .12, Z1, Z1 + .4, FELS, "stone"); _bx(b, 21.0, X1, -3.0, -.03, Z1, Z1 + .2, FELS, "stone"); _bx(b, X1 - .2, X1 + .1, -2.5, -.03, Z0, Z1, FELS, "stone")
	# Rampe am Suedende auf das Gelaende
	var a := t * Vector3(21.2, 0, Z1 + 5.0); var c := t * Vector3(X1, 0, Z1 + 5.0); var ya := G.world.height(a.x, a.z) - BY + .03; var yc := G.world.height(c.x, c.z) - BY + .03
	b.quad(Vector3(21.2, ya, Z1 + 5.0), Vector3(X1, yc, Z1 + 5.0), Vector3(X1, -.03, Z1), Vector3(21.2, -.03, Z1), KI, "stone"); b.quad(Vector3(21.2, -4, Z1), Vector3(21.2, -4, Z1 + 5.0), Vector3(21.2, ya, Z1 + 5.0), Vector3(21.2, -.03, Z1), FELS, "stone"); b.quad(Vector3(X1, -4, Z1 + 5.0), Vector3(X1, -4, Z1), Vector3(X1, -.03, Z1), Vector3(X1, yc, Z1 + 5.0), FELS, "stone")
	var GE := Color(.33, .40, .34)
	for q: Array in [[X0 - .2, Z0 + .1, X0 - .2, Z1 + .2], [X0 - .2, Z1 + .2, 21.0, Z1 + .2]]:
		var p := Vector3(q[0], .12, q[1]); var o := Vector3(q[2], .12, q[3]); var k := roundi(p.distance_to(o) / 1.8); var f := (o - p); var u := f.normalized()
		for y: float in [.12, 1.0]: e.rod(p + Vector3(0, y, 0), o + Vector3(0, y, 0), .025, GE, 5)
		for i in k + 1: b.box(p + f * (float(i) / k) + Vector3(0, .5, 0), Vector3(.06, 1.05, .06), GE)
		for i in int(p.distance_to(o) / .13): var w := p + u * (i * .13 + .05); e.quad(w + Vector3(0, .12, 0) - u * .01, w + Vector3(0, .12, 0) + u * .01, w + Vector3(0, 1.0, 0) + u * .01, w + Vector3(0, 1.0, 0) - u * .01, GE, "two")
	# Fernrohr, Fahnenmasten, Wegweiser
	b.cyl(Vector3(14.0, -.03, 20.5), .06, 1.2, GRA, 8); b.rod(Vector3(14.35, 1.25, 20.5), Vector3(13.6, 1.32, 20.5), .10, GRA, 10, "std", .13)
	for z: float in [14.0, 18.0]: b.cyl(Vector3(13.5, -.03, z), .045, 7.5, WEI, 7, "std", .03)
	var w := t * Vector3(27.6, 0, 20.0); var o2 := Transform3D(Basis(Vector3.UP, -.55), Vector3(w.x, G.world.height(w.x, w.z), w.z)); b.xf = o2; b.cyl(Vector3(0, -.3, 0), .05, 3.0, Color(.45, .33, .22), 8); b.box(Vector3(.38, 2.45, .06), Vector3(1.15, .20, .03), Color(.93, .80, .25)); b.box(Vector3(.38, 2.18, .06), Vector3(1.15, .20, .03), Color(.93, .80, .25))
	_add(n, b, 700); _add(n, e, 140, false)
	for q: Array in [["Merkurturm  100 m", 2.45], ["Gleitschirm-Start", 2.18]]: var l := Sites.sign_(n, Vector3.ZERO, q[0], .10, Color(.05, .05, .05), 0, false); l.transform = o2 * Transform3D(Basis(), Vector3(.38, q[1], .08)); l.visibility_range_end = 40
	var T := []; var S1_ := []; var S2_ := []; var K := []
	for i in 3:
		for j in 3:
			if i == 1 and j == 0: continue
			T.append(t * Transform3D(Basis(Vector3.UP, .05 * (i - j)), Vector3(15.2 + i * 3.6, -.03, 12.9 + j * 3.2)))
	for q: Array in [[26.0, 9.0], [29.5, 9.0]]: T.append(t * Transform3D(Basis(), Vector3(q[0], -.03, q[1])))
	for q: Array in [[17.0, 14.6], [22.2, 17.8]]: S1_.append(t * Transform3D(Basis(Vector3.UP, .1), Vector3(q[0], -.03, q[1])))
	for q: Array in [[16.9, 19.3]]: S2_.append(t * Transform3D(Basis(Vector3.UP, .3), Vector3(q[0], -.03, q[1])))
	for q: Array in [[16.2, 10.9], [20.4, 10.9], [13.6, 11.0], [25.4, 11.0], [33.0, 9.6], [21.4, 21.4]]: K.append(t * Transform3D(Basis(), Vector3(q[0], -.03, q[1])))
	_mm(n, _garnitur_mb(), T, 110, true); _mm(n, _schirm_mb(Color(.92, .90, .83)), S1_, 260, true); _mm(n, _schirm_mb(Color(.10, .33, .20)), S2_, 260, true); _mm(n, _kuebel_mb(), K, 110, true)
	for q: Array in [[15.2, 12.9], [22.4, 12.9], [26.0, 9.0], [29.5, 9.0]]: Sites.act(n, t * Vector3(q[0], .6, q[1]), Vector3(2.0, 1.2, 2.0), "Merkurstüble: Hinsetzen und bestellen", func(): Story.menu())

# ---- Wagen (Holzfront, dunkler Rahmen, helles Dach). Gebaut fuer 40 % Neigung: Koerper als Parallelogramm, Boden in Stufen
const NEI := .40
static func _lot() -> Transform3D: return Transform3D(Basis(Vector3.RIGHT, atan(NEI)), Vector3.ZERO)
static func _schief() -> Transform3D: return _lot() * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, NEI, 1)), Vector3.ZERO)
## Auge des Fahrgasts am oberen oder unteren Fenster
static func auge(oben: bool) -> Vector3: return _lot() * (Vector3(-.45, 3.85, 4.15) if oben else Vector3(-.45, .48, -4.15))
static func _stirn(b: MB) -> void:
	var L := 4.6; var bz := func(x: float) -> float: return L - .16 * (x / 1.2) * (x / 1.2)
	for i in 6:
		var x := -1.2 + i * .4; var z0: float = bz.call(x); var z1: float = bz.call(x + .4)
		for q: Array in [[.34, .74, .03, GRA], [1.60, 1.70, .04, GRA], [2.66, 2.74, .03, GRA], [2.74, 2.98, .02, CRE]]:
			var o: float = q[2]; var c: Color = q[3]; var y0: float = q[0]; var y1: float = q[1]; b.quad(Vector3(x, y0, z0 + o), Vector3(x + .4, y0, z1 + o), Vector3(x + .4, y1, z1 + o), Vector3(x, y1, z0 + o), c, "paint" if y1 < 2.8 else "std"); b.quad(Vector3(x, y1, z0 + o), Vector3(x + .4, y1, z1 + o), Vector3(x + .4, y1, z1 - .08), Vector3(x, y1, z0 - .08), c); b.quad(Vector3(x + .4, y0, z1 - .06), Vector3(x, y0, z0 - .06), Vector3(x, y1, z0 - .06), Vector3(x + .4, y1, z1 - .06), c.lightened(.2))
		b.quad(Vector3(x, 1.70, z0), Vector3(x + .4, 1.70, z1), Vector3(x + .4, 2.66, z1), Vector3(x, 2.66, z0), Color(.78, .86, .86), "glass"); b.quad(Vector3(x + .4, .74, z1 - .05), Vector3(x, .74, z0 - .05), Vector3(x, 1.6, z0 - .05), Vector3(x + .4, 1.6, z1 - .05), Color(.72, .71, .67))
	for i in 15:
		var x := -1.12 + i * .16; var z: float = bz.call(x); b.box(Vector3(x, 1.17, z - .01), Vector3(.166, .86, .05), HOLZ.lightened(.06 * fposmod(i * .618, 1.0)).darkened(.08 * fposmod(i * .37, 1.0)), "std", "b")
	for s: float in [-1.0, 1.0]: b.box(Vector3(s * 1.155, 2.18, 4.43), Vector3(.09, .98, .12), GRA, "paint"); b.lathe(Vector3(s * .62, .54, 4.55), [Vector2(0, 0), Vector2(.11, 0), Vector2(.11, .10), Vector2(.09, .115), Vector2(0, .115)], Color(.40, .42, .44), 14, "metal", Basis(Vector3.RIGHT, PI / 2))
	for i in 3: b.box(Vector3(0, 2.80 + i * .055, 4.615), Vector3(1.40 - .02 * i, .03, .02), Color(.33, .34, .34))
	b.lathe(Vector3(0, 1.16, 4.58), [Vector2(0, 0), Vector2(.19, 0), Vector2(.20, .10), Vector2(.165, .13), Vector2(.15, .06), Vector2(0, .05)], Color(.50, .51, .51), 20, "metal", Basis(Vector3.RIGHT, PI / 2)); b.lathe(Vector3(0, 1.16, 4.64), [Vector2(0, 0), Vector2(.05, 0), Vector2(.03, .05), Vector2(0, .06)], Color(1, .96, .85), 10, "emit3", Basis(Vector3.RIGHT, PI / 2))
	b.box(Vector3(0, .24, 4.42), Vector3(1.9, .05, .10), DUN); b.box(Vector3(0, 1.62, 4.62), Vector3(.02, .02, .02), GRA)
static func _wagen(nr: int) -> Node3D:
	var n := AnimatableBody3D.new(); n.collision_layer = 16; n.collision_mask = 0; n.sync_to_physics = false; var b := MB.new(); var sh := _schief(); var lo := _lot()
	b.xf = sh; _stirn(b); b.xf = sh * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); _stirn(b); b.xf = sh; var tz := [-4.44, -3.05, -1.75, -.05, .05, 1.75, 3.05, 4.44]
	for s: float in [-1.0, 1.0]:
		_bx(b, s * 1.17 - .03, s * 1.17 + .03, .34, .74, -4.44, 4.44, GRA, "paint"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 2.66, 2.76, -4.44, 4.44, GRA, "paint"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 2.76, 2.98, -4.44, 4.44, CRE)
		for i in 7:
			var z0: float = tz[i]; var z1: float = tz[i + 1]
			if z1 - z0 < .2: _bx(b, s * 1.17 - .035, s * 1.17 + .035, .74, 2.66, z0, z1, GRA, "paint"); continue
			if i == 1 or i == 5:
				for q: float in [z0 + .03, (z0 + z1) * .5 - .03, (z0 + z1) * .5 + .03, z1 - .03]: _bx(b, s * 1.19 - .03, s * 1.19 + .03, .50, 2.66, q - .03, q + .03, DUN)
				_bx(b, s * 1.19 - .01, s * 1.19 + .01, .62, 2.62, z0 + .05, z1 - .05, Color(.75, .84, .84), "glass"); _bx(b, s * 1.19 - .03, s * 1.19 + .03, .50, .62, z0, z1, DUN); _bx(b, s * 1.21 - .02, s * 1.21 + .02, 1.5, 1.75, (z0 + z1) * .5 - .12, (z0 + z1) * .5 - .08, VERZ, "chrome"); continue
			var k := roundi((z1 - z0) / .17)
			for j in k: _bx(b, s * 1.17 - .03, s * 1.17 + .03, .74, 1.60, lerpf(z0, z1, float(j) / k), lerpf(z0, z1, float(j + 1) / k), HOLZ.lightened(.06 * fposmod(j * .618 + i, 1.0)))
			_bx(b, s * 1.17 - .035, s * 1.17 + .035, 1.60, 1.70, z0, z1, GRA, "paint"); _bx(b, s * 1.17 - .008, s * 1.17 + .008, 1.70, 2.66, z0, z1, Color(.78, .86, .86), "glass"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 1.70, 2.66, z0 - .035, z0 + .035, GRA, "paint"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 1.70, 2.66, z1 - .035, z1 + .035, GRA, "paint")
	# gewoelbtes Dach mit hellen Oberlichtern
	var ro := func(x: float) -> float: return 2.98 + .13 * (1.0 - (x / 1.3) * (x / 1.3))
	for i in 8:
		var x0 := -1.3 + i * .325; var x1 := x0 + .325; var y0: float = ro.call(x0); var y1: float = ro.call(x1); b.quad(Vector3(x0, y0 + .04, 4.78), Vector3(x1, y1 + .04, 4.78), Vector3(x1, y1 + .04, -4.78), Vector3(x0, y0 + .04, -4.78), CRE.lightened(.3)); b.quad(Vector3(x1, y1 - .03, 4.78), Vector3(x0, y0 - .03, 4.78), Vector3(x0, y0 - .03, -4.78), Vector3(x1, y1 - .03, -4.78), Color(.88, .87, .83))
		for s: float in [-1.0, 1.0]: b.quad(Vector3(x0, y0 - .03, s * 4.78), Vector3(x1, y1 - .03, s * 4.78), Vector3(x1, y1 + .04, s * 4.78), Vector3(x0, y0 + .04, s * 4.78), CRE, "two")
		if i in [2, 3, 4, 5]:
			for z: float in [-3.0, 0.0, 3.0]: b.quad(Vector3(x0, y0 + .055, z + .75), Vector3(x1, y1 + .055, z + .75), Vector3(x1, y1 + .055, z - .75), Vector3(x0, y0 + .055, z - .75), Color(.78, .78, .52), "dglass"); b.quad(Vector3(x1, y1 - .04, z + .6), Vector3(x0, y0 - .04, z + .6), Vector3(x0, y0 - .04, z - .6), Vector3(x1, y1 - .04, z - .6), Color(1, .97, .88), "emit")
	for s: float in [-1.0, 1.0]: _bx(b, s * 1.31 - .015, s * 1.31 + .015, 2.94, 3.03, -4.78, 4.78, CRE)
	# Rahmen, Raeder, Zange
	_bx(b, -1.14, 1.14, .30, .36, -4.4, 4.4, DUN)
	for s: float in [-1.0, 1.0]: _bx(b, s * .62 - .05, s * .62 + .05, .12, .30, -3.9, 3.9, DUN, "metal")
	b.xf = Transform3D()
	for z: float in [-3.0, 3.0]:
		b.rod(Vector3(-.75, .20, z), Vector3(.75, .20, z), .045, SCH, 7, "metal")
		for s: float in [-1.0, 1.0]: b.lathe(Vector3(s * .5 - .06, .20, z), [Vector2(0, 0), Vector2(.21, 0), Vector2(.21, .12), Vector2(0, .12)], Color(.36, .34, .32), 18, "metal", Basis(Vector3.BACK, -PI / 2))
	b.box(Vector3(0, .16, 4.3), Vector3(.34, .16, .5), Color(.32, .33, .35), "metal")
	# Stufenboden mit Baenken
	b.xf = lo
	for i in 6:
		var z := -3.75 + i * 1.5; var h := NEI * z + .62; var zz := clampf(z, -3.70, 3.70); b.box(Vector3(0, h - .04, zz), Vector3(2.24, .08, 1.5 if absf(z) < 3.0 else 1.4), Color(.33, .33, .34))
		if i > 0: b.box(Vector3(0, h - .3, z - .75), Vector3(2.24, .6, .03), Color(.60, .60, .58))
		b.box(Vector3(.0, h + .15, z + .60), Vector3(.62, .30, .28), Color(.42, .42, .43))
		if i == 5: continue
		for s: float in [-1.0, 1.0]:
			for j in 4: b.box(Vector3(s * .73, h + .45, z + .22 + j * .11), Vector3(.72, .03, .095), HOLZ.darkened(.25))
			b.box(Vector3(s * .73, h + .22, z + .52), Vector3(.70, .44, .05), Color(.60, .60, .58)); b.box(Vector3(s * .73, h + .80, z + .69), Vector3(.76, .62, .04), Color(.86, .86, .83)); b.rod(Vector3(s * 1.08, h + 1.22, z + .69), Vector3(s * .38, h + 1.22, z + .69), .02, VERZ, 6, "chrome"); b.rod(Vector3(s * .38, h + 1.22, z + .69), Vector3(s * .38, h + .1, z + .69), .02, VERZ, 6, "chrome")
	var m := b.node(false); m.visibility_range_end = 1600; n.add_child(m); var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(2.36, 2.6, 9.0); cs.shape = bs; cs.position.y = 1.6; n.add_child(cs)
	for q: float in [0.0, PI]:
		var f := sh * Transform3D(Basis(Vector3.UP, q), Vector3.ZERO)
		for e: Array in [["MerkurBergbahn", 0.0, 1.46, 4.665, .085], [str(nr), 0.0, .86, 4.665, .13], [str(nr), .82, 2.83, 4.60, .16]]: var l := Sites.sign_(n, Vector3.ZERO, e[0], e[4], Color(.13, .08, .05), 0, false); l.transform = f * Transform3D(Basis(), Vector3(e[1], e[2], e[3])); l.visibility_range_end = 70
	return n
## Zugseil auf ganzer Laenge; der Shader blendet aus, was unterhalb des Wagens liegt
static func _seil_mb(i: int) -> MB:
	var b := MB.new(); var o := .12 if i == 0 else -.12; var r := .02
	for j in 280:
		var s := -4.0 + j * 4.0; var t := s + 4.0; var x := o + (ab(s) if i == 1 else 0.0); var y := o + (ab(t) if i == 1 else 0.0)
		_band(b, s, t, [[x - r, .27], [x, .27 + r], [x + r, .27], [x, .27 - r], [x - r, .27]], [[y - r, .27], [y, .27 + r], [y + r, .27], [y, .27 - r], [y - r, .27]], [SCH])
	return b
## einfache Fernansicht je Kachel, solange dort noch nichts im Detail steht
static func _fern(k: Vector2i) -> MB:
	var b := MB.new()
	for j in 70:
		var s := j * 16.0
		if kachel(gl(s + 8.0)) != k or (s > 595.0 and s < 636.0): continue
		_band(b, s, minf(s + 16.0, 1112.0), [[ab(s) - 1.9, -.6], [ab(s) - 1.2, .7], [1.2, .7], [2.4, -.6]], [[ab(s + 16.0) - 1.9, -.6], [ab(s + 16.0) - 1.2, .7], [1.2, .7], [2.4, -.6]], [FELS, BET.darkened(.15), FELS])
	if k == Vector2i(3, -1):
		b.xf = _tt(); _bx(b, -20.8, 1.8, -1, 5.9, -3.6, 3.6, BEI); _bx(b, -15.6, -5.4, -1, 3.4, 3.6, 9.5, BEI); _bx(b, -19.2, -8.5, -1, 3.4, -7.0, -3.6, BEI); b.quad(Vector3(-21.3, 5.9, 4.1), Vector3(2.4, 5.9, 4.1), Vector3(2.4, 10.6, 0), Vector3(-21.3, 10.6, 0), DACH); b.quad(Vector3(2.4, 5.9, -4.1), Vector3(-21.3, 5.9, -4.1), Vector3(-21.3, 10.6, 0), Vector3(2.4, 10.6, 0), DACH)
		b.tri(Vector3(-20.8, 5.9, -3.7), Vector3(-20.8, 5.9, 3.7), Vector3(-20.8, 10.2, 0), BEI); b.tri(Vector3(1.8, 5.9, 3.7), Vector3(1.8, 5.9, -3.7), Vector3(1.8, 10.2, 0), BEI); b.tri(Vector3(-16.2, 3.4, 10), Vector3(-4.9, 3.4, 10), Vector3(-10.5, 8.0, 2), DACH); b.tri(Vector3(-16.2, 3.4, 1.6), Vector3(-16.2, 3.4, 10), Vector3(-10.5, 8.0, 2), DACH); b.tri(Vector3(-4.9, 3.4, 10), Vector3(-4.9, 3.4, 1.6), Vector3(-10.5, 8.0, 2), DACH)
	if k == Vector2i(5, -2):
		b.xf = _bt(); _bx(b, 13.0, 33.6, -6, 3.4, -7.4, 7.2, BEI); _bx(b, 13.0, 23.7, -6, 3.4, 7.2, 10.2, BEI); _bx(b, 35.5, 48.0, -2, 3.0, -7.0, 11.0, Color(.36, .22, .14)); _bx(b, 14.6, 32.2, 3.4, 7.0, -4.6, 5.0, SLA); var P := [Vector3(13.9, 7.0, -5.4), Vector3(32.9, 7.0, -5.4), Vector3(32.9, 7.0, 5.8), Vector3(13.9, 7.0, 5.8)]; var a := Vector3(19.8, 10.8, .2); var e := Vector3(27.0, 10.8, .2)
		b.quad(P[3], P[2], e, a, DACH); b.quad(P[1], P[0], a, e, DACH); b.tri(P[0], P[3], a, DACH); b.tri(P[2], P[1], e, DACH); b.tri(Vector3(12.3, 3.5, 11), Vector3(24.3, 3.5, 11), Vector3(18.3, 8.1, 3.6), DACH); b.tri(Vector3(12.3, 3.5, 1.4), Vector3(12.3, 3.5, 11), Vector3(18.3, 8.1, 3.6), DACH); b.tri(Vector3(24.3, 3.5, 11), Vector3(24.3, 3.5, 1.4), Vector3(18.3, 8.1, 3.6), DACH)
		var y0 := _br(0.0); b.quad(Vector3(-.7, y0 + 5.0, 4), Vector3(13.1, 2.8, 4), Vector3(13.1, 2.8, -4), Vector3(-.7, y0 + 5.0, -4), VERZ); b.quad(Vector3(0, y0 - 2, 3.7), Vector3(13.1, -7, 3.7), Vector3(13.1, 2.8, 3.7), Vector3(0, y0 + 5.0, 3.7), BEI); b.quad(Vector3(13.1, -7, -3.7), Vector3(0, y0 - 2, -3.7), Vector3(0, y0 + 5.0, -3.7), Vector3(13.1, 2.8, -3.7), BEI)
	return b

# ---- Betrieb: zwei Wagen gegenlaeufig, Mitfahren wie im Linienbus
class Zug extends Node3D:
	var wag: Array[Node3D] = []
	var seil: Array[ShaderMaterial] = []
	var ton: Array[AudioStreamPlayer3D] = []
	var fern := {}
	var takt := 0.0
	var fahrt := -1        # Wagen, in dem der Spieler sitzt
	var oben := false      # Blick aus dem oberen Fenster
	var ly := 0.0
	var lp := 0.0
	var sperre := 0.0      # damit das E vom Einsteigen nicht gleich wieder aussteigt
	var hielt := true
	var gruss := false
	func _ready() -> void:
		Live.bahn = self; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; OrtBahn._mats(); OrtBahn.tafeln = OrtBahn.tafeln.filter(func(x): return is_instance_valid(x))
		var sc := Shader.new(); sc.code = OrtBahn.SEIL_SH
		for i in 2:
			var w := OrtBahn._wagen(i + 1); add_child(w); wag.append(w); ton.append(Sfx.loop3("bus", w, 5.0))
			for x: float in [-1.42, 1.42]: Sites.act(w, Vector3(x, 1.5, 0), Vector3(.55, 2.4, 8.8), "Einsteigen: Merkur-Bergbahn (%s)" % G.eur(OrtBahn.PREIS), _ein.bind(i))
			var m := ShaderMaterial.new(); m.shader = sc; var r := OrtBahn._seil_mb(i).node(false); r.material_override = m; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(r); seil.append(m)
		for k: Vector2i in OrtBahn.KACHELN:
			var f := OrtBahn._fern(k).node(false); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f); fern[k] = f
	func _process(dt: float) -> void:
		if G.world == null or G.world.region != "bb": _raus(); queue_free(); return
		var p := G.player
		if p == null or not is_instance_valid(p): return
		visible = fahrt >= 0 or Vector2(p.global_position.x - 2500.0, p.global_position.z + 480.0).length() < 3200.0
		for w in ton: w.stream_paused = not visible
		if not visible: return
		var z := OrtBahn.lage(OrtBahn.jetzt()); var s: float = z[0]; var v: float = z[1]; var halt: bool = z[2]; var rest: float = z[3]
		for i in 2:
			var q := s if i == 0 else OrtBahn.S0 + OrtBahn.S1 - s; wag[i].global_transform = OrtBahn.lager(q, i); seil[i].set_shader_parameter("s0", q + 4.3)
			ton[i].pitch_scale = 1.25 + absf(v) * .07; ton[i].volume_db = -60.0 if halt else -15.0
		takt -= dt
		if takt <= 0.0: takt = .5; _anzeige(halt, rest)
		if fahrt >= 0: _mit(dt, s if fahrt == 0 else OrtBahn.S0 + OrtBahn.S1 - s, v if fahrt == 0 else -v, halt)
	func _anzeige(halt: bool, rest: float) -> void:
		var tx := "Abfahrt in %d s" % ceili(rest) if halt else "nächste Abfahrt  %d:%02d" % [int(rest) / 60, int(rest) % 60]
		for i in range(OrtBahn.tafeln.size() - 1, -1, -1):
			if is_instance_valid(OrtBahn.tafeln[i]): OrtBahn.tafeln[i].text = tx
			else: OrtBahn.tafeln.remove_at(i)
		for k: Vector2i in fern:
			var c: World.Chunk = G.world.chunks.get(k); fern[k].visible = c == null or not c.near
	func _ein(i: int) -> void:
		var p := G.player; var z := OrtBahn.lage(OrtBahn.jetzt())
		if p.mode != "walk" or fahrt >= 0: return
		if not z[2]: G.toast.emit("Einsteigen geht nur in den Stationen"); return
		if not G.pay(OrtBahn.PREIS, "Merkur-Bergbahn"): return
		var s: float = z[0] if i == 0 else OrtBahn.S0 + OrtBahn.S1 - float(z[0]); fahrt = i; oben = s < 555.0; ly = 0.0; lp = .12 if oben else -.12; sperre = .6; hielt = true; gruss = false; p.mode = "off"; p.visible = false; p.col.disabled = true; G.ui.set_focus(""); Sfx.play("door")
		G.toast.emit("Merkur-Bergbahn %s, Abfahrt in %d Sekunden. Aussteigen mit E, wenn der Wagen hält." % ["zum Gipfel" if oben else "ins Tal", ceili(float(z[3]))])
	func _mit(dt: float, s: float, v: float, halt: bool) -> void:
		var p := G.player; sperre -= dt
		if p.mode != "off": fahrt = -1; return   # etwas anderes hat den Spieler uebernommen
		var w := wag[fahrt]; p.global_position = w.global_position; var d := w.global_basis.z; var yaw := atan2(d.x, d.z) + (PI if oben else 0.0)
		p.cam.global_transform = Transform3D(Basis(Vector3.UP, yaw + ly) * Basis(Vector3.RIGHT, lp), w.global_transform * OrtBahn.auge(oben)); p.cam.fov = lerpf(p.cam.fov, 78.0, minf(1.0, dt * 4.0))
		if not halt and not gruss and absf(s - (OrtBahn.S0 + OrtBahn.S1) * .5) < 40.0: gruss = true; G.toast.emit("Ausweiche: hier kommt der andere Wagen entgegen")
		if halt and not hielt: G.toast.emit("%s   (E: aussteigen)" % ("Merkur-Bergstation, 657 m" if s > 555.0 else "Talstation Bahnhof Merkurwald")); Sfx.play("door"); gruss = false
		if not halt and hielt: oben = v > 0.0; lp = .12 if oben else -.12; ly = 0.0
		hielt = halt
		if sperre < 0.0 and Input.is_action_just_pressed("use") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if halt: _raus()
			else: G.toast.emit("Der Wagen hält erst an der %s" % ("Bergstation" if v > 0.0 else "Talstation"))
	func _unhandled_input(e: InputEvent) -> void:
		if fahrt >= 0 and e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: ly = wrapf(ly - e.relative.x * G.cfg.sens, -PI, PI); lp = clampf(lp - e.relative.y * G.cfg.sens * (-1 if G.cfg.invert else 1), -1.2, 1.2)
	func _raus() -> void:
		if fahrt < 0: return
		var w := wag[fahrt]; fahrt = -1; var p := G.player
		if p == null or not is_instance_valid(p) or p.mode != "off": return
		var s := OrtBahn.nah(w.global_position.x, w.global_position.z); var q := OrtBahn.at(s, 2.35); q.y = OrtBahn.st(s) + .25; var d := w.global_basis.z; Sfx.play("door"); p.leave(q); p.rotation.y = atan2(d.x, d.z) + (0.0 if s > 555.0 else PI); p.pitch = 0.0
