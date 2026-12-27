class_name OrtLicht
## Lichtental: Kloster Lichtenthal, Bruecke am Klosterplatz, Brahmsplatz, Brahmshaus, St. Bonifatius
## Nach freien Fotos (Wikimedia Commons, Quellen: orte/quellen_licht.txt), Umrisse aus OSM, Trauf- und Firsthoehen aus LOD2
const HIDE := [89133291, 89133275, 89133282, 1590350123, 89133285, 89133276, 89133290, 89133287, 89133295, 89133283, 89133293, 446865419, 446865417, 1590350106, 1590350107, 1590350108, 1590350109, 304111995, 89133292, 318288375, 386901296, 283922256, 958685117, 199095636, 283922254]
const KACHELN := [Vector2i(2, 2), Vector2i(2, 3), Vector2i(3, 3)]
const WEISS := Color(.93, .92, .89); const ROT := Color(.66, .31, .27); const SAND := Color(.70, .50, .44); const GRAUS := Color(.66, .58, .52); const GELB := Color(.93, .81, .57); const PUTZ := Color(.87, .82, .81); const HOLZ := Color(.30, .19, .13); const EISEN := Color(.07, .07, .08)
const BRAUND := Color(.38, .27, .215); const ROTD := Color(.63, .29, .20); const SCHIEF := Color(.25, .27, .30); const KUPF := Color(.42, .62, .54); const RINNE := Color(.33, .20, .15)
## Fensterarten. f: 0 eckig, 1 rund, 2 spitz, 3 Stichbogen; tw/tc: Rahmung; lad: Laeden; nx/ny: Sprossen; g: 0 Wohnen, 1 Kirche, 2 Laden; tuer: Holztuer
const STY := {
	"abtei": {"f": 0, "tw": .20, "tc": Color(.66, .43, .37), "ear": 1, "key": 1, "sill": 1, "nx": 1, "ny": 2},
	"keller": {"f": 0, "tw": .14, "tc": Color(.55, .33, .31), "nx": 3, "ny": 0, "rc": Color(.10, .10, .11)},
	"tor": {"f": 0, "tw": .20, "tc": Color(.74, .46, .42), "nx": 1, "ny": 2},
	"portal": {"f": 0, "tw": .28, "tc": Color(.64, .40, .34), "tuer": Color(.30, .17, .13), "ear": 1},
	"rundtuer": {"f": 1, "tw": .24, "tc": Color(.76, .48, .44), "tuer": Color(.27, .13, .10)},
	"tuer": {"f": 0, "tw": .16, "tc": Color(.70, .47, .42), "tuer": Color(.33, .20, .15)},
	"kirche": {"f": 1, "tw": .34, "tc": Color(.66, .31, .27), "zahn": 1, "nx": 3, "ny": 0, "g": 1},
	"chor": {"f": 2, "tw": .30, "tc": Color(.66, .31, .27), "nx": 1, "ny": 0, "g": 1, "mass": 1, "rc": Color(.60, .28, .25)},
	"schlitz": {"f": 0, "tw": .20, "tc": Color(.66, .31, .27), "nx": 0, "ny": 0, "g": 1},
	"spitz": {"f": 2, "tw": .16, "tc": Color(.76, .66, .56), "nx": 1, "ny": 0, "g": 1, "mass": 1, "rc": Color(.66, .52, .46)},
	"bogen": {"f": 1, "tw": .24, "tc": Color(.66, .42, .37), "nx": 3, "ny": 0, "g": 1, "rc": Color(.62, .44, .38)},
	"stein": {"f": 0, "tw": .13, "tc": Color(.73, .54, .49), "sill": 1, "nx": 0, "ny": 1, "rc": Color(.27, .16, .12)},
	"steinb": {"f": 3, "tw": .30, "tc": Color(.73, .54, .49), "sill": 1, "nx": 3, "ny": 1, "rc": Color(.70, .52, .47)},
	"hof": {"f": 0, "tw": .12, "tc": Color(.78, .66, .58), "nx": 1, "ny": 1},
	"glast": {"f": 0, "tw": .16, "tc": Color(.72, .52, .47), "nx": 1, "ny": 2, "rc": Color(.93, .92, .90)},
	"glasb": {"f": 1, "tw": .30, "tc": Color(.74, .50, .46), "nx": 3, "ny": 1},
	"muehle": {"f": 0, "tw": .18, "tc": Color(.76, .47, .42), "nx": 1, "ny": 2, "lad": Color(.86, .82, .74)},
	"brahms": {"f": 0, "tw": .10, "tc": Color(.95, .95, .94), "nx": 1, "ny": 2, "sill": 1, "lad": Color(.93, .93, .92)},
	"brahmsk": {"f": 0, "tw": .10, "tc": Color(.95, .95, .94), "nx": 1, "ny": 1, "sill": 1, "lad": Color(.93, .93, .92)},
	"roman": {"f": 1, "tw": .26, "tc": Color(.63, .36, .30), "nx": 1, "ny": 0, "g": 1, "rc": Color(.30, .20, .18)},
	"romtor": {"f": 1, "tw": .60, "tc": Color(.66, .40, .33), "tuer": Color(.24, .13, .10)},
	"loewe": {"f": 0, "tw": .14, "tc": Color(.93, .92, .90), "nx": 1, "ny": 2, "sill": 1, "lad": Color(.35, .38, .30)},
	"loewe0": {"f": 0, "tw": .10, "tc": Color(.93, .92, .90), "nx": 1, "ny": 2, "sill": 1},
	"rat": {"f": 1, "tw": .16, "tc": Color(.88, .87, .82), "nx": 1, "ny": 2, "sill": 1, "lad": Color(.84, .86, .88)},
	"rato": {"f": 0, "tw": .18, "tc": Color(.88, .87, .82), "nx": 1, "ny": 2, "sill": 1, "dach": 1, "lad": Color(.84, .86, .88)},
	"back": {"f": 0, "tw": .20, "tc": Color(.76, .67, .50), "nx": 1, "ny": 0, "sill": 1},
	"laden": {"f": 0, "tw": .10, "tc": Color(.72, .63, .47), "nx": 1, "ny": 0, "g": 2, "rc": Color(.12, .12, .13)},
	"ladenw": {"f": 0, "tw": .10, "tc": Color(.93, .92, .89), "nx": 2, "ny": 0, "g": 2},
	"zier": {"f": 0, "tw": .20, "tc": Color(.93, .91, .86), "nx": 1, "ny": 0, "sill": 1, "dach": 1, "key": 1},
	"zierb": {"f": 1, "tw": .22, "tc": Color(.93, .91, .86), "nx": 1, "ny": 0, "sill": 1, "key": 1},
	"fachw": {"f": 0, "tw": .12, "tc": Color(.33, .18, .14), "nx": 1, "ny": 2, "sill": 1},
	"haus": {"f": 0, "tw": .12, "tc": Color(.90, .88, .84), "nx": 1, "ny": 1, "sill": 1}}

static func _g(i: float, j: float) -> float: return G.world.height(i, j)
static func hy(x: float, z: float) -> float:
	var i := floorf(x / 4.0) * 4.0; var j := floorf(z / 4.0) * 4.0; var u := (x - i) / 4.0; var v := (z - j) / 4.0; var b := _g(i + 4.0, j); var c := _g(i, j + 4.0)
	if u + v <= 1.0:
		var a := _g(i, j); return a + (b - a) * u + (c - a) * v
	var d := _g(i + 4.0, j + 4.0); return d + (c - d) * (1.0 - u) + (b - d) * (1.0 - v)

static func build_k(_S: Sites, n: Node3D, k: Vector2i) -> void:
	_mats()
	for i in 9:
		if i > 0:
			await n.get_tree().process_frame
			if not is_instance_valid(n): return
		_teil(n, k, i)
static func _teil(n: Node3D, k: Vector2i, i: int) -> void:
	if k == Vector2i(2, 2):
		if i == 0: _torfluegel(n)
		elif i == 1: _torbau(n)
		elif i == 2: _bruecke(n)
	elif k == Vector2i(2, 3):
		if i == 0: _kirche(n)
		elif i == 1: _kapelle(n)
		elif i == 2: _abtei(n)
		elif i == 3: _kreuzgang(n)
		elif i == 4: _schule(n)
		elif i == 5: _hof(n)
		elif i == 6: _muehle(n)
		elif i == 7: _mauer(n)
		elif i == 8: _brunnen(n)
	elif k == Vector2i(3, 3):
		if i == 0: _bonifatius(n)
		elif i == 1: _boniturm(n)
		elif i == 2: _brahms(n)
		elif i == 3: _loewe(n)
		elif i == 4: _fachwerk(n)
		elif i == 5: _rathaus(n)
		elif i == 6: _backstein(n)
		elif i == 7: _eckhaus(n)
		elif i == 8: _giebelhaus(n); _platz(n)

# ---- Materialien
static func _mats() -> void:
	if MB.mats.has("li_gl"): return
	var nz: Texture2D = World.load_tex("res://assets/noise.png")
	var a := Shader.new(); a.code = GL_SH; var m := ShaderMaterial.new(); m.shader = a; MB.mats["li_gl"] = m
	var b := Shader.new(); b.code = ZI_SH; var p := ShaderMaterial.new(); p.shader = b; p.set_shader_parameter("nz", nz); MB.mats["li_zi"] = p
	var c := Shader.new(); c.code = SW_SH; var q := ShaderMaterial.new(); q.shader = c; q.set_shader_parameter("nz", nz); MB.mats["li_sw"] = q
# Glas: alpha .2 Wohnfenster, .5 Schaufenster, .8 Kirchenfenster. Zufall je Fenster aus dem Standort der Instanz
const GL_SH := """shader_type spatial;
global uniform float night;
varying vec3 p; varying flat float id;
float h1(float a){ return fract(sin(a * 12.9898 + 4.1) * 43758.5453); }
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 o = MODEL_MATRIX[3].xyz; id = h1(floor(o.x * 3.0) * 0.137 + floor(o.y * 2.0) * 1.71 + floor(o.z * 3.0) * 0.311); }
void fragment(){
	float k = COLOR.a; vec3 c = COLOR.rgb * COLOR.rgb; vec3 e = vec3(0.0); float r = 0.06; float m = 0.3;
	if (k < 0.35) {
		float on = step(0.60, id); float cu = step(0.45, h1(id * 7.0)) * (0.5 + 0.5 * sin((p.x + p.z) * 40.0));
		c = mix(c * 0.8, vec3(0.42, 0.40, 0.36), cu * 0.35); e = vec3(1.0, 0.70, 0.38) * on * night * (0.45 + 0.25 * cu);
	} else if (k < 0.65) { c = mix(c, vec3(0.20, 0.16, 0.12), 0.5); e = vec3(1.0, 0.86, 0.66) * (0.03 + 0.9 * night); m = 0.1; }
	else {
		vec2 q = vec2(p.x + p.z, p.y) * 3.2; vec2 f = abs(fract(vec2(q.x + q.y, q.x - q.y)) - 0.5); float l = smoothstep(0.44, 0.48, max(f.x, f.y)); float t = h1(floor(q.x + q.y) * 3.1 + floor(q.x - q.y));
		vec3 g = mix(vec3(0.10, 0.12, 0.13), vec3(0.13, 0.10, 0.09), t); c = mix(g, vec3(0.02), l); r = 0.25; e = vec3(1.0, 0.62, 0.30) * night * 0.10 * (1.0 - l);
	}
	ALBEDO = c; ROUGHNESS = r; METALLIC = m; SPECULAR = 0.8; EMISSION = e;
}"""
# Biberschwanzdach, alpha < .5 = Schiefer/Blech mit Stehfalz
const ZI_SH := """shader_type spatial;
global uniform float wet; uniform sampler2D nz : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 p; varying vec3 wn;
float h2(vec2 a){ return fract(sin(dot(a, vec2(127.1, 311.7))) * 43758.5453); }
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment(){
	vec2 d = normalize(vec2(-wn.z, wn.x) + 1e-5); float sl = max(sqrt(max(1.0 - wn.y * wn.y, 0.0)), 0.15); vec2 uv = vec2(dot(p.xz, d), p.y / sl); vec3 c = COLOR.rgb * COLOR.rgb;
	vec2 q = uv / vec2(0.20, 0.17); float row = floor(q.y); q.x += 0.5 * mod(row, 2.0); vec2 f = fract(q); float aa = clamp(fwidth(uv.x) + fwidth(uv.y), 0.001, 1.0); float fd = 1.0 - smoothstep(0.04, 0.22, aa);
	float sc = 0.28 - 1.1 * (f.x - 0.5) * (f.x - 0.5); float edge = smoothstep(0.0, 0.10, abs(f.y - 0.28 + sc)); float gap = smoothstep(0.0, 0.07, min(f.x, 1.0 - f.x));
	float n1 = texture(nz, uv * 0.07).r, n2 = texture(nz, uv * 0.6).g; c *= mix(1.0, (0.78 + 0.42 * h2(floor(q))) * mix(0.55, 1.0, edge) * mix(0.7, 1.0, gap), fd * COLOR.a);
	c *= 0.72 + 0.38 * n1 + 0.22 * n2; c = mix(c, vec3(0.10, 0.11, 0.05), 0.35 * smoothstep(0.62, 0.80, n1 * 0.6 + n2 * 0.5)); c *= mix(1.0, 0.62, wet);
	ALBEDO = c; ROUGHNESS = mix(0.86, 0.35, wet); SPECULAR = 0.3;
}"""
# Holzschindeln (Brahmshaus)
const SW_SH := """shader_type spatial;
uniform sampler2D nz : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 p; varying vec3 wn;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment(){
	vec2 uv = vec2(dot(p.xz, normalize(vec2(-wn.z, wn.x) + 1e-5)), p.y); vec3 c = COLOR.rgb * COLOR.rgb; vec2 q = uv / vec2(0.09, 0.13); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = fract(q);
	float aa = clamp(fwidth(uv.x) + fwidth(uv.y), 0.001, 1.0); float fd = 1.0 - smoothstep(0.03, 0.16, aa); float ed = smoothstep(0.0, 0.16, f.y - 0.9 * (f.x - 0.5) * (f.x - 0.5)); float g = smoothstep(0.0, 0.08, min(f.x, 1.0 - f.x));
	c *= mix(1.0, mix(0.62, 1.0, ed) * mix(0.85, 1.0, g), fd) * (0.92 + 0.12 * texture(nz, uv * 0.3).r); ALBEDO = c; ROUGHNESS = 0.7; SPECULAR = 0.3;
}"""

# ---- Baukasten: B = {b: Waende/Daecher, t: Zierat, k: Kollision, w: Fenster}
static func _neu() -> Dictionary: return {"b": MB.new(), "t": MB.new(), "k": MB.new(), "w": {}}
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
static func _fertig(n: Node3D, B: Dictionary, far := 650.0) -> void:
	var b: MB = B["b"]; var t: MB = B["t"]; var k: MB = B["k"]; var w: Dictionary = B["w"]
	if not b.s.is_empty(): _add(n, b, far)
	if not t.s.is_empty(): _add(n, t, far * .55)
	for q: Array in w.values():
		var u: MB = q[0]; var xs: Array = q[1]; _mm(n, u, xs, far, false)
	if not k.s.is_empty(): n.add_child(MB.body(k.mesh()))
## Achsen auf eine Wand legen: a links, c rechts (von aussen gesehen), z zeigt nach aussen
static func _auf(B: Dictionary, a: Vector2, c: Vector2) -> float:
	var d := (c - a).normalized(); var x := Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, 0, a.y))
	for s: String in ["b", "t", "k"]:
		var m: MB = B[s]; m.xf = x
	return a.distance_to(c)
static func _welt(B: Dictionary) -> void:
	for s: String in ["b", "t", "k"]:
		var m: MB = B[s]; m.xf = Transform3D()
static func _fq(b: MB, x0: float, y0: float, x1: float, y1: float, z: float, c: Color, m := "std") -> void: b.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), c, m)
## Wand mit beliebigem oberem Rand T = [(x, y), ...] und Oeffnungen [x Mitte, y, Breite, Hoehe, Art]
static func _wandp(B: Dictionary, a: Vector2, c: Vector2, y0: float, T: Array, ops: Array, wc: Color, m := "plaster") -> void:
	_auf(B, a, c); var b: MB = B["b"]; var k: MB = B["k"]; var xs: Array = []
	for p: Vector2 in T: xs.append(p.x)
	for o: Array in ops:
		var ox: float = o[0]; var ow: float = o[2]; xs.append(ox - ow * .5); xs.append(ox + ow * .5)
	xs.sort()
	for i in xs.size() - 1:
		var u: float = xs[i]; var v: float = xs[i + 1]
		if v - u < .002: continue
		var mi := (u + v) * .5; var yu := y0; var yv := y0
		for j in T.size() - 1:
			var p: Vector2 = T[j]; var q: Vector2 = T[j + 1]
			if q.x - p.x > .001 and mi > p.x and mi < q.x: yu = lerpf(p.y, q.y, (u - p.x) / (q.x - p.x)); yv = lerpf(p.y, q.y, (v - p.x) / (q.x - p.x))
		var hs: Array = []
		for o: Array in ops:
			var ox: float = o[0]; var oy: float = o[1]; var ow: float = o[2]; var oh: float = o[3]
			if absf(mi - ox) < ow * .5: hs.append(Vector2(oy, oy + oh))
		hs.sort(); var lo := y0
		for h: Vector2 in hs:
			if h.x - lo > .002: _fq(b, u, lo, v, h.x, 0, wc, m)
			lo = h.y
		if maxf(yu, yv) - lo > .002: b.quad(Vector3(u, lo, 0), Vector3(v, lo, 0), Vector3(v, yv, 0), Vector3(u, yu, 0), wc, m)
	for j in T.size() - 1:
		var p: Vector2 = T[j]; var q: Vector2 = T[j + 1]
		if q.x - p.x > .001: k.quad(Vector3(p.x, y0, 0), Vector3(q.x, y0, 0), Vector3(q.x, q.y, 0), Vector3(p.x, p.y, 0), wc)
	for o: Array in ops: _setz(B, o, wc, m)
static func _wand(B: Dictionary, a: Vector2, c: Vector2, y0: float, y1: float, ops: Array, wc: Color, m := "plaster") -> void: _wandp(B, a, c, y0, [Vector2(0, y1), Vector2(a.distance_to(c), y1)], ops, wc, m)
static func _giebel(B: Dictionary, a: Vector2, c: Vector2, y0: float, ye: float, yr: float, ops: Array, wc: Color, m := "plaster") -> void:
	var l := a.distance_to(c); _wandp(B, a, c, y0, [Vector2(0, ye), Vector2(l * .5, yr), Vector2(l, ye)], ops, wc, m)
static func _setz(B: Dictionary, o: Array, wc: Color, m: String) -> void:
	var b: MB = B["b"]; var w: Dictionary = B["w"]; var x: float = o[0]; var y: float = o[1]; var ow: float = o[2]; var oh: float = o[3]; var st: String = o[4]
	var key := "%s|%.2f|%.2f|%.2f|%.2f|%s" % [st, ow, oh, wc.r, wc.b, m]
	if not w.has(key): w[key] = [_einheit(ow, oh, STY[st], wc, m), []]
	var q: Array = w[key]; var xs: Array = q[1]; xs.append(b.xf * Transform3D(Basis(), Vector3(x, y, 0)))
## gleichmaessige Fensterreihe
static func _reihe(x0: float, x1: float, k: int, y: float, w: float, h: float, st: String) -> Array:
	var o: Array = []
	for i in k: o.append([x0 + (x1 - x0) * (i + .5) / k, y, w, h, st])
	return o
## Kante der Oeffnung: links unten, ueber den Bogen, rechts unten
static func _prof(f: int, w: float, h: float, seg := 5) -> Array:
	var r := w * .5; var P: Array = [Vector2(-r, 0)]
	if f == 1:
		for i in seg * 2 + 1: var a := PI - PI * i / (seg * 2.0); P.append(Vector2(cos(a) * r, h - r + sin(a) * r))
	elif f == 2:
		var sp := h - .866 * w
		for i in seg + 1: var a := PI - PI / 3.0 * i / seg; P.append(Vector2(r + w * cos(a), sp + w * sin(a)))
		for i in seg: var a := PI / 3.0 - PI / 3.0 * (i + 1) / seg; P.append(Vector2(-r + w * cos(a), sp + w * sin(a)))
	elif f == 3:
		for i in seg + 1: var u := -1.0 + 2.0 * i / seg; P.append(Vector2(u * r, h - .17 * w * u * u))
	else: P.append(Vector2(-r, h)); P.append(Vector2(r, h))
	P.append(Vector2(r, 0)); return P
static func _oben(P: Array, x: float) -> float:
	for i in P.size() - 1:
		var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]
		if q.x - p.x > .0001 and x >= p.x - .001 and x <= q.x + .001: return lerpf(p.y, q.y, (x - p.x) / (q.x - p.x))
	return 0.0
static func _v3(p: Vector2, z: float) -> Vector3: return Vector3(p.x, p.y, z)
## Kreisring (Masswerk), Ebene xy
static func _reif(b: MB, c: Vector3, r: float, w: float, col: Color, seg := 12, m := "std", d := .06) -> void:
	for i in seg:
		var a := TAU * i / seg; var e := TAU * (i + 1) / seg; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0)
		b.quad(c + p * (r - w), c + p * r, c + q * r, c + q * (r - w), col, m); b.quad(c + q * (r - w), c + q * (r - w) - Vector3(0, 0, d), c + p * (r - w) - Vector3(0, 0, d), c + p * (r - w), col.darkened(.15), m)
		b.quad(c + p * r, c + p * r - Vector3(0, 0, d), c + q * r - Vector3(0, 0, d), c + q * r, col.darkened(.1), m)
