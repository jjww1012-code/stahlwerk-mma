class_name OrtLeo
## Leopoldsplatz: Haus Victoria, gelbes Eckhaus (Luisenstr. 2), Belag, Brunnen, Cafe, Skulptur, Laternen
## Nach freien Fotos (Wikimedia Commons, Quellen: orte/quellen_leo.txt), Umrisse und Standorte aus OSM
const HIDE := [264219401, 264678084]
const ED := Vector2(.9017, -.4321)      # Richtung Sophienstrasse
const EN := Vector2(.4321, .9017)       # quer dazu, nach Suedosten
const Y0 := 161.95; const F1 := 166.95; const F2 := 170.65; const F3 := 174.35; const EV := 177.75; const RT := 180.55
const CREAM := Color(.925, .885, .79); const PINK := Color(.85, .74, .67); const RED := Color(.42, .235, .19); const BLK := Color(.055, .055, .06); const IRON := Color(.06, .065, .07); const SLATE := Color(.255, .27, .295); const GRN := Color(.14, .33, .25); const WHT := Color(.93, .93, .91); const GLS := Color(.17, .20, .23)
const YEL := Color(.93, .82, .58); const YTR := Color(.89, .77, .54); const TRAV := Color(.72, .60, .46); const MARM := Color(.83, .82, .79); const RATT := Color(.74, .54, .31)
static var _hc := {}
static func _g(i: float, j: float) -> float:
	var k := Vector2i(int(i), int(j))
	if not _hc.has(k): _hc[k] = G.world.height(i, j)
	return _hc[k]
## Gelaendehoehe genau wie das gezeichnete Dreiecksnetz (4-m-Raster, Diagonale wie World._grid)
static func hy(x: float, z: float) -> float:
	var i := floorf(x / 4.0) * 4.0; var j := floorf(z / 4.0) * 4.0; var u := (x - i) / 4.0; var v := (z - j) / 4.0; var b := _g(i + 4, j); var c := _g(i, j + 4)
	if u + v <= 1.0:
		var a := _g(i, j); return a + (b - a) * u + (c - a) * v
	var d := _g(i + 4, j + 4); return d + (c - d) * (1.0 - u) + (b - d) * (1.0 - v)
static func _side(a: Vector2, c: Vector2, y := 0.0) -> Transform3D:
	var d := (c - a).normalized(); return Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, y, a.y))
static func _lp(i: float, f: float) -> Vector2: return Vector2(156.0, -181.0) + ED * i + EN * f

