class_name OrtBahn
## Merkur-Bergbahn (Standseilbahn, 1000 mm, 23 bis 54 %): Strecke, Abtsche Ausweiche, Tunnel, Bruecken,
## Talstation "Bahnhof Merkurwald", Bergstation, Merkurstueble und zwei fahrende Wagen zum Mitfahren.
## Nach freien Fotos (Wikimedia Commons, Quellen: orte/quellen_bahn.txt), Verlauf und Umrisse aus OSM.
const HIDE := [601774243, 1486899625, 138999095, 799044065]
const KACHELN := [Vector2i(3, -1), Vector2i(4, -1), Vector2i(4, -2), Vector2i(5, -2)]
## Gleisachse alle 8 m ab s = -24: x, y (Oberkante Betonplatte), z. Aus der Kartenhoehe geglaettet
const PROFIL := [@@PROFIL@@]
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
static func jetzt() -> float: return Time.get_ticks_msec() * .001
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
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	if k == Vector2i(3, -1): _talplatz(n)
	if k == Vector2i(5, -2): _gast(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	if k == Vector2i(4, -2): _tunnel(n); _bruecke(n, 557.0, 3.4, -7.6, 3.5)
	if k == Vector2i(5, -2): _bruecke(n, 955.0, 4.0, -3.2, 3.5); _bruecke(n, 1012.0, 4.4, -3.2, 3.5); _terrasse(n)
	for i in 36:
		if kachel(gl(minf(11.0 + i * 32.0, 1116.0))) != k: continue
		_strecke(n, i)
		await Engine.get_main_loop().process_frame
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
	var bi := c.node.get_node_or_null("bill") as MultiMeshInstance3D
	if bi and bi.multimesh:
		var b := bi.multimesh.buffer; var treffer := false
		for i in range(0, b.size() - 15, 16):
			if b[i] != 0.0 and _weg_da(b[i + 3], b[i + 11]): b[i] = 0.0; b[i + 5] = 0.0; b[i + 10] = 0.0; treffer = true
		if treffer: bi.multimesh.buffer = b
	c.trees = _ohne(c.trees)
	for q: Variant in c.cells.keys():
		if q is Vector2i: c.cells[q] = _ohne(c.cells[q])
## Oeffnung im Gelaende fuer den Tunnel (gleiches Verfahren wie bei den Strassentunneln)
static func _tunnelloch(k: Vector2i) -> void:
	if not k in [Vector2i(4, -2), Vector2i(5, -2)]: return
	var c: World.Chunk = G.world.chunks.get(k)
	if c == null or c.ter == null: return
	var a := gl(606.5); var b := gl(640.0); var u := (b - a); u.y = 0.0; u = u.normalized(); var m: ShaderMaterial = c.ter.material_override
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
	var a := -5.0 + i * 32.0; var e := minf(a + 32.0, 1116.0); var b := MB.new(); var r := MB.new(); var k := roundi((e - a) / 2.0); var tun := func(x: float) -> bool: return x > 602.0 and x < 644.0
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
	var g := gl(s); var u := gl(s + 1.0) - gl(s - 1.0); u.y = 0.0; u = u.normalized(); var y := gl(s + w * .5 + .3).y + 3.45; var top := y + .42; var b := MB.new(); var e := MB.new(); var t := Transform3D(Basis(rt(s), Vector3.UP, -u), Vector3(g.x, 0, g.z)); b.xf = t; e.xf = t; var h := w * .5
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
	for i in 9:
		var s := lerpf(612.0, s1 - .3, i / 8.0); var p := gl(s); var y := maxf(G.world.height(p.x, p.z) + .22, p.y + 4.95); P.append([s, y - p.y])
	for i in 8:
		var s: float = P[i][0]; var t: float = P[i + 1][0]; var y: float = P[i][1]; var z: float = P[i + 1][1]; _band(b, s, t, [[-3.7, y - 2.5], [-3.5, y - .12], [-2.6, y], [2.6, y], [3.5, y - .12], [3.7, y - 2.5]], [[-3.7, z - 2.5], [-3.5, z - .12], [-2.6, z], [2.6, z], [3.5, z - .12], [3.7, z - 2.5]], [MOOS, MOOS, Color(.52, .45, .36), MOOS, MOOS], "stone")
	_add(n, b, 700)
	for s: float in [612.0, 622.0, 632.0]: Sites.lamp(n, at(s, 1.2, 3.4), .7, 7.0, Color(1, .86, .62))