## Ein Fenster oder eine Tuer als Koerper: Laibung, Glas, Rahmen, Sprossen, Steinrahmung, Laeden
static func _einheit(w: float, h: float, s: Dictionary, wc: Color, wm: String) -> MB:
	var b := MB.new(); var f: int = s["f"]; var P := _prof(f, w, h); var tw: float = s["tw"]; var tc: Color = s["tc"]; var r := .20; var vo := .055; var rc: Color = s.get("rc", Color(.94, .94, .93)); var g: int = s.get("g", 0); var n := P.size()
	if s.has("tuer") or g == 1: r = .34
	if f != 0:
		for i in n - 1:
			var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]
			if q.x - p.x > .0005: b.quad(_v3(p, 0), _v3(q, 0), Vector3(q.x, h, 0), Vector3(p.x, h, 0), wc, wm)
	var gc := Color(.13, .17, .19, .2)
	if g == 1: gc = Color(.2, .2, .2, .8)
	if g == 2: gc = Color(.16, .17, .18, .5)
	var kx := (w + tw * 2.0) / w; var ky := (h + tw) / h; var fr := .07; var ix := (w - fr * 2.0) / w; var iy := (h - fr * 2.0) / h; var dc := gc; var dm := "li_gl"
	if s.has("tuer"): dc = s["tuer"]; dm = "wood"
	for i in n:
		var p: Vector2 = P[i]; var q: Vector2 = P[(i + 1) % n]
		b.quad(_v3(p, vo), _v3(p, -r), _v3(q, -r), _v3(q, vo), tc.darkened(.12), "plaster")
		if i > 0 and i < n - 1: b.tri(Vector3(-w * .5, 0, -r + .02), _v3(q, -r + .02), _v3(p, -r + .02), dc, dm)
		var pi := Vector2(p.x * ix, h * .5 + (p.y - h * .5) * iy); var qi := Vector2(q.x * ix, h * .5 + (q.y - h * .5) * iy)
		if not s.has("tuer"): b.quad(_v3(p, -r + .06), _v3(pi, -r + .06), _v3(qi, -r + .06), _v3(q, -r + .06), rc)
		if i < n - 1:
			var po := Vector2(p.x * kx, p.y * ky); var qo := Vector2(q.x * kx, q.y * ky)
			b.quad(_v3(po, vo), _v3(p, vo), _v3(q, vo), _v3(qo, vo), tc, "plaster"); b.quad(_v3(po, 0), _v3(po, vo), _v3(qo, vo), _v3(qo, 0), tc.darkened(.08), "plaster")
	if s.has("tuer"):
		var d: Color = s["tuer"]; var hh := h if f == 0 else h - w * .5; b.box(Vector3(0, hh * .5, -r + .04), Vector3(.05, hh, .04), d.darkened(.4), "wood", "b")
		for sx: float in [-1.0, 1.0]:
			for u: float in [.18, .50, .80]: b.box(Vector3(sx * w * .25, hh * u, -r + .035), Vector3(w * .32, hh * .22, .03), d.lightened(.07), "wood", "b")
		b.ball(Vector3(.12, 1.05, -r + .09), .035, Color(.7, .55, .3), 6, "metal")
	else:
		var nx: int = s.get("nx", 0); var ny: int = s.get("ny", 0); var z := -r + .065; var fh := h if f == 0 else h - w * (.5 if f == 1 else .8 if f == 2 else .2)
		for i in nx: var x := -w * .5 + w * (i + 1) / (nx + 1.0); _fq(b, x - .03, 0, x + .03, _oben(P, x) - .02, z, rc)
		for i in ny: var y := fh * (i + 1) / (ny + 1.0); _fq(b, -w * .5, y - .022, w * .5, y + .022, z + .002, rc)
		if s.has("mass"): _reif(b, Vector3(0, h - w * .50, z + .03), w * .23, .06, rc, 10); _fq(b, -w * .5, fh - .1, w * .5, fh - .02, z + .02, rc)
	if s.has("sill"): b.box(Vector3(0, -.06, .07), Vector3(w + tw * 2.0 + .12, .12, .16), tc, "plaster", "b")
	if s.has("ear"):
		for sx: float in [-1.0, 1.0]:
			b.box(Vector3(sx * (w * .5 + tw + .035), h + tw - .22, .025), Vector3(.10, .40, .055), tc, "plaster", "b")
			if not s.has("tuer"): b.box(Vector3(sx * (w * .5 + tw + .03), .10, .025), Vector3(.09, .26, .055), tc, "plaster", "b")
	if s.has("key"): b.box(Vector3(0, h + tw * .55, .05), Vector3(.30, tw * 1.5, .10), tc.lightened(.05), "plaster", "b"); b.box(Vector3(0, h + tw + .06, .05), Vector3(w * .5, .10, .11), tc, "plaster", "b")
	if s.has("dach"): b.box(Vector3(0, h + tw + .20, .10), Vector3(w + tw * 2.0 + .20, .11, .20), tc.lightened(.04), "plaster", "b")
	if s.has("zahn"):
		for i in int(h / .8):
			for sx: float in [-1.0, 1.0]: b.box(Vector3(sx * (w * .5 + tw + .10), .3 + i * .8, .02), Vector3(.22, .38, .05), tc, "plaster", "b")
	if s.has("lad"):
		var lc: Color = s["lad"]; var lw := w * .5
		for sx: float in [-1.0, 1.0]:
			var x := sx * (w * .5 + tw + lw * .5 - .02); b.box(Vector3(x, h * .5, .075), Vector3(lw, h, .05), lc, "std", "b")
			for i in 2: _fq(b, x - lw * .34, h * (.07 + .48 * i), x + lw * .34, h * (.45 + .48 * i), .102, lc.darkened(.22))
	return b
## Sockel oder Gesims ueber die ganze Wand (Achsen der zuletzt gesetzten Wand)
static func _band(B: Dictionary, x0: float, x1: float, y0: float, y1: float, dep: float, c: Color, m := "plaster") -> void:
	var t: MB = B["t"]; t.box(Vector3((x0 + x1) * .5, (y0 + y1) * .5, dep * .5), Vector3(x1 - x0, y1 - y0, dep), c, m, "b")
static func _quader(B: Dictionary, x: float, s: float, y0: float, y1: float, c: Color, hq := .42) -> void:
	var t: MB = B["t"]; var k := int((y1 - y0) / hq)
	for i in k: var w := .62 if i % 2 == 0 else .36; t.box(Vector3(x + s * w * .5, y0 + (i + .5) * hq, .02), Vector3(w, hq - .015, .045), c.lightened(.05 * (i % 3)), "plaster", "b")
## Satteldach oder Walm: P0 -> P1 Traufe vorn (links -> rechts von aussen), ia/ib Walmtiefe links/rechts (0 = Giebel)
static func _sattel(B: Dictionary, P: Array, ye: float, yr: float, ia: float, ib: float, ov: float, og: float, col: Color, sk := "", al := 1.0) -> void:
	_welt(B); var b: MB = B["b"]; var t: MB = B["t"]; var k: MB = B["k"]; var p0: Vector2 = P[0]; var p1: Vector2 = P[1]; var p2: Vector2 = P[2]; var p3: Vector2 = P[3]
	var u := (p1 - p0).normalized(); var vf := Vector2(-u.y, u.x); var u2 := (p3 - p2).normalized(); var vb := Vector2(-u2.y, u2.x); var ma := (p0 + p3) * .5; var mb := (p1 + p2) * .5; var ud := (mb - ma).normalized()
	var ha := p0.distance_to(p3) * .5; var hb := p1.distance_to(p2) * .5; var ga := og if ia <= 0.0 else ov * ia / ha; var gb := og if ib <= 0.0 else ov * ib / hb
	if "l" in sk: ga = 0.0
	if "r" in sk: gb = 0.0
	var ea := p0 + vf * ov - ud * ga; var eb := p1 + vf * ov + ud * gb; var ec := p2 + vb * ov + ud * gb; var ed := p3 + vb * ov - ud * ga; var y := ye - ov * (yr - ye) / ha
	var ra := ma + ud * (ia if ia > 0.0 else -ga); var rb := mb - ud * (ib if ib > 0.0 else -gb); var dc := col; dc.a = al
	var E := [Vector3(ea.x, y, ea.y), Vector3(eb.x, y, eb.y), Vector3(ec.x, y, ec.y), Vector3(ed.x, y, ed.y)]; var A := Vector3(ra.x, yr, ra.y); var Z := Vector3(rb.x, yr, rb.y); var F := [[E[0], E[1], Z, A], [E[2], E[3], A, Z]]
	if ib > 0.0 and not "r" in sk: F.append([E[1], E[2], Z])
	if ia > 0.0 and not "l" in sk: F.append([E[3], E[0], A])
	_flaechen(B, F, dc)
	for e: Array in [[E[0], E[1]], [E[2], E[3]]]:
		var g: Vector3 = e[0]; var h: Vector3 = e[1]; t.rod(g + Vector3(0, -.06, 0), h + Vector3(0, -.06, 0), .075, RINNE, 5, "std")
	if ib > 0.0 and not "r" in sk: t.rod(E[1], E[2], .075, RINNE, 5, "std"); t.rod(E[1], Z, .09, col.darkened(.1), 5); t.rod(E[2], Z, .09, col.darkened(.1), 5)
	if ia > 0.0 and not "l" in sk: t.rod(E[3], E[0], .075, RINNE, 5, "std"); t.rod(E[3], A, .09, col.darkened(.1), 5); t.rod(E[0], A, .09, col.darkened(.1), 5)
	t.rod(A, Z, .12, col.darkened(.12), 6)
## Dachflaechen mit Unterseite und Stirnkanten; jede Flaeche beginnt mit der Traufe
static func _flaechen(B: Dictionary, F: Array, c: Color) -> void:
	var b: MB = B["b"]; var k: MB = B["k"]; var d := Vector3(0, -.17, 0); var hc := Color(.36, .25, .19)
	for f: Array in F:
		var n := f.size()
		for i in range(1, n - 1): b.tri(f[0], f[i], f[i + 1], c, "li_zi"); b.tri(f[0] + d, f[i + 1] + d, f[i] + d, hc); k.tri(f[0], f[i], f[i + 1], hc)
		for i in n: var p: Vector3 = f[i]; var q: Vector3 = f[(i + 1) % n]; b.quad(p + d, q + d, q, p, hc)
## Zeltdach ueber einem Vieleck (Chor, Turm): P von links nach rechts, zu bei Rundum
static func _zelt(B: Dictionary, P: Array, ye: float, ap: Vector3, ov: float, col: Color, zu := false, al := 1.0) -> void:
	_welt(B); var c := col; c.a = al; var F: Array = []; var E: Array = []; var m := Vector2(ap.x, ap.z)
	for p: Vector2 in P: var l := p.distance_to(m); var e := p + (p - m) / l * ov; E.append(Vector3(e.x, ye - ov * (ap.y - ye) / l, e.y))
	for i in (E.size() if zu else E.size() - 1): F.append([E[i], E[(i + 1) % E.size()], ap])
	_flaechen(B, F, c)
## Dachgaube in Wandachsen: s = Dachsteigung, zi = Abstand der Stirn von der Wand; art 0 Schlepp, 1 Giebel
static func _gaube(B: Dictionary, x: float, ye: float, s: float, zi: float, w: float, h: float, sc: Color, dc: Color, art := 0) -> void:
	var b: MB = B["b"]; var y := ye + s * zi; var z := -zi; var a := x - w * .5; var e := x + w * .5; var g := y + h; var zb := z - h / s; var o := .16
	_fq(b, a, y - .1, e, g, z, sc); _fq(b, a + .10, y + .12, e - .10, g - .06, z + .015, Color(.93, .93, .92)); _fq(b, a + .18, y + .20, e - .18, g - .14, z + .03, Color(.13, .17, .19, .2), "li_gl"); _fq(b, x - .03, y + .2, x + .03, g - .14, z + .04, Color(.93, .93, .92))
	b.tri(Vector3(a, y, z), Vector3(a, g, z), Vector3(a, g, zb), sc.darkened(.1)); b.tri(Vector3(e, y, z), Vector3(e, g, zb), Vector3(e, g, z), sc.darkened(.1))
	if art == 0:
		var q := h / (s * .68); var yb := g + q * s * .32; b.quad(Vector3(a - o, g - .05, z + .25), Vector3(e + o, g - .05, z + .25), Vector3(e + o, yb, z - q), Vector3(a - o, yb, z - q), dc, "li_zi"); b.quad(Vector3(e + o, g - .12, z + .25), Vector3(a - o, g - .12, z + .25), Vector3(a - o, yb - .07, z - q), Vector3(e + o, yb - .07, z - q), HOLZ); _fq(b, a - o, g - .12, e + o, g - .05, z + .25, HOLZ)
		for sx: float in [a, e]: b.tri(Vector3(sx, g, z), Vector3(sx, yb, z - q), Vector3(sx, g, zb), sc.darkened(.1), "two")
	else:
		var k := g + w * .48; var zr := z - (k - y) / s; var f := z + .2
		b.tri(Vector3(a, g, z), Vector3(e, g, z), Vector3(x, k, z), sc); b.quad(Vector3(a - o, g - .1, zb), Vector3(a - o, g - .1, f), Vector3(x, k + .06, f), Vector3(x, k + .06, zr), dc, "li_zi"); b.quad(Vector3(e + o, g - .1, f), Vector3(e + o, g - .1, zb), Vector3(x, k + .06, zr), Vector3(x, k + .06, f), dc, "li_zi")
		b.quad(Vector3(a - o, g - .2, f), Vector3(x, k - .04, f), Vector3(x, k + .06, f), Vector3(a - o, g - .1, f), HOLZ, "two"); b.quad(Vector3(x, k - .04, f), Vector3(e + o, g - .2, f), Vector3(e + o, g - .1, f), Vector3(x, k + .06, f), HOLZ, "two")
## Strebepfeiler mit zwei Absaetzen und verzahnten Quadern
static func _strebe(B: Dictionary, x: float, y0: float, y1: float, w: float, dep: float, c: Color, zahn := true, m := "stone") -> void:
	var b: MB = B["b"]; var k: MB = B["k"]; var t: MB = B["t"]; var ym := lerpf(y0, y1, .52); var P := [Vector2(dep + .12, y0), Vector2(dep + .12, y0 + 1.0), Vector2(dep, y0 + 1.12), Vector2(dep, ym), Vector2(dep * .62, ym + .55), Vector2(dep * .62, y1 - .9), Vector2(.03, y1)]; var a := x - w * .5; var e := x + w * .5
	for i in P.size() - 1:
		var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]; b.quad(Vector3(a, p.y, p.x), Vector3(e, p.y, p.x), Vector3(e, q.y, q.x), Vector3(a, q.y, q.x), c, m)
		b.quad(Vector3(a, p.y, 0), Vector3(a, p.y, p.x), Vector3(a, q.y, q.x), Vector3(a, q.y, 0), c, m); b.quad(Vector3(e, p.y, p.x), Vector3(e, p.y, 0), Vector3(e, q.y, 0), Vector3(e, q.y, q.x), c, m)
	k.box(Vector3(x, (y0 + ym) * .5, dep * .5), Vector3(w, ym - y0, dep), c)
	if zahn:
		for i in int((y1 - y0 - 1.0) / .84): t.box(Vector3(x, y0 + 1.2 + i * .84, .018), Vector3(w + .52, .40, .04), c, "plaster", "b")
static func _figur(t: MB, p: Vector3, h: float, c: Color, m := "stone") -> void:
	t.lathe(p, [Vector2(.17 * h, 0), Vector2(.155 * h, .05 * h), Vector2(.145 * h, .30 * h), Vector2(.12 * h, .52 * h), Vector2(.10 * h, .60 * h), Vector2(.13 * h, .70 * h), Vector2(.145 * h, .76 * h), Vector2(.10 * h, .82 * h), Vector2(.04 * h, .845 * h), Vector2(.038 * h, .87 * h)], c, 12, m, Basis.from_scale(Vector3(1, 1, .82))); t.ball(p + Vector3(0, .925 * h, .008 * h), .068 * h, c, 9, m, Vector3(.88, 1.15, .95))
	for x: float in [-1.0, 1.0]: t.rod(p + Vector3(x * .135 * h, .76 * h, 0), p + Vector3(x * .15 * h, .60 * h, .05 * h), .036 * h, c, 6, m); t.rod(p + Vector3(x * .15 * h, .60 * h, .05 * h), p + Vector3(x * .02 * h, .62 * h, .15 * h), .032 * h, c, 6, m)
	for i in 5: var x := (i - 2) * .055 * h; t.rod(p + Vector3(x * 1.25, .01 * h, .125 * h - absf(x) * .35), p + Vector3(x * .7, .50 * h, .092 * h - absf(x) * .3), .016 * h, c.darkened(.08), 4, m)
static func _kreuz(t: MB, p: Vector3, h: float, c: Color, m := "metal") -> void: t.box(p + Vector3(0, h * .5, 0), Vector3(h * .07, h, h * .07), c, m); t.box(p + Vector3(0, h * .68, 0), Vector3(h * .55, h * .07, h * .07), c, m)
## Fachwerk auf einer Wand: Schwellen, Staender, Streben
static func _fach(B: Dictionary, x0: float, x1: float, y0: float, y1: float, k: int, c: Color, streben := true) -> void:
	var t: MB = B["t"]; var w := .16; var z := .045
	for y: float in [y0, (y0 + y1) * .5, y1]: _fq(t, x0, y - w * .5, x1, y + w * .5, z, c)
	for i in k + 1:
		var x := lerpf(x0, x1, float(i) / k); _fq(t, x - w * .5, y0, x + w * .5, y1, z + .004, c)
		if streben and i < k and i % 3 != 1: var v := lerpf(x0, x1, (i + 1.0) / k); var g := y0 if i % 2 == 0 else y1; var h := y1 if i % 2 == 0 else y0; _latte(t, Vector2(x, g), Vector2(v, h), w * .9, z - .004, c)
static func _latte(t: MB, p: Vector2, q: Vector2, w: float, z: float, c: Color) -> void:
	var d := (q - p).normalized(); var o := Vector2(-d.y, d.x) * w * .5; t.quad(_v3(p - o, z), _v3(q - o, z), _v3(q + o, z), _v3(p + o, z), c)
static func _rohr(n: MB, a: Vector2, y0: float, y1: float) -> void: n.rod(Vector3(a.x, y0, a.y), Vector3(a.x, y1, a.y), .055, RINNE, 6)
static func _kamin(B: Dictionary, x: float, z: float, y: float, h: float, c := Color(.80, .77, .72)) -> void:
	_welt(B); var b: MB = B["b"]; b.box(Vector3(x, y + h * .5, z), Vector3(.75, h, .6), c, "plaster", "d"); b.box(Vector3(x, y + h + .06, z), Vector3(.92, .12, .76), c.darkened(.25), "plaster")