static func build(S: Sites, n: Node3D) -> void:
	_hc = {}; _mats()
	_victoria(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_gelb(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_belag(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_brunnen(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_cafe(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_moebel(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return

# ---- Materialien
static func _mats() -> void:
	if MB.mats.has("leo_gl"): return
	var nz: Texture2D = World.load_tex("res://assets/noise.png")
	var a := Shader.new(); a.code = GL_SH; var m := ShaderMaterial.new(); m.shader = a; MB.mats["leo_gl"] = m
	var b := Shader.new(); b.code = PV_SH; var p := ShaderMaterial.new(); p.shader = b; p.set_shader_parameter("nz", nz); MB.mats["leo_pv"] = p
# Glas: alpha < .5 Wohnfenster (Zufallszahl), .5-.79 Schaufenster, ab .8 Laterne
const GL_SH := """shader_type spatial;
global uniform float night;
varying vec3 p;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h1(float a){ return fract(sin(a * 12.9898 + 4.1) * 43758.5453); }
void fragment(){
	float k = COLOR.a; vec3 c = COLOR.rgb * COLOR.rgb; vec3 e = vec3(0.0); float r = 0.05; float m = 0.3;
	if (k < 0.5) {
		float id = floor(k * 255.0 + 0.5); float on = step(0.52, h1(id)); float ed = min(UV.x, 1.0 - UV.x);
		float cu = smoothstep(0.25, 0.19, ed) * step(0.35, h1(id + 31.0));
		c = mix(c * (0.7 + 0.5 * UV.y), vec3(0.45, 0.43, 0.38) * (0.8 + 0.2 * sin(UV.x * 95.0)), cu * 0.5); m *= 1.0 - cu;
		e = vec3(1.0, 0.70, 0.38) * on * night * (0.5 + 0.35 * cu + 0.4 * (1.0 - UV.y));
	} else if (k < 0.8) {
		float gx = p.x * 1.3 + p.z * 1.1; float fg = fract(gx); float id = h1(floor(gx));
		float fig = smoothstep(0.17, 0.12, abs(fg - 0.5) * (0.8 + 0.7 * UV.y)) * smoothstep(0.25, 0.32, UV.y) * step(0.45, id);
		vec3 dc = mix(vec3(0.42, 0.33, 0.23), vec3(0.20, 0.15, 0.11), UV.y); dc = mix(dc, mix(vec3(0.55, 0.52, 0.48), vec3(0.10, 0.12, 0.20), step(0.7, id)), fig);
		c = mix(c, dc * 0.55, 0.75); e = dc * (0.10 + 1.9 * night) * vec3(1.0, 0.9, 0.75); m = 0.1; r = 0.08;
	} else { c = vec3(0.75, 0.72, 0.62); e = vec3(1.0, 0.80, 0.52) * (0.05 + 5.0 * night); m = 0.0; r = 0.25; }
	ALBEDO = c; ROUGHNESS = r; METALLIC = m; SPECULAR = 0.8; EMISSION = e;
}"""
# Betonplatten: grosse helle, mittlere und dunkle Felder laengs der Sophienstrasse
const PV_SH := """shader_type spatial;
global uniform float wet; uniform sampler2D nz : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 p;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; TANGENT = vec3(1.0, 0.0, 0.0); BINORMAL = vec3(0.0, 0.0, 1.0); }
float h2(vec2 a){ return fract(sin(dot(a, vec2(127.1, 311.7))) * 43758.5453); }
void fragment(){
	vec2 u = vec2(dot(p.xz, vec2(0.9017, -0.4321)), dot(p.xz, vec2(0.4321, 0.9017))); vec2 fs = vec2(4.6, 3.3); vec2 q = u / fs; float row = floor(q.y); q.x += 0.35 * mod(row, 3.0);
	vec2 id = vec2(floor(q.x), row); vec2 f = fract(q); float aa = clamp(fwidth(u.x) + fwidth(u.y), 0.002, 2.0); float h = h2(id); float ch = mod(id.x + id.y, 2.0);
	vec3 li = vec3(0.345, 0.325, 0.290), mi = vec3(0.205, 0.203, 0.198), dk = vec3(0.128, 0.132, 0.137);
	vec3 c = ch < 0.5 ? (h > 0.28 ? li : mi) : (h > 0.25 ? dk : mi); c *= 0.93 + 0.14 * h2(id + 7.3);
	vec2 e = min(f, 1.0 - f) * fs; float half_x = abs(f.x - 0.5) * fs.x; float j = min(min(e.x, e.y), half_x); float ln = 1.0 - smoothstep(0.006, 0.012 + aa * 0.6, j); c *= 1.0 - 0.55 * ln * clamp(0.03 / aa, 0.0, 1.0);
	vec4 n1 = texture(nz, p.xz * 0.045), n2 = texture(nz, p.xz * 0.31), n3 = texture(nz, p.xz * 1.9); c *= 0.80 + 0.24 * n1.r + 0.12 * n2.g + 0.08 * n3.r; c *= 1.0 - 0.18 * smoothstep(0.62, 0.74, n2.r);
	float pud = smoothstep(0.58, 0.68, n1.r) * wet; c *= mix(1.0, 0.55, wet);
	ALBEDO = c; ROUGHNESS = mix(mix(0.80, 0.34, wet), 0.05, pud); SPECULAR = 0.35; NORMAL_MAP = vec3(mix(vec2(0.5), n3.ba, 0.35 * (1.0 - pud)), 1.0); NORMAL_MAP_DEPTH = 0.35;
}"""

# ---- kleine Bauteile
static func _add(n: Node3D, b: MB, far: float, shadow := true) -> MeshInstance3D:
	var m := b.node(); m.visibility_range_end = far
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m); return m
static func _mm(n: Node3D, b: MB, xs: Array, far: float, shadow := true) -> void:
	if xs.is_empty(): return
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = b.mesh(); m.instance_count = xs.size()
	for i in xs.size():
		var t: Transform3D = xs[i]; m.set_instance_transform(i, t)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.visibility_range_end = far
	if not shadow: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
static func _fq(b: MB, x0: float, y0: float, x1: float, y1: float, z: float, c: Color, m := "std") -> void: b.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), c, m)
static func _rid(x: float, y: float, s: float) -> float: return fposmod(sin(x * 12.7 + y * 7.31 + s) * 4375.85, 1.0) * .47 + .005
## Fenster mit Laibung, Glas, weissem Rahmen und Steinrahmung. bl = Rollladen (0..1), sill = Brustgesims
static func _win(b: MB, t: MB, x: float, y: float, w: float, h: float, tc: Color, bl := 0.0, sill := true, head := true) -> void:
	var a := x - w * .5; var e := x + w * .5; var g := y + h; var r := .18; var rc := tc.darkened(.12); var f := .07
	b.quad(Vector3(a, y, 0), Vector3(a, y, -r), Vector3(a, g, -r), Vector3(a, g, 0), rc, "plaster"); b.quad(Vector3(e, y, -r), Vector3(e, y, 0), Vector3(e, g, 0), Vector3(e, g, -r), rc, "plaster")
	b.quad(Vector3(a, g, -r), Vector3(e, g, -r), Vector3(e, g, 0), Vector3(a, g, 0), rc, "plaster"); b.quad(Vector3(a, y, 0), Vector3(e, y, 0), Vector3(e, y, -r), Vector3(a, y, -r), rc, "plaster")
	var gc := GLS; gc.a = _rid(x, y, b.xf.origin.x + b.xf.origin.z); _fq(b, a, y, e, g, -r + .02, gc, "leo_gl")
	if bl > 0.0: _fq(b, a + f, g - h * bl, e - f, g, -r + .035, Color(.86, .85, .81))
	var z := -r + .05; _fq(b, a, y, a + f, g, z, WHT); _fq(b, e - f, y, e, g, z, WHT); _fq(b, a + f, y, e - f, y + f * 1.6, z, WHT); _fq(b, a + f, g - f, e - f, g, z, WHT)
	if bl < .9: _fq(b, x - .05, y + f, x + .05, g - f, z + .004, WHT); _fq(b, a + f, y + h * .73, e - f, y + h * .73 + .06, z + .002, WHT)
	for s: float in [-1.0, 1.0]: t.box(Vector3(x + s * (w * .5 + .08), y + h * .5, .03), Vector3(.16, h, .06), tc, "plaster", "bd")
	t.box(Vector3(x, g + .10, .035), Vector3(w + .36, .20, .07), tc, "plaster", "b")
	if head: t.box(Vector3(x, g + .26, .08), Vector3(w + .50, .10, .16), tc.lightened(.06), "plaster", "b")
	if sill: t.box(Vector3(x, y - .06, .06), Vector3(w + .36, .12, .14), tc, "plaster", "b")
## Wand mit Oeffnungen; ops: [x, y, w, h, Rollladen, Brustgesims, Verdachung]
static func _face(b: MB, t: MB, x0: float, x1: float, y0: float, y1: float, ops: Array, wc: Color, tc: Color) -> void:
	var ho := []
	for o: Array in ops:
		var x: float = o[0]; var y: float = o[1]; var w: float = o[2]; var h: float = o[3]; ho.append([x - w * .5, x + w * .5, y, y + h])
	Furn.wall(b, x0, x1, y0, y1, 0, 1, ho, wc, "plaster")
	for o: Array in ops:
		var bl: float = o[4]; var si: bool = o[5]; var hd: bool = o[6]; _win(b, t, o[0], o[1], o[2], o[3], tc, bl, si, hd)
## Gitterfeld .5 x 1 m, wird aneinandergereiht
static func _gitter() -> MB:
	var b := MB.new(); b.box(Vector3(.25, 1.0, 0), Vector3(.5, .045, .05), IRON, "two"); b.box(Vector3(.25, .10, 0), Vector3(.5, .03, .03), IRON, "two", "lr"); b.box(Vector3(.25, .80, 0), Vector3(.5, .02, .02), IRON, "two", "lr")
	for x: float in [.0, .25]: b.box(Vector3(x, .5, 0), Vector3(.018, .98, .018), IRON, "two", "td")
	for q: Array in [[.125, .45, .105, 8], [.375, .45, .105, 8], [.125, .90, .07, 6], [.375, .90, .07, 6], [.125, .235, .09, 6], [.375, .235, .09, 6]]:
		var k: int = q[3]; var R: float = q[2]; var c := Vector3(q[0], q[1], 0)
		for i in k:
			var a := TAU * i / k; var e := TAU * (i + 1) / k; var p := Vector3(cos(a), sin(a), 0); var u := Vector3(cos(e), sin(e), 0); b.quad(c + p * (R - .018), c + p * R, c + u * R, c + u * (R - .018), IRON, "two")
	return b
static func _rail(R: Array, X: Transform3D, p: Vector3, q: Vector3) -> void:
	var l := p.distance_to(q); var k := maxi(1, roundi(l / .55)); var d := (q - p) / l; var s := l / k
	for i in k: R.append(X * Transform3D(Basis(d * s / .5, Vector3.UP, d.cross(Vector3.UP)), p + d * s * i))
## Balkon mit Platte, Konsolen und Gitter (Koordinaten der Fassade)
static func _balc(t: MB, R: Array, x0: float, x1: float, y: float, dep: float, sc: Color, sides := true) -> void:
	var cx := (x0 + x1) * .5; var w := x1 - x0; t.box(Vector3(cx, y - .07, dep * .5), Vector3(w, .14, dep), sc, "plaster", "b"); t.box(Vector3(cx, y - .19, dep * .5 - .05), Vector3(w - .12, .10, dep - .1), sc.darkened(.08), "plaster", "bt")
	var k := maxi(2, roundi(w / 1.5) + 1)
	for i in k:
		var x := lerpf(x0 + .22, x1 - .22, float(i) / (k - 1)); t.box(Vector3(x, y - .36, dep * .30), Vector3(.17, .25, dep * .6), sc, "plaster", "bt"); t.box(Vector3(x, y - .58, dep * .14), Vector3(.15, .22, dep * .28), sc, "plaster", "bt")
	var z := dep - .06; _rail(R, t.xf, Vector3(x0 + .04, y, z), Vector3(x1 - .04, y, z))
	if sides: _rail(R, t.xf, Vector3(x0 + .04, y, .02), Vector3(x0 + .04, y, z)); _rail(R, t.xf, Vector3(x1 - .04, y, z), Vector3(x1 - .04, y, .02))
## gewoelbte Markise mit Zackenrand
static func _awn(t: MB, x: float, y: float, w: float, c: Color) -> void:
	var a := x - w * .5; var e := x + w * .5; var P := [Vector2(.02, 0), Vector2(.20, -.05), Vector2(.33, -.19), Vector2(.38, -.40)]
	for i in 3:
		var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]; t.quad(Vector3(a, q.y, q.x) + Vector3(0, y, 0), Vector3(e, q.y, q.x) + Vector3(0, y, 0), Vector3(e, p.y, p.x) + Vector3(0, y, 0), Vector3(a, p.y, p.x) + Vector3(0, y, 0), c, "two")
		t.tri(Vector3(a, y - .40, .02), Vector3(a, y + q.y, q.x), Vector3(a, y + p.y, p.x), c.darkened(.1), "two"); t.tri(Vector3(e, y - .40, .02), Vector3(e, y + p.y, p.x), Vector3(e, y + q.y, q.x), c.darkened(.1), "two")
	for i in 5:
		var u := lerpf(a, e, i / 5.0); var v := lerpf(a, e, (i + 1) / 5.0); t.tri(Vector3(u, y - .40, .38), Vector3((u + v) * .5, y - .50, .385), Vector3(v, y - .40, .38), c.lightened(.08), "two")
## schraege Stoffmarkise vor Laeden
static func _mark(t: MB, x0: float, x1: float, y: float, dep: float, c: Color) -> void:
	var d := dep * .42; t.quad(Vector3(x0, y - d, dep), Vector3(x1, y - d, dep), Vector3(x1, y, .02), Vector3(x0, y, .02), c, "two"); t.quad(Vector3(x0, y - d - .22, dep), Vector3(x1, y - d - .22, dep), Vector3(x1, y - d, dep), Vector3(x0, y - d, dep), c.darkened(.08), "two")
	for x: float in [x0, x1]: t.rod(Vector3(x, y - .8, .03), Vector3(x, y - d, dep), .015, IRON, 4, "metal")
## Kranzgesims mit Fries und Zahnschnitt
static func _kranz(b: MB, t: MB, x0: float, x1: float, y: float, c: Color, rich := true) -> void:
	var cx := (x0 + x1) * .5; var w := x1 - x0; b.box(Vector3(cx, y + .25, .02), Vector3(w, .50, .10), c, "plaster", "b"); b.box(Vector3(cx, y + .56, .22), Vector3(w, .13, .50), c.lightened(.05), "plaster", "b"); b.box(Vector3(cx, y + .66, .27), Vector3(w, .10, .62), SLATE.darkened(.25), "zinc", "b"); t.box(Vector3(cx, y - .06, .05), Vector3(w, .10, .12), c, "plaster", "b")
	var k := int(w / (.46 if rich else .9))
	for i in k: t.box(Vector3(x0 + (i + .5) * w / k, y + .38, .16), Vector3(.17, .20, .22), c.lightened(.08) if i % 2 or not rich else c.darkened(.10), "plaster", "bt")
	if not rich: return
	for i in k: _fq(t, x0 + (i + .28) * w / k, y + .05, x0 + (i + .72) * w / k, y + .22, .075, Color(.70, .44, .38), "plaster")
## Gaube mit Giebeldach
static func _gaube(b: MB, x: float, y: float, w: float, h: float, z: float, hip := false) -> void:
	var a := x - w * .5; var e := x + w * .5; b.box(Vector3(x, y + h * .5, z - .85), Vector3(w, h, 1.7), SLATE, "std", "btd"); var gc := GLS; gc.a = _rid(x, y, z + b.xf.origin.x)
	_fq(b, a + .06, y + .05, e - .06, y + h - .02, z + .012, WHT); _fq(b, a + .20, y + .20, e - .20, y + h - .14, z + .02, gc, "leo_gl"); _fq(b, x - .035, y + .2, x + .035, y + h - .14, z + .03, WHT)
	var g := y + h; var o := .14; var k := g + w * .30; var f := z + .16; var zr := z - 1.8; var rz := f - (.55 if hip else 0.0)
	b.quad(Vector3(a - o, g - .05, zr), Vector3(a - o, g - .05, f), Vector3(x, k, rz), Vector3(x, k, zr), SLATE.darkened(.15)); b.quad(Vector3(e + o, g - .05, f), Vector3(e + o, g - .05, zr), Vector3(x, k, zr), Vector3(x, k, rz), SLATE.darkened(.15)); b.tri(Vector3(a - o, g - .05, f), Vector3(e + o, g - .05, f), Vector3(x, k, rz), SLATE if hip else WHT.darkened(.1))
	b.box(Vector3(x, g - .05, z + .08), Vector3(w + o * 2, .08, .18), WHT.darkened(.12), "std", "b")
## Umriss einruecken, D je Kante (Kante i: P[i] -> P[i+1]); aussen liegt rechts der Kante (-dz, dx)
static func _ring(P: Array, D: Array) -> PackedVector2Array:
	var o := PackedVector2Array(); var k := P.size()
	for i in k:
		var a: Vector2 = P[(i + k - 1) % k]; var p: Vector2 = P[i]; var c: Vector2 = P[(i + 1) % k]; var u := (p - a).normalized(); var v := (c - p).normalized(); var du: float = D[(i + k - 1) % k]; var dv: float = D[i]
		var A := p - Vector2(-u.y, u.x) * du; var B := p - Vector2(-v.y, v.x) * dv; var x: Variant = Geometry2D.line_intersects_line(A, u, B, v)
		if x == null or absf(u.cross(v)) < .05: o.append((A + B) * .5)
		else: var h: Vector2 = x; o.append(h)
	return o
static func _flat(b: MB, P: PackedVector2Array, y: float, c: Color, m := "std") -> void:
	var t := Geometry2D.triangulate_polygon(P)
	for i in range(0, t.size(), 3): _up(b, Vector3(P[t[i]].x, y, P[t[i]].y), Vector3(P[t[i + 1]].x, y, P[t[i + 1]].y), Vector3(P[t[i + 2]].x, y, P[t[i + 2]].y), c, m)
static func _up(b: MB, p: Vector3, q: Vector3, r: Vector3, c: Color, m: String) -> void:
	if (q - p).cross(r - p).y >= 0.0: b.tri(p, q, r, c, m)
	else: b.tri(p, r, q, c, m)
## Mansarddach: st = Strassenkanten, die schraeg sind; die anderen bekommen eine glatte Wand bis oben
static func _dach(b: MB, P: Array, st: Array, y: float, top: float, ins: float, wc: Color) -> void:
	var k := P.size(); var da := []; var di := []
	for i in k: da.append(-.52 if st[i] else 0.0); di.append(ins if st[i] else 0.0)
	var O := _ring(P, da); var I := _ring(P, di); b.xf = Transform3D()
	for i in k:
		var j := (i + 1) % k
		if not st[i]:
			var p: Vector2 = P[i]; var q: Vector2 = P[j]; b.quad(Vector3(p.x, 159.0, p.y), Vector3(q.x, 159.0, q.y), Vector3(q.x, top, q.y), Vector3(p.x, top, p.y), wc, "plaster"); continue
		for s in 6:
			var f := s / 6.0; var g := (s + 1) / 6.0; var a := O[i].lerp(I[i], f); var e := O[j].lerp(I[j], f); var a2 := O[i].lerp(I[i], g); var e2 := O[j].lerp(I[j], g); var h := lerpf(y, top, f); var h2 := lerpf(y, top, g)
			b.quad(Vector3(a.x, h, a.y), Vector3(e.x, h, e.y), Vector3(e2.x, h2, e2.y), Vector3(a2.x, h2, a2.y), SLATE.lightened(.05 * (s % 2)))
	_flat(b, I, top, SLATE.darkened(.12), "zinc")
static func _kamin(b: MB, x: float, z: float, y: float, c := Color(.52, .27, .20)) -> void:
	b.box(Vector3(x, y + .7, z), Vector3(1.3, 1.6, .7), c, "brick"); b.box(Vector3(x, y + 1.55, z), Vector3(1.45, .12, .85), Color(.5, .48, .45), "stone")
	for i in 3: b.cyl(Vector3(x - .4 + i * .4, y + 1.6, z), .11, .4, Color(.55, .30, .22), 6)
## Schriftzug an einer Fassade
static func _txt(n: Node3D, X: Transform3D, p: Vector3, s: String, h: float, c: Color, serif := false, far := 160.0) -> void:
	var l := Label3D.new(); l.text = s; l.font_size = 128; l.pixel_size = h / 128.0; l.transform = X * Transform3D(Basis(), p); l.modulate = c; l.outline_size = 0; l.double_sided = false; l.shaded = true; l.visibility_range_end = far
	if serif:
		var f := SystemFont.new(); f.font_names = PackedStringArray(["Copperplate", "Times New Roman", "Georgia", "DejaVu Serif"]); f.font_weight = 700; l.font = f
	else: l.font = Kit.font(600)
	n.add_child(l)

# ---- Haus Victoria, Sophienstrasse 3
static func _victoria(n: Node3D) -> void:
	var A := Vector2(143.3, -196.6); var B := Vector2(152.7, -191.6); var C := Vector2(171.9, -200.8); var K := Vector2(157.0, -226.7); var L := Vector2(154.2, -217.7)
	var b := MB.new(); var t := MB.new(); var R := []
	# Platzfront zwischen den Erkern
	var X := _side(A, B); var W := A.distance_to(B); var m := W * .5; b.xf = X; t.xf = X
	_face(b, t, 0, W, F1, EV, [[m - 2.75, F1 + .05, 1.25, 2.75, 0.0, false, true], [m, F1 + .05, 1.35, 2.75, 0.0, false, true], [m + 2.75, F1 + .05, 1.25, 2.75, 0.0, false, true], [m - 2.75, F2 + .55, 1.15, 2.05, 0.0, true, true], [m - .62, F2 + .05, 1.0, 2.6, 0.0, false, true], [m + .62, F2 + .05, 1.0, 2.6, 0.0, false, true], [m + 2.75, F2 + .55, 1.15, 2.05, .25, true, true], [m - 2.75, F3 + .05, 1.1, 2.5, 0.0, false, false], [m, F3 + .05, 2.0, 2.5, 0.0, false, false], [m + 2.75, F3 + .05, 1.1, 2.5, 0.0, false, false]], CREAM, PINK)
	_balc(t, R, 1.25, W - 1.25, F1, 1.25, CREAM.darkened(.1), false); _balc(t, R, m - 1.75, m + 1.75, F2, 1.0, CREAM.darkened(.06)); _balc(t, R, 1.4, W - 1.4, F3, 1.0, CREAM.darkened(.06)); _kranz(b, t, .9, W - .9, EV, PINK)
	for y: float in [F2 - .32, EV - .24]: t.quad(Vector3(1.3, y - .16, .34), Vector3(W - 1.3, y - .16, .34), Vector3(W - 1.3, y, .05), Vector3(1.3, y, .05), GRN, "two")
	for x: float in [m - 2.75, m, m + 2.75]: _gaube(b, x, EV + 1.02, 1.5 if x != m else 2.3, 1.2, .22)
	for i in 4: # Buchskegel auf dem Balkon
		var x := 1.9 + i * (W - 3.8) / 3.0; t.cyl(Vector3(x, F1, .95), .19, .36, Color(.45, .28, .18), 8, "std", .24); t.lathe(Vector3(x, F1 + .36, .95), [Vector2(.12, 0), Vector2(.38, .2), Vector2(.34, .55), Vector2(.18, 1.15), Vector2(0, 1.5)], Color(.13, .25, .10), 8, "carpet")
	_txt(n, X, Vector3(m, F1 + .54, 1.27), "HAUS  VICTORIA", .82, Color(.88, .72, .30), true, 220.0)
	_eg_platz(b, t, W)
	_txt(n, X, Vector3(m, F1 - 1.22, .16), "van Laack", .42, WHT, true, 90.0)
	# Sophienstrasse, 7 Achsen
	var ls := B.distance_to(C); X = _side(B, C); b.xf = X; t.xf = X; _laengs(b, t, R, ls, 7, 1.45, 0.0, [[1, 2], [4, 5]], B, C)
	# Rueckseite zur Gernsbacher Strasse, 8 + 3 Achsen
	X = _side(L, A); b.xf = X; t.xf = X; _laengs(b, t, R, L.distance_to(A), 8, 0.0, 1.45, [[1, 2], [5, 6]], L, A)
	X = _side(K, L); b.xf = X; t.xf = X; _laengs(b, t, R, K.distance_to(L), 3, 0.0, 0.0, [[1, 1]], K, L)
	for q: Array in [[A, B, L], [B, C, A]]:
		var c: Vector2 = q[0]; var nx: Vector2 = q[1]; var pv: Vector2 = q[2]; var u := (nx - c).normalized(); var v := (c - pv).normalized(); _erker(b, t, c, (Vector2(-u.y, u.x) + Vector2(-v.y, v.x)).normalized())
	# Dach, Hofwaende, Fahne
	var P := [A, B, C, Vector2(169.0, -206.6), Vector2(170.9, -207.5), Vector2(168.1, -213.1), Vector2(164.6, -211.9), Vector2(167.7, -219.7), Vector2(168.9, -225.8), K, L]
	_dach(b, P, [true, true, false, false, false, false, false, false, false, true, true], EV + .70, RT, 1.15, CREAM.darkened(.12)); t.xf = Transform3D()
	for q: Vector2 in [Vector2(158, -203), Vector2(165, -205), Vector2(160, -214), Vector2(163, -222)]: _kamin(b, q.x, q.y, RT)
	var fp := Vector3(150.2, RT, -196.6); t.rod(fp, fp + Vector3(0, 4.6, 0), .04, WHT, 6, "std", .025); _fahne(t, fp + Vector3(0, 4.5, 0), Vector3(.62, -.15, .40), 1.5, [Color(.93, .75, .10), Color(.80, .10, .10), Color(.93, .75, .10)])
	_add(n, b, 600.0); _add(n, t, 240.0); _mm(n, _gitter(), R, 170.0, false)
	# Kollision: glatter Koerper plus Balkonplatte
	var k := MB.new(); var o := P.size()
	for i in o:
		var p: Vector2 = P[i]; var q: Vector2 = P[(i + 1) % o]; k.quad(Vector3(p.x, 158, p.y), Vector3(q.x, 158, q.y), Vector3(q.x, RT, q.y), Vector3(p.x, RT, p.y), WHT)
	_flat(k, PackedVector2Array(P), RT, WHT); k.xf = _side(A, B); k.box(Vector3(m, F1 - .1, .62), Vector3(W, .2, 1.25), WHT); k.xf = _side(B, C); k.box(Vector3(ls * .5, F1 - .1, .5), Vector3(ls, .2, 1.0), WHT); n.add_child(MB.body(k.mesh()))
## Erdgeschoss am Platz: polierter rotbrauner Stein, schwarzes Schaufenster, braune Markise
static func _eg_platz(b: MB, t: MB, W: float) -> void:
	var a := 1.75; var e := W - 1.75; var top := F1 - .62; Furn.wall(b, 0, W, 159.8, F1, 0, 1, [[a, e, 161.6, top]], RED, "leather"); b.box(Vector3((a + e) * .5, 163.9, -.42), Vector3(e - a, 5.6, .10), BLK, "leather")
	for s: float in [a, e]: b.box(Vector3(s, 163.9, -.18), Vector3(.12, 5.6, .40), BLK, "leather")
	var k := 5
	for i in k:
		var x0 := lerpf(a + .1, e - .1, float(i) / k) + .05; var x1 := lerpf(a + .1, e - .1, (i + 1.0) / k) - .05; var g := Color(.10, .10, .11, .62); _fq(b, x0, 162.35 if i != 2 else 162.12, x1, 164.75, -.35, g, "leo_gl")
	for i in 4: _fq(b, lerpf(a + .1, e - .1, i / 4.0) + .06, 165.22, lerpf(a + .1, e - .1, (i + 1) / 4.0) - .06, top - .12, -.02, Color(.10, .11, .13, .02), "leo_gl")
	b.box(Vector3((a + e) * .5, 165.02, .02), Vector3(e - a, .34, .24), BLK, "leather"); b.box(Vector3((a + e) * .5, top - .05, -.02), Vector3(e - a, .12, .14), BLK, "leather"); _mark(t, a + .1, e - .1, 164.95, 1.1, Color(.36, .20, .14))
	for x: float in [.85, W - .85]: # Plakatkaesten
		b.box(Vector3(x, 163.55, .05), Vector3(1.05, 1.75, .12), BLK, "leather"); _fq(b, x - .43, 162.78, x + .43, 164.32, .115, Color(.80, .70, .66)); _fq(b, x - .15, 162.95, x + .13, 163.85, .12, Color(.20, .24, .38)); b.ball(Vector3(x, 163.98, .10), .10, Color(.55, .38, .30), 6, "std", Vector3(1, 1.2, .3))
	t.box(Vector3(W * .5, F1 - .22, .12), Vector3(W - 2.2, .12, .24), RED.lightened(.08), "leather", "b")
## lange Fassade: na Achsen, z0/z1 = Platz fuer den Erker an den Enden, dbl = doppelte Balkone im 2. OG
static func _laengs(b: MB, t: MB, R: Array, l: float, na: int, z0: float, z1: float, dbl: Array, wa: Vector2, wb: Vector2) -> void:
	var p := (l - z0 - z1) / na; var ops := []; var xs := []
	for i in na:
		var x := z0 + (i + .5) * p; xs.append(x); var in_d := false
		for d: Array in dbl: if i >= int(d[0]) and i <= int(d[1]): in_d = true
		var h := _rid(x, 3.0, wa.x) * 2.0; var h2 := _rid(x, 9.0, wa.y) * 2.0
		ops.append([x, F1 + .05, 1.15, 2.75, 0.0, false, true]); ops.append([x, F2 + (.05 if in_d else .60), 1.15, 2.55 if in_d else 2.0, .97 if h > .72 else 0.0, not in_d, true]); ops.append([x, F3 + .05, 1.15, 2.45, .97 if h2 > .55 else .3 if h2 > .4 else 0.0, false, false])
	_face(b, t, 0, l, F1, EV, ops, CREAM, PINK.lightened(.15)); _kranz(b, t, z0 * .7, l - z1 * .7, EV, PINK); t.box(Vector3(l * .5, F2 - .14, .04), Vector3(l, .14, .10), CREAM.darkened(.06), "plaster", "b"); t.box(Vector3(l * .5, F3 - .14, .04), Vector3(l, .14, .10), CREAM.darkened(.06), "plaster", "b")
	var sc := CREAM.darkened(.08); _balc(t, R, z0 * .85, l - z1 * .85, F1, 1.0, sc, z0 == 0.0 and z1 == 0.0)
	for x: float in xs: _balc(t, R, x - .85, x + .85, F3, .85, sc); _gaube(b, x, EV + 1.02, 1.15, 1.2, .22)
	for d: Array in dbl: var u: float = xs[int(d[0])]; var v: float = xs[int(d[1])]; _balc(t, R, u - .95, v + .95, F2, .95, sc)
	t.rod(Vector3(l - .12, 162.0, .09), Vector3(l - .12, EV, .09), .055, Color(.45, .40, .36), 6, "zinc")
	# Laeden: schwarzer Stahl und Glas
	b.box(Vector3(l * .5, F1 - .42, .02), Vector3(l, .84, .16), RED.darkened(.25), "leather", "b"); _fq(b, 0, 159.0, l, F1, -.34, BLK, "leather")
	for i in na + 1:
		var x := clampf(z0 + i * p, .16, l - .16); b.box(Vector3(x, 163.1, -.12), Vector3(.32, 7.2, .46), BLK if i % 3 else RED, "leather", "btd")
	for i in na:
		var x := z0 + (i + .5) * p; var w := p - .40; var q := wa.lerp(wb, x / l); var g := hy(q.x, q.y); var dr := i % 3 == 1; var y1 := maxf(g + 2.75, 164.6)
		_fq(b, x - w * .5, g + (.06 if dr else .42), x + w * .5, y1, -.28, Color(.12, .12, .13, .52 + fposmod(i * .37, .2)), "leo_gl"); b.box(Vector3(x, g - .4, -.14), Vector3(w, 1.55 if not dr else .9, .30), BLK.lightened(.05), "stone", "b")
		b.box(Vector3(x, y1 + .14, -.10), Vector3(w, .28, .34), BLK, "leather", "b"); _fq(b, x - w * .5, y1 + .28, x + w * .5, F1 - .84, -.28, Color(.10, .11, .13, .60), "leo_gl"); t.box(Vector3(x, (g + y1) * .5, -.25), Vector3(.05, y1 - g, .06), IRON, "metal", "b")
		if i % 3 != 2: _mark(t, x - w * .5, x + w * .5, y1 + .26, 1.0, Color(.90, .88, .82))
## achteckiger Eckerker ueber drei Geschosse mit Konsole, Markisen und Haube
static func _erker(b: MB, t: MB, c: Vector2, u: Vector2) -> void:
	var r := 1.36; var ap := r * cos(PI / 8); var hw := r * sin(PI / 8); var F := [F1, F2, F3, EV]; var sc := Color(.895, .835, .765); var ax := Basis(Vector3.UP, -u.angle() + PI / 8)
	for k in range(-2, 3):
		var v := u.rotated(k * PI / 4); var X := Transform3D(Basis(Vector3(v.y, 0, -v.x), Vector3.UP, Vector3(v.x, 0, v.y)), Vector3(c.x + v.x * ap, 0, c.y + v.y * ap)); b.xf = X; t.xf = X
		for i in 3:
			var y: float = F[i]; var y1: float = F[i + 1]; var wh := y1 - y - 1.72; Furn.wall(b, -hw, hw, y, y1, 0, 1, [[-.31, .31, y + 1.0, y + 1.0 + wh]], sc, "plaster")
			var gc := GLS; gc.a = _rid(c.x + k * 3.1, y, 2.0); _fq(b, -.31, y + 1.0, .31, y + 1.0 + wh, -.10, gc, "leo_gl")
			for s: float in [-1.0, 1.0]: b.quad(Vector3(-.31 * s, y + 1.0, -.10 if s < 0 else 0.0), Vector3(-.31 * s, y + 1.0, 0.0 if s < 0 else -.10), Vector3(-.31 * s, y + 1.0 + wh, 0.0 if s < 0 else -.10), Vector3(-.31 * s, y + 1.0 + wh, -.10 if s < 0 else 0.0), sc.darkened(.15), "plaster"); _fq(b, minf(s * .31, s * .25), y + 1.0, maxf(s * .31, s * .25), y + 1.0 + wh, -.085, WHT); t.box(Vector3(s * (hw - .055), y + 1.0 + wh * .5, .03), Vector3(.10, wh + .1, .07), sc.lightened(.10), "plaster", "bd")
			_fq(b, -.25, y + 1.0, .25, y + 1.09, -.085, WHT); _fq(b, -.25, y + 1.0 + wh * .70, .25, y + 1.06 + wh * .70, -.085, WHT)
			b.box(Vector3(0, y + .08, .05), Vector3(hw * 2 + .10, .18, .16), sc.lightened(.12), "plaster", "b"); b.box(Vector3(0, y + .94, .05), Vector3(hw * 2 + .10, .12, .16), sc.lightened(.12), "plaster", "b"); t.box(Vector3(0, y + .52, .02), Vector3(hw * 1.5, .44, .06), sc.lightened(.07), "plaster", "b"); t.box(Vector3(0, y + .52, .035), Vector3(hw * .9, .20, .07), sc.darkened(.10), "plaster", "b")
			b.box(Vector3(0, y1 - .30, .03), Vector3(hw * 2 + .07, .14, .10), sc.darkened(.06), "plaster", "b"); _awn(t, 0, y + 1.0 + wh + .14, .82, GRN)
		b.box(Vector3(0, EV + .30, .01), Vector3(hw * 2 + .05, .62, .08), sc, "plaster", "b"); b.box(Vector3(0, EV + .66, .16), Vector3(hw * 2 + .28, .14, .42), sc.lightened(.10), "plaster", "b"); b.box(Vector3(0, EV + .78, .22), Vector3(hw * 2 + .36, .10, .54), SLATE.darkened(.25), "zinc", "b")
		for s in 3: t.box(Vector3((s - 1) * .32, EV + .48, .12), Vector3(.13, .20, .18), sc.lightened(.12), "plaster", "bt"); _fq(t, (s - 1) * .32 - .08, EV + .10, (s - 1) * .32 + .08, EV + .28, .06, Color(.70, .44, .38), "plaster")
	b.xf = Transform3D(); t.xf = Transform3D(); var o := Vector3(c.x, 0, c.y)
	b.lathe(o + Vector3(0, F1 - 2.55, 0), [Vector2(0, 0), Vector2(.09, .03), Vector2(.17, .22), Vector2(.13, .30), Vector2(.36, .66), Vector2(.44, .72), Vector2(.52, 1.05), Vector2(.84, 1.52), Vector2(.94, 1.60), Vector2(1.02, 1.85), Vector2(1.36, 2.28), Vector2(1.46, 2.34), Vector2(1.46, 2.56), Vector2(1.30, 2.60)], sc, 8, "plaster", ax)
	b.lathe(o + Vector3(0, EV + .82, 0), [Vector2(1.86, 0), Vector2(1.80, .06), Vector2(1.10, .62), Vector2(.34, 1.06), Vector2(.12, 1.16), Vector2(.08, 1.45), Vector2(0, 1.47)], SLATE, 8, "zinc", ax); b.ball(o + Vector3(0, EV + 2.45, 0), .22, Color(.42, .46, .48), 10, "zinc")

# ---- gelbes Eckhaus Luisenstrasse 2 mit Saeulengang und Dachterrasse
static func _gp(x: float, z: float) -> Vector2: return Vector2(106.7, -208.3) + Vector2(.8874, .4610) * x + Vector2(-.4610, .8874) * z
static func _gelb(n: Node3D) -> void:
	const G1 := 166.15; const G2 := 169.75; const G3 := 173.35; const GE := 176.75; const GT := 179.6; const XE := 28.9; const XS := 23.2; const ZN := -3.5; const ZU := -5.2; const ZB := -20.0
	var b := MB.new(); var t := MB.new(); var R := []; var U := _side(_gp(0, 0), _gp(10, 0)); var W := XE - .4
	# Obergeschosse zur Luisenstrasse: 9 Achsen, zurueckgesetzt hinter der Terrasse
	for q: Array in [[_gp(0, ZU), _gp(W, ZU), 9, [[2, 5], [6, 7]], W], [_gp(W, ZU), _gp(W, ZB), 4, [[0, 0], [2, 3]], ZU - ZB]]:
		var p: Vector2 = q[0]; var e: Vector2 = q[1]; var na: int = q[2]; var L: float = q[4]; var X := _side(p, e); b.xf = X; t.xf = X; var ops := []; var s := L / na; var grp: Array = q[3]
		for i in na:
			var x := (i + .5) * s; ops.append([x, G1 + .1, 1.35, 2.6, 0.0, false, true]); ops.append([x, G2 + .05, 1.1, 2.5, 0.0, false, true]); ops.append([x, G3 + .05, 1.1, 2.4, .97 if _rid(x, 1.0, p.x) > .4 else 0.0, false, false]); _gaube(b, x, GE + 1.02, 1.15, 1.25, .22, true)
		_face(b, t, 0, L, G1 - .6, GE, ops, YEL, YTR); _kranz(b, t, 0, L, GE, YTR, false)
		for y: float in [G2 - .22, G3 - .22]: t.box(Vector3(L * .5, y, .05), Vector3(L, .16, .12), YTR.lightened(.08), "plaster", "b")
		for f: float in [G2, G3]:
			var used := {}
			for d: Array in grp:
				var i0 := int(d[0]); var i1 := int(d[1]); _balc(t, R, (i0 + .5) * s - .95, (i1 + .5) * s + .95, f, .95, YTR)
				for i in range(i0, i1 + 1): used[i] = true
			for i in na: if not used.has(i): _balc(t, R, (i + .5) * s - .8, (i + .5) * s + .8, f, .8, YTR)
		for x: float in [.25, L - .25]: t.box(Vector3(x, (G1 + GE) * .5, .04), Vector3(.5, GE - G1, .08), YTR, "plaster", "b")
	var P := [_gp(0, ZU), _gp(W, ZU), _gp(W, ZB), _gp(0, ZB)]; _dach(b, P, [true, true, false, false], GE + .70, GT, 1.35, YEL.darkened(.12))
	for q: Vector2 in [_gp(6, -12), _gp(14, -13), _gp(22, -12)]: _kamin(b, q.x, q.y, GT)
	# Erdgeschoss: Travertin, Gebaelk mit Bruestung, Pfeiler
	b.xf = U; t.xf = U; var u0 := G1 - 1.25; var u1 := G1 + .75
	b.box(Vector3(XS * .5, (u0 + u1) * .5, -.3), Vector3(XS, u1 - u0, .6), TRAV, "stone"); b.box(Vector3(XS - .3, (u0 + u1) * .5, ZN * .5 - .15), Vector3(.6, u1 - u0, -ZN - .3), TRAV, "stone"); b.box(Vector3((XS + XE) * .5 - .3, (u0 + u1) * .5, ZN - .3), Vector3(XE - XS + .6, u1 - u0, .6), TRAV, "stone"); b.box(Vector3(XE - .3, (u0 + u1 - .5) * .5, (ZN + ZB) * .5 - .3), Vector3(.6, u1 - u0 - .5, ZN - ZB - .6), TRAV, "stone")
	b.box(Vector3(XS * .5, G1 - .12, ZU * .5), Vector3(XS - .1, .24, -ZU), Color(.55, .53, .50), "stone"); b.box(Vector3((XS + XE) * .5, G1 - .12, (ZN + ZB) * .5), Vector3(XE - XS - .1, .24, ZN - ZB - .1), Color(.62, .56, .48), "stone")
	for q: Array in [[XS * .5, .03, XS + .1, .12], [(XS + XE) * .5, ZN + .03, XE - XS + .1, .12]]: t.box(Vector3(q[0], u1 + .04, float(q[1]) - .3), Vector3(q[2], .09, .75), Color(.40, .42, .44), "zinc")
	var pil: Array = [Vector2(XE - .4, ZN - .4), Vector2(XS - .4, -.4)]
	for i in 4: pil.append(Vector2(XE - .4, ZN - .4 - (i + 1) * 4.0))
	for i in 6: pil.append(Vector2(.4 + i * 3.75, -.4))
	for q: Vector2 in pil: b.box(Vector3(q.x, 162.4, q.y), Vector3(.8, 5.2, .8), TRAV.lightened(.04), "stone", "td")
	# Laeden hinter den Pfeilern
	_fq(b, 0, 159.4, XS, u0 + .1, -.75, BLK, "leather")
	for i in 6: var x0 := .85 + i * 3.75; _fq(b, x0, 161.75, minf(x0 + 2.9, XS - .85), u0 - .1, -.7, Color(.12, .12, .13, .6), "leo_gl"); b.box(Vector3(x0 + 1.45, 161.4, -.6), Vector3(2.95, .8, .25), TRAV.darkened(.15), "stone")
	_mark(t, 1.0, 15.5, u0 + .05, 2.4, Color(.88, .85, .78))
	b.xf = _side(_gp(XS, 0), _gp(XS, ZN)); t.xf = b.xf; _fq(b, .8, 160.4, 3.5, u0 + .1, -.35, BLK, "leather"); _fq(b, .95, 161.35, 3.3, u0 - .1, -.3, Color(.12, .12, .13, .6), "leo_gl"); _txt(n, b.xf, Vector3(1.75, (u0 + u1) * .5, .03), "Lindt", .8, Color(.20, .15, .10), true, 120.0)
	b.xf = _side(_gp(XS, ZN - 2.4), _gp(XE - 2.4, ZN - 2.4)); _laden(b, XE - 2.4 - XS, u0); b.xf = _side(_gp(XE - 2.4, ZN - 2.4), _gp(XE - 2.4, ZB)); _laden(b, ZN - 2.4 - ZB, u0); b.xf = _side(_gp(XS, ZN), _gp(XS, ZN - 2.4)); _fq(b, 0, 159.4, 2.4, u0 + .1, 0, TRAV.darkened(.1), "stone")
	b.xf = _side(_gp(0, ZB), _gp(0, 0)); _fq(b, 0, 159, -ZB, G1, 0, TRAV, "stone")
	# Terrasse: Gruen, Schirm, Ranken
	t.xf = U; var g := RandomNumberGenerator.new(); g.seed = 11
	for i in 15: var x := .8 + i * 1.5; t.ball(Vector3(x, G1 + .75 + g.randf() * .25, -.95), g.randf_range(.45, .7), Color(.16, .30, .11).lightened(g.randf() * .1), 6, "carpet", Vector3(1.3, .9, .8))
	for q: Vector2 in [Vector2(9, -3), Vector2(19.5, -2.8)]: t.rod(Vector3(q.x, G1, q.y), Vector3(q.x, G1 + 2.7, q.y), .035, WHT, 6); t.lathe(Vector3(q.x, G1 + 2.2, q.y), [Vector2(1.9, 0), Vector2(.05, .6)], Color(.78, .73, .64), 8, "two")
	for q: Array in [[11.0, 2.4], [17.4, 3.2], [20.6, 3.0], [27.8, 3.1]]:
		for i in 7: t.ball(Vector3(float(q[0]) + g.randf_range(-.35, .35), G1 + float(q[1]) * i / 6.0 + .2, ZU + .12), .30, Color(.17, .32, .12), 5, "carpet", Vector3(1.1, 1.2, .5))
	for i in 5: _rail(R, U, Vector3(XS + .1 + i * 1.1, u1 - .2, ZN - .35), Vector3(XS + 1.2 + i * 1.1, u1 - .2, ZN - .35))
	_add(n, b, 600.0); _add(n, t, 240.0); _mm(n, _gitter(), R, 170.0, false)
	var k := MB.new(); k.xf = U # Kollision
	k.box(Vector3((XS - .3) * .5, 163.0, (ZB - .5) * .5), Vector3(XS - .3, 8.5, -ZB - .5), WHT); k.box(Vector3((XS + XE - 2.4) * .5, 163.0, (ZN - 2.4 + ZB) * .5), Vector3(XE - 2.4 - XS, 6.6, ZN - 2.4 - ZB), WHT); k.box(Vector3(W * .5, (u0 + GT) * .5, (ZU + ZB) * .5), Vector3(W, GT - u0, ZU - ZB), WHT); k.box(Vector3((XS + XE) * .5, (u0 + G1) * .5, (ZN + ZU) * .5), Vector3(XE - XS, G1 - u0, ZN - ZU + .1), WHT)
	for q: Vector2 in pil: k.box(Vector3(q.x, 162.4, q.y), Vector3(.8, 5.2, .8), WHT)
	n.add_child(MB.body(k.mesh()))
static func _laden(b: MB, l: float, top: float) -> void:
	_fq(b, 0, 159.4, l, top + .1, 0, TRAV.darkened(.18), "stone"); var k := maxi(1, int(l / 3.4)); var w := l / k
	for i in k: b.box(Vector3((i + .5) * w, (161.5 + top) * .5, .02), Vector3(w - .5, top - 161.7, .06), BLK, "leather", "b"); _fq(b, i * w + .35, 161.75, (i + 1) * w - .35, top - .2, .06, Color(.12, .12, .13, .6), "leo_gl")

# ---- Belag
## legt ein Vieleck genau auf das Gelaendenetz (Dreiecke der 4-m-Zellen, am Rand beschnitten)
static func _drape(b: MB, P: PackedVector2Array, off: float, c: Color, m: String) -> void:
	var lo := P[0]; var hi := P[0]
	for p in P: lo = lo.min(p); hi = hi.max(p)
	for j in range(floori(lo.y / 4.0), ceili(hi.y / 4.0)):
		for i in range(floori(lo.x / 4.0), ceili(hi.x / 4.0)):
			var x := i * 4.0; var z := j * 4.0; var a := Vector2(x, z); var u := Vector2(x + 4, z); var v := Vector2(x, z + 4); var w := Vector2(x + 4, z + 4); var ha := _g(x, z); var hu := _g(x + 4, z); var hv := _g(x, z + 4); var hw := _g(x + 4, z + 4)
			for s in 2:
				var T := PackedVector2Array([a, u, v]) if s == 0 else PackedVector2Array([u, w, v])
				for q: PackedVector2Array in Geometry2D.intersect_polygons(T, P):
					if q.size() < 3: continue
					var t := Geometry2D.triangulate_polygon(q)
					for k in range(0, t.size(), 3):
						var e: Array[Vector3] = []
						for r in 3:
							var p: Vector2 = q[t[k + r]]; var fx := (p.x - x) / 4.0; var fz := (p.y - z) / 4.0; var y := ha + (hu - ha) * fx + (hv - ha) * fz if s == 0 else hw + (hv - hw) * (1.0 - fx) + (hu - hw) * (1.0 - fz); e.append(Vector3(p.x, y + off, p.y))
						if absf((e[1] - e[0]).cross(e[2] - e[0]).y) > .0005: _up(b, e[0], e[1], e[2], c, m)
const PLATZ := [Vector2(125.7, -177.9), Vector2(119.6, -181.2), Vector2(126.4, -197.9), Vector2(127.3, -197.6), Vector2(129.1, -200.6), Vector2(133.9, -198.1), Vector2(135.4, -200.9), Vector2(145.1, -200.1), Vector2(143.3, -196.6), Vector2(152.7, -191.6), Vector2(167.3, -198.6), Vector2(170.0, -193.4), Vector2(175.5, -184.5), Vector2(161.7, -173.9), Vector2(152.7, -168.7), Vector2(153.6, -164.0), Vector2(151.8, -157.4), Vector2(150.3, -150.0), Vector2(151.4, -147.2), Vector2(150.3, -144.5), Vector2(153.0, -139.3), Vector2(140.2, -137.0), Vector2(133.6, -144.7), Vector2(128.1, -151.2), Vector2(127.0, -151.0), Vector2(123.2, -145.1), Vector2(121.0, -141.9), Vector2(107.8, -144.3), Vector2(112.7, -153.0), Vector2(110.7, -154.4), Vector2(113.6, -159.2), Vector2(111.6, -160.6), Vector2(117.5, -169.0), Vector2(118.8, -168.3), Vector2(120.4, -171.1), Vector2(121.5, -170.6)]
const CAFE := [Vector2(170.4, -192.3), Vector2(154.6, -184.6), Vector2(153.8, -184.0), Vector2(153.2, -183.2), Vector2(152.8, -182.3), Vector2(152.7, -181.4), Vector2(152.8, -180.4), Vector2(153.1, -179.5), Vector2(153.6, -178.9), Vector2(154.3, -178.2), Vector2(155.2, -177.8), Vector2(156.1, -177.5), Vector2(157.1, -177.5), Vector2(158.0, -177.8), Vector2(173.9, -185.5)]
static func _belag(n: Node3D) -> void:
	var b := MB.new(); _drape(b, PackedVector2Array(PLATZ), .02, WHT, "leo_pv"); _drape(b, PackedVector2Array(CAFE), .05, Color(.80, .70, .58), "stone")
	var k := CAFE.size()
	for i in k: # Stahlkante um die Kiesflaeche
		var p: Vector2 = CAFE[i]; var q: Vector2 = CAFE[(i + 1) % k]; var l := maxi(1, ceili(p.distance_to(q) / 2.0))
		for s in l:
			var a := p.lerp(q, float(s) / l); var e := p.lerp(q, float(s + 1) / l); var ya := hy(a.x, a.y); var ye := hy(e.x, e.y); var o := Vector2(e.y - a.y, a.x - e.x).normalized() * .10
			b.quad(Vector3(a.x, ya - .1, a.y), Vector3(e.x, ye - .1, e.y), Vector3(e.x, ye + .09, e.y), Vector3(a.x, ya + .09, a.y), Color(.42, .41, .40), "two"); b.quad(Vector3(a.x, ya + .09, a.y), Vector3(e.x, ye + .09, e.y), Vector3(e.x + o.x, ye + .09, e.y + o.y), Vector3(a.x + o.x, ya + .09, a.y + o.y), Color(.50, .49, .47), "two")
	for q: Vector2 in [Vector2(133.2, -170.6), Vector2(140.6, -176.4), Vector2(146.0, -183.2), Vector2(122.0, -165.6), Vector2(136.0, -157.5)]: # Schachtdeckel
		var o := Vector3(q.x, hy(q.x, q.y) + .028, q.y); var gx := hy(q.x + .5, q.y) - hy(q.x - .5, q.y); var gz := hy(q.x, q.y + .5) - hy(q.x, q.y - .5); var ax := Basis(Vector3(1, gx, 0).normalized(), Vector3(-gx, 1, -gz).normalized(), Vector3(0, gz, 1).normalized()); b.lathe(o, [Vector2(.36, 0), Vector2(0, .003)], Color(.30, .29, .28), 16, "metal", ax); b.torus(o, .36, .012, Color(.20, .19, .18), 16, "metal", ax)
	_add(n, b, 600.0, false)

# ---- Brunnen
static func _mauer(b: MB, P: PackedVector2Array, H: PackedFloat32Array, hb: float, ht: float, c: Color) -> void:
	var k := P.size(); var N := PackedVector2Array(); var g := PackedFloat32Array()
	for i in k: var d := (P[mini(i + 1, k - 1)] - P[maxi(i - 1, 0)]).normalized(); N.append(Vector2(-d.y, d.x)); g.append(hy(P[i].x, P[i].y) - .3)
	for i in k:
		var a := P[i] + N[i] * hb; var e := P[i] - N[i] * hb; var a1 := P[i] + N[i] * ht; var e1 := P[i] - N[i] * ht; var A := Vector3(a.x, g[i], a.y); var E := Vector3(e.x, g[i], e.y); var A1 := Vector3(a1.x, H[i], a1.y); var E1 := Vector3(e1.x, H[i], e1.y)
		if i == 0: b.quad(E, A, A1, E1, c, "plaster")
		if i == k - 1: b.quad(A, E, E1, A1, c, "plaster"); break
		var j := i + 1; var f := P[j] + N[j] * hb; var h := P[j] - N[j] * hb; var f1 := P[j] + N[j] * ht; var h1 := P[j] - N[j] * ht; var B := Vector3(f.x, g[j], f.y); var C := Vector3(h.x, g[j], h.y); var B1 := Vector3(f1.x, H[j], f1.y); var C1 := Vector3(h1.x, H[j], h1.y); var s := c.lightened(.03 * (i % 2))
		b.quad(A, B, B1, A1, s, "plaster"); b.quad(C, E, E1, C1, s, "plaster"); b.quad(A1, B1, C1, E1, s.lightened(.06), "plaster")
static func _kurve(P: Array, sub: int) -> PackedVector2Array:
	var o := PackedVector2Array(); var k := P.size()
	for i in k - 1:
		var a: Vector2 = P[maxi(i - 1, 0)]; var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]; var e: Vector2 = P[mini(i + 2, k - 1)]
		for s in sub: o.append(p.cubic_interpolate(q, a, e, float(s) / sub))
	var z: Vector2 = P[k - 1]; o.append(z); return o
static func _brunnen(n: Node3D) -> void:
	var b := MB.new(); var y := hy(129.0, -167.0) + .10; var ws := y + .28
	# zwei aeussere Mauern (Verlauf aus OSM), Enden zum Platz hin spitz hochgezogen
	var r := _kurve([Vector2(125.0, -160.6), Vector2(127.6, -162.3), Vector2(129.8, -163.5), Vector2(131.8, -164.3), Vector2(133.8, -164.9)], 3); var l := _kurve([Vector2(123.7, -162.5), Vector2(125.2, -165.6), Vector2(126.6, -168.6), Vector2(127.7, -171.4), Vector2(128.6, -174.4)], 3)
	for q: PackedVector2Array in [r, l]:
		var h := PackedFloat32Array()
		for i in q.size(): h.append(y + .60 + .38 * smoothstep(.78, 1.0, float(i) / (q.size() - 1)))
		_mauer(b, q, h, .40, .27, MARM)
	# Mittelmauer unter dem Fels, davor der ansteigende Keil
	var c := _kurve([Vector2(123.95, -161.15), Vector2(126.3, -163.9), Vector2(128.6, -166.4), Vector2(130.4, -168.6)], 3); var hc := PackedFloat32Array()
	for i in c.size(): hc.append(y + .56)
	_mauer(b, c, hc, .44, .33, MARM.lightened(.03)); var kp := _kurve([Vector2(118.9, -154.6), Vector2(121.0, -157.6), Vector2(122.5, -159.5), Vector2(123.85, -161.05)], 3); var hk := PackedFloat32Array()
	for i in kp.size(): var f := 1.0 - float(i) / (kp.size() - 1); hk.append(y + .58 + 1.15 * f * f)
	_mauer(b, kp, hk, .52, .34, MARM)
	var rim := _kurve([Vector2(128.4, -173.2), Vector2(131.6, -170.6), Vector2(133.3, -167.8), Vector2(133.2, -164.9)], 3); var hr := PackedFloat32Array()
	for i in rim.size(): hr.append(maxf(ws + .10, hy(rim[i].x, rim[i].y) + .06))
	_mauer(b, rim, hr, .24, .20, MARM)
	# Edelstahlwehre vorn
	for q: Array in [[Vector2(124.0, -161.4), Vector2(123.75, -162.3)], [Vector2(124.3, -161.0), Vector2(124.9, -160.7)]]: var p: Vector2 = q[0]; var e: Vector2 = q[1]; b.quad(Vector3(p.x, y - .4, p.y), Vector3(e.x, y - .4, e.y), Vector3(e.x, ws + .03, e.y), Vector3(p.x, ws + .03, p.y), Color(.55, .55, .56), "two")
	# Felsplatte quer ueber beiden Becken
	var rk := MB.new(); var ax := Vector2(.74, .673); rk.xf = Transform3D(Basis(Vector3(ax.x, 0, ax.y), Vector3.UP, Vector3(-ax.y, 0, ax.x)), Vector3(128.55, y + 1.06, -166.45)); var g := RandomNumberGenerator.new(); g.seed = 5; var k := 20; var G4 := []
	for q: Array in [[.55, .03, .05], [1.0, -.06, .06], [1.03, -.30, .07], [.70, -.50, .05]]:
		var ring := []
		for i in k:
			var a := TAU * i / k; var ca := cos(a); var sa := sin(a); var s: float = q[0]; var j := 1.0 + g.randf_range(-.07, .07); ring.append(Vector3(signf(ca) * pow(absf(ca), .72) * 2.80 * s * j, float(q[1]) + g.randf_range(-1, 1) * float(q[2]), signf(sa) * pow(absf(sa), .72) * 1.42 * s * j))
		G4.append(ring)
	for i in k:
		var j := (i + 1) % k; var t0: Vector3 = G4[0][i]; var t1: Vector3 = G4[0][j]; rk.tri(Vector3(0, .05, 0), t1, t0, _fels(g), "leather")
		for s in 3: var a: Vector3 = G4[s][i]; var e: Vector3 = G4[s][j]; var a2: Vector3 = G4[s + 1][i]; var e2: Vector3 = G4[s + 1][j]; rk.tri(e2, a2, a, _fels(g), "leather"); rk.tri(e2, a, e, _fels(g), "leather")
		var u0: Vector3 = G4[3][i]; var u1: Vector3 = G4[3][j]; rk.tri(Vector3(0, -.52, 0), u0, u1, _fels(g).darkened(.4), "leather")
	for m: MB in [b, rk]: var mi := _add(n, m, 400.0); mi.add_child(MB.body(mi.mesh))
	# Wasser: zwei Becken, Faelle, Fontaenen
	var w := MB.new(); var pl := PackedVector2Array(); var nn := l.size()
	for p in r: pl.append(p)
	for i in rim.size(): pl.append(rim[rim.size() - 1 - i])
	for i in nn: if l[nn - 1 - i].y > -173.0: pl.append(l[nn - 1 - i])
	_flat(w, pl, ws, Color(.33, .62, .60), "water"); _add(n, w, 300.0, false)
	var fw := MB.new(); fw.xf = rk.xf
	for q: Array in [[-2.3, 1.22, .30], [-1.15, 1.42, .45], [-.35, 1.45, .25], [.75, 1.45, .55], [2.1, 1.28, .35], [-1.5, -1.40, .4], [1.2, -1.45, .5]]:
		var x: float = q[0]; var z: float = q[1]; var h: float = float(q[2]) * .5; var s := signf(z)
		for i in 4:
			var f := i / 4.0; var e := (i + 1) / 4.0; var z0 := z + s * .24 * sqrt(f); var z1 := z + s * .24 * sqrt(e); var y0 := -.04 - .74 * f; var y1 := -.04 - .74 * e; var v0 := h * (1 - .25 * f); var v1 := h * (1 - .25 * e); var wc := Color(.92, .97, 1.0); fw.quad(Vector3(x - v1 * s, y1, z1), Vector3(x + v1 * s, y1, z1), Vector3(x + v0 * s, y0, z0), Vector3(x - v0 * s, y0, z0), wc, "glass"); fw.quad(Vector3(x + v1 * s, y1, z1), Vector3(x - v1 * s, y1, z1), Vector3(x - v0 * s, y0, z0), Vector3(x + v0 * s, y0, z0), wc, "glass")
	for i in 7: fw.ball(Vector3(-.5 + (i % 3) * .42, .08, -.2 + floorf(i / 3.0) * .28), .17, Color(.95, .98, 1.0), 8, "glass", Vector3(1, .9, 1))
	_add(n, fw, 130.0, false); var o := rk.xf.origin
	for q: Array in [[-.55, 0.0, 1.15], [.45, .1, 1.05], [-.05, -.1, .6], [.1, .25, .5]]: Sites.jet(n, rk.xf * Vector3(q[0], .05, q[1]), q[2])
	Sites.lamp(n, o + Vector3(0, .9, 1.6), .8, 9.0, Color(.62, .88, 1.0))
static func _fels(g: RandomNumberGenerator) -> Color: return Color(.19, .21, .20).lightened(g.randf() * .13).darkened(g.randf() * .25)

# ---- Cafe mit roten Schirmen, Terrasse mit hellen Schirmen
static func _satz(c: Color, big: float) -> MB:
	var b := MB.new(); var h := 2.35; var k := big * .5; b.rod(Vector3.ZERO, Vector3(0, h + .72, 0), .035, Color(.75, .74, .70), 6, "metal"); b.box(Vector3(0, .05, 0), Vector3(.7, .10, .7), Color(.32, .32, .33), "stone", "d")
	var E := [Vector3(-k, h, k), Vector3(k, h, k), Vector3(k, h, -k), Vector3(-k, h, -k)]
	for i in 4:
		var p: Vector3 = E[i]; var q: Vector3 = E[(i + 1) % 4]; var m := (p + q) * .5 + Vector3(0, .05, 0); var s := Vector3(0, h + .72, 0); b.tri(p, m, s, c.lightened(.03 * (i % 2)), "two"); b.tri(m, q, s, c.darkened(.03), "two"); b.quad(p - Vector3(0, .20, 0), q - Vector3(0, .20, 0), q, p, c.darkened(.10), "two")
	for s: float in [-1.0, 1.0]:
		var o := Vector3(s * .82, 0, 0); b.box(o + Vector3(0, .73, 0), Vector3(.75, .035, .75), Color(.86, .85, .82)); b.rod(o, o + Vector3(0, .72, 0), .03, IRON, 5, "metal"); b.box(o + Vector3(0, .015, 0), Vector3(.42, .03, .42), IRON, "metal", "d")
		for z: float in [-1.0, 1.0]: Furn.at(b, o + Vector3(0, 0, z * .66), PI if z > 0 else 0.0, _stuhl.bind(b))
	return b
static func _stuhl(b: MB) -> void:
	b.box(Vector3(0, .45, 0), Vector3(.46, .05, .44), RATT, "carpet")
	for i in 5: var a := PI + PI * (i + .5) / 5.0; var o := Vector3(cos(a) * .24, .68, sin(a) * .22); b.xf = b.xf * Transform3D(Basis(Vector3.UP, -a + PI / 2), o); b.box(Vector3.ZERO, Vector3(.16, .30 if i in [1, 2, 3] else .14, .025), RATT.lightened(.05), "carpet", "td"); b.xf = b.xf * Transform3D(Basis(Vector3.UP, -a + PI / 2), o).affine_inverse()
	for x: float in [-.19, .19]: for z: float in [-.18, .18]: b.box(Vector3(x, .22, z), Vector3(.03, .45, .03), IRON, "metal", "td")
static func _cafe(n: Node3D) -> void:
	var xs := []; var bs := Basis(Vector3(ED.x, 0, ED.y), Vector3.UP, Vector3(EN.x, 0, EN.y)); var col := []
	for i in 5: for f: float in [-.6, 2.25]: var p := _lp(2.4 + i * 3.02, f); xs.append(Transform3D(bs, Vector3(p.x, hy(p.x, p.y) + .05, p.y))); col.append(p)
	_mm(n, _satz(Color(.52, .10, .15), 2.75), xs, 190.0); xs = []
	for i in 3: for f in 2: var p := Vector2(158.6, -166.9) + ED * (f * 3.9) + EN * (i * 3.7 - 2.6); xs.append(Transform3D(bs, Vector3(p.x, hy(p.x, p.y) + .02, p.y))); col.append(p)
	_mm(n, _satz(Color(.90, .87, .78), 3.5), xs, 190.0); var sb := StaticBody3D.new(); n.add_child(sb)
	for p: Vector2 in col:
		for s: float in [-.82, 0.0, .82]: var c := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = .38 if s != 0.0 else .08; sh.height = .8 if s != 0.0 else 2.4; c.shape = sh; var q := p + ED * s; c.position = Vector3(q.x, hy(q.x, q.y) + sh.height * .5, q.y); sb.add_child(c)

# ---- Skulptur, Laternen, Palmen, Pflanzschalen, Baenke, Liegen, Fahnen, Treppe
static func _fahne(b: MB, p: Vector3, d: Vector3, h: float, cs: Array) -> void:
	# p = obere Ecke am Mast, d = Richtung (Laenge egal), haengt leicht gewellt; cs = Streifen von oben
	var u := Vector3(d.x, 0, d.z).normalized(); var s := Vector3(-u.z, 0, u.x); var k := cs.size(); var l := h * 1.45
	for i in 6:
		var f := i / 6.0; var e := (i + 1) / 6.0; var a := p + u * l * f + s * sin(f * 7.0) * .10 * f + Vector3(0, d.y * l * f * f, 0); var c := p + u * l * e + s * sin(e * 7.0) * .10 * e + Vector3(0, d.y * l * e * e, 0)
		for j in k: var y0 := -h * (j + 1) / k; var y1 := -h * j / k; var co: Color = cs[j]; b.quad(a + Vector3(0, y0, 0), c + Vector3(0, y0, 0), c + Vector3(0, y1, 0), a + Vector3(0, y1, 0), co, "two")
static func _laterne(k: int) -> MB:
	var b := MB.new(); b.lathe(Vector3.ZERO, [Vector2(.24, 0), Vector2(.24, .12), Vector2(.15, .2), Vector2(.17, .55), Vector2(.10, .75), Vector2(.075, 1.1), Vector2(.06, 2.9), Vector2(.10, 2.95), Vector2(.05, 3.05), Vector2(.04, 3.45 if k == 2 else 3.2)], IRON, 10, "metal"); var P := [Vector3(0, 3.15, 0)]
	if k == 2:
		P = [Vector3(-.62, 3.10, 0), Vector3(.62, 3.10, 0)]; b.rod(Vector3(-.62, 3.02, 0), Vector3(.62, 3.02, 0), .028, IRON, 6, "metal"); b.ball(Vector3(0, 3.5, 0), .07, IRON, 8, "metal")
		for s: float in [-1.0, 1.0]: b.torus(Vector3(s * .30, 2.86, 0), .16, .016, IRON, 12, "metal", Basis(Vector3.RIGHT, PI / 2), TAU * .8)
	for p: Vector3 in P:
		b.lathe(p, [Vector2(.05, 0), Vector2(.12, .06), Vector2(.125, .07)], IRON, 6, "metal"); b.lathe(p + Vector3(0, .07, 0), [Vector2(.12, 0), Vector2(.205, .42)], Color(1, .95, .8, .92), 6, "leo_gl"); b.lathe(p + Vector3(0, .49, 0), [Vector2(.25, 0), Vector2(.24, .03), Vector2(.12, .17), Vector2(.05, .22), Vector2(.03, .32), Vector2(0, .33)], IRON, 6, "metal")
		for i in 6: var a := TAU * i / 6; b.rod(p + Vector3(cos(a) * .125, .07, sin(a) * .125), p + Vector3(cos(a) * .21, .49, sin(a) * .21), .010, IRON, 3, "metal")
	return b
static func _moebel(n: Node3D) -> void:
	# Bronze "Fugue-Fougue" auf Steinsockel
	var b := MB.new(); var o := Vector3(156.8, hy(156.8, -180.7), -180.7); b.xf = Transform3D(Basis(Vector3.UP, .45), o); b.box(Vector3(0, .42, 0), Vector3(1.05, .94, 1.05), Color(.62, .61, .58), "stone"); var pr := []; var k := 14; var R := 18
	for i in R + 1:
		var t := float(i) / R; var w := .10 + .44 * pow(sin(PI * clampf(t * .86 + .07, 0, 1)), 1.3) * (1.0 - .35 * t); var tw := .4 + 1.7 * t; var cx := .16 * sin(t * TAU * .9); var ring := []
		for j in k: var a := TAU * j / k; var q := Vector2(cos(a) * w, sin(a) * (.09 + .10 * (1 - t))); ring.append(Vector3(cx, .9 + t * 2.7, 0) + Vector3(q.x * cos(tw) - q.y * sin(tw), 0, q.x * sin(tw) + q.y * cos(tw)))
		pr.append(ring)
	for i in R: for j in k: var j2 := (j + 1) % k; var p0: Vector3 = pr[i][j]; var p1: Vector3 = pr[i][j2]; var p2: Vector3 = pr[i + 1][j2]; var p3: Vector3 = pr[i + 1][j]; b.quad(p1, p0, p3, p2, Color(.075, .085, .085), "leather")
	b.box(Vector3(-.04, 2.35, 0), Vector3(.05, .95, .46), Color(.02, .02, .02), "rubber")
	# Treppe und helle Mauer vor Sophienstrasse 10
	b.xf = Transform3D(); var tr := MB.new(); var a0 := Vector2(151.9, -157.4); var a1 := Vector2(155.7, -159.1); var d := (a1 - a0).normalized(); var s := Vector2(-d.y, d.x); var st := 11
	for i in st: var p := a0.lerp(a1, (i + .5) / st) + s * 1.0; var y := hy(p.x, p.y) + .07; tr.xf = Transform3D(Basis(Vector3(s.x, 0, s.y), Vector3.UP, Vector3(-d.x, 0, -d.y)), Vector3(p.x, y, p.y)); tr.box(Vector3(0, -.3, 0), Vector3(7.4, .6, a0.distance_to(a1) / st + .02), MARM.darkened(.04 * (i % 2)), "stone", "bd")
	_add(n, tr, 300.0); var wl := _kurve([Vector2(156.9, -155.0), Vector2(153.4, -152.0), Vector2(151.0, -150.0), Vector2(151.8, -148.4)], 2); var wh := PackedFloat32Array(); var wt := hy(157.2, -156.6) + .35
	for i in wl.size(): wh.append(maxf(wt - .1 * maxi(0, i - 4), hy(wl[i].x, wl[i].y) + .5))
	_mauer(b, wl, wh, .20, .18, MARM); var mi := _add(n, b, 300.0); mi.add_child(MB.body(mi.mesh))
	# Laternen an den Standorten aus OSM
	var X := []; var sb := StaticBody3D.new(); n.add_child(sb)
	for q: Array in [[148.6, -188.7, 2], [142.7, -192.0, 2], [161.0, -179.9, 1], [158.8, -185.6, 1], [169.6, -191.1, 1], [172.0, -185.7, 1], [170.3, -165.9, 1]]:
		var x: float = q[0]; var z: float = q[1]; X.append([int(q[2]), Transform3D(Basis(Vector3.UP, .45), Vector3(x, hy(x, z), z))]); _saeule(sb, x, z, .14, 3.2)
	for kd in [1, 2]:
		var xs := []
		for q: Array in X: if int(q[0]) == kd: xs.append(q[1])
		_mm(n, _laterne(kd), xs, 220.0)
	# Hanfpalmen in Holzkuebeln
	var pm := MB.new(); var pp := []
	Fsh._palm(pm, Vector3.ZERO, 4)
	for q: Array in [[145.2, -190.7, .2], [154.7, -188.6, 1.4], [124.2, -186.0, 2.6], [135.4, -152.6, .9], [140.2, -146.2, 3.0], [121.7, -190.0, 4.1]]: var x: float = q[0]; var z: float = q[1]; var ry: float = q[2]; pp.append(Transform3D(Basis(Vector3.UP, ry).scaled(Vector3.ONE * (1.0 + fposmod(ry * .37, .2))), Vector3(x, hy(x, z), z))); _saeule(sb, x, z, .75, 1.6)
	_mm(n, pm, pp, 200.0)
	# flache Pflanzschalen mit Blumen
	var bl := MB.new(); bl.lathe(Vector3.ZERO, [Vector2(.42, 0), Vector2(.48, .08), Vector2(.98, .40), Vector2(1.02, .47), Vector2(.92, .47), Vector2(.80, .40), Vector2(0, .44)], Color(.80, .77, .70), 18, "stone"); var g := RandomNumberGenerator.new(); g.seed = 3
	for i in 26: var a := i * 2.4; var r := .84 * sqrt((i + .5) / 26.0); bl.ball(Vector3(cos(a) * r, .50 + .22 * (1 - r), sin(a) * r), g.randf_range(.14, .22), Color(.16, .31, .11).lightened(g.randf() * .12), 5, "carpet"); bl.ball(Vector3(cos(a + .3) * r, .66 + .22 * (1 - r), sin(a + .3) * r), .055, [Color(.95, .94, .90), Color(.85, .25, .30), Color(.93, .60, .70)][i % 3], 4)
	pp = []
	for q: Vector2 in [Vector2(144.0, -193.9), Vector2(146.6, -192.5), Vector2(149.4, -191.1), Vector2(133.2, -155.4), Vector2(137.6, -150.4), Vector2(142.2, -142.6), Vector2(116.2, -160.4), Vector2(177.0, -181.0)]: pp.append(Transform3D(Basis(Vector3.UP, q.x), Vector3(q.x, hy(q.x, q.y), q.y))); _saeule(sb, q.x, q.y, .85, .5)
	_mm(n, bl, pp, 150.0)
	# Rundbank um den Baum vor dem gelben Haus, zwei Holzliegen am Brunnen
	var h := MB.new(); var hz := Color(.38, .15, .12); o = Vector3(132.1, hy(132.1, -193.3), -193.3); h.lathe(o + Vector3(0, .38, 0), [Vector2(.75, 0), Vector2(1.75, 0), Vector2(1.75, .08), Vector2(.75, .08), Vector2(.75, 0)], hz, 24, "wood")
	for i in 8: var a := TAU * i / 8; h.box(o + Vector3(cos(a) * 1.25, .19, sin(a) * 1.25), Vector3(.10, .38, .10), IRON, "metal", "t")
	for q: Array in [[133.9, -167.0, 2.2], [131.6, -173.0, 2.6]]:
		var x: float = q[0]; var z: float = q[1]; var ry: float = q[2]; h.xf = Transform3D(Basis(Vector3.UP, ry), Vector3(x + .8, hy(x + .8, z), z)); var Q := [Vector2(-.95, .78), Vector2(-.45, .38), Vector2(.10, .34), Vector2(.55, .48), Vector2(1.0, .36)]
		for i in 4:
			var p: Vector2 = Q[i]; var e: Vector2 = Q[i + 1]; var an := (e - p).angle(); var hx := h.xf
			for sl in 3: var m := p.lerp(e, (sl + .5) / 3.0); h.xf = hx * Transform3D(Basis(Vector3.BACK, an), Vector3(m.x, m.y, 0)); h.box(Vector3.ZERO, Vector3(p.distance_to(e) / 3.0 - .02, .04, 1.05), hz, "wood")
			h.xf = hx
		h.cyl(Vector3(0, 0, 0), .10, .34, IRON, 10, "metal"); h.box(Vector3(0, .02, 0), Vector3(.6, .04, .6), IRON, "metal", "d")
	h.xf = Transform3D(); mi = _add(n, h, 160.0); mi.add_child(MB.body(mi.mesh))
	# grosse zweiseitige Wanduhr an der Ecke Luisenstrasse 1
	var uh := MB.new(); var uy := hy(126.0, -178.0) + 4.7; uh.rod(Vector3(125.2, uy, -177.9), Vector3(126.35, uy, -178.35), .04, IRON, 6, "metal")
	for s2 in 2:
		uh.xf = Transform3D(Basis(Vector3.UP, PI * s2), Vector3(126.75, uy, -178.4))
		if s2 == 0: uh.lathe(Vector3.ZERO, [Vector2(0, -.12), Vector2(.52, -.12), Vector2(.56, 0), Vector2(.52, .12), Vector2(0, .12)], IRON, 20, "metal", Basis(Vector3.RIGHT, PI / 2))
		uh.lathe(Vector3(0, 0, .125), [Vector2(.48, 0), Vector2(0, .004)], Color(.95, .94, .88), 20, "std", Basis(Vector3.RIGHT, PI / 2)); uh.box(Vector3(-.10, .06, .14), Vector3(.26, .05, .01), BLK); uh.box(Vector3(0, .19, .14), Vector3(.04, .38, .01), BLK)
		for i in 12: var a := TAU * i / 12; uh.box(Vector3(cos(a) * .41, sin(a) * .41, .14), Vector3(.045, .045, .01), BLK, "std", "b")
	_add(n, uh, 160.0, false)
	# Fahnenmasten an der Luisenstrasse
	var f := MB.new(); var w := Color(.94, .94, .93); var i2 := 0
	for cs: Array in [[Color(.10, .20, .55), w, Color(.80, .10, .14)], [Color(.08, .45, .22), w, Color(.80, .12, .14)], [Color(.93, .75, .10), Color(.80, .10, .10), Color(.93, .75, .10)], [Color(.80, .10, .14), w, Color(.12, .22, .55)]]:
		var x := 124.6 - i2 * 2.4; var z := -193.6 - i2 * 1.25; var y := hy(x, z); f.rod(Vector3(x, y, z), Vector3(x, y + 7.2, z), .05, Color(.86, .86, .85), 8, "metal", .03); f.ball(Vector3(x, y + 7.25, z), .07, Color(.8, .7, .3), 6, "metal"); _fahne(f, Vector3(x, y + 7.0, z), Vector3(.75, -.32, .66), 1.5, cs); _saeule(sb, x, z, .08, 3.0); i2 += 1
	_add(n, f, 260.0)
static func _saeule(sb: StaticBody3D, x: float, z: float, r: float, h: float) -> void:
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = h; c.shape = s; c.position = Vector3(x, hy(x, z) + h * .5, z); sb.add_child(c)