static func _h3(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
static func _ry(a: Vector2, c: Vector2) -> float:
	var d := (c - a).normalized(); return atan2(-d.y, d.x)

# ==== Kloster: Torbau
static func _torfluegel(n: Node3D) -> void:
	var B := _neu(); var y := 181.35; var sk := Color(.62, .42, .39)
	# Westfluegel (rechts vom Tor)
	var a := Vector2(1278.19, 1505.06); var c := Vector2(1256.2, 1504.35); var l := a.distance_to(c); var o := _reihe(1.6, l - .8, 7, 185.55, 1.05, 1.45, "tor")
	o.append_array(_reihe(4.6, l - .8, 6, 182.45, 1.05, 1.40, "tor")); _wand(B, a, c, y - 1.0, 188.1, o, PUTZ); _band(B, 0, l, y - 1.0, y + .35, .06, sk)
	for i in 3: _gaube(B, 4.4 + i * 5.6, 188.1, 1.0, 1.4, 1.5, .75, Color(.70, .30, .24), BRAUND)
	var e := Vector2(1278.29, 1514.68); l = e.distance_to(a); o = [[2.2, y + .15, 1.25, 2.5, "rundtuer"], [5.4, 182.45, 1.05, 1.4, "tor"], [2.2, 185.55, 1.05, 1.45, "tor"], [5.4, 185.55, 1.05, 1.45, "tor"], [8.0, 185.55, 1.05, 1.45, "tor"]]
	_wand(B, e, a, y - 1.0, 188.1, o, PUTZ); _band(B, 0, 1.3, y - 1.0, y + .35, .06, sk); _band(B, 3.1, l, y - 1.0, y + .35, .06, sk)
	_wand(B, Vector2(1267.63, 1514.49), e, y - 1.0, 188.1, _reihe(.6, 10.2, 4, 185.55, 1.05, 1.45, "tor") + _reihe(.6, 10.2, 4, 182.45, 1.05, 1.4, "tor"), PUTZ); _band(B, 0, 10.6, y - 1.0, y + .35, .06, sk)
	_wand(B, Vector2(1256.2, 1504.35), Vector2(1253.85, 1506.67), 178.5, 188.1, [], PUTZ)
	_sattel(B, [a, c, Vector2(1255.9, 1514.4), e], 188.1, 193.0, 4.7, 4.7, .45, .3, BRAUND); _kamin(B, 1263.5, 1509.0, 192.0, 2.6, Color(.72, .42, .34))
	# Ostfluegel mit Knick
	var p0 := Vector2(1310.76, 1505.73); var p1 := Vector2(1284.33, 1505.10); var p2 := Vector2(1284.36, 1514.22); var p3 := Vector2(1309.99, 1515.06); var q0 := Vector2(1335.22, 1524.0); var q3 := Vector2(1329.96, 1530.29); var ye := 188.1
	l = p0.distance_to(p1); o = _reihe(.6, l - 1.6, 9, 185.55, 1.05, 1.45, "tor") + _reihe(.6, l - 1.6, 9, 182.55, 1.05, 1.35, "tor"); _wand(B, p0, p1, y - 1.0, ye, o, PUTZ); _band(B, 0, l, y - 1.0, y + .4, .06, sk)
	for i in 4: _gaube(B, 3.6 + i * 6.0, ye, 1.1, 1.3, 1.5, .75, Color(.70, .30, .24), BRAUND)
	l = q0.distance_to(p0); o = _reihe(.8, l - .4, 10, 185.65, 1.05, 1.45, "tor") + _reihe(.8, l - .4, 10, 182.95, 1.05, 1.25, "tor"); _wand(B, q0, p0, y - 1.0, ye, o, PUTZ); _band(B, 0, l, y - 1.0, y + .9, .06, sk)
	for i in 4: _gaube(B, 4.0 + i * 7.0, ye, 1.1, 1.3, 1.5, .75, Color(.70, .30, .24), BRAUND)
	l = p2.distance_to(p3); o = _reihe(.6, l, 8, 185.55, 1.05, 1.45, "tor"); for i in 8: o.append([2.2 + i * 3.17, y + .15 if i % 3 == 1 else 182.45, 1.3 if i % 3 == 1 else 1.05, 2.5 if i % 3 == 1 else 1.4, "rundtuer" if i % 3 == 1 else "tor"])
	_wand(B, p2, p3, y - 1.0, ye, o, PUTZ)
	l = p3.distance_to(q3); o = _reihe(.6, l, 7, 185.65, 1.05, 1.45, "tor"); for i in 7: o.append([2.4 + i * 3.45, 182.35 if i % 3 == 1 else 183.0, 2.2 if i % 3 == 1 else 1.05, 2.5 if i % 3 == 1 else 1.2, "rundtuer" if i % 3 == 1 else "tor"])
	_wand(B, p3, q3, y - 1.0, ye, o, PUTZ)
	_giebel(B, q3, q0, y - 1.0, ye, 192.9, _reihe(.6, 7.6, 2, 185.65, 1.05, 1.45, "tor") + _reihe(.6, 7.6, 2, 183.0, 1.05, 1.25, "tor") + [[4.1, 189.0, .9, 1.2, "tor"]], PUTZ)
	_giebel(B, p1, p2, y - 1.0, ye, 192.9, [[4.6, 182.45, 1.05, 1.4, "tor"], [7.0, 182.45, 1.05, 1.4, "tor"], [4.6, 185.55, 1.05, 1.45, "tor"], [7.0, 185.55, 1.05, 1.45, "tor"]], PUTZ)
	_sattel(B, [p0, p1, p2, p3], ye, 192.9, 0, 0, .45, .15, BRAUND, "l"); _sattel(B, [q0, p0, p3, q3], ye, 192.9, 0, 0, .45, .3, BRAUND, "r"); _kamin(B, 1298.0, 1509.0, 192.2, 1.9); _kamin(B, 1322.0, 1517.5, 192.2, 1.9)
	_fertig(n, B)
static func _torbau(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1285.20, 1504.62); var c := Vector2(1277.30, 1504.42); var y := hy(1281.3, 1504.0); var b: MB = B["b"]; var t: MB = B["t"]; var k: MB = B["k"]; var s1 := Color(.66, .57, .51); var s2 := Color(.69, .49, .43); var gd := Color(.62, .55, .49)
	_auf(B, a, c); var m := 3.95; var d := 3.4
	for sx: float in [-1.0, 1.0]:
		var x := m + sx * 2.92; b.box(Vector3(x, y + 1.9, -d * .5), Vector3(2.06, 4.9, d), s1, "stone", "d"); k.box(Vector3(x, y + 4.0, -d * .5), Vector3(2.06, 9.0, d), s1)
		# Pfeiler: Sockel, Quaderbaender, Kaempfer
		t.box(Vector3(x + sx * .18, y + .45, .10), Vector3(1.50, .95, .28), s2.darkened(.1), "stone", "b"); t.box(Vector3(x + sx * .18, y + 1.02, .13), Vector3(1.62, .16, .34), s1, "stone", "b")
		for i in 8: t.box(Vector3(x + sx * .18, y + 1.42 + i * .72, .07), Vector3(1.30 if i % 2 else 1.44, .66, .16 if i % 2 else .22), s2 if i % 3 == 1 else s1, "stone", "b")
		t.box(Vector3(m + sx * 2.0, y + 4.32, .10), Vector3(.62, .26, .30), s1.lightened(.06), "stone", "b")
		b.box(Vector3(m + sx * 1.87, y + 2.1, -2.6), Vector3(.12, 4.2, 1.6), Color(.22, .13, .10), "wood")
	b.box(Vector3(m, y + 6.25, -d * .5), Vector3(7.9, 3.8, d), s1, "stone"); b.box(Vector3(m, y + 4.32, -d * .5), Vector3(3.8, .10, d - .1), s1.darkened(.3), "stone")
	# Bogen mit Wappenrelief
	var ce := Vector3(m, y + 4.50, .0); var sg := 14
	for i in sg:
		var u := PI * i / sg; var v := PI * (i + 1) / sg; var p := Vector3(cos(u), sin(u), 0); var q := Vector3(cos(v), sin(v), 0)
		for r: Array in [[1.72, 2.02, .12, s2], [2.02, 2.34, .20, s1]]:
			var r0: float = r[0]; var r1: float = r[1]; var z: float = r[2]; var cc: Color = r[3]; var zz := Vector3(0, 0, z); t.quad(ce + p * r0 + zz, ce + p * r1 + zz, ce + q * r1 + zz, ce + q * r0 + zz, cc, "stone"); t.quad(ce + p * r1, ce + q * r1, ce + q * r1 + zz, ce + p * r1 + zz, cc.darkened(.1), "stone"); t.quad(ce + q * r0, ce + p * r0, ce + p * r0 + zz, ce + q * r0 + zz, cc.darkened(.2), "stone")
	t.box(ce + Vector3(0, 2.15, .15), Vector3(.46, .72, .34), s1.lightened(.05), "stone", "b"); t.ball(ce + Vector3(0, .78, .06), .42, gd, 10, "stone", Vector3(.85, 1.15, .45)); t.ball(ce + Vector3(0, 1.36, .08), .16, gd, 8, "stone")
	for sx: float in [-1.0, 1.0]: _figur(t, ce + Vector3(sx * .98, .10, .02), 1.12, gd); t.rod(ce + Vector3(sx * .35, 1.25, .08), ce + Vector3(sx * .85, .85, .08), .07, gd, 5, "stone"); t.box(ce + Vector3(sx * .55, .12, .06), Vector3(.5, .12, .12), gd, "stone", "b")
	# Gebaelk, Attika mit zwei Luken, Dreiecksgiebel
	t.box(Vector3(m, y + 7.02, .12), Vector3(8.0, .22, .30), s2, "stone", "b"); t.box(Vector3(m, y + 7.24, .22), Vector3(8.3, .20, .50), s1.lightened(.06), "stone", "b")
	for sx: float in [-1.0, 1.0]: t.box(Vector3(m + sx * 1.45, y + 7.78, .012), Vector3(1.05, .52, .03), Color(.05, .05, .05), "std", "b"); t.box(Vector3(m + sx * 1.45, y + 7.46, .06), Vector3(1.4, .10, .14), s1, "stone", "b")
	var g := y + 8.15; var hh := 1.95; var w := 4.25
	for z: float in [.0, -d]:
		var f := 1.0 if z == 0.0 else -1.0; var L := Vector3(m - f * w, g, z); var R := Vector3(m + f * w, g, z); var T := Vector3(m, g + hh, z); b.tri(L, R, T, s1.darkened(.05), "stone"); var o := Vector3(0, 0, f * .45); var up := Vector3(0, .34, 0)
		for e: Array in [[L, T], [T, R]]:
			var p: Vector3 = e[0]; var q: Vector3 = e[1]; t.quad(p + o, q + o, q + o + up, p + o + up, s1.lightened(.04), "stone"); t.quad(q + o, p + o, p, q, s1.darkened(.25), "stone")
		t.box(Vector3(m, g, z + f * .22), Vector3(w * 2.0, .20, .50), s1.lightened(.05), "stone", "b" if f > 0.0 else "f")
	var u3 := Vector3(0, .36, 0)
	for sx: float in [-1.0, 1.0]:
		var p := Vector3(m + sx * w, g, .45) + u3; var q := Vector3(m, g + hh, .45) + u3; var bk := Vector3(0, 0, -d - .9)
		if sx < 0.0: b.quad(p, q, q + bk, p + bk, Color(.36, .34, .33), "stone")
		else: b.quad(q, p, p + bk, q + bk, Color(.36, .34, .33), "stone")
	b.box(Vector3(m, g + hh * .42, .05), Vector3(.62, .66, .12), Color(.62, .24, .19), "stone", "b"); t.lathe(Vector3(m + .75, g + hh * .36, .02), [Vector2(.34, 0), Vector2(.30, .08), Vector2(0, .10)], gd, 12, "stone", Basis(Vector3.RIGHT, PI / 2))
	for q: Array in [[0.0, hh + .30, 1.25, Color(.74, .36, .26)], [-3.75, .55, 1.05, Color(.70, .56, .46)], [3.75, .55, 1.05, Color(.70, .56, .46)]]:
		var x: float = q[0]; var hy0: float = q[1]; var s: float = q[2]; var uc: Color = q[3]; var p := Vector3(m + x, g + hy0, -.25); t.lathe(p, [Vector2(.46 * s, 0), Vector2(.30 * s, .26 * s)], Color(.62, .66, .68), 4, "zinc")
		t.lathe(p + Vector3(0, .24 * s, 0), [Vector2(.18 * s, 0), Vector2(.13 * s, .14 * s), Vector2(.34 * s, .52 * s), Vector2(.38 * s, .62 * s), Vector2(.17 * s, .70 * s), Vector2(.15 * s, .86 * s), Vector2(.17 * s, 1.0 * s), Vector2(.0, 1.18 * s)], uc, 10, "stone")
	# Schild und Poller davor
	t.box(Vector3(m + 2.95, y + 1.95, .20), Vector3(.66, .42, .04), Color(.90, .90, .88)); _welt(B)
	for x: float in [1276.4, 1279.0, 1281.3, 1283.6, 1286.2]:
		var p := Vector3(x, hy(x, 1501.0), 1501.0); t.cyl(p, .055, .92, Color(.62, .63, .62), 8, "metal"); t.ball(p + Vector3(0, .95, 0), .075, Color(.66, .67, .66), 8, "metal")
	_fertig(n, B); Sites.lamp(n, Vector3(1281.3, y + 3.9, 1506.3), 1.1, 8.0)
# Bruecke am Klosterplatz: Platte kommt aus der Karte, hier Randbalken, Gelaender, Widerlager, Laternen
static func _bruecke(n: Node3D) -> void:
	var B := _neu(); var t: MB = B["t"]; var b: MB = B["b"]; var k: MB = B["k"]; var p := Vector2(1254.6, 1473.6); var q := Vector2(1269.6, 1480.8); var d := (q - p).normalized(); var s := Vector2(-d.y, d.x); var y0 := maxf(hy(p.x - d.x * 2.0, p.y - d.y * 2.0), 180.4); var y1 := hy(q.x + d.x, q.y + d.y); var l := p.distance_to(q); var gr := Color(.42, .44, .43)
	for sx: float in [-1.0, 1.0]:
		var a := p + s * sx * 3.75; var e := q + s * sx * 3.75; var A := Vector3(a.x, y0, a.y); var E := Vector3(e.x, y1, e.y); var up := Vector3(0, 1, 0)
		_strich(b, A + up * .04, E + up * .04, .30, .22, Color(.60, .59, .56), "stone"); _strich(b, A - up * .28, E - up * .28, .16, .42, Color(.20, .15, .13), "std")
		_strich(t, A + up * 1.14, E + up * 1.14, .07, .06, gr, "metal"); _strich(t, A + up * .26, E + up * .26, .04, .04, gr, "metal"); k.quad(A, E, E + up * 1.15, A + up * 1.15, gr)
		var c := int(l / .13)
		for i in c + 1:
			var v := A.lerp(E, float(i) / c); var dick := .026 if i % 14 == 0 else .010; t.box(v + up * .62, Vector3(dick * 2.0, 1.04, dick * 2.0), gr, "metal", "td")
		for g: Vector3 in [A, E]:
			var m := g; _laterne(t, Vector3(m.x, m.y, m.z) + Vector3(s.x, 0, s.y) * sx * .45)
	# Widerlager aus Buntsandstein unter beiden Enden
	for e: Array in [[p + d * 1.2, 1.0], [q - d * 1.2, -1.0]]:
		var c: Vector2 = e[0]; var f: float = e[1]; var u := c - s * f * 5.6; var v := c + s * f * 5.6; _wand(B, v, u, 176.5, minf(y0, y1) - .12, [], Color(.62, .43, .38), "stone")
	_fertig(n, B, 320.0)
static func _strich(b: MB, p: Vector3, q: Vector3, w: float, h: float, c: Color, m: String) -> void:
	var d := q - p; var l := d.length(); var x := d / l; var z := x.cross(Vector3.UP).normalized(); var o := b.xf; b.xf = o * Transform3D(Basis(x, z.cross(x), z), (p + q) * .5); b.box(Vector3.ZERO, Vector3(l, h, w), c, m); b.xf = o
static func _laterne(t: MB, p: Vector3) -> void:
	t.lathe(p, [Vector2(.15, 0), Vector2(.12, .5), Vector2(.06, .62), Vector2(.045, 2.9), Vector2(.10, 3.0), Vector2(.05, 3.1)], EISEN, 8, "metal"); t.lathe(p + Vector3(0, 3.1, 0), [Vector2(.11, 0), Vector2(.19, .42)], Color(1, .86, .62), 6, "emit"); t.lathe(p + Vector3(0, 3.52, 0), [Vector2(.24, 0), Vector2(.14, .14), Vector2(.05, .24), Vector2(0, .34)], EISEN, 6, "metal")

# ==== Kloster: Kirche
static func _kirche(n: Node3D) -> void:
	var B := _neu(); var y := 182.6; var N1 := Vector2(1345.5, 1589.35); var N0 := Vector2(1291.1, 1589.6); var S0 := Vector2(1291.2, 1601.6); var S1 := Vector2(1345.6, 1601.3); var C1 := Vector2(1348.9, 1592.9); var C2 := Vector2(1348.9, 1598.0); var ye := 197.4; var yr := 206.2
	var xs := [1338.2, 1328.9, 1318.9, 1312.3, 1297.0]; var o: Array = []
	for x: float in xs: o.append([N1.x - x, 188.4, 1.35, 6.4, "kirche"])
	o.append([N1.x - 1311.9, 184.2, .5, .8, "schlitz"]); o.append([N1.x - 1298.6, 183.3, .6, .9, "schlitz"])
	_wand(B, N1, N0, y - 1.0, ye, o, WEISS); var l := N1.distance_to(N0); _band(B, 0, l, y - 1.0, y + 1.1, .10, ROT.darkened(.1)); _band(B, 0, l, 187.55, 187.75, .12, ROT.lightened(.08)); _band(B, 0, l, ye - .55, ye - .1, .16, ROT); _quader(B, l, -1.0, y + 1.0, ye - .5, ROT)
	for x: float in [1341.0, 1335.0, 1322.2, 1315.5, 1300.3, 1293.9]: _strebe(B, N1.x - x, y - .6, 196.5, .95, 1.5, ROT)
	# runder Treppenturm und Pultdach-Anbau
	_welt(B); var b: MB = B["b"]; var t: MB = B["t"]; var k: MB = B["k"]; var tc := Vector3(1307.9, y - .6, 1589.7); b.lathe(tc, [Vector2(2.2, 0), Vector2(2.2, 1.4), Vector2(2.1, 1.5), Vector2(2.1, 14.4)], WEISS, 18, "plaster"); k.cyl(tc, 2.15, 14.4, WEISS, 8); t.lathe(tc + Vector3(0, 13.9, 0), [Vector2(2.12, 0), Vector2(2.3, .2), Vector2(2.3, .45)], ROT, 18, "plaster")
	b.lathe(tc + Vector3(0, 14.35, 0), [Vector2(2.6, 0), Vector2(1.5, .9), Vector2(0, 2.6)], BRAUND, 12, "li_zi")
	for u: Array in [[1307.2, 194.3], [1307.0, 189.0]]: var ux: float = u[0]; var uy: float = u[1]; t.box(Vector3(ux, uy, 1587.62), Vector3(.75, 1.0, .22), ROT, "plaster"); t.box(Vector3(ux, uy, 1587.50), Vector3(.40, .62, .04), Color(.05, .05, .05))
	var v0 := Vector2(1305.7, 1587.2); var v1 := Vector2(1302.7, 1587.2); _wand(B, v0, v1, y - .6, y + 2.6, [[1.5, y, 1.7, 2.1, "tuer"]], ROT, "stone"); _wand(B, v1, Vector2(1302.7, 1589.5), y - .6, y + 3.0, [], WEISS); _welt(B)
	b.quad(Vector3(1305.9, y + 2.3, 1586.6), Vector3(1302.3, y + 2.3, 1586.6), Vector3(1302.3, y + 4.4, 1589.55), Vector3(1305.9, y + 4.4, 1589.55), BRAUND, "li_zi"); b.quad(Vector3(1302.3, y + 2.15, 1586.6), Vector3(1305.9, y + 2.15, 1586.6), Vector3(1305.9, y + 4.2, 1589.55), Vector3(1302.3, y + 4.2, 1589.55), HOLZ)
	# Chor 5/8, Sued- und Westseite
	for e: Array in [[C1, N1], [C2, C1], [S1, C2]]: var p: Vector2 = e[0]; var q: Vector2 = e[1]; var cl := p.distance_to(q); _wand(B, p, q, y, ye, [[cl * .5, 188.0, 1.7, 7.2, "chor"]], WEISS); _band(B, 0, cl, y, y + 1.6, .10, ROT); _band(B, 0, cl, 187.2, 187.4, .12, ROT); _band(B, 0, cl, ye - .55, ye - .1, .16, ROT)
	_wand(B, S0, S1, y, ye, [[S1.x - 1291.2 - 4.6, 189.0, 1.4, 6.0, "chor"]], WEISS); _band(B, 44.5, 54.4, y, y + 1.6, .10, ROT); _band(B, 0, 54.4, ye - .55, ye - .1, .16, ROT); _strebe(B, 50.1, y, 196.5, .9, 1.5, ROT)
	_giebel(B, N0, S0, 194.0, ye, yr, [[6.0, 202.4, .8, 1.3, "schlitz"]], WEISS)
	for e: Array in [[N1, Vector2(1, -1)], [C1, Vector2(1.6, -.7)], [C2, Vector2(1.6, .7)], [S1, Vector2(1, 1)]]:
		var p: Vector2 = e[0]; var dv: Vector2 = e[1]; dv = dv.normalized(); var r := Vector2(dv.y, -dv.x); _auf(B, p - dv * .25 - r, p - dv * .25 + r)
		if b.xf.basis.z.dot(Vector3(dv.x, 0, dv.y)) < 0.0: _auf(B, p - dv * .25 + r, p - dv * .25 - r)
		_strebe(B, 1.0, y, 196.4, .9, 1.75, ROT, false)
	_sattel(B, [N1, N0, S0, S1], ye, yr, 1.7, 0, .55, .25, BRAUND, "l"); _zelt(B, [S1, C2, C1, N1], ye, Vector3(1343.8, yr, 1595.4), .55, ROTD.darkened(.12))
	_auf(B, N1, N0)
	for x: float in [14.0, 26.0, 46.0]: _gaube(B, x, ye, 1.46, 1.6, 1.3, .7, ROTD, BRAUND)
	# Dachreiter mit welscher Haube
	_welt(B); var q := Vector3(1316.0, yr - 1.2, 1595.45); var sl := Color(.29, .32, .36)
	b.lathe(q, [Vector2(1.75, 0), Vector2(1.15, 1.6), Vector2(1.05, 3.2), Vector2(1.25, 3.3), Vector2(1.25, 3.5)], sl, 8, "std"); b.lathe(q + Vector3(0, 3.5, 0), [Vector2(.62, 0), Vector2(.62, 1.9)], Color(.08, .08, .08), 8)
	for i in 8: var w := TAU * i / 8; var r := Vector3(cos(w), 0, sin(w)); b.rod(q + r * 1.0 + Vector3(0, 3.5, 0), q + r * 1.0 + Vector3(0, 5.4, 0), .13, Color(.35, .29, .25), 5)
	b.lathe(q + Vector3(0, 5.35, 0), [Vector2(1.0, 0), Vector2(1.32, .12), Vector2(1.36, .3), Vector2(1.55, .95), Vector2(1.45, 1.6), Vector2(.95, 2.2), Vector2(.50, 2.65), Vector2(.42, 2.9), Vector2(.46, 3.0), Vector2(.40, 3.05), Vector2(.36, 4.0), Vector2(.56, 4.1), Vector2(.72, 4.55), Vector2(.60, 5.0), Vector2(.26, 5.4), Vector2(.10, 5.8), Vector2(.05, 6.9)], sl, 10)
	b.ball(q + Vector3(0, 12.3, 0), .17, Color(.80, .64, .25), 8, "metal"); _kreuz(b, q + Vector3(0, 12.4, 0), 1.3, Color(.30, .28, .24)); _fertig(n, B, 900.0)
# ==== Fuerstenkapelle
static func _kapelle(n: Node3D) -> void:
	var B := _neu(); var y := 183.2; var pc := Color(.86, .74, .56); var st := Color(.70, .47, .41); var he := Color(.86, .82, .74); var W0 := Vector2(1324.8, 1573.10); var W1 := Vector2(1324.88, 1584.90); var ye := 193.0; var yr := 199.6; var l := W0.distance_to(W1); var m := l * .5
	_giebel(B, W0, W1, y - 1.0, ye, yr + .15, [[m, y + .15, 1.35, 2.75, "tuer"], [m, y + 5.6, 1.25, 3.4, "spitz"], [m - 3.45, y + 1.0, 1.9, 2.1, "bogen"], [m + 3.45, y + 1.0, 1.9, 2.1, "bogen"]], pc)
	var t: MB = B["t"]; var b: MB = B["b"]; _band(B, 0, l, y - 1.0, y + .75, .12, st); _band(B, .2, l - .2, ye + .20, ye + .42, .16, st); var dk := Color(.13, .14, .15, .8)
	# Fensterrosen
	for q: Array in [[-3.2, y + 7.9, .92], [3.2, y + 7.9, .92], [0.0, yr - 2.2, .85]]:
		var x: float = q[0]; var qy: float = q[1]; var r: float = q[2]; var c := Vector3(m + x, qy, .03); t.lathe(c, [Vector2(r, 0), Vector2(0, .001)], dk, 16, "li_gl", Basis(Vector3.RIGHT, PI / 2)); _reif(t, c + Vector3(0, 0, .08), r + .10, .20, st, 16, "plaster", .08); _reif(t, c + Vector3(0, 0, .06), r * .32, .07, st, 8, "plaster")
		for i in 6: var a := TAU * i / 6; var e := Vector2(cos(a), sin(a)); _latte(t, Vector2(c.x, c.y) + e * r * .3, Vector2(c.x, c.y) + e * r * .92, .08, .10, st); _reif(t, c + Vector3(cos(a + PI / 6) * r * .66, sin(a + PI / 6) * r * .66, .055), r * .25, .05, st, 7)
	# Blendmasswerk im Giebel
	for i in range(-4, 5):
		if i == 0: continue
		var x := i * 1.12; var top := yr - absf(x) * (yr - ye) / m - 1.25; _fq(t, m + x - .05, ye + .42, m + x + .05, top, .06, st, "plaster")
		if absf(x) < 4.2: _latte(t, Vector2(m + x, top - .1), Vector2(m + x - .52 * signf(x), top + .62), .10, .06, st); _latte(t, Vector2(m + x - 1.02 * signf(x), top - .1), Vector2(m + x - .50 * signf(x), top + .62), .10, .06, st)
	for sx: float in [-1.0, 1.0]:
		var oa := Vector2(m + sx * (m - .05), ye + .1); var ob := Vector2(m, yr + .12)
		if sx < 0.0: _latte(t, oa, ob, .30, .16, st)
		else: _latte(t, ob, oa, .30, .16, st)
		# Portalfialen, Heilige auf Konsolen mit Baldachin
		var px := m + sx * 1.35; t.box(Vector3(px, y + 3.6, .16), Vector3(.24, 6.6, .28), he, "stone", "b"); t.lathe(Vector3(px, y + 6.9, .16), [Vector2(.20, 0), Vector2(.06, 1.3), Vector2(.12, 1.36), Vector2(0, 1.5)], he, 6, "stone")
		var fx := m + sx * 3.3; t.lathe(Vector3(fx, y + 3.45, .20), [Vector2(.10, 0), Vector2(.32, .36), Vector2(.32, .44)], st, 8, "stone"); _figur(t, Vector3(fx, y + 3.9, .24), 1.75, he); t.lathe(Vector3(fx, y + 5.85, .24), [Vector2(.30, 0), Vector2(.34, .16), Vector2(.10, .9), Vector2(.03, 1.5)], st, 6, "stone")
	# Wimperg ueber der Tuer mit Masswerk
	t.quad(Vector3(m - 1.25, y + 3.1, .10), Vector3(m - .75, y + 3.1, .10), Vector3(m, y + 5.0, .10), Vector3(m, y + 5.6, .10), he, "stone"); t.quad(Vector3(m + .75, y + 3.1, .10), Vector3(m + 1.25, y + 3.1, .10), Vector3(m, y + 5.6, .10), Vector3(m, y + 5.0, .10), he, "stone"); _reif(t, Vector3(m, y + 3.85, .12), .42, .10, he, 10, "stone"); _figur(t, Vector3(m, yr - 5.1, .22), 1.6, he)
	for sx: float in [-1.0, 1.0]: t.box(Vector3(m + sx * .95, y + 1.6, .10), Vector3(.40, 3.2, .20), he, "stone", "b")
	_latte(t, Vector2(m - 1.2, y + 5.35), Vector2(m + 1.2, y + 5.35), .16, .12, he)
	# Eckfiale rechts
	t.box(Vector3(l + .05, y + 5.0, .15), Vector3(.75, 12.0, .75), st, "stone", "d"); t.lathe(Vector3(l + .05, y + 11.0, .15), [Vector2(.62, 0), Vector2(.60, .3), Vector2(.36, .5), Vector2(.36, 2.2), Vector2(.52, 2.4), Vector2(.10, 5.0), Vector2(.22, 5.1), Vector2(.0, 5.4)], st, 8, "stone")
	# Laengswaende, Chor
	var E := [Vector2(1341.2, 1585.0), Vector2(1343.9, 1583.6), Vector2(1345.7, 1580.5), Vector2(1345.7, 1577.3), Vector2(1343.9, 1574.6), Vector2(1341.1, 1573.1)]
	_wand(B, W1, E[0], y, ye, [[4.5, y + 3.4, 1.5, 5.0, "chor"], [12.5, y + 3.4, 1.5, 5.0, "chor"]], pc); _strebe(B, 8.5, y, 191.8, .75, .8, st, false); _strebe(B, 16.2, y, 191.8, .75, .8, st, false)
	for i in 5:
		var p: Vector2 = E[i]; var q: Vector2 = E[i + 1]; var cl := p.distance_to(q); var ops: Array = []
		if cl > 2.5: ops = [[cl * .5, y + 3.4, 1.3, 5.0, "chor"]]
		_wand(B, p, q, y, ye, ops, pc); _band(B, 0, cl, y, y + .8, .1, st); _strebe(B, 0.0, y, 191.8, .6, .8, st, false)
	_wand(B, E[5], W0, y, ye, [[12.8, y + 3.4, 1.5, 5.0, "chor"]], pc)
	_sattel(B, [E[5], W0, W1, E[0]], ye, yr, .01, 0, .35, .2, BRAUND, "l"); _zelt(B, E, ye, Vector3(1341.1, yr, 1579.05), .35, BRAUND)
	# kleine Nordapsis
	var A := [Vector2(1335.5, 1573.1), Vector2(1335.4, 1569.9), Vector2(1337.3, 1568.4), Vector2(1339.2, 1569.8), Vector2(1339.2, 1573.1)]; A.reverse()
	for i in 4: var p: Vector2 = A[i]; var q: Vector2 = A[i + 1]; var ops: Array = [[p.distance_to(q) * .5, y + 1.6, .8, 2.2, "spitz"]]; _wand(B, p, q, y, 187.6, ops, pc)
	_zelt(B, A, 187.6, Vector3(1337.3, 189.9, 1572.9), .3, BRAUND)
	# Verbindungsbau zur Kirche mit Spitzbogentor
	var V0 := Vector2(1325.3, 1585.3); var V1 := Vector2(1325.3, 1589.3); _wand(B, V0, V1, y - .6, 190.4, [[2.0, y - .1, 2.9, 3.9, "bogen"], [1.0, y + 4.9, .7, 1.2, "stein"]], pc); _band(B, 0, 4.0, y + 4.25, y + 4.45, .14, st); _figur(B["t"], Vector3(2.7, y + 4.7, .2), 1.35, he)
	_welt(B); b.box(Vector3(1330.0, y + 5.6, 1587.3), Vector3(9.4, 2.9, 4.2), pc, "plaster", "l"); b.quad(Vector3(1324.9, 190.3, 1584.9), Vector3(1324.9, 190.3, 1589.5), Vector3(1329.5, 191.6, 1589.5), Vector3(1329.5, 191.6, 1584.9), BRAUND, "li_zi")
	# Dachreiter: gruener Kupfersockel, steiler Helm
	var q := Vector3(1328.0, yr - .9, 1579.0); b.lathe(q, [Vector2(1.05, 0), Vector2(.92, 2.6)], KUPF, 6, "zinc")
	for i in 6: var a := TAU * (i + .5) / 6; b.box(q + Vector3(cos(a) * .88, 1.6, sin(a) * .88), Vector3(.30, 1.0, .30), Color(.12, .10, .09)); t.lathe(q + Vector3(cos(a) * .98, 2.3, sin(a) * .98), [Vector2(.13, 0), Vector2(0, 1.1)], KUPF, 4, "zinc")
	b.lathe(q + Vector3(0, 2.6, 0), [Vector2(1.10, 0), Vector2(.72, .7), Vector2(.05, 7.4)], Color(.52, .38, .29), 6); _kreuz(b, q + Vector3(0, 9.9, 0), 1.0, EISEN); _fertig(n, B, 900.0)
# ==== Abteigebaeude: drei Geschosse, zwei Risalite, zwei Barockportale
static func _stock(x0: float, x1: float, k: int, st := "abtei") -> Array:
	var o := _reihe(x0, x1, k, 185.55, 1.15, 1.85, st) + _reihe(x0, x1, k, 189.0, 1.15, 1.80, st) + _reihe(x0, x1, k, 192.45, 1.15, 1.65, st)
	return o
static func _keller(B: Dictionary, x0: float, x1: float, k: int, y: float, z: float, w := .95, c := Color(.52, .32, .30)) -> void:
	var t: MB = B["t"]
	for i in k:
		var x := lerpf(x0, x1, (i + .5) / k); t.box(Vector3(x, y, z), Vector3(w + .26, .66, .10), c, "stone", "b"); _fq(t, x - w * .5, y - .20, x + w * .5, y + .20, z + .055, Color(.07, .07, .08))
		for j in 5: _fq(t, x - w * .5 + w * (j + .5) / 5.0 - .012, y - .20, x - w * .5 + w * (j + .5) / 5.0 + .012, y + .20, z + .062, Color(.30, .29, .29))
static func _sockel(B: Dictionary, l: float, luecken := []) -> void:
	var c := Color(.60, .38, .36); var x := 0.0
	for g: Vector2 in luecken: _band(B, x, g.x, 182.0, 183.45, .09, c); x = g.y
	_band(B, x, l, 182.0, 183.45, .09, c); _band(B, 0, l, 184.35, 184.55, .10, c); _band(B, 0, l, 194.75, 194.98, .14, Color(.60, .38, .33)); _band(B, 0, l, 194.98, 195.25, .34, Color(.68, .46, .39))
static func _abtei(n: Node3D) -> void:
	var B := _neu(); var y := 181.8; var ye := 195.3; var a := Vector2(1291.08, 1589.77); var b1 := Vector2(1280.57, 1589.58); var b2 := Vector2(1280.58, 1593.03); var c1 := Vector2(1263.04, 1593.08); var c2 := Vector2(1263.02, 1589.79); var d := Vector2(1252.83, 1589.83); var e := Vector2(1252.88, 1605.84); var f := Vector2(1286.6, 1605.73); var sk := Color(.60, .38, .36)
	_wand(B, a, b1, y, ye, _stock(.7, 9.8, 3), GELB); _sockel(B, 10.5); _keller(B, .7, 9.8, 3, 183.75, .10); _band(B, 0, 10.5, 183.4, 184.4, .07, sk)
	_wand(B, b1, b2, y, ye, _stock(.4, 3.0, 1, "abtei"), GELB); _sockel(B, 3.4)
	# Mittelbau mit Portalen in Achse 2 und 4
	var l := b2.distance_to(c1); var o: Array = []; var kx: Array = []
	for i in 6:
		var x := l * (i + .5) / 6.0; o.append([x, 189.0, 1.1, 1.8, "abtei"]); o.append([x, 192.45, 1.1, 1.65, "abtei"])
		if i == 1 or i == 3: o.append([x, 184.55, 1.45, 3.0, "portal"])
		else: o.append([x, 185.55, 1.1, 1.85, "abtei"]); kx.append(x)
	_wand(B, b2, c1, y, ye, o, GELB); _sockel(B, l); for x: float in kx: _keller(B, x - 1.0, x + 1.0, 1, 183.75, .10, .85)
	_band(B, 0, l, 183.4, 184.4, .07, sk); var t: MB = B["t"]; var b: MB = B["b"]; var k: MB = B["k"]; var ps := Color(.63, .39, .33)
	for i: int in [1, 3]:
		var x := l * (i + .5) / 6.0; _reif_halb(t, Vector3(x, 187.75, .10), 1.05, .26, ps); t.box(Vector3(x, 187.62, .20), Vector3(2.35, .16, .42), ps, "plaster", "b"); t.ball(Vector3(x, 188.25, .14), .34, ps.lightened(.1), 8, "plaster", Vector3(1, 1.1, .5)); _treppe(B, x, 2.5, 184.5, 183.0, 1.2)
		for sx: float in [-1.0, 1.0]: t.box(Vector3(x + sx * 1.0, 186.0, .12), Vector3(.26, 3.1, .22), ps, "plaster", "b")
	var wx := l * 3.0 / 6.0; t.box(Vector3(wx, 188.75, .10), Vector3(.70, .95, .16), Color(.72, .56, .40), "stone", "b"); t.ball(Vector3(wx, 189.35, .12), .22, Color(.80, .66, .30), 8, "metal")
	_wand(B, c1, c2, y, ye, [[1.65, 184.55, 1.3, 2.7, "portal"], [1.65, 189.0, 1.0, 1.8, "abtei"], [1.65, 192.45, 1.0, 1.65, "abtei"]], GELB); _sockel(B, 3.3, [Vector2(.8, 2.5)]); _treppe(B, 1.65, 1.9, 184.5, 183.0, 1.0)
	_wand(B, c2, d, y, ye, _stock(.7, 9.5, 3), GELB); _sockel(B, 10.2); _keller(B, .7, 9.5, 3, 183.75, .10); _band(B, 0, 10.2, 183.4, 184.4, .07, sk)
	_wand(B, d, e, y, ye, _stock(.8, 15.2, 4), GELB); _sockel(B, 16.0); _keller(B, .8, 15.2, 4, 183.75, .10); _wand(B, e, f, y, ye, _stock(.8, 33.0, 9), GELB); _sockel(B, 33.7); _keller(B, .8, 33.0, 9, 183.75, .10)
	# Daecher: Hauptfirst Ost-West, Risalite als Mansardwalm in rotem Biber
	_sattel(B, [Vector2(1291.1, 1593.0), Vector2(1252.9, 1593.05), e, Vector2(1291.1, 1605.7)], ye, 202.4, 6.3, 6.3, .55, .3, BRAUND)
	var rd := Color(.52, .29, .23)
	for q: Array in [[1252.83, 1263.02], [1280.57, 1291.08]]:
		var x0: float = q[0]; var x1: float = q[1]; _mansard(B, [Vector2(x0, 1589.75), Vector2(x0, 1599.5), Vector2(x1, 1599.5), Vector2(x1, 1589.75)], ye, 197.7, 201.6, 1.35, .55, rd, "r")
		_auf(B, Vector2(x1, 1589.75), Vector2(x0, 1589.75))
		for i in 2: _gaube(B, 3.2 + i * 3.8, ye, 1.9, .35, 1.15, 1.1, Color(.28, .20, .17), Color(.20, .17, .16))
	_auf(B, b2, c1)
	for i in 3: _gaube(B, 3.4 + i * 5.4, ye, 1.1, 1.5, 1.4, .8, ROTD, BRAUND)
	for q: Array in [[1259.5, 1599.2], [1272.0, 1599.9], [1284.0, 1599.2]]: var x: float = q[0]; var z: float = q[1]; _kamin(B, x, z, 200.8, 3.0)
	_fertig(n, B, 800.0)
static func _reif_halb(t: MB, c: Vector3, r: float, w: float, col: Color) -> void:
	for i in 8:
		var a := PI * i / 8; var e := PI * (i + 1) / 8; var p := Vector3(cos(a), sin(a) * .9, 0); var q := Vector3(cos(e), sin(e) * .9, 0); var z := Vector3(0, 0, .16); t.quad(c + p * (r - w) + z, c + p * r + z, c + q * r + z, c + q * (r - w) + z, col, "plaster"); t.quad(c + p * r, c + q * r, c + q * r + z, c + p * r + z, col.lightened(.05), "plaster"); t.quad(c + q * (r - w), c + p * (r - w), c + p * (r - w) + z, c + q * (r - w) + z, col.darkened(.15), "plaster")
## Freitreppe vor einer Wand (Wandachsen), Podest oben, Stufen nach aussen
static func _treppe(B: Dictionary, x: float, w: float, y1: float, y0: float, pod: float) -> void:
	var b: MB = B["b"]; var k: MB = B["k"]; var t: MB = B["t"]; var c := Color(.60, .55, .50); var m := maxi(2, ceili((y1 - y0) / .17)); var h := (y1 - y0) / m; b.box(Vector3(x, (y0 + y1) * .5 - .3, pod * .5), Vector3(w, y1 - y0 + .6, pod), c, "stone", "bd")
	for i in m - 1: var yy := y1 - h * (i + 1); b.box(Vector3(x, yy * .5 + (y0 - .6) * .5, pod + .16 + i * .32), Vector3(w, yy - y0 + .6, .32), c.lightened(.04 * (i % 2)), "stone", "bd")
	var ze := pod + (m - 1) * .32; k.box(Vector3(x, (y0 + y1) * .5 - .3, pod * .5), Vector3(w, y1 - y0 + .6, pod), c); k.quad(Vector3(x - w * .5, y0, ze + .1), Vector3(x + w * .5, y0, ze + .1), Vector3(x + w * .5, y1, pod), Vector3(x - w * .5, y1, pod), c)
	for sx: float in [-1.0, 1.0]:
		var gx := x + sx * (w * .5 - .06); t.rod(Vector3(gx, y1, pod), Vector3(gx, y1 + .95, pod), .02, EISEN, 5, "metal"); t.rod(Vector3(gx, y0 + .1, ze), Vector3(gx, y0 + 1.0, ze), .02, EISEN, 5, "metal"); t.rod(Vector3(gx, y1 + .95, pod), Vector3(gx, y0 + 1.0, ze), .022, EISEN, 5, "metal"); t.rod(Vector3(gx, y1 + .95, .05), Vector3(gx, y1 + .95, pod), .022, EISEN, 5, "metal")
## Mansarddach: steiler Kranz bis yk (Einzug ein), darueber flacher Walm bis yr
static func _mansard(B: Dictionary, P: Array, ye: float, yk: float, yr: float, ein: float, ov: float, c: Color, offen := "") -> void:
	_welt(B); var m := Vector2.ZERO; var I: Array = []; var O: Array = []
	for p: Vector2 in P: m += p / 4.0
	for i in 4:
		var p: Vector2 = P[i]; var u: Vector2 = P[(i + 1) % 4]; var v: Vector2 = P[(i + 3) % 4]; var d := (u - p).normalized() + (v - p).normalized(); I.append(p + d * ein); O.append(p - d * ov)
	var F: Array = []; var s := ov * (yk - ye) / (ein + ov)
	for i in 4:
		var j := (i + 1) % 4; var p: Vector2 = O[i]; var q: Vector2 = O[j]; var r: Vector2 = I[j]; var w: Vector2 = I[i]; F.append([Vector3(p.x, ye - s * .4, p.y), Vector3(q.x, ye - s * .4, q.y), Vector3(r.x, yk, r.y), Vector3(w.x, yk, w.y)])
	_flaechen(B, F, c); var i0: Vector2 = I[0]; var i3: Vector2 = I[3]; var ha := i0.distance_to(i3) * .5; _sattel(B, I, yk, yr, ha * .9, .01 if "r" in offen else ha * .9, .28, .2, c, offen)
static func _kreuzgang(n: Node3D) -> void:
	var B := _neu(); var y := 182.6; var ye := 195.3; var w0 := Vector2(1286.6, 1605.73); var w1 := Vector2(1286.63, 1636.89); var o1 := Vector2(1335.64, 1636.75); var o0 := Vector2(1335.68, 1601.4); var h0 := Vector2(1299.0, 1601.7); var h1 := Vector2(1299.03, 1625.82); var h2 := Vector2(1324.42, 1625.73); var h3 := Vector2(1324.35, 1601.5)
	_wand(B, w0, w1, y, ye, _stock(6.0, 30.6, 7), GELB); _sockel(B, 31.1); _keller(B, 6.0, 30.6, 7, 183.75, .10); _wand(B, w1, o1, y, ye, _stock(.8, 48.2, 13), GELB); _sockel(B, 49.0); _keller(B, .8, 48.2, 13, 183.75, .10); _wand(B, o1, o0, y, ye, _stock(.8, 34.6, 9), GELB); _sockel(B, 35.3); _keller(B, .8, 34.6, 9, 183.75, .10)
	for q: Array in [[h2, h1, 7], [h1, h0, 6], [h3, h2, 6]]:
		var a: Vector2 = q[0]; var c: Vector2 = q[1]; var k: int = q[2]; var l := a.distance_to(c); _wand(B, a, c, y, ye, _reihe(.6, l - .6, k, 185.3, 1.7, 2.6, "bogen") + _reihe(.6, l - .6, k, 189.2, 1.1, 1.7, "hof") + _reihe(.6, l - .6, k, 192.5, 1.1, 1.6, "hof"), GELB); _band(B, 0, l, 188.5, 188.7, .1, SAND)
	_sattel(B, [w0, w1, Vector2(1299.03, 1636.85), h0], ye, 202.0, 0, 6.2, .5, .1, BRAUND, "l"); _sattel(B, [w1, o1, Vector2(1335.6, 1625.7), Vector2(1286.6, 1625.8)], ye, 201.5, 5.6, 5.6, .5, .1, BRAUND); _sattel(B, [o1, o0, h3, Vector2(1324.4, 1636.8)], ye, 201.5, 5.6, 0, .5, .3, BRAUND)
	_giebel(B, o0, h3, 194.0, ye, 201.5, [], GELB)
	for q: Array in [[1292.8, 1616.0], [1310.0, 1631.3], [1330.0, 1618.0]]: var x: float = q[0]; var z: float = q[1]; _kamin(B, x, z, 200.6, 2.6)
	_auf(B, w1, o1)
	for i in 6: _gaube(B, 6.0 + i * 7.4, ye, 1.1, 1.6, 1.4, .8, ROTD, BRAUND)
	# Friedhofs- und Gartenmauer an der Suedseite schliesst an (siehe _mauer); kleiner Brunnen im Kreuzhof
	_welt(B); var t: MB = B["t"]; var p := Vector3(1311.7, hy(1311.7, 1613.6), 1613.6); t.lathe(p, [Vector2(1.5, 0), Vector2(1.5, .7), Vector2(1.3, .75), Vector2(1.25, .5), Vector2(0, .5)], SAND, 8, "stone"); t.lathe(p + Vector3(0, .5, 0), [Vector2(.22, 0), Vector2(.18, 1.3), Vector2(.5, 1.5), Vector2(.1, 1.7), Vector2(0, 2.2)], SAND, 10, "stone")
	_fertig(n, B)
# ==== Klosterschule (Jugendstil-Neugotik): gelber Putz, Steinpfosten, Marienstatue
static func _schule(n: Node3D) -> void:
	var B := _neu(); var y := 182.2; var ye := 194.9; var yr := 204.1; var pc := Color(.78, .69, .50); var st := Color(.72, .53, .48); var a := Vector2(1302.95, 1549.32); var c := Vector2(1315.86, 1573.12); var d := Vector2(1336.18, 1573.12); var e := Vector2(1324.29, 1551.06); var f := Vector2(1328.7, 1548.4); var g := Vector2(1323.2, 1538.42); var q0 := Vector2(1318.8, 1540.7)
	var l := a.distance_to(c); var o: Array = []; var ys := [183.9, 187.6, 191.3]
	for yy: float in ys:
		for i in 3: o.append([1.7 + i * 2.5, yy, 1.05, 1.9, "stein"])
		for i in 3: o.append([19.4 + i * 2.5, yy, 1.05, 1.9, "stein"])
	for i in 4: o.append([9.3 + i * .92, 187.5, .66, 2.2, "stein"]); o.append([9.3 + i * .92, 191.4, .66, 1.9, "stein"]); o.append([14.0 + i * 1.0, 187.5, .74, 2.6, "stein"]); o.append([14.0 + i * 1.0, 191.4, .74, 1.9, "stein"])
	o.append([15.5, 183.7, 4.0, 2.7, "steinb"]); o.append([10.6, y + .75, 1.7, 3.1, "rundtuer"]); var r1 := (c - a) / l; var t: MB = B["t"]
	for q: Array in [[0.0, 8.4, y - 1.0, ye, pc], [8.4, 18.1, y - 1.0, 190.35, st], [8.4, 18.1, 190.35, ye, pc], [18.1, l, y - 1.0, ye, pc]]:
		var x0: float = q[0]; var x1: float = q[1]; var y0: float = q[2]; var y1: float = q[3]; var wc: Color = q[4]; var oo: Array = []
		for e1: Array in o:
			var ex: float = e1[0]; var ey: float = e1[1]
			if ex > x0 and ex < x1 and ey > y0 and ey < y1: oo.append([ex - x0, ey, e1[2], e1[3], e1[4]])
		_wand(B, a + r1 * x0, a + r1 * x1, y0, y1, oo, wc, "stone" if wc == st else "plaster")
	_auf(B, a, c); _band(B, 0, 9.4, y - 1.0, y + .85, .10, st); _band(B, 11.8, l, y - 1.0, y + .85, .10, st); _quader(B, .02, 1.0, y + .9, ye - .4, st, .5); _quader(B, l - .02, -1.0, y + .9, ye - .4, st, .5)
	for yy: float in [186.95, 190.3]: _band(B, 8.4, 18.1, yy, yy + .22, .12, st.lightened(.06), "stone")
	_band(B, 8.4, 8.75, y - 1.0, ye - .3, .10, st, "stone"); _band(B, 17.75, 18.1, y - 1.0, ye - .3, .10, st, "stone")
	# Erker-Konsole mit Madonna, Eingangspodest
	t.lathe(Vector3(12.9, 185.2, .30), [Vector2(.10, 0), Vector2(.16, 1.5), Vector2(.36, 1.95), Vector2(.40, 2.1)], st, 8, "stone"); _figur(t, Vector3(12.9, 187.3, .32), 2.1, Color(.80, .74, .64)); t.lathe(Vector3(12.9, 189.7, .32), [Vector2(.42, 0), Vector2(.46, .2), Vector2(.12, 1.0), Vector2(.0, 1.7)], st, 6, "stone"); _treppe(B, 10.6, 2.8, y + .72, y, .8)
	for r: Array in [[g, q0, 2, 0], [q0, a, 5, 0], [c, d, 6, 0], [d, e, 7, 1], [f, g, 3, 0]]:
		var p: Vector2 = r[0]; var q: Vector2 = r[1]; var k: int = r[2]; var w := p.distance_to(q); var ho := ye if k > 3 else 198.3; var ops: Array = []
		for yy: float in ys: ops.append_array(_reihe(.7, w - .7, k, yy, 1.1, 1.9, "stein"))
		_wand(B, p, q, y - 1.0, ho, ops, pc); _band(B, 0, w, y - 1.0, y + .85, .10, st); _quader(B, .02, 1.0, y + .9, ho - .4, st, .5); _quader(B, w - .02, -1.0, y + .9, ho - .4, st, .5)
	_wand(B, e, f, y - 1.0, 198.3, [], pc); _wand(B, q0, Vector2(1324.2, 1550.8), 194.0, 198.3, [], pc)
	_giebel(B, c, d, 194.0, ye, yr, [[8.0, 197.0, 1.0, 1.6, "stein"], [12.3, 197.0, 1.0, 1.6, "stein"], [10.15, 200.4, .8, 1.2, "stein"]], pc)
	_sattel(B, [a, c, d, q0], ye, yr, 5.5, 0, .6, .4, BRAUND.lightened(.05)); _sattel(B, [g, q0, Vector2(1324.2, 1550.8), f], 198.3, 203.8, 2.0, 2.0, .45, .3, BRAUND.lightened(.05)); _auf(B, a, c)
	for i in 4: _gaube(B, 4.5 + i * 6.0, ye, 1.0, 2.2, 2.2, 1.1, Color(.45, .28, .20), BRAUND)
	_welt(B); var b: MB = B["b"]; var p := Vector3(1313.6, yr - .7, 1550.0); b.lathe(p, [Vector2(.95, 0), Vector2(.80, 1.2)], SCHIEF, 8); b.lathe(p + Vector3(0, 1.2, 0), [Vector2(.45, 0), Vector2(.45, 1.2)], Color(.1, .09, .08), 8)
	for i in 8: var w := TAU * i / 8; b.box(p + Vector3(cos(w) * .66, 1.8, sin(w) * .66), Vector3(.14, 1.2, .14), Color(.55, .44, .34), "wood")
	b.lathe(p + Vector3(0, 2.4, 0), [Vector2(1.0, 0), Vector2(.5, .7), Vector2(.06, 2.0)], ROTD, 8, "li_zi"); b.ball(p + Vector3(0, 4.5, 0), .12, KUPF, 6, "metal"); _kamin(B, 1322.0, 1562.0, 202.5, 3.0, Color(.55, .36, .30)); _fertig(n, B)
# ==== Wirtschaftsgebaeude mit Treppengiebeln (Cafe Lumen, Klosterladen)
static func _hof(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1233.31, 1574.62); var c := Vector2(1267.63, 1514.49); var d := Vector2(1253.85, 1506.67); var e := Vector2(1219.53, 1566.79); var y := 181.6; var ye := 188.3; var yr := 196.2; var pc := Color(.88, .84, .74); var st := Color(.74, .56, .51); var l := a.distance_to(c); var o: Array = []
	var T := [[2.6, 2.9, 2.6, "glasb"], [6.4, .8, .8, "hof"], [9.5, 1.2, 2.4, "glast"], [12.6, .8, .8, "hof"], [16.8, 1.3, 2.5, "glast"], [21.0, 1.9, 2.5, "tuer"], [25.6, 1.1, .8, "hof"], [28.8, .8, .8, "hof"], [31.4, 1.6, 2.6, "tuer"], [35.6, 2.6, 2.6, "glasb"], [40.0, 1.1, .8, "hof"], [43.5, 1.2, 2.4, "glast"], [47.6, 1.9, 2.5, "tuer"], [52.0, 1.1, .8, "hof"], [55.6, 2.6, 2.6, "glasb"], [60.4, 1.1, .8, "hof"], [64.4, 1.4, 2.5, "tuer"]]
	for q: Array in T: var x: float = q[0]; var w: float = q[1]; var h: float = q[2]; var s: String = q[3]; o.append([x, y + (.15 if h > 1.0 else 1.6), w, h, s])
	for i in 12: o.append([4.0 + i * 5.55, 185.55, 1.5 if i % 4 == 2 else .95, 1.75 if i % 4 == 2 else 1.1, "glast" if i % 4 == 2 else "hof"])
	_wand(B, a, c, y - 1.2, ye, o, pc); var xs := 0.0; var t: MB = B["t"]
	for q: Array in T:
		var x: float = q[0]; var w: float = q[1]; var h: float = q[2]
		if h > 1.0: _band(B, xs, x - w * .5 - .32, y - 1.2, 184.85, .07, st, "stone"); xs = x + w * .5 + .32
	_band(B, xs, l, y - 1.2, 184.85, .07, st, "stone")
	for i in 12:
		if i % 4 == 2: var x := 4.0 + i * 5.55; t.box(Vector3(x, 185.6, .28), Vector3(1.9, .08, .5), HOLZ, "wood", "b"); for r in 3: t.rod(Vector3(x - .92, 185.8 + r * .35, .5), Vector3(x + .92, 185.8 + r * .35, .5), .02, EISEN, 5, "metal")
	for x: float in [11.2, 19.0, 33.6, 45.4, 62.0]: _bank(t, Vector3(x, y + .2, .55))
	for i in 9: _gaube(B, 5.5 + i * 7.2, ye, 1.0, 3.0, 1.2, .55, Color(.45, .30, .24), BRAUND)
	for i in 3: _gaube(B, 14.0 + i * 20.0, ye, 1.0, 5.6, 1.0, .5, Color(.45, .30, .24), BRAUND)
	o = []
	for i in 13: o.append([2.8 + i * 5.3, 185.3, .95, 1.2, "hof"]); o.append([2.8 + i * 5.3, 182.2, .9, .9, "hof"])
	_wand(B, d, e, 177.5, 187.9, o, pc); _band(B, 0, l, 177.5, 181.0, .10, st, "stone")
	# Giebel mit neun Staffeln je Seite
	var w := c.distance_to(d); var P: Array = []; var k := 9
	for i in k: P.append(Vector2(w * .5 * i / (k + .35), 189.4 + (yr + .9 - 189.4) * i / (k - 1.0))); P.append(Vector2(w * .5 * (i + 1) / (k + .35), 189.4 + (yr + .9 - 189.4) * i / (k - 1.0)))
	var Q := P.duplicate(); P.reverse()
	for p: Vector2 in P: Q.append(Vector2(w - p.x, p.y))
	var go: Array = [[3.6, 185.5, 1.0, 1.3, "hof"], [7.9, 185.5, 1.0, 1.3, "hof"], [12.2, 185.5, 1.0, 1.3, "hof"], [6.0, 189.4, .9, 1.2, "hof"], [9.8, 189.4, .9, 1.2, "hof"], [7.9, 192.6, .8, 1.0, "hof"], [4.4, 182.4, 1.0, 1.1, "hof"], [11.4, 182.4, 1.0, 1.1, "hof"]]
	for g: Array in [[c, d], [e, a]]:
		var p: Vector2 = g[0]; var q: Vector2 = g[1]; var r := (q - p).normalized(); var ins := Vector2(r.y, -r.x) * .55
		_wandp(B, p, q, 179.0, Q, go, pc); _wandp(B, q + ins, p + ins, 187.5, Q, [], pc); _auf(B, p, q); var b: MB = B["b"]
		for i in Q.size() - 1:
			var u: Vector2 = Q[i]; var v: Vector2 = Q[i + 1]
			if absf(v.x - u.x) > .01: t.box(Vector3((u.x + v.x) * .5, u.y + .06, -.27), Vector3(v.x - u.x + .10, .14, .74), st, "stone")
			elif v.y > u.y: b.quad(Vector3(u.x, u.y, -.55), Vector3(u.x, u.y, 0), Vector3(u.x, v.y, 0), Vector3(u.x, v.y, -.55), pc, "plaster")
			else: b.quad(Vector3(u.x, v.y, 0), Vector3(u.x, v.y, -.55), Vector3(u.x, u.y, -.55), Vector3(u.x, u.y, 0), pc, "plaster")
	_sattel(B, [a, c, d, e], ye, yr, 0, 0, .95, -.5, BRAUND); _kamin(B, 1256.0, 1528.0, 194.0, 3.2, Color(.70, .40, .32)); _kamin(B, 1238.0, 1560.0, 194.0, 3.0, Color(.70, .40, .32)); _fertig(n, B, 800.0)
static func _bank(t: MB, p: Vector3) -> void:
	var c := Color(.45, .20, .12)
	for i in 3: t.box(p + Vector3(0, .45, -.16 + i * .16), Vector3(1.7, .04, .13), c, "wood"); t.box(p + Vector3(0, .62 + i * .15, -.28 - i * .03), Vector3(1.7, .12, .035), c, "wood")
	for sx: float in [-.7, .7]: t.box(p + Vector3(sx, .22, 0), Vector3(.06, .44, .42), EISEN, "metal")
# ==== Alte Muehle und Suedfluegel
static func _muehle(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1231.47, 1599.76); var c := Vector2(1228.87, 1577.72); var d := Vector2(1216.66, 1578.38); var e := Vector2(1219.92, 1600.49); var y := 182.25; var ye := 188.4; var pc := Color(.89, .87, .83); var sk := Color(.75, .48, .43); var l := a.distance_to(c)
	var o := _reihe(.8, l - .8, 7, 185.45, 1.05, 1.5, "muehle"); for i in 7: o.append([.8 + (l - 1.6) * (i + .5) / 7.0, y + .15 if i == 3 else y + 1.2, 1.75 if i == 3 else 1.0, 2.35 if i == 3 else 1.1, "rundtuer" if i == 3 else "tor"])
	_wand(B, a, c, y - 1.0, ye, o, pc); _band(B, 0, l * .5 - 1.3, y - 1.0, y + .75, .08, sk); _band(B, l * .5 + 1.3, l, y - 1.0, y + .75, .08, sk); _band(B, 0, l, ye - .35, ye - .05, .22, Color(.36, .22, .17))
	_wand(B, c, d, 178.5, ye, _reihe(.6, 11.6, 4, 185.45, 1.05, 1.5, "muehle") + _reihe(.6, 11.6, 4, 182.9, 1.0, 1.1, "tor"), pc); _wand(B, d, e, 176.0, ye, _reihe(.6, 21.6, 7, 185.45, 1.05, 1.5, "muehle") + _reihe(.6, 21.6, 7, 182.0, 1.0, 1.1, "tor"), pc); _wand(B, e, a, 178.5, ye, _reihe(.6, 11.0, 4, 185.45, 1.05, 1.5, "muehle") + _reihe(.6, 11.0, 4, 182.9, 1.0, 1.1, "tor"), pc)
	_mansard(B, [a, c, d, e], ye, 191.4, 195.7, 1.2, .5, Color(.50, .26, .25)); _auf(B, a, c); _gaube(B, l * .5, ye, 2.6, -.04, 3.0, 2.7, Color(.56, .36, .37), Color(.50, .26, .25), 1); var t: MB = B["t"]; var pl := Color(.56, .36, .37)
	for i in 12:
		var x := l * .5 - 1.375 + i * .25; var mi := i > 3 and i < 8; t.box(Vector3(x, ye + (.30 if mi else 1.25), .12), Vector3(.235, .6 if mi else 2.5, .05), pl.lightened(.03 * (i % 2)), "wood", "b")
		if mi: t.box(Vector3(x, ye + 2.3, .12), Vector3(.235, .42, .05), pl, "wood", "b")
	t.box(Vector3(l * .5, ye + 1.36, .15), Vector3(1.16, .07, .08), WEISS); t.box(Vector3(l * .5, ye + .62, .15), Vector3(1.16, .08, .10), WEISS); t.box(Vector3(l * .5, ye + 2.08, .15), Vector3(1.16, .08, .08), WEISS)
	for x: float in [-.54, 0.0, .54]: t.box(Vector3(l * .5 + x, ye + 1.36, .15), Vector3(.08, 1.44, .08), WEISS)
	for x: float in [6.4, 15.8]: _gaube(B, x, 191.4, .85, 1.7, 1.2, .5, Color(.50, .28, .27), Color(.50, .26, .25))
	_kamin(B, 1224.0, 1583.0, 194.2, 2.6); _kamin(B, 1226.0, 1594.0, 194.0, 2.6)
	# Findlinge vor der Muehle
	_welt(B)
	for q: Array in [[1235.6, 1585.0, .75, 1.3], [1236.4, 1587.0, .8, 1.4], [1234.8, 1588.8, .55, 1.1], [1237.6, 1589.4, .5, 1.0], [1235.2, 1583.0, .5, 1.1]]: var x: float = q[0]; var z: float = q[1]; var r: float = q[2]; var f: float = q[3]; t.ball(Vector3(x, hy(x, z) + r * .45, z), r, Color(.50, .47, .43), 9, "stone", Vector3(f, .8, 1.0))
	# geknickter Suedwestfluegel und Suedfluegel
	var W0 := Vector2(1228.79, 1602.64); var W1 := Vector2(1230.4, 1608.9); var W2 := Vector2(1246.9, 1627.5); var X0 := Vector2(1220.68, 1603.32); var X1 := Vector2(1222.39, 1611.3); var X2 := Vector2(1242.57, 1632.7); var ph := 189.1
	for q: Array in [[W0, X0, 2], [X0, X1, 3], [X1, X2, 9], [X2, W2, 2], [W2, W1, 8], [W1, W0, 2]]: var p: Vector2 = q[0]; var r: Vector2 = q[1]; var k: int = q[2]; var w := p.distance_to(r); _wand(B, p, r, 178.0, ph, _reihe(.5, w - .5, k, 183.7, 1.0, 1.4, "tor") + _reihe(.5, w - .5, k, 186.7, 1.0, 1.4, "tor"), pc)
	_sattel(B, [W1, W0, X0, X1], ph, 193.6, .01, 0, .4, .3, BRAUND, "l"); _sattel(B, [W2, W1, X1, X2], ph, 193.3, 0, .01, .4, .3, BRAUND, "r")
	_giebel(B, W0, X0, 188.0, ph, 193.6, [[4.05, 190.0, .9, 1.2, "tor"]], pc); _giebel(B, X2, W2, 188.0, ph, 193.3, [], pc)
	var G := [Vector2(1258.1, 1631.2), Vector2(1249.8, 1630.0), Vector2(1246.9, 1627.5), Vector2(1243.2, 1632.2), Vector2(1250.0, 1637.8), Vector2(1257.4, 1638.5)]
	for i in 6: var p: Vector2 = G[i]; var r: Vector2 = G[(i + 1) % 6]; var w := p.distance_to(r); _wand(B, p, r, 181.5, 187.0, _reihe(.4, w - .4, maxi(1, int(w / 2.6)), 184.2, .95, 1.3, "tor"), pc)
	_sattel(B, [G[0], Vector2(1246.0, 1630.0), Vector2(1246.0, 1637.3), G[5]], 187.0, 190.4, 0, 2.5, .35, .3, BRAUND); _giebel(B, G[5], G[0], 186.0, 187.0, 190.4, [], pc)
	var S := [Vector2(1261.73, 1642.54), Vector2(1273.9, 1644.03), Vector2(1280.15, 1641.5), Vector2(1280.6, 1635.93), Vector2(1271.21, 1635.1), Vector2(1279.87, 1605.83), Vector2(1272.49, 1605.89)]
	for i in 7:
		if i == 5: continue
		var p: Vector2 = S[i]; var r: Vector2 = S[(i + 1) % 7]; var w := p.distance_to(r); _wand(B, p, r, 182.4, 191.8, _reihe(.6, w - .6, maxi(1, int(w / 3.2)), 185.0, 1.1, 1.6, "abtei") + _reihe(.6, w - .6, maxi(1, int(w / 3.2)), 188.6, 1.1, 1.6, "abtei"), GELB)
	_sattel(B, [S[6], S[0], Vector2(1269.0, 1643.0), S[5]], 191.8, 195.3, 0, 3.7, .45, .1, BRAUND); _sattel(B, [S[0], Vector2(1280.1, 1642.0), S[3], Vector2(1263.4, 1635.4)], 191.8, 194.6, 3.0, 3.0, .45, .3, BRAUND); _fertig(n, B)
# ==== Klostermauer mit Fachwerk-Wehrgang, Eckturm und Friedhofskapelle
static func _gang(B: Dictionary, a: Vector2, c: Vector2, y0: float, hu: float, ho: float, dep: float) -> void:
	var l := a.distance_to(c); var ub := y0 + hu; var tr := ub + ho; var r := (c - a) / l; var ins := Vector2(r.y, -r.x) * dep; var k := maxi(2, int(l / 1.45)); var hz := Color(.36, .22, .17)
	_wand(B, a, c, y0 - 1.6, ub, [], Color(.62, .58, .55)); _band(B, 0, l, y0 - 1.6, y0 + .45, .08, Color(.50, .45, .42), "stone"); _wand(B, a, c, ub, tr, [], WEISS); _band(B, 0, l, ub - .12, ub + .10, .12, hz, "wood"); _fach(B, .1, l - .1, ub + .18, tr - .1, k, hz)
	_wand(B, c + ins, a + ins, y0 - 1.6, ub, [], Color(.70, .66, .60)); _wand(B, c + ins, a + ins, ub, ub + 1.0, [], WEISS); _fach(B, .1, l - .1, ub + .06, ub + .95, k, hz, false); var t: MB = B["t"]
	for i in k + 1: t.box(Vector3(lerpf(.1, l - .1, float(i) / k), tr - .75, -.06), Vector3(.14, 1.7, .14), hz, "wood", "td")
	_sattel(B, [a, c, c + ins, a + ins], tr, tr + 1.15, 0, 0, .42, .05, BRAUND.lerp(ROTD, .35))
static func _mauer(n: Node3D) -> void:
	var B := _neu(); var P0 := Vector2(1371.6, 1558.0); var P1 := Vector2(1417.2, 1597.6); var P2 := Vector2(1401.6, 1628.4); var y := 184.0; var hz := Color(.33, .20, .16)
	_gang(B, Vector2(1417.4, 1598.6), P0, y, 2.7, 2.1, 2.0); _gang(B, P2, Vector2(1417.6, 1600.2), 184.6, 2.5, 1.9, 2.2)
	_gang(B, Vector2(1341.8, 1642.1), Vector2(1353.2, 1635.9), 184.6, 2.4, 1.9, 3.6); _gang(B, Vector2(1353.2, 1635.9), Vector2(1366.8, 1633.7), 184.7, 2.4, 1.9, 3.8); _gang(B, Vector2(1366.8, 1633.7), Vector2(1391.0, 1633.6), 184.9, 2.4, 1.9, 4.0); _gang(B, Vector2(1321.4, 1644.1), Vector2(1341.8, 1642.1), 184.4, 2.4, 1.9, 4.0)
	# sechseckiger Eckturm: Fachwerkerker auf Konsole, Spitzhelm, Wetterfahne
	var m := Vector2(1417.6, 1599.2); var R := 1.75; var E: Array = []; var hh := 191.6
	for i in 6: var w := -TAU * i / 6.0; E.append(m + Vector2(cos(w), sin(w)) * R)
	for i in 6: var a: Vector2 = E[i]; var c: Vector2 = E[(i + 1) % 6]; _wand(B, a, c, 186.5, hh, [[R * .5, 189.5, .45, .7, "fachw"]], WEISS); _fach(B, .05, R - .05, 186.6, hh - .1, 1, hz, false); var t: MB = B["t"]; _latte(t, Vector2(.1, 186.7), Vector2(R - .1, 189.0), .13, .04, hz); _latte(t, Vector2(.1, 189.0), Vector2(R - .1, 186.7), .13, .043, hz)
	_zelt(B, E, hh, Vector3(m.x, 196.0, m.y), .55, BRAUND, true); var b: MB = B["b"]; b.lathe(Vector3(m.x, 185.0, m.y), [Vector2(.35, 0), Vector2(.75, .5), Vector2(1.7, 1.6)], Color(.60, .55, .50), 12, "stone"); b.rod(Vector3(m.x, 195.9, m.y), Vector3(m.x, 197.5, m.y), .035, EISEN, 5, "metal"); b.ball(Vector3(m.x, 196.5, m.y), .13, KUPF, 6, "metal"); b.box(Vector3(m.x + .25, 197.3, m.y), Vector3(.5, .22, .02), EISEN, "metal")
	# Friedhofskapelle
	var K0 := Vector2(1390.8, 1633.55); var K1 := Vector2(1400.3, 1633.6); var K2 := Vector2(1402.4, 1629.7); var K3 := Vector2(1400.7, 1627.2); var K4 := Vector2(1390.9, 1627.0); var pc := Color(.90, .87, .80)
	for q: Array in [[K0, K1, 2], [K1, K2, 0], [K2, K3, 0], [K3, K4, 2], [K4, K0, 1]]:
		var a: Vector2 = q[0]; var c: Vector2 = q[1]; var k: int = q[2]; var l := a.distance_to(c); var o: Array = []
		if k > 0: o = _reihe(.6, l - .6, k, 186.4, .9, 2.0, "spitz")
		if k == 1: o = [[l * .5, 184.6, 1.5, 2.8, "rundtuer"]]
		_wand(B, a, c, 183.0, 189.9, o, pc); _band(B, 0, l, 183.0, 185.1, .08, SAND)
	_giebel(B, K4, K0, 189.0, 189.9, 192.9, [], pc); _sattel(B, [K0, K1, Vector2(1400.7, 1627.0), K4], 189.9, 192.9, 0, 2.0, .4, .35, BRAUND)
	b.box(Vector3(1393.0, 193.4, 1630.2), Vector3(.8, 1.5, .8), Color(.68, .30, .22), "brick"); b.lathe(Vector3(1393.0, 194.1, 1630.2), [Vector2(.75, 0), Vector2(.60, .35), Vector2(.18, .95), Vector2(.04, 1.6)], KUPF, 8, "zinc"); _kreuz(b, Vector3(1393.0, 195.6, 1630.2), .7, EISEN); _fertig(n, B)
# ==== Marienbrunnen von 1602 im Klosterhof
static func _brunnen(n: Node3D) -> void:
	var B := _neu(); var b: MB = B["b"]; var t: MB = B["t"]; var k: MB = B["k"]; var c := Vector2(1289.5, 1561.0); var y := 0.0; var s := Color(.68, .42, .37); var P: Array = []; var R := 3.05
	for i in 8: y = maxf(y, hy(c.x + cos(TAU * i / 8) * 3.0, c.y + sin(TAU * i / 8) * 3.0))
	for i in 8: var w := -TAU * (i + .5) / 8.0; P.append(c + Vector2(cos(w), sin(w)) * R)
	for i in 8:
		var a: Vector2 = P[i]; var e: Vector2 = P[(i + 1) % 8]; var l := _auf(B, a, e); _fq(b, 0, y - .5, l, y + 1.12, 0, s, "stone"); k.quad(Vector3(0, y - .5, 0), Vector3(l, y - .5, 0), Vector3(l, y + 1.2, 0), Vector3(0, y + 1.2, 0), s); t.box(Vector3(l * .5, y + .08, .10), Vector3(l + .12, .26, .24), s.darkened(.1), "stone", "b"); t.box(Vector3(l * .5, y + 1.14, -.08), Vector3(l + .16, .14, .46), s.lightened(.06), "stone"); _fq(b, l, y + .5, 0, y + 1.1, -.24, s.darkened(.15), "stone")
		for q: Array in [[.24, .30], [l * .5, .52], [l - .24, .30]]: var x: float = q[0]; var w: float = q[1]; t.box(Vector3(x, y + .64, .03), Vector3(w, .62, .06), s.lightened(.05), "stone", "b")
		_reif(t, Vector3(l * .5, y + .64, .09), .22, .05, s.darkened(.08), 10, "stone")
		_welt(B); var d := (a - c).normalized(); var p := Vector3(a.x, y, a.y); t.lathe(p, [Vector2(.24, 0), Vector2(.24, .25), Vector2(.17, .32), Vector2(.15, .8), Vector2(.23, .95), Vector2(.23, 1.2), Vector2(0, 1.24)], s, 8, "stone"); t.ball(p + Vector3(d.x * .16, .92, d.y * .16), .14, s, 8, "stone"); t.ball(p + Vector3(d.x * .18, .40, d.y * .18), .10, s, 8, "stone")
	b.lathe(Vector3(c.x, y + .82, c.y), [Vector2(2.82, 0), Vector2(0, .001)], Color(.16, .25, .24), 16, "water"); var o := Vector3(c.x, y, c.y); var hs := Color(.70, .63, .53)
	t.lathe(o, [Vector2(.62, 0), Vector2(.62, .9), Vector2(.42, 1.05), Vector2(.36, 1.3), Vector2(.31, 1.4), Vector2(.29, 2.9), Vector2(.36, 3.0), Vector2(.32, 3.1), Vector2(.50, 3.55), Vector2(.52, 3.72), Vector2(.36, 3.76), Vector2(.34, 3.95), Vector2(0, 3.95)], hs, 14, "stone"); _figur(t, o + Vector3(0, 3.95, 0), 1.75, hs); t.ball(o + Vector3(.24, 5.28, .16), .11, hs, 8, "stone"); t.ball(o + Vector3(.24, 5.08, .15), .14, hs, 8, "stone"); t.lathe(o + Vector3(0, 5.66, 0), [Vector2(.085, 0), Vector2(.125, .12), Vector2(.085, .10)], Color(.75, .62, .32), 8, "metal")
	for i in 4:
		var w := TAU * (i + .5) / 4.0; var d := Vector3(cos(w), 0, sin(w)); t.ball(o + d * .34 + Vector3(0, 1.75, 0), .17, hs, 8, "stone"); t.rod(o + d * .40 + Vector3(0, 1.72, 0), o + d * 1.35 + Vector3(0, 1.66, 0), .028, EISEN, 6, "metal"); t.rod(o + d * .34 + Vector3(0, 2.25, 0), o + d * 1.20 + Vector3(0, 1.72, 0), .016, EISEN, 5, "metal"); t.torus(o + d * .80 + Vector3(0, 1.90, 0), .13, .013, EISEN, 10, "metal", Basis(d, PI / 2) * Basis(Vector3.UP, -w)); var g := o + d * 1.36 + Vector3(0, 1.64, 0)
		for j in 6: var u := j / 6.0; var v := (j + 1) / 6.0; t.rod(g + d * .28 * u + Vector3(0, -.84 * u * u, 0), g + d * .28 * v + Vector3(0, -.84 * v * v, 0), .016, Color(.75, .84, .88), 5, "glass")
	_fertig(n, B, 260.0)

# ==== St. Bonifatius: neuromanische Basilika aus Buntsandstein. Achsen: x laengs der Turmfassade, z nach aussen (Nordwest)
const BA := Vector2(1640.75, 1861.25); const BC := Vector2(1618.25, 1869.60)
static func _bw(x: float, z: float) -> Vector2:
	var d := (BC - BA).normalized(); return BA + d * x + Vector2(-d.y, d.x) * z
static func _lisene(B: Dictionary, x: float, w: float, y0: float, y1: float, c: Color) -> void:
	var t: MB = B["t"]; t.box(Vector3(x, (y0 + y1) * .5, .09), Vector3(w, y1 - y0, .18), c, "stone", "b")
## Rundbogenfries unter einer Schraege oder Waagrechten
static func _fries(B: Dictionary, p: Vector2, q: Vector2, c: Color) -> void:
	var t: MB = B["t"]; var l := p.distance_to(q); var k := maxi(2, int(l / .75)); _latte(t, p - Vector2(0, .16), q - Vector2(0, .16), .34, .20, c.lightened(.05))
	for i in k:
		var m := p.lerp(q, (i + .5) / k); t.box(Vector3(m.x, m.y - .60, .07), Vector3(.17, .56, .14), c, "stone", "b")
static func _bonifatius(n: Node3D) -> void:
	var B := _neu(); var c := Color(.75, .52, .44); var h := Color(.70, .46, .39); var L := BA.distance_to(BC); var m := L * .5; var y := 206.0; var D := -43.5; var na := 6.0; var ya0 := 215.0; var ya1 := 218.2; var yn := 222.4; var yr := 227.1; var g := 207.3; var t: MB = B["t"]; var b: MB = B["b"]
	# Turmfassade
	var T := [Vector2(0, ya0 + .5), Vector2(na, ya1 + .6), Vector2(na, yn + .5), Vector2(m, yr + .8), Vector2(L - na, yn + .5), Vector2(L - na, ya1 + .6), Vector2(L, ya0 + .5)]
	_wandp(B, BA, BC, y - 2.0, T, [[m, g, 2.5, 5.0, "romtor"], [3.0, g, 1.5, 2.9, "romtor"], [L - 3.0, g, 1.5, 2.9, "romtor"], [m - 4.2, 218.6, .9, 2.4, "roman"], [m + 4.2, 218.6, .9, 2.4, "roman"]], c, "stone")
	for q: Array in [[0.0, .9], [L, -.9], [na, .9], [L - na, -.9]]: var x: float = q[0]; var w: float = q[1]; _lisene(B, x + w * .5, absf(w), y - 2.0, (ya0 if x < 1.0 or x > L - 1.0 else yn) + .1, h)
	for x: float in [m - 2.6, m + 2.6]: _lisene(B, x, .7, y - 2.0, 224.2, h)
	for i in 3: var a: Vector2 = T[[0, 2, 3][i]]; var e: Vector2 = T[[1, 3, 4][i]]; _fries(B, a, e, h)
	_fries(B, T[5], T[6], h); _band(B, 0, L, y - 2.0, g + .55, .30, h, "stone"); _band(B, na, L - na, 214.6, 214.9, .22, h, "stone")
	var dk := Color(.12, .13, .14, .8)
	for q: Array in [[m, 219.0, 1.75], [3.0, 213.3, .85], [L - 3.0, 213.3, .85]]:
		var x: float = q[0]; var qy: float = q[1]; var r: float = q[2]; t.lathe(Vector3(x, qy, .03), [Vector2(r, 0), Vector2(0, .001)], dk, 18, "li_gl", Basis(Vector3.RIGHT, PI / 2)); _reif(t, Vector3(x, qy, .22), r + .28, .34, h.lightened(.22), 18, "stone", .22); _reif(t, Vector3(x, qy, .12), r * .30, .09, h, 10, "stone")
		for i in 8: var w := TAU * i / 8; var e := Vector2(cos(w), sin(w)); _latte(t, Vector2(x, qy) + e * r * .28, Vector2(x, qy) + e * r, .10, .11, h); _reif(t, Vector3(x + cos(w + PI / 8) * r * .74, qy + sin(w + PI / 8) * r * .74, .10), r * .21, .05, h, 7, "stone")
	# Portalvorbau mit Giebel und Figur
	for i in 2:
		var r := 1.75 + i * .42; var z := .55 - i * .22
		for sx: float in [-1.0, 1.0]: t.cyl(Vector3(m + sx * r, g, z), .16, 3.7, h.lightened(.08), 8, "stone"); t.box(Vector3(m + sx * r, g + 3.8, z), Vector3(.44, .26, .44), h, "stone")
		for j in 10: var u := PI * j / 10; var v := PI * (j + 1) / 10; var p := Vector3(cos(u), sin(u), 0); var q := Vector3(cos(v), sin(v), 0); var o := Vector3(m, g + 3.9, z + .15); t.quad(o + p * (r - .20), o + p * (r + .22), o + q * (r + .22), o + q * (r - .20), h.lightened(.04), "stone"); t.quad(o + p * (r + .22) - Vector3(0, 0, .5), o + q * (r + .22) - Vector3(0, 0, .5), o + q * (r + .22), o + p * (r + .22), h, "stone")
	_figur(t, Vector3(m, 214.95, .30), 1.7, Color(.78, .62, .50)); _treppe(B, m, 5.4, g, hy(_bw(m, 6.0).x, _bw(m, 6.0).y), 1.6)
	for x: float in [3.0, L - 3.0]: _treppe(B, x, 2.4, g, hy(_bw(x, 3.0).x, _bw(x, 3.0).y), .9)
	# Seitenschiffe und Lichtgaden, acht Joche
	var s0 := _bw(0, 0); var s1 := _bw(0, D); var u0 := _bw(L, 0); var u1 := _bw(L, D); var w0 := _bw(na, 0); var w1 := _bw(na, D); var x0 := _bw(L - na, 0); var x1 := _bw(L - na, D); var l := absf(D); var o1: Array = []; var o2: Array = []
	for i in 8: o1.append([l * (i + .5) / 8.0, 210.0, 1.15, 3.0, "roman"]); o2.append([l * (i + .5) / 8.0 - .85, 219.3, .85, 2.0, "roman"]); o2.append([l * (i + .5) / 8.0 + .85, 219.3, .85, 2.0, "roman"])
	for q: Array in [[s1, s0, w1, w0], [u0, u1, x0, x1]]:
		var a: Vector2 = q[0]; var e: Vector2 = q[1]; var f: Vector2 = q[2]; var k: Vector2 = q[3]; _wand(B, a, e, y - 1.0, ya0, o1, c, "stone"); _band(B, 0, l, y - 1.0, g + .7, .18, h, "stone"); _fries(B, Vector2(0, ya0 - .05), Vector2(l, ya0 - .05), h)
		for i in 9: _lisene(B, l * i / 8.0, .8, y - 1.0, ya0 - .3, h)
		_wand(B, f, k, 217.0, yn, o2, c, "stone"); _fries(B, Vector2(0, yn - .05), Vector2(l, yn - .05), h)
	_welt(B)
	var sd := (s0 - w0).normalized() * .45; var sf := Color(.40, .29, .26); _flaechen(B, [[_h3(s1 + sd, ya0 - .15), _h3(s0 + sd, ya0 - .15), _h3(w0, ya1), _h3(w1, ya1)], [_h3(u0 - sd, ya0 - .15), _h3(u1 - sd, ya0 - .15), _h3(x1, ya1), _h3(x0, ya1)]], sf)
	_sattel(B, [w1, w0, x0, x1], yn, yr, 0, 0, .45, -.1, sf)
	# Chorwand und Apsis mit Zwerggalerie
	_wandp(B, u1, s1, y - 1.0, [Vector2(0, ya0), Vector2(na, ya1), Vector2(na, yn), Vector2(m, yr + .3), Vector2(L - na, yn), Vector2(L - na, ya1), Vector2(L, ya0)], [[3.0, 209.6, 1.1, 2.8, "roman"], [L - 3.0, 209.6, 1.1, 2.8, "roman"]], c, "stone"); _fries(B, Vector2(na, yn + .2), Vector2(m, yr + .5), h); _fries(B, Vector2(m, yr + .5), Vector2(L - na, yn + .2), h)
	_kreuz(t, Vector3(m, yr + .3, .1), 1.9, h, "stone"); var ac := _bw(m, D); var R := 5.6; var P: Array = []; var dn := (BC - BA).normalized(); var bn := Vector2(dn.y, -dn.x); var ea := 219.6
	for i in 10: var w := PI * i / 9.0; P.append(ac + dn * cos(w) * R + bn * sin(w) * R)
	for i in 9:
		var a: Vector2 = P[i]; var e: Vector2 = P[i + 1]; var w := a.distance_to(e); var ops: Array = [[w * .5, 211.4, 1.0, 3.6, "roman"]] if i % 2 == 0 and i > 0 and i < 8 or i == 4 else []
		_wand(B, a, e, y - 1.0, ea, ops, c, "stone"); _band(B, -.05, w + .05, y - 1.0, g + .7, .2, h, "stone"); _band(B, -.05, w + .05, 216.4, 216.65, .22, h, "stone"); _band(B, -.05, w + .05, ea - .5, ea - .1, .26, h, "stone"); _band(B, .02, w - .02, 216.9, 218.6, .02, Color(.14, .09, .08), "std")
		for j in 2: var xx := w * (.25 + .5 * j); t.cyl(Vector3(xx - w * .25, 216.7, .14), .09, 1.35, h.lightened(.1), 7, "stone"); t.box(Vector3(xx - w * .25, 218.12, .13), Vector3(.30, .18, .24), h, "stone", "b"); _reif_halb(t, Vector3(xx, 218.15, .02), w * .25, .15, h)
		_lisene(B, 0, .5, y - 1.0, 216.4, h)
	_zelt(B, P, ea, Vector3(ac.x, 222.3, ac.y), .5, Color(.42, .44, .46), false, .2); _fertig(n, B, 1000.0)
static func _boniturm(n: Node3D) -> void:
	var B := _neu(); var c := Color(.75, .52, .44); var h := Color(.69, .45, .38); var L := BA.distance_to(BC); var m := L * .5; var w := 2.35; var y0 := 222.0; var y1 := 230.2; var t: MB = B["t"]; var b: MB = B["b"]; var ct := _bw(m, -2.6); var dn := (BC - BA).normalized(); var ot := Vector2(-dn.y, dn.x); var gl := Color(.10, .09, .09)
	for i in 4:
		var u: Vector2 = [dn, -ot, -dn, ot][i]; var o := Vector2(-u.y, u.x); var a := ct + o * w - u * w; var e := ct + o * w + u * w; _wand(B, a, e, y0, y1, [[w, 224.9 if i > 0 else 226.4, .8, 1.7, "roman"]], c, "stone"); _lisene(B, .3, .6, y0, y1, h); _lisene(B, w * 2.0 - .3, .6, y0, y1, h); _fries(B, Vector2(0, y1), Vector2(w * 2.0, y1), h); _band(B, -.2, w * 2.0 + .2, y1, y1 + .35, .3, h, "stone")
		# Zifferblatt
		t.lathe(Vector3(w, 229.0, .10), [Vector2(.72, 0), Vector2(0, .01)], Color(.90, .88, .80), 18, "std", Basis(Vector3.RIGHT, PI / 2)); _reif(t, Vector3(w, 229.0, .16), .82, .13, h, 16, "stone", .12); t.box(Vector3(w, 229.22, .14), Vector3(.05, .46, .02), gl); t.box(Vector3(w + .15, 229.0, .14), Vector3(.32, .06, .02), gl)
	# Achteck mit Schalloeffnungen und Wimpergen
	_welt(B); var P: Array = []; var R := 2.35; var y2 := 230.5; var y3 := 237.2; var C := Vector3(ct.x, 0, ct.y)
	for i in 8: var f := -TAU * (i + .5) / 8.0; P.append(ct + dn * cos(f) * R + ot * sin(f) * R)
	for i in 8:
		var a: Vector2 = P[i]; var e: Vector2 = P[(i + 1) % 8]; var l := a.distance_to(e)
		if (e - a).cross(ct - a) > 0.0: var s := a; a = e; e = s
		_wandp(B, a, e, y2, [Vector2(0, y3), Vector2(l * .5, y3 + 1.5), Vector2(l, y3)], [], c, "stone"); _fq(t, l * .5 - .48, y2 + 1.2, l * .5 + .48, y3 - .9, .03, gl); t.lathe(Vector3(l * .5, y3 - .9, .03), [Vector2(.48, 0), Vector2(0, .001)], gl, 12, "std", Basis(Vector3.RIGHT, PI / 2)); _fq(t, l * .5 - .06, y2 + 1.2, l * .5 + .06, y3 - .7, .08, h, "stone"); _reif(t, Vector3(l * .5, y3 - .9, .10), .60, .13, h, 12, "stone", .08); _band(B, l * .5 - .75, l * .5 + .75, y2 + 1.0, y2 + 1.2, .22, h, "stone")
		for q: Array in [[Vector2(0, y3), Vector2(l * .5, y3 + 1.5)], [Vector2(l * .5, y3 + 1.5), Vector2(l, y3)]]: _latte(t, q[0], q[1], .22, .12, h)
		_welt(B); t.rod(Vector3(a.x, y2, a.y), Vector3(a.x, y3 + .5, a.y), .19, h, 6, "stone"); t.lathe(Vector3(a.x, y3 + .5, a.y), [Vector2(.27, 0), Vector2(0, 1.0)], h, 5, "stone")
	b.lathe(C + Vector3(0, y3 - .1, 0), [Vector2(2.35, 0), Vector2(1.75, 2.2), Vector2(.07, 13.0)], KUPF, 8, "zinc"); b.ball(C + Vector3(0, y3 + 13.0, 0), .28, Color(.80, .64, .25), 8, "metal"); _kreuz(b, C + Vector3(0, y3 + 13.1, 0), 2.0, Color(.25, .22, .18))
	# Missionskreuz auf der Boeschung
	var q := _bw(m, 15.5); var p := Vector3(q.x, hy(q.x, q.y), q.y); _auf(B, q - dn, q + dn); var sh := Color(.50, .40, .32); t.box(Vector3(1, p.y + .6, 0), Vector3(.95, 1.8, .7), sh, "stone"); t.box(Vector3(1, p.y + 3.5, 0), Vector3(.42, 4.2, .36), sh, "stone"); t.box(Vector3(1, p.y + 4.7, 0), Vector3(2.5, .42, .36), sh, "stone"); _figur(t, Vector3(1, p.y + 3.5, .28), 1.4, Color(.42, .34, .28)); _fertig(n, B, 1400.0)

# ==== Brahmshaus: weiss geschindelt, Klapplaeden, Holzveranda; darunter die Stuetzmauer der Maximilianstrasse
static func _brahms(n: Node3D) -> void:
	var B := _neu(); var p0 := Vector2(1668.3, 1687.3); var p1 := Vector2(1680.1, 1680.4); var p2 := Vector2(1675.8, 1673.3); var p3 := Vector2(1664.1, 1680.2); var y := 199.5; var g := 201.7; var ye := 207.5; var yr := 212.0; var w := Color(.94, .94, .93); var l := p0.distance_to(p1); var gi := p3.distance_to(p0); var t: MB = B["t"]; var b: MB = B["b"]; var k: MB = B["k"]
	# Giebel zur Strasse, dahinter Laengsseiten
	_giebel(B, p3, p0, y, ye, yr, [[2.1, 205.0, 1.0, 1.6, "brahms"], [4.1, 205.0, 1.0, 1.6, "brahms"], [6.8, 205.0, 1.0, 1.6, "brahms"], [2.0, 202.3, 1.0, 1.3, "brahmsk"], [5.8, 202.3, 1.0, 1.3, "brahmsk"], [3.2, 208.1, .85, 1.3, "brahmsk"], [5.1, 208.1, .85, 1.3, "brahmsk"], [4.15, 210.4, .5, .5, "haus"]], w, "li_sw")
	_band(B, 0, gi, y, g + .5, .08, Color(.80, .79, .76)); _band(B, 0, gi, 204.25, 204.45, .16, w); _schuerze(B, gi, 204.3, w); _schuerze(B, gi, ye + .1, w)
	_wand(B, p0, p1, y, ye, [[1.6, 204.9, 1.0, 1.9, "loewe0"], [1.8, g + .1, 1.0, 2.1, "tuer"], [5.0, 204.6, 1.1, 2.2, "loewe0"], [8.0, 204.6, 1.1, 2.2, "loewe0"], [11.0, 204.9, 1.0, 1.7, "loewe0"], [5.0, 202.2, 1.0, 1.4, "haus"], [8.0, 202.2, 1.0, 1.4, "haus"], [11.0, 202.2, 1.0, 1.4, "haus"]], w, "li_sw"); _schuerze(B, 3.6, 204.3, w)
	_giebel(B, p1, p2, y, ye, yr, [[2.2, 205.0, 1.0, 1.6, "brahms"], [6.0, 205.0, 1.0, 1.6, "brahms"], [4.1, 208.3, .9, 1.3, "brahmsk"]], w, "li_sw"); _wand(B, p2, p3, y, ye, _reihe(.6, l - .6, 5, 205.0, 1.0, 1.6, "brahms") + _reihe(.6, l - .6, 4, 203.0, .9, 1.0, "haus"), w, "li_sw")
	_sattel(B, [p0, p1, p2, p3], ye, yr, 0, 0, .55, .5, Color(.42, .28, .24)); _auf(B, p0, p1); _gaube(B, 4.4, ye, 1.09, 1.0, 1.5, 1.2, Color(.55, .27, .22), Color(.45, .26, .22), 1); _gaube(B, 9.2, ye, 1.09, 1.0, 1.5, 1.2, Color(.55, .27, .22), Color(.45, .26, .22), 1); _kamin(B, 1671.2, 1682.2, 210.6, 2.4, Color(.40, .24, .20))
	# Veranda im Obergeschoss auf Holzpfosten, Rautengitter
	_auf(B, p0, p1); var v0 := 4.0; var v1 := l + 2.6; var dz := 2.3; var fy := 204.25; b.box(Vector3((v0 + v1) * .5, fy - .1, dz * .5), Vector3(v1 - v0, .20, dz), w, "wood"); k.box(Vector3((v0 + v1) * .5, fy - .1, dz * .5), Vector3(v1 - v0, .20, dz), w)
	for i in 6:
		var x := lerpf(v0 + .1, v1 - .1, i / 5.0); t.box(Vector3(x, (fy + 206.9) * .5, dz - .1), Vector3(.13, 206.9 - fy, .13), w); t.box(Vector3(x, (y + fy) * .5, dz - .1), Vector3(.17, fy - y, .17), w)
		for sx: float in [-1.0, 1.0]: t.rod(Vector3(x, 206.35, dz - .1), Vector3(x + sx * .45, 206.85, dz - .1), .035, w, 5)
	t.box(Vector3((v0 + v1) * .5, fy + 1.0, dz - .1), Vector3(v1 - v0, .08, .12), w); t.box(Vector3((v0 + v1) * .5, fy + .1, dz - .1), Vector3(v1 - v0, .06, .08), w); t.box(Vector3((v0 + v1) * .5, 206.92, dz - .1), Vector3(v1 - v0, .16, .16), w); k.quad(Vector3(v0, fy, dz - .1), Vector3(v1, fy, dz - .1), Vector3(v1, fy + 1.0, dz - .1), Vector3(v0, fy + 1.0, dz - .1), w)
	var r := int((v1 - v0) / .30)
	for i in r: var a := v0 + i * .30; t.quad(Vector3(a, fy + .13, dz - .10), Vector3(a + .03, fy + .13, dz - .10), Vector3(a + .33, fy + .97, dz - .10), Vector3(a + .30, fy + .97, dz - .10), w, "two"); t.quad(Vector3(a + .30, fy + .13, dz - .095), Vector3(a + .33, fy + .13, dz - .095), Vector3(a + .03, fy + .97, dz - .095), Vector3(a, fy + .97, dz - .095), w, "two")
	b.quad(Vector3(v0 - .3, 206.75, dz + .35), Vector3(v1 + .2, 206.75, dz + .35), Vector3(v1 + .2, 207.75, .0), Vector3(v0 - .3, 207.75, .0), Color(.42, .28, .24), "li_zi"); b.quad(Vector3(v1 + .2, 206.65, dz + .35), Vector3(v0 - .3, 206.65, dz + .35), Vector3(v0 - .3, 207.65, .0), Vector3(v1 + .2, 207.65, .0), w)
	Sites.sign_(n, b.xf * Vector3(1.8, 204.05, .25), "Brahmshaus", .26, Color(.12, .10, .09), _ry(p0, p1), false)
	# Anbau im Osten
	var q0 := p1; var q1 := Vector2(1684.8, 1678.4); var q2 := Vector2(1682.9, 1675.2); var q3 := Vector2(1678.1, 1677.2); _wand(B, q0, q1, y, 206.9, [[2.4, 204.6, 1.0, 2.0, "loewe0"]], w, "li_sw"); _wand(B, q1, q2, y, 206.9, [], w, "li_sw"); _wand(B, q2, q3, y, 206.9, [[2.4, 205.0, 1.0, 1.4, "haus"]], w, "li_sw"); _sattel(B, [q0, q1, q2, q3], 206.9, 208.6, 0, 0, .3, .3, Color(.42, .28, .24))
	# Stuetzmauer: folgt der Strasse, oben gestufte helle Granitplatten
	var M := [Vector2(1651.6, 1668.0), Vector2(1655.2, 1676.6), Vector2(1659.4, 1685.4), Vector2(1663.4, 1693.8), Vector2(1665.6, 1698.4), Vector2(1671.6, 1697.6)]; var ms := Color(.50, .44, .42); var gt := Color(.80, .79, .77); var gr := Color(.27, .36, .17); var weg := 0.0; var gb := 31.0; var vo := Vector3.ZERO; var vi := Vector3.ZERO
	for i in 5:
		var a: Vector2 = M[i]; var e: Vector2 = M[i + 1]; var s := maxi(1, int(e.distance_to(a) / 1.05))
		for j in s:
			var u := a.lerp(e, float(j) / s); var v := a.lerp(e, (j + 1.0) / s); var d := (v - u).normalized(); var nr := Vector2(d.y, -d.x); var mi := (u + v) * .5; var wl := u.distance_to(v); var q := (weg + wl * .5) / gb; weg += wl
			var fu := minf(hy(mi.x - nr.x * 1.5, mi.y - nr.y * 1.5), hy(mi.x, mi.y)) - .7; var ob := 197.4 + 4.0 * smoothstep(.0, .36, q) - 3.3 * smoothstep(.52, .82, q); ob = maxf(snappedf(ob, .40), fu + 2.0)
			_wand(B, u, v, fu, ob - .55, [], ms, "stone"); b.box(Vector3(wl * .5, ob - .28, -.2), Vector3(wl + .02, .60, .62), gt, "stone"); b.quad(Vector3(wl, fu, -.45), Vector3(0, fu, -.45), Vector3(0, ob - .5, -.45), Vector3(wl, ob - .5, -.45), ms, "stone"); k.quad(Vector3(wl, fu, -.45), Vector3(0, fu, -.45), Vector3(0, ob, -.45), Vector3(wl, ob, -.45), ms); k.quad(Vector3(0, ob, 0), Vector3(wl, ob, 0), Vector3(wl, ob, -.5), Vector3(0, ob, -.5), gt)
			# Erdanschluss: bepflanzte Schraege von der Mauerkrone zum Hang
			_welt(B); var ia := v + nr * .4; var ib := v + nr * 5.0; var po := Vector3(ia.x, ob - .45, ia.y); var pi2 := Vector3(ib.x, hy(ib.x, ib.y) + .04, ib.y)
			if vo == Vector3.ZERO: var ja := u + nr * .4; var jb := u + nr * 5.0; vo = Vector3(ja.x, ob - .45, ja.y); vi = Vector3(jb.x, hy(jb.x, jb.y) + .04, jb.y)
			b.quad(vo, po, pi2, vi, gr, "two"); k.quad(vo, po, pi2, vi, gr); vo = po; vi = pi2
	# Bogennische mit Gedenktafel
	_auf(B, M[1], M[2]); var nx := 4.6; var ny := 197.2; t.lathe(Vector3(nx, ny + 1.5, .03), [Vector2(1.25, 0), Vector2(0, .001)], ms.darkened(.45), 18, "stone", Basis(Vector3.RIGHT, PI / 2)); _fq(t, nx - 1.25, ny, nx + 1.25, ny + 1.5, .03, ms.darkened(.45), "stone"); _reif_halb(t, Vector3(nx, ny + 1.5, .02), 1.62, .38, ms.lightened(.10)); t.box(Vector3(nx, ny - .06, .10), Vector3(3.3, .16, .24), gt, "stone"); t.box(Vector3(nx, ny + 1.15, .06), Vector3(1.0, 1.25, .06), Color(.66, .62, .57), "stone")
	for sx: float in [-1.43, 1.43]: t.box(Vector3(nx + sx, ny + .75, .09), Vector3(.38, 1.5, .16), ms.lightened(.10), "stone")
	_fertig(n, B, 800.0)
static func _schuerze(B: Dictionary, l: float, y: float, c: Color) -> void:
	var b: MB = B["b"]; b.quad(Vector3(0, y - .35, .42), Vector3(l, y - .35, .42), Vector3(l, y + .12, .02), Vector3(0, y + .12, .02), c, "li_sw"); b.quad(Vector3(l, y - .36, .42), Vector3(0, y - .36, .42), Vector3(0, y - .10, .02), Vector3(l, y - .10, .02), c.darkened(.15))

# ==== Ortsmitte am Brahmsplatz
static func _gitter(t: MB, x0: float, x1: float, y: float, z: float, h := .95) -> void:
	t.box(Vector3((x0 + x1) * .5, y + h, z), Vector3(x1 - x0, .05, .06), EISEN, "metal"); t.box(Vector3((x0 + x1) * .5, y + .08, z), Vector3(x1 - x0, .035, .035), EISEN, "metal"); var k := int((x1 - x0) / .125)
	for i in k + 1: _fq(t, lerpf(x0, x1, float(i) / k) - .009, y, lerpf(x0, x1, float(i) / k) + .009, y + h, z, EISEN, "two")
	for i in int((x1 - x0) / .5): _reif(t, Vector3(x0 + .25 + i * .5, y + h * .55, z + .02), .16, .025, EISEN, 8, "two", .01)
static func _balkon(B: Dictionary, x0: float, x1: float, y: float, dep: float, c: Color) -> void:
	var t: MB = B["t"]; var k: MB = B["k"]; t.box(Vector3((x0 + x1) * .5, y - .09, dep * .5), Vector3(x1 - x0, .18, dep), c, "plaster", "b"); k.box(Vector3((x0 + x1) * .5, y - .09, dep * .5), Vector3(x1 - x0, .18, dep), c); _gitter(t, x0 + .04, x1 - .04, y, dep - .05)
	for x: float in [x0 + .04, x1 - .04]:
		t.box(Vector3(x, y + .95, dep * .5), Vector3(.05, .05, dep), EISEN, "metal")
		for i in 7: t.box(Vector3(x, y + .5, dep * i / 7.0), Vector3(.018, .9, .018), EISEN, "metal", "td")
	for x: float in [x0 + .45, x1 - .45]: t.rod(Vector3(x, y - .2, dep * .85), Vector3(x, y - .95, .03), .05, EISEN, 6, "metal")
static func _markise(t: MB, x0: float, x1: float, y: float, dep: float, c: Color) -> void:
	var d := dep * .40; t.quad(Vector3(x0, y - d, dep), Vector3(x1, y - d, dep), Vector3(x1, y, .05), Vector3(x0, y, .05), c, "two"); t.quad(Vector3(x0, y - d - .24, dep), Vector3(x1, y - d - .24, dep), Vector3(x1, y - d, dep), Vector3(x0, y - d, dep), c.lightened(.06), "two")
	for x: float in [x0 + .05, x1 - .05]: t.rod(Vector3(x, y - .9, .05), Vector3(x, y - d, dep), .018, EISEN, 5, "metal")
static func _loewe(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1561.97, 1690.48); var c := Vector2(1573.70, 1699.10); var d := Vector2(1582.4, 1681.4); var e := Vector2(1573.9, 1674.6); var y := 186.0; var g := 187.0; var ye := 199.4; var w := Color(.92, .915, .89); var l := a.distance_to(c); var xs := [2.4, 5.3, 8.15, 11.8]; var o: Array = []; var sk := Color(.50, .36, .33)
	for x: float in xs: o.append([x, 189.1, 1.0, 1.55, "loewe0"]); o.append([x, 192.45, 1.05, 1.85, "loewe"]); o.append([x, 195.95 if x < 5.0 or x > 9.0 else 195.45, 1.05, 1.75 if x < 5.0 or x > 9.0 else 2.25, "loewe"])
	_wand(B, a, c, y, ye, o, w); var t: MB = B["t"]; _band(B, 0, l, y, 188.2, .05, sk, "stone"); for x: float in xs: _keller(B, x - 1.0, x + 1.0, 1, 187.65, .08, .75, sk.lightened(.08))
	_band(B, 0, l, 191.35, 191.6, .12, w); _band(B, 0, l, 194.65, 194.85, .12, w); _band(B, 0, l, ye - .55, ye - .3, .22, w); _band(B, 0, l, ye - .3, ye - .05, .5, Color(.80, .79, .75))
	for i in 26: t.box(Vector3((i + .5) * l / 26.0, ye - .42, .26), Vector3(.16, .2, .2), w, "plaster", "b")
	_balkon(B, 4.0, 9.45, 195.35, 1.15, Color(.80, .79, .76)); var b: MB = B["b"]; Sites.sign_(n, b.xf * Vector3(6.75, 191.02, .16), "Goldener Löwe", .52, Color(.20, .25, .20), _ry(a, c), false, 600)
	for q: Array in [[c, d, 5], [d, e, 3], [e, a, 5]]:
		var p: Vector2 = q[0]; var r: Vector2 = q[1]; var k: int = q[2]; var m := p.distance_to(r); _wand(B, p, r, y, ye, _reihe(.8, m - .8, k, 189.1, 1.0, 1.55, "loewe0") + _reihe(.8, m - .8, k, 192.45, 1.05, 1.85, "loewe") + _reihe(.8, m - .8, k, 195.95, 1.05, 1.75, "loewe"), w); _band(B, 0, m, y, 188.2, .05, sk, "stone"); _band(B, 0, m, ye - .5, ye - .05, .4, Color(.80, .79, .75))
	_sattel(B, [a, c, d, e], ye, 203.6, 5.0, 4.0, .55, .3, Color(.27, .23, .22)); _auf(B, a, c)
	for x: float in [5.6, 8.6]: _gaube(B, x, ye, .42, .9, 1.3, 1.7, w, SCHIEF, 1)
	_kamin(B, 1571.0, 1684.0, 202.4, 2.2); _kamin(B, 1577.0, 1689.0, 202.0, 2.2)
	# Saalbau und Hoteltrakt dahinter
	for q: Array in [[Vector2(1570.1, 1652.7), Vector2(1561.5, 1665.4), Vector2(1571.6, 1668.9), Vector2(1578.7, 1658.4), 196.8, 200.3, 3], [Vector2(1561.5, 1665.5), Vector2(1558.7, 1674.3), Vector2(1568.9, 1680.0), Vector2(1574.4, 1673.9), 197.6, 199.3, 3], [Vector2(1571.7, 1668.9), Vector2(1573.9, 1674.6), Vector2(1584.0, 1684.2), Vector2(1589.6, 1678.8), 191.4, 192.4, 1]]:
		var P: Array = [q[0], q[1], q[2], q[3]]; var h: float = q[4]; var f: float = q[5]; var k: int = q[6]
		for i in 4:
			var p: Vector2 = P[i]; var r: Vector2 = P[(i + 1) % 4]; var m := p.distance_to(r); var ops: Array = []
			for j in k: ops.append_array(_reihe(.8, m - .8, maxi(1, int(m / 3.0)), 188.4 + j * 3.1, 1.1, 1.5, "haus"))
			_wand(B, p, r, y, h, ops, Color(.86, .85, .82))
		_sattel(B, P, h, f, 1.5, 1.5, .4, .3, Color(.33, .27, .25))
	_fertig(n, B, 700.0)
static func _fachwerk(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1576.8, 1696.2); var c := Vector2(1581.0, 1699.92); var d := Vector2(1595.52, 1686.83); var e := Vector2(1589.4, 1680.0); var y := 186.0; var ye := 196.4; var yr := 200.3; var w := Color(.92, .89, .80); var hz := Color(.33, .15, .11); var st := Color(.60, .36, .32); var l := a.distance_to(c)
	_giebel(B, a, c, y, ye + .5, yr, [], w); _fach(B, .1, l - .1, 191.2, 196.6, 4, hz)
	for q: Array in [[c, d, 6], [d, e, 3], [e, a, 6]]:
		var p: Vector2 = q[0]; var r: Vector2 = q[1]; var k: int = q[2]; var m := p.distance_to(r); _wand(B, p, r, y, ye, _reihe(.6, m - .6, k, 188.5, 1.3, 1.9, "fachw") + _reihe(.6, m - .6, k, 192.6, 1.2, 1.7, "fachw"), w); _band(B, 0, m, y, 188.1, .12, st, "stone"); _fach(B, .1, m - .1, 191.2, ye - .1, k * 2, hz); _band(B, 0, m, 190.85, 191.15, .16, hz, "wood")
	_giebel(B, d, e, 194.0, ye, yr, [], w); _sattel(B, [c, d, e, a], ye, yr, 0, 0, .7, .9, Color(.30, .24, .22))
	# Runderker mit Glasfronten, Baluster und Haube
	var u := (c - a).normalized(); var ou := Vector2(-u.y, u.x); var m := (a + c) * .5 + ou * .35; var R := 2.35; var P: Array = []; var t: MB = B["t"]; var b: MB = B["b"]
	for i in 8: var f := PI + .25 - (PI + .5) * i / 7.0; P.append(m + u * cos(f) * R + ou * sin(f) * R)
	for i in 7:
		var p: Vector2 = P[i]; var r: Vector2 = P[i + 1]; var s := p.distance_to(r); _wand(B, p, r, y, 197.4, [[s * .5, 188.45, s - .26, 2.45, "fachw"], [s * .5, 192.3, s - .30, 1.9, "fachw"]], w); _band(B, 0, s, y, 188.0, .14, st, "stone"); _band(B, 0, s, 191.0, 191.3, .20, hz, "wood"); _band(B, 0, s, 194.5, 194.8, .22, hz, "wood"); _band(B, 0, s, 195.75, 195.95, .26, Color(.90, .87, .78)); _band(B, 0, s, 197.2, 197.5, .3, hz, "wood"); _fach(B, .04, s - .04, 191.35, 192.2, 2, hz, false)
		for j in 5: t.lathe(Vector3(s * (j + .5) / 5.0, 194.85, .16), [Vector2(.04, 0), Vector2(.08, .3), Vector2(.03, .6), Vector2(.06, .88)], Color(.90, .87, .78), 6)
		_fq(t, .15, 196.05, s - .15, 197.15, .03, Color(.12, .09, .08))
	_welt(B); b.lathe(Vector3(m.x, 197.45, m.y), [Vector2(2.75, 0), Vector2(2.70, .25), Vector2(2.30, 1.15), Vector2(1.35, 1.95), Vector2(.35, 2.35), Vector2(.10, 2.6), Vector2(.05, 3.5)], SCHIEF, 16, "zinc"); b.ball(Vector3(m.x, 200.9, m.y), .13, SCHIEF, 6, "metal"); _fertig(n, B, 600.0)
# Altes Rathaus und Schulhaus mit Glockentuermchen
static func _rathaus(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1525.95, 1647.23); var c := Vector2(1542.67, 1665.35); var d := Vector2(1552.97, 1655.88); var e := Vector2(1536.25, 1637.77); var y := 185.4; var ye := 198.2; var yr := 203.8; var w := Color(.79, .80, .70); var tr := Color(.86, .86, .80); var l := a.distance_to(c); var g := c.distance_to(d); var o: Array = []
	for i in 9: var x := l * (i + .5) / 9.0; o.append([x, 187.8 if i != 5 else 186.75, 1.25, 2.6 if i != 5 else 3.6, "rat" if i != 5 else "rundtuer"]); o.append([x, 193.0, 1.2, 2.5, "rato"])
	_wand(B, a, c, y, ye, o, w); _zier(B, l, y, ye, tr); _wand(B, d, e, y, ye, _reihe(.4, l - .4, 9, 187.8, 1.25, 2.6, "rat") + _reihe(.4, l - .4, 9, 193.0, 1.2, 2.5, "rato"), w); _zier(B, l, y, ye, tr)
	for q: Array in [[c, d], [e, a]]:
		var p: Vector2 = q[0]; var r: Vector2 = q[1]; _giebel(B, p, r, y, ye, yr, _reihe(.4, g - .4, 5, 187.8, 1.25, 2.6, "rat") + _reihe(.4, g - .4, 5, 193.0, 1.2, 2.5, "rato") + [[g * .5 - 1.35, 199.1, 1.1, 1.9, "rat"], [g * .5 + 1.35, 199.1, 1.1, 1.9, "rat"]], w); _zier(B, g, y, 198.0, tr); var t: MB = B["t"]; _reif(t, Vector3(g * .5, 202.2, .05), .45, .12, tr, 12, "plaster"); _latte(t, Vector2(0, ye - .1), Vector2(g * .5, yr - .1), .36, .10, tr); _latte(t, Vector2(g * .5, yr - .1), Vector2(g, ye - .1), .36, .10, tr)
	_sattel(B, [a, c, d, e], ye, yr, 0, 0, .7, .65, Color(.36, .32, .29)); _welt(B); var b: MB = B["b"]; var m := (a + e) * .5 + (c - a) / l * (l - 6.5); var q := Vector3(m.x, yr - .9, m.y); var zi := Color(.66, .38, .29)
	b.lathe(q, [Vector2(1.25, 0), Vector2(1.25, 1.9), Vector2(1.38, 2.0), Vector2(1.38, 2.25), Vector2(.0, 2.26)], zi, 8, "brick"); b.lathe(q + Vector3(0, 2.2, 0), [Vector2(.55, 0), Vector2(.55, 2.3)], Color(.07, .06, .06), 8)
	for i in 8: var f := TAU * i / 8; var r := Vector3(cos(f), 0, sin(f)); b.rod(q + r * 1.05 + Vector3(0, 2.2, 0), q + r * 1.05 + Vector3(0, 4.4, 0), .16, zi, 6); b.lathe(q + r * 1.12 + Vector3(0, 5.0, 0), [Vector2(.16, 0), Vector2(0, .8)], KUPF, 4, "zinc")
	b.lathe(q + Vector3(0, 4.3, 0), [Vector2(1.18, 0), Vector2(1.30, .15), Vector2(1.30, .75), Vector2(1.36, .8), Vector2(.80, 1.9), Vector2(.05, 6.6), Vector2(.03, 7.8)], KUPF, 8, "zinc"); b.box(q + Vector3(.22, 11.7, 0), Vector3(.5, .3, .03), KUPF, "metal")
	# Sirene
	var s := (a + e) * .5 + (c - a) / l * (l - 2.6); b.rod(Vector3(s.x, yr - .3, s.y), Vector3(s.x, yr + 2.6, s.y), .06, Color(.7, .7, .7), 6, "metal")
	for i in 4: b.lathe(Vector3(s.x, yr + 1.2 + i * .42, s.y), [Vector2(.18, 0), Vector2(.30, .1), Vector2(.30, .3), Vector2(.18, .38)], Color(.72, .73, .73), 10, "metal")
	b.lathe(Vector3(s.x, yr + 2.9, s.y), [Vector2(.62, 0), Vector2(0, .22)], Color(.72, .73, .73), 12, "two"); _kamin(B, 1534.0, 1645.0, 202.2, 2.4); _fertig(n, B, 800.0)
static func _zier(B: Dictionary, l: float, y0: float, ye: float, c: Color) -> void:
	_band(B, 0, l, y0, 187.0, .10, Color(.62, .44, .38), "stone"); _band(B, 0, l, 191.9, 192.15, .14, c); _band(B, 0, l, ye - .5, ye - .1, .22, c); _quader(B, .02, 1.0, 187.0, ye - .5, c, .45); _quader(B, l - .02, -1.0, 187.0, ye - .5, c, .45)
# Hauptstrasse 64: Backsteinbau der Zwischenkriegszeit mit Laeden und Arkade
static func _backstein(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1561.61, 1706.14); var c := Vector2(1539.96, 1684.61); var r := (c - a).normalized(); var ins := Vector2(r.y, -r.x); var y := 185.4; var ye := 199.1; var yr := 203.5; var bk := Color(.55, .34, .30); var st := Color(.76, .67, .50); var l := a.distance_to(c); var x0 := 4.4; var p := a + r * x0; var dep := 9.6; var d := c + ins * dep; var e := p + ins * dep; var L := l - x0; var o: Array = []; var g := 187.0
	for i in 9: var x := L * (i + .5) / 9.0; o.append([x, 192.05, 1.35, 1.75, "back"]); o.append([x, 195.55, 1.35, 1.85, "back"]); o.append([x, g + (.1 if i == 4 or i == 0 else .75), 2.15, 2.9 if i == 4 or i == 0 else 2.25, "tuer" if i == 4 else "laden"])
	_wand(B, p, c, y, ye, o, bk, "brick"); var t: MB = B["t"]; var b: MB = B["b"]
	for i in 10: var x := L * i / 9.0; _band(B, maxf(x - .34, 0), minf(x + .34, L), y, 190.6, .12, st, "stone")
	for i: int in [1, 2, 3, 5, 6, 7, 8]: var x := L * (i + .5) / 9.0; _band(B, x - 1.35, x + 1.35, y, g + .72, .09, st, "stone")
	_band(B, 0, L, 189.95, 190.3, .10, st, "stone"); _band(B, 0, L, 190.3, 191.2, .12, st, "plaster"); _band(B, 0, L, 191.2, 191.45, .28, st, "plaster"); _band(B, 0, L, ye - .55, ye - .05, .45, st.lightened(.1), "plaster"); _quader(B, .02, 1.0, 191.5, ye - .6, bk.darkened(.12), .3); _quader(B, L - .02, -1.0, 191.5, ye - .6, bk.darkened(.12), .3)
	_balkon(B, L * .5 - 1.3, L * .5 + 1.3, 195.45, .95, st)
	# Schleppdachgauben als durchlaufendes Band
	b.box(Vector3(L * .5, ye + 1.25, -1.6), Vector3(L - 2.2, 2.1, 1.6), Color(.21, .21, .22), "std", "d")
	for i in 7: var x := 2.6 + (L - 5.2) * i / 6.0; _fq(t, x - 1.15, ye + .75, x + 1.15, ye + 2.0, -.78, Color(.94, .94, .93)); for j in 3: _fq(t, x - 1.05 + j * .72, ye + .85, x - .43 + j * .72, ye + 1.9, -.76, Color(.13, .17, .19, .2), "li_gl")
	b.box(Vector3(L * .5, ye + 2.38, -1.4), Vector3(L - 1.9, .16, 2.2), Color(.30, .28, .27), "std")
	_wand(B, c, d, y, ye, _reihe(.6, 9.0, 3, 192.05, 1.2, 1.7, "back") + _reihe(.6, 9.0, 3, 195.55, 1.2, 1.8, "back"), bk, "brick"); _wand(B, d, e, y, ye, _reihe(.6, L - .6, 8, 188.2, 1.2, 1.6, "back") + _reihe(.6, L - .6, 8, 192.05, 1.2, 1.7, "back") + _reihe(.6, L - .6, 8, 195.55, 1.2, 1.8, "back"), bk, "brick")
	_wand(B, e, p, y, ye, _reihe(3.4, 9.2, 2, 195.55, 1.2, 1.8, "back") + _reihe(3.4, 9.2, 2, 192.05, 1.2, 1.7, "back"), bk, "brick"); _sattel(B, [p, c, d, e], ye, yr, 4.0, 0, .35, .25, BRAUND.lightened(.05))
	# zurueckgesetzter Kopfbau am Platz mit Bogenarkade und Terrasse
	var a1 := a + ins * 3.2; var p1 := p + ins * 3.2; var f := a + ins * 14.0; var h := p + ins * 14.0; _wand(B, a1, p1, y, ye - .6, [[2.2, g + .1, 2.6, 2.9, "laden"], [2.2, 191.7, 1.4, 2.2, "back"], [2.2, 195.4, 1.3, 1.8, "back"]], bk, "brick"); _wand(B, f, a1, y, ye - .6, _reihe(.6, 10.4, 3, g + .5, 2.2, 2.5, "laden") + _reihe(.6, 10.4, 4, 192.05, 1.2, 1.7, "back") + _reihe(.6, 10.4, 4, 195.4, 1.2, 1.8, "back"), bk, "brick"); _wand(B, h, f, y, ye - .6, [], bk, "brick"); _wand(B, e, h, y, ye - .6, [], bk, "brick")
	_sattel(B, [f, a1, p1, h], ye - .6, yr - 1.2, 2.2, 0, .4, .2, BRAUND.lightened(.05)); _auf(B, a, p); b.arch_wall(0, x0, y, 191.0, 0, 1.45, 188.9, .5, st, "stone", 10); b.box(Vector3(x0 * .5, 191.05, -1.6), Vector3(x0 + .2, .22, 3.5), st, "stone"); var k: MB = B["k"]; k.box(Vector3(x0 * .5, 191.05, -1.6), Vector3(x0 + .2, .22, 3.5), st)
	_auf(B, a + ins * 3.2, a); b.arch_wall(0, 3.2, y, 191.0, 0, 1.05, 188.9, .5, st, "stone", 8); _auf(B, p + ins * .5, a + ins * .5); b.arch_wall(0, x0, y, 191.0, 0, 1.45, 188.9, .02, st, "stone", 10); _auf(B, a, p); _baluster(t, Vector3(0, 191.16, 0), Vector3(x0, 191.16, 0), st); _baluster(t, Vector3(0, 191.16, 0), Vector3(0, 191.16, -3.2), st); _fertig(n, B, 700.0)
static func _baluster(t: MB, p: Vector3, q: Vector3, c: Color) -> void:
	var k := int(p.distance_to(q) / .32); _strich(t, p + Vector3(0, .82, 0), q + Vector3(0, .82, 0), .26, .13, c, "plaster"); _strich(t, p + Vector3(0, .06, 0), q + Vector3(0, .06, 0), .24, .12, c, "plaster")
	for i in k: t.lathe(p.lerp(q, (i + .5) / k) + Vector3(0, .1, 0), [Vector2(.06, 0), Vector2(.11, .22), Vector2(.05, .5), Vector2(.09, .66)], c, 6, "plaster")
	for e: Vector3 in [p, q]: t.box(e + Vector3(0, .46, 0), Vector3(.30, .94, .30), c, "plaster"); t.ball(e + Vector3(0, 1.06, 0), .15, c, 8, "plaster")
# Hauptstrasse 70: Gruenderzeithaus mit Eckerker und Haube
static func _eckhaus(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1588.6, 1722.28); var c := Vector2(1581.07, 1726.51); var d := Vector2(1591.88, 1745.67); var e := Vector2(1599.41, 1741.45); var y := 186.2; var g := 187.3; var ye := 200.7; var yr := 204.3; var w := Color(.92, .85, .70); var z := Color(.93, .91, .86); var st := Color(.55, .41, .38); var l := a.distance_to(c)
	var T := [Vector2(0, ye), Vector2(2.7, ye), Vector2(2.7, 201.7), Vector2(3.5, 201.9), Vector2(3.9, 202.7), Vector2(5.35, 204.9), Vector2(6.8, 202.7), Vector2(7.2, 201.9), Vector2(8.0, 201.7), Vector2(8.0, ye), Vector2(l, ye)]
	_wandp(B, a, c, y, T, [[3.0, g + .5, 2.1, 2.5, "laden"], [6.6, g + .5, 2.3, 2.5, "laden"], [5.0, g + .1, .9, 2.6, "tuer"], [4.3, 191.25, 1.25, 2.4, "zier"], [6.9, 191.75, 1.2, 1.9, "zier"], [4.3, 194.75, 1.15, 2.35, "zierb"], [6.9, 194.95, 1.15, 2.1, "zierb"], [4.75, 198.35, .95, 1.7, "zier"], [6.05, 198.35, .95, 1.7, "zier"]], w)
	var t: MB = B["t"]; var b: MB = B["b"]
	for i in 5: var x: float = [.0, 1.45, 4.2, 5.55, 7.85][i]; var x1: float = [1.85, 1.85, 4.5, 5.35, l][i]; if x1 - x > .05: _band(B, x, x1, y, 190.7, .10, st, "stone")
	_band(B, 0, l, 190.55, 190.95, .22, z); _band(B, 0, l, 194.1, 194.35, .16, z); _band(B, 0, l, 197.6, 197.95, .30, z); _band(B, 0, l, 200.5, 200.8, .25, z); _quader(B, l - .02, -1.0, 191.0, 200.4, z, .5); _balkon(B, 3.1, 5.5, 194.6, 1.0, z); _gitter(t, 3.65, 4.95, 191.25, .12)
	for i in 4: var p: Vector2 = T[[3, 4, 5, 6][i]]; var q: Vector2 = T[[4, 5, 6, 7][i]]; _latte(t, p, q, .30, .12, z)
	for x: float in [2.9, 7.8]: t.lathe(Vector3(x, 201.75, .0), [Vector2(.16, 0), Vector2(.10, .2), Vector2(.12, .3), Vector2(.0, .32)], z, 8); t.ball(Vector3(x, 202.25, 0), .24, z, 8)
	_reif(t, Vector3(5.35, 203.3, .08), .42, .11, z, 12); t.lathe(Vector3(5.35, 204.8, 0), [Vector2(.30, 0), Vector2(.22, .4), Vector2(.34, .55), Vector2(.12, 1.0), Vector2(.20, 1.2), Vector2(.0, 2.0)], z, 8); _fq(t, 1.95, 190.0, 4.05, 190.5, .20, Color(.93, .91, .80)); Sites.sign_(n, b.xf * Vector3(3.0, 190.24, .24), "Goldschmiede", .26, Color(.25, .20, .16), _ry(a, c), false, 500)
	# Seiten und Rueckseite
	for q: Array in [[c, d, 7], [d, e, 3], [e, a, 7]]:
		var p: Vector2 = q[0]; var r: Vector2 = q[1]; var k: int = q[2]; var m := p.distance_to(r); var ops: Array = []
		for yy: float in [188.2, 191.75, 195.0, 198.35]: ops.append_array(_reihe(1.4, m - 1.4, k, yy, 1.1, 1.75, "zier" if k == 7 and yy > 190.0 else "haus"))
		_wand(B, p, r, y, ye, ops, w); _band(B, 0, m, y, 188.0, .08, st, "stone"); _band(B, 0, m, 190.55, 190.95, .2, z); _band(B, 0, m, 197.6, 197.9, .22, z); _band(B, 0, m, ye - .3, ye, .28, z)
	_sattel(B, [c, d, e, a], ye, yr, .4, 2.5, .45, .1, ROTD); _auf(B, c, d); for i in 3: _gaube(B, 5.0 + i * 5.5, ye, .82, .9, 1.4, 1.1, z, ROTD, 1)
	# Eckerker ueber drei Geschosse
	var u := (c - a).normalized(); var ou := Vector2(-u.y, u.x); var m := a + u * .75 + ou * .15; var R := 1.75; var P: Array = []
	for i in 8: var f := -TAU * (i + .5) / 8.0; P.append(m + Vector2(cos(f), sin(f)) * R)
	for i in 8: var p: Vector2 = P[i]; var q: Vector2 = P[(i + 1) % 8]; var s := p.distance_to(q); _wand(B, p, q, 190.9, 201.6, [[s * .5, 191.75, .80, 1.8, "zier"], [s * .5, 194.95, .80, 2.0, "zierb"], [s * .5, 198.4, .80, 1.7, "zier"]], w); for yy: float in [190.95, 194.15, 197.65, 201.35]: _band(B, -.05, s + .05, yy, yy + .3, .16, z)
	_welt(B); b.lathe(Vector3(m.x, 189.6, m.y), [Vector2(.35, 0), Vector2(.6, .3), Vector2(1.2, .75), Vector2(1.75, 1.3)], z, 12); b.lathe(Vector3(m.x, 201.6, m.y), [Vector2(2.15, 0), Vector2(2.05, .2), Vector2(1.85, .45), Vector2(1.95, 1.0), Vector2(1.75, 1.8), Vector2(1.1, 2.6), Vector2(.35, 3.05), Vector2(.14, 3.4), Vector2(.22, 3.7), Vector2(.06, 4.0), Vector2(.03, 5.2)], SCHIEF, 16, "zinc"); _fertig(n, B, 700.0)
# Hauptstrasse 68: geschweifter Neurenaissance-Giebel, Restaurant im Erdgeschoss
static func _giebelhaus(n: Node3D) -> void:
	var B := _neu(); var a := Vector2(1577.16, 1724.96); var c := Vector2(1570.78, 1729.52); var d := Vector2(1586.45, 1745.25); var e := Vector2(1587.9, 1744.37); var y := 186.0; var g := 187.3; var w := Color(.93, .86, .71); var z := Color(.93, .92, .88); var l := a.distance_to(c); var H: Array = [Vector2(0, 194.0), Vector2(.55, 194.1), Vector2(.60, 194.6), Vector2(1.0, 194.75), Vector2(1.25, 195.3), Vector2(1.35, 196.0), Vector2(1.7, 196.35), Vector2(2.15, 196.45), Vector2(2.25, 197.1), Vector2(2.55, 197.75), Vector2(3.1, 198.2), Vector2(l * .5, 198.45)]; var T := H.duplicate(); H.reverse()
	for p: Vector2 in H.slice(1): T.append(Vector2(l - p.x, p.y))
	_wandp(B, a, c, y, T, [[1.55, g + .1, 2.3, 2.7, "ladenw"], [3.92, g + .1, 1.5, 2.6, "ladenw"], [6.29, g + .1, 2.3, 2.7, "ladenw"], [1.6, 191.5, 1.05, 1.9, "zierb"], [3.92, 191.5, 1.05, 1.9, "zierb"], [6.24, 191.5, 1.05, 1.9, "zierb"], [3.35, 194.9, .85, 1.5, "zier"], [4.5, 194.9, .85, 1.5, "zier"]], w); var t: MB = B["t"]; var b: MB = B["b"]
	for i in T.size() - 1:
		var p: Vector2 = T[i]; var q: Vector2 = T[i + 1]; _latte(t, p, q, .24, .10, z); t.quad(Vector3(p.x, p.y, .12), Vector3(q.x, q.y, .12), Vector3(q.x, q.y, -.35), Vector3(p.x, p.y, -.35), z, "two")
	_wandp(B, c + (c - a).normalized() * 0.0 + Vector2(.2, .28), a + Vector2(.2, .28), 193.0, T, [], w)
	_band(B, 0, .0001 + l, 190.45, 190.5, .02, z); _auf(B, a, c); _band(B, 0, l, 190.75, 191.1, .24, z); _band(B, 0, l, 194.0, 194.25, .18, z); _quader(B, .02, 1.0, 191.1, 194.0, z, .5); _quader(B, l - .02, -1.0, 191.1, 194.0, z, .5); t.lathe(Vector3(l * .5, 198.4, -.1), [Vector2(.42, 0), Vector2(.30, .5), Vector2(.42, .65), Vector2(.18, 1.2), Vector2(.24, 1.4), Vector2(.10, 1.6), Vector2(.0, 1.9)], z, 8)
	var rt := Color(.55, .10, .10)
	for q: Array in [[.3, 2.85], [5.0, 7.55]]: var x0: float = q[0]; var x1: float = q[1]; _markise(t, x0, x1, 190.15, 1.7, rt); _fq(t, x0, 190.2, x1, 190.72, .14, Color(.34, .06, .07)); Sites.sign_(n, b.xf * Vector3((x0 + x1) * .5, 190.46, .18), "Dolce Vita", .32, Color(.95, .93, .86), _ry(a, c), true, 500)
	# Windfang aus Glas
	for sx: float in [-.95, .95]: t.box(Vector3(3.92 + sx, g + 1.25, 1.5), Vector3(.08, 2.5, .08), z); t.quad(Vector3(3.92 + sx, g, .05), Vector3(3.92 + sx, g, 1.5), Vector3(3.92 + sx, g + 2.5, 1.5), Vector3(3.92 + sx, g + 2.5, .05), Color(.7, .8, .8), "glass")
	t.quad(Vector3(2.85, g + 2.5, 1.6), Vector3(3.92, g + 3.1, 1.6), Vector3(3.92, g + 3.1, .05), Vector3(2.85, g + 2.5, .05), z, "two"); t.quad(Vector3(3.92, g + 3.1, 1.6), Vector3(4.99, g + 2.5, 1.6), Vector3(4.99, g + 2.5, .05), Vector3(3.92, g + 3.1, .05), z, "two")
	for q: Array in [[c, d, 6], [d, e, 0], [e, a, 6]]:
		var p: Vector2 = q[0]; var r: Vector2 = q[1]; var k: int = q[2]; var m := p.distance_to(r); var ops: Array = []
		if k > 0: ops = _reihe(.6, m - .8, k, 191.5, 1.0, 1.8, "zier") + _reihe(.6, m - .8, k, 188.1, 1.4, 1.9, "ladenw")
		_wand(B, p, r, y, 194.1, ops, w); _band(B, 0, m, 190.75, 191.05, .16, z); _band(B, 0, m, 193.75, 194.05, .24, z)
	_sattel(B, [c, d, e, a], 194.1, 197.3, 0, 0, .4, -.2, Color(.36, .26, .22)); _kamin(B, 1577.0, 1730.4, 195.6, 2.4, Color(.62, .30, .22)); _fertig(n, B, 700.0)
# Uhr, Pflanzkuebel, Cafetische und Bank am Brahmsplatz
static func _platz(n: Node3D) -> void:
	var B := _neu(); var t: MB = B["t"]; var k: MB = B["k"]; var p := Vector3(1579.3, hy(1579.3, 1721.7), 1721.7); var c := Color(.13, .14, .16); var rm := Color(.40, .37, .33)
	t.lathe(p, [Vector2(.36, 0), Vector2(.36, .18), Vector2(.27, .24), Vector2(.25, .75), Vector2(.30, .82), Vector2(.17, .95), Vector2(.13, 1.2), Vector2(.10, 1.3), Vector2(.075, 3.1), Vector2(.12, 3.2), Vector2(.08, 3.3), Vector2(.15, 3.45), Vector2(.10, 3.6)], c, 12, "metal"); k.cyl(p, .3, 3.5, c, 6); var q := p + Vector3(0, 4.05, 0)
	for i in 4:
		t.xf = Transform3D(Basis(Vector3.UP, TAU * i / 4 + .5), q); t.box(Vector3(0, 0, .30), Vector3(.62, .92, .06), c, "metal"); t.lathe(Vector3(0, 0, .345), [Vector2(.29, 0), Vector2(0, .004)], Color(.95, .94, .86), 18, "emit", Basis(Vector3.RIGHT, PI / 2)); _reif(t, Vector3(0, 0, .37), .33, .05, c, 16, "metal", .03); t.box(Vector3(0, .09, .36), Vector3(.03, .20, .01), EISEN); t.box(Vector3(-.09, .03, .36), Vector3(.20, .025, .01), EISEN)
		for j in 12: var w := TAU * j / 12; t.box(Vector3(cos(w) * .24, sin(w) * .24, .355), Vector3(.025, .025, .01), EISEN, "std", "b")
	t.xf = Transform3D(); t.lathe(q + Vector3(0, .46, 0), [Vector2(.50, 0), Vector2(.46, .06), Vector2(.25, .26), Vector2(.10, .34), Vector2(.12, .42), Vector2(.0, .62)], c, 8, "metal")
	for r: Array in [[1577.6, 1720.6], [1581.2, 1721.2], [1574.6, 1723.0], [1583.4, 1719.9], [1571.6, 1725.4]]:
		var x: float = r[0]; var z: float = r[1]; var o := Vector3(x, hy(x, z), z); t.lathe(o, [Vector2(.30, 0), Vector2(.58, .28), Vector2(.62, .48), Vector2(.54, .48), Vector2(.0, .42)], rm, 12, "stone"); k.cyl(o, .58, .5, rm, 6)
		for j in 7: var w := j * 2.4; t.ball(o + Vector3(cos(w) * .30, .60 + .05 * (j % 3), sin(w) * .30), .20, Color(.17, .30, .12).lightened(.03 * (j % 4)), 6, "carpet"); t.ball(o + Vector3(cos(w + .5) * .34, .78, sin(w + .5) * .34), .06, [Color(.80, .16, .18), Color(.92, .80, .30), Color(.88, .86, .84)][j % 3], 5, "std")
	_auf(B, Vector2(1577.16, 1724.96), Vector2(1570.78, 1729.52)); var g := hy(1573.0, 1725.4)
	for x: float in [.6, 2.4, 5.4, 7.3]:
		for z: float in [1.0, 2.6]: _tisch(t, Vector3(x, g, z))
	for r: Array in [[-1.6, 3.8], [9.2, 3.4]]: var x: float = r[0]; var z: float = r[1]; _bank(t, Vector3(x, g, z))
	_fertig(n, B, 260.0)
static func _tisch(t: MB, p: Vector3) -> void:
	t.cyl(p + Vector3(0, .71, 0), .33, .03, Color(.72, .72, .70), 12, "metal"); t.rod(p, p + Vector3(0, .71, 0), .03, EISEN, 6, "metal"); t.cyl(p, .20, .02, EISEN, 8, "metal")
	for s: float in [-1.0, 1.0]:
		var q := p + Vector3(s * .62, 0, 0); t.box(q + Vector3(0, .45, 0), Vector3(.42, .035, .42), Color(.16, .16, .17), "leather"); t.box(q + Vector3(s * .20, .68, 0), Vector3(.03, .40, .42), Color(.16, .16, .17), "leather")
		for u: Array in [[-.18, -.18], [.18, -.18], [-.18, .18], [.18, .18]]: var ux: float = u[0]; var uz: float = u[1]; t.rod(q + Vector3(ux, 0, uz), q + Vector3(ux, .45, uz), .012, Color(.65, .66, .67), 4, "metal")
