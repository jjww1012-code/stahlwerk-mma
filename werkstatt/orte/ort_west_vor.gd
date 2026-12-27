class_name OrtWest
## Weststadt, Oos und Flughafen: Bahnhof Baden-Baden, St. Dionysius, St. Bernhard, Dreieichenkapelle, Friedenskirche, Autobahnkirche, Flughafen (Aussenhuelle, Tower)
## Nach freien Fotos (Wikimedia Commons, Panoramax; Quellen: orte/quellen_west.txt), Umrisse und Standorte aus OSM
const KACHELN := [Vector2i(-7, -7), Vector2i(-22, -5), Vector2i(-2, -4), Vector2i(-3, -5), Vector2i(-6, -6), Vector2i(-9, -12)]
const HIDE := [63209118, 233518177, 233518178, 233518179, 233518180, 346284869, 346284871, 1417401104, 1417037175, 321539157, 321539155, 346552307, 100623226, 1228016887, 203289630, 203289629, 173320386, 25092439, 44110318, 1080829711, 1492423732]
const KLI := Color(.95, .82, .57); const SDS := Color(.80, .64, .57); const ZIE := Color(.37, .30, .26); const WHT := Color(.93, .93, .91); const EIS := Color(.27, .30, .36); const DKG := Color(.12, .125, .13); const STL := Color(.62, .64, .66)
const PFL := Color(.60, .48, .44); const BLAU := Color(.03, .10, .33); const MUS := Color(.70, .67, .62); const KUP := Color(.50, .72, .64); const RSS := Color(.72, .50, .43); const GSS := Color(.84, .73, .54); const SFR := Color(.27, .27, .29)

static func build_k(S: Sites, n: Node3D, k: Vector2i) -> void:
	_mats()
	if k == Vector2i(-7, -7):
		var h := _haus(n, Vector2(-3417.826, -3410.573), Vector2(.57668, -.81697)); _bf_haus(h)
		await n.get_tree().process_frame
		if not is_instance_valid(n): return
		_bf_steige(h)
		await n.get_tree().process_frame
		if not is_instance_valid(n): return
		_bf_daecher(h)
		await n.get_tree().process_frame
		if not is_instance_valid(n): return
		_bf_vorplatz(h)
		await n.get_tree().process_frame
		if not is_instance_valid(n): return
		_dionys(_haus(n, Vector2(-3125, -3361), Vector2(.9713, -.2377)))
	elif k == Vector2i(-22, -5):
		_term(_haus(n, Vector2(-11006.1, -2180.6), Vector2(.5394, -.8420)))
		await n.get_tree().process_frame
		if not is_instance_valid(n): return
		_tower(_haus(n, Vector2(-10963.72, -2430.03), Vector2(.836, .549)))
	elif k == Vector2i(-2, -4):
		var h := _haus(n, Vector2(-948.3, -1617.3), Vector2(.7362, -.6767)); _bern(h)
		await n.get_tree().process_frame
		if not is_instance_valid(n): return
		_bern_vor(h)
	elif k == Vector2i(-3, -5): _drei(_haus(n, Vector2(-1497.5, -2101.5), Vector2(.5264, -.8503)))
	elif k == Vector2i(-6, -6): _fried(_haus(n, Vector2(-3019, -2625), Vector2(-.3345, .9424)))
	elif k == Vector2i(-9, -12): _auto(_haus(n, Vector2(-4245.2, -5661.8), Vector2(.7402, .6724)))

# ---- Material: Glas. alpha < .5 Fenster (Zufallszahl), .5-.79 Laden/Halle, ab .8 Kirchenfenster
static func _mats() -> void:
	if MB.mats.has("west_gl"): return
	var a := Shader.new(); a.code = GL_SH; var m := ShaderMaterial.new(); m.shader = a; MB.mats["west_gl"] = m
const GL_SH := """shader_type spatial;
global uniform float night;
varying vec3 p;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h1(float a){ return fract(sin(a * 12.9898 + 4.1) * 43758.5453); }
void fragment(){
	float k = COLOR.a; vec3 c = COLOR.rgb * COLOR.rgb; vec3 e = vec3(0.0); float r = 0.05; float m = 0.35;
	if (k < 0.5) { float on = step(0.5, h1(floor(k * 255.0 + 0.5))); c *= 0.75 + 0.5 * fract(p.y * 0.31); e = vec3(1.0, 0.72, 0.42) * on * night * 0.55; }
	else if (k < 0.8) { float g = h1(floor(p.x * 0.7 + p.z * 0.9) + floor(p.y * 1.4)); c = mix(c, vec3(0.16, 0.14, 0.11) * g, 0.5); e = vec3(1.0, 0.88, 0.70) * (0.03 + 0.75 * night) * (0.5 + 0.5 * g); }
	else { vec2 q = vec2((p.x + p.z) * 3.4, p.y * 3.4); vec2 f = abs(fract(q) - 0.5); float g = h1(floor(q.x) * 3.1 + floor(q.y) * 7.7); vec3 t = mix(vec3(0.03, 0.05, 0.12), mix(vec3(0.14, 0.03, 0.03), vec3(0.03, 0.09, 0.06), step(0.6, g)), step(0.35, g)); c = mix(t, vec3(0.012), smoothstep(0.43, 0.48, max(f.x, f.y))); e = c * 5.0 * night; m = 0.1; r = 0.2; }
	ALBEDO = c; ROUGHNESS = r; METALLIC = m; SPECULAR = 0.8; EMISSION = e;
}"""

# ---- Grundlagen
## eigener Knoten: x = u, z = rechts davon, y = Meereshoehe
static func _haus(n: Node3D, o: Vector2, u: Vector2, y := 0.0) -> Node3D:
	var d := u.normalized(); var h := Node3D.new(); h.transform = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(o.x, y, o.y)); n.add_child(h); return h
## Achsen fuer eine Wand von a nach c, aussen liegt rechts
static func _sd(a: Vector2, c: Vector2) -> Transform3D:
	var d := (c - a).normalized(); return Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, 0, a.y))
static func _add(n: Node3D, b: MB, far: float, shadow := true) -> void:
	var m := b.node(); m.visibility_range_end = far
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
static func _mm(n: Node3D, b: MB, xs: Array, far: float, shadow := true, cell := 60.0) -> void:
	var g := {}
	for i in xs.size():
		var t: Transform3D = xs[i]; var k := floori(t.origin.x / cell)
		if not g.has(k): g[k] = []
		g[k].append(t)
	var me := b.mesh()
	for k: int in g:
		var L: Array = g[k]; var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = me; m.instance_count = L.size()
		for i in L.size():
			var t: Transform3D = L[i]; m.set_instance_transform(i, t)
		var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.visibility_range_end = far
		if not shadow: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
static func _koll(n: Node3D, k: MB) -> void: n.add_child(MB.body(k.mesh()))
static func _at(p: Vector3, r := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, r), p)
static func _txt(n: Node3D, X: Transform3D, p: Vector3, s: String, h: float, c: Color, far := 120.0, w := 600, both := false) -> void:
	var l := Label3D.new(); l.text = s; l.font = Kit.font(w); l.font_size = 96; l.pixel_size = h / 96.0; l.transform = X * Transform3D(Basis(), p); l.modulate = c; l.outline_size = 0; l.double_sided = both; l.shaded = true; l.visibility_range_end = far; n.add_child(l)
static func _q(b: MB, x0: float, y0: float, x1: float, y1: float, z: float, c: Color, m := "std") -> void: b.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), c, m)
static func _rd(a: float, c: float) -> float: return fposmod(sin(a * 12.7 + c * 7.31) * 4375.85, 1.0) * .47 + .005
## Bogenlinie von links nach rechts: s = 0 gerade, s <= a Stich-/Rundbogen, s > a Spitzbogen
static func _bog(x: float, sp: float, a: float, s: float, k := 8) -> PackedVector2Array:
	var o := PackedVector2Array()
	if s < .02: o.append(Vector2(x - a, sp)); o.append(Vector2(x + a, sp)); return o
	if s > a * 1.02:
		var R := (a * a + s * s) / (2.0 * a); var f := acos((R - a) / R); var j := maxi(2, k / 2)
		for i in j + 1: var t := f * i / j; o.append(Vector2(x - a + R - R * cos(t), sp + R * sin(t)))
		for i in j: var t := f * (j - 1 - i) / j; o.append(Vector2(x + a - R + R * cos(t), sp + R * sin(t)))
		return o
	var r := (a * a + s * s) / (2.0 * s); var w := asin(minf(1.0, a / r)); var cy := sp + s - r
	for i in k + 1: var t := -w + 2.0 * w * i / k; o.append(Vector2(x + r * sin(t), cy + r * cos(t)))
	return o
## Oeffnung in der Wand: Laibung, Glas, Rahmen. art 0 weisses Fenster, 1 Kirchenfenster, 2 Schalllamellen, 3 Holztuer, 4 Glastuer, 5 dunkel, 6 Gitterfenster
static func _oeff(b: MB, x: float, y: float, w: float, h: float, s: float, dep: float, wc: Color, wm: String, fc: Color, art: int, sg := 8) -> void:
	var a := x - w * .5; var e := x + w * .5; var sp := y + h - s; var z := -dep; var rc := wc.darkened(.14); var top := y + h; var P := _bog(x, sp, w * .5, s, sg)
	b.quad(Vector3(a, y, 0), Vector3(a, y, z), Vector3(a, sp, z), Vector3(a, sp, 0), rc, wm); b.quad(Vector3(e, y, z), Vector3(e, y, 0), Vector3(e, sp, 0), Vector3(e, sp, z), rc, wm); b.quad(Vector3(a, y, 0), Vector3(e, y, 0), Vector3(e, y, z), Vector3(a, y, z), rc.lightened(.15), wm)
	var gc := Color(.13, .16, .18, _rd(x + b.xf.origin.x, y + b.xf.origin.z)); var gm := "west_gl"
	if art == 4: gc.a = .6
	elif art == 1: gc.a = .9
	elif art == 3: gc = fc; gm = "wood"
	elif art == 5 or art == 2: gc = DKG.darkened(.5); gm = "std"
	elif art == 7: gc = Color(.40, .25, .19); gm = "plaster"
	elif art == 7: gc = Color(.40, .25, .19); gm = "plaster"
	var zg := z + .02; _q(b, a, y, e, sp, zg, gc, gm); var zf := z + .06
	for i in P.size() - 1:
		var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]
		if s >= .02: b.quad(Vector3(p.x, p.y, 0), Vector3(q.x, q.y, 0), Vector3(q.x, top, 0), Vector3(p.x, top, 0), wc, wm); b.quad(Vector3(p.x, sp, zg), Vector3(q.x, sp, zg), Vector3(q.x, q.y, zg), Vector3(p.x, p.y, zg), gc, gm)
		b.quad(Vector3(q.x, q.y, 0), Vector3(p.x, p.y, 0), Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), rc, wm)
		if art == 0 or art == 4 or art == 6:
			var d := Vector2(p.x - x, p.y - sp) * .9 + Vector2(x, sp); var g := Vector2(q.x - x, q.y - sp) * .9 + Vector2(x, sp); b.quad(Vector3(d.x, d.y, zf), Vector3(g.x, g.y, zf), Vector3(q.x, q.y, zf), Vector3(p.x, p.y, zf), fc)
	if art == 0 or art == 4 or art == 6:
		var f := .08; _q(b, a, y, a + f, sp, zf, fc); _q(b, e - f, y, e, sp, zf, fc); _q(b, a, y, e, y + f * 1.4, zf, fc)
		if art == 6:
			var nx := maxi(2, roundi(w / .8)); var ny := maxi(2, roundi(h / .9))
			for i in range(1, nx): var u := a + w * i / nx; _q(b, u - .03, y, u + .03, sp + s * (.95 - 1.6 * absf(float(i) / nx - .5)), zf, fc)
			for i in range(1, ny):
				if y + h * i / ny <= sp + .05: _q(b, a, y + h * i / ny - .03, e, y + h * i / ny + .03, zf, fc)
		else:
			_q(b, x - .055, y, x + .055, top - .06, zf + .01, fc)
			var tr := sp - h * .14 if s >= .02 and h > 2.4 else y + h * .7
			_q(b, a, tr - .05, e, tr + .06, zf + .012, fc)
			if art == 4:
				_q(b, a, y + .1, e, y + .85 if w < 2.5 else y + .25, zf + .006, fc)
				if w > 2.5:
					for u: float in [x - w * .3, x + w * .3]: _q(b, u - .06, y, u + .06, tr, zf + .008, fc)
			elif s >= .02:
				for u: float in [x - w * .25, x + w * .25]: _q(b, u - .02, tr, u + .02, top - s * .45, zf + .004, fc)
	elif art == 1:
		_q(b, x - .03, y, x + .03, top - .05, zf, DKG)
		for i in range(1, maxi(2, int(h / .8))):
			if y + .8 * i < sp: _q(b, a, y + .8 * i - .02, e, y + .8 * i + .02, zf, DKG)
	elif art == 2:
		var k := int((h - s * .3) / .34)
		for i in k:
			var yy := y + .06 + i * .34; var hw := w * .5
			if yy + .2 > sp and s >= .02: hw = maxf(.05, w * .5 * sqrt(maxf(0.0, 1.0 - pow((yy + .2 - sp) / s, 2.0))))
			b.quad(Vector3(x - hw, yy, z + .30), Vector3(x + hw, yy, z + .30), Vector3(x + hw, yy + .24, z + .05), Vector3(x - hw, yy + .24, z + .05), fc, "two")
	elif art == 3:
		_q(b, x - .02, y, x + .02, sp, zf, DKG)
		for i in 2:
			for u: float in [x - w * .25, x + w * .25]: b.box(Vector3(u, y + .75 + i * 1.1, z + .05), Vector3(w * .34, .85, .06), fc.lightened(.08), "wood", "b")
## Wand mit Oeffnungen: [x, y, w, h, Stich, Tiefe, Rahmenfarbe, Art]
static func _wand(b: MB, x0: float, x1: float, y0: float, y1: float, ops: Array, c: Color, m: String, sg := 8) -> void:
	var ho := []
	for o: Array in ops:
		var x: float = o[0]; var y: float = o[1]; var w: float = o[2]; var h: float = o[3]; ho.append([x - w * .5, x + w * .5, y, y + h])
	Furn.wall(b, x0, x1, y0, y1, 0, 1, ho, c, m)
	for o: Array in ops:
		var fc: Color = o[6]; var art: int = o[7]; _oeff(b, o[0], o[1], o[2], o[3], o[4], o[5], c, m, fc, art, sg)
## Rahmung um eine Oeffnung, bw breit, pr vor der Wand; key = Schlussstein
static func _gew(t: MB, x: float, y: float, w: float, h: float, s: float, bw: float, pr: float, c: Color, m := "plaster", key := false, sg := 8) -> void:
	var sp := y + h - s; var a := w * .5; var P := _bog(x, sp, a, s, sg)
	for q: float in [-1.0, 1.0]: t.box(Vector3(x + q * (a + bw * .5), (y + sp) * .5, pr * .5), Vector3(bw, sp - y, pr), c, m, "bd")
	if s < .02: t.box(Vector3(x, y + h + bw * .5, pr * .5), Vector3(w + bw * 2, bw, pr), c, m, "b")
	else:
		for i in P.size() - 1:
			var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]; var c0 := Vector2(x, sp); var ss := Vector2((a + bw) / a, (s + bw) / s); var u := c0 + (p - c0) * ss; var v := c0 + (q - c0) * ss
			t.quad(Vector3(p.x, p.y, pr), Vector3(q.x, q.y, pr), Vector3(v.x, v.y, pr), Vector3(u.x, u.y, pr), c, m); t.quad(Vector3(u.x, u.y, pr), Vector3(v.x, v.y, pr), Vector3(v.x, v.y, 0), Vector3(u.x, u.y, 0), c, m); t.quad(Vector3(q.x, q.y, pr), Vector3(p.x, p.y, pr), Vector3(p.x, p.y, 0), Vector3(q.x, q.y, 0), c.darkened(.1), m)
	if key: t.box(Vector3(x, y + h + bw * .75, pr * .8), Vector3(.34, bw * 1.9, pr * 1.6), c.lightened(.05), m, "b")
	t.box(Vector3(x, y - .07, pr * .7), Vector3(w + bw * 2 + .08, .14, pr * 1.5), c, m, "b")
## Gesims aus Stufen [Hoehe, Ausladung], von y nach oben
static func _sims(b: MB, x0: float, x1: float, y: float, P: Array, c: Color, m := "plaster") -> void:
	var h := y
	for p: Array in P:
		var a: float = p[0]; var d: float = p[1]; b.box(Vector3((x0 + x1) * .5, h + a * .5, d * .5), Vector3(x1 - x0 + d * 2, a, d), c, m, "b"); h += a
static func _kons(b: MB, x0: float, x1: float, y: float, st: float, sz: Vector3, c: Color, m := "plaster") -> void:
	var k := maxi(1, int((x1 - x0) / st))
	for i in k: b.box(Vector3(x0 + (i + .5) * (x1 - x0) / k, y, sz.z * .5), sz, c, m, "bt")
## Dachflaeche mit Ziegelreihen: a, e Traufe von links nach rechts (von aussen), c, d First rechts, links
static func _dfl(b: MB, a: Vector3, e: Vector3, c: Vector3, d: Vector3, col: Color, st := .42, m := "std") -> void:
	var n := (e - a).cross(d - a)
	if n.length_squared() < 1e-6: n = (c - e).cross(d - e)
	n = n.normalized() * .035; var k := maxi(2, int(maxf((d - a).length(), (c - e).length()) / st))
	for i in k:
		var f := float(i) / k; var g := (i + 1.0) / k; var p := a.lerp(d, f); var q := e.lerp(c, f); var u := e.lerp(c, g); var v := a.lerp(d, g); var cc := col.lightened(.05) if i % 2 else col
		b.quad(p + n, q + n, u, v, cc, m); b.quad(p, q, q + n, p + n, col.darkened(.35), m)
## Walmdach ueber einem Rechteck, First laengs x von r0 bis r1
static func _walm(b: MB, x0: float, x1: float, z0: float, z1: float, y: float, yr: float, r0: float, r1: float, rz: float, col: Color, tc := WHT, st := .42) -> void:
	var A := Vector3(x0, y, z1); var B := Vector3(x1, y, z1); var C := Vector3(x1, y, z0); var D := Vector3(x0, y, z0); var P := Vector3(r0, yr, rz); var Q := Vector3(r1, yr, rz)
	_dfl(b, A, B, Q, P, col, st); _dfl(b, B, C, Q, Q, col, st); _dfl(b, C, D, P, Q, col, st); _dfl(b, D, A, P, P, col, st); b.box(Vector3((x0 + x1) * .5, y - .09, (z0 + z1) * .5), Vector3(x1 - x0, .18, z1 - z0), tc, "std", "t")
	for q: Array in [[A, P], [B, Q], [C, Q], [D, P], [P, Q]]:
		var u: Vector3 = q[0]; var v: Vector3 = q[1]; b.rod(u, v, .11, col.darkened(.12), 5)
## Satteldach, First laengs x; offene Giebel
static func _sattel(b: MB, x0: float, x1: float, z0: float, z1: float, y: float, yr: float, rz: float, col: Color, st := .42) -> void:
	_dfl(b, Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, yr, rz), Vector3(x0, yr, rz), col, st); _dfl(b, Vector3(x1, y, z0), Vector3(x0, y, z0), Vector3(x0, yr, rz), Vector3(x1, yr, rz), col, st)
	b.quad(Vector3(x0, y - .04, z0), Vector3(x1, y - .04, z0), Vector3(x1, yr - .04, rz), Vector3(x0, yr - .04, rz), col.darkened(.4)); b.quad(Vector3(x1, y - .04, z1), Vector3(x0, y - .04, z1), Vector3(x0, yr - .04, rz), Vector3(x1, yr - .04, rz), col.darkened(.4)); b.rod(Vector3(x0, yr, rz), Vector3(x1, yr, rz), .12, col.darkened(.12), 5)
static func _balken(b: MB, a: Vector3, e: Vector3, w: float, h: float, c: Color, m := "std") -> void:
	var o := b.xf; var d := (e - a).normalized(); var r := (Vector3.UP if absf(d.y) < .98 else Vector3.RIGHT).cross(d).normalized(); b.xf = o * Transform3D(Basis(r, d.cross(r), d), (a + e) * .5); b.box(Vector3.ZERO, Vector3(w, h, (e - a).length()), c, m); b.xf = o
static func _kreuz(b: MB, p: Vector3, h: float, c: Color, w := .09) -> void: b.box(p + Vector3(0, h * .5, 0), Vector3(w, h, w), c, "metal"); b.box(p + Vector3(0, h * .66, 0), Vector3(w, w, h * .56), c, "metal")
## Figur aus Stein (Heilige, Bekroenungen)
static func _figur(b: MB, p: Vector3, h: float, c: Color, m := "stone", sg := 7) -> void: b.lathe(p, [Vector2(h * .17, 0), Vector2(h * .13, h * .35), Vector2(h * .16, h * .68), Vector2(h * .13, h * .78), Vector2(h * .05, h * .84)], c, sg, m); b.ball(p + Vector3(0, h * .91, 0), h * .085, c, 6, m)
static func _uhr(b: MB, x: float, y: float, z: float, r: float, c := WHT) -> void:
	var ax := Basis(Vector3.RIGHT, PI / 2); b.lathe(Vector3(x, y, z), [Vector2(r * 1.12, 0), Vector2(r * 1.12, .07), Vector2(r, .07), Vector2(r, .05), Vector2(0, .05)], c, 20, "std", ax)
	for i in 12: var a := TAU * i / 12; b.box(Vector3(x + sin(a) * r * .84, y + cos(a) * r * .84, z + .06), Vector3(r * .07, r * .07, .02), DKG)
	b.rod(Vector3(x, y, z + .08), Vector3(x + r * .62, y + r * .38, z + .08), r * .035, DKG, 4); b.rod(Vector3(x, y, z + .08), Vector3(x - r * .34, y + r * .30, z + .08), r * .05, DKG, 4)

# ---- Bahnhof Baden-Baden (Oos): Empfangsgebaeude von 1895. x laeuft an der Front nach Nordosten, z zur Strasse
const B0 := 126.15
## Eckpfeiler mit Quaderbaendern unten und kanneliertem Pfeiler oben
static func _bf_pfeil(t: MB, x: float, w: float, top: float, zwei: bool) -> void:
	var y := B0; t.box(Vector3(x, y + .6, .11), Vector3(w + .1, 1.2, .22), SDS.darkened(.1), "stone", "bd"); y += 1.2
	var hi := B0 + 5.2 if zwei else top - .9
	while y < hi - .3: t.box(Vector3(x, y + .2, .08), Vector3(w, .4, .16), SDS, "plaster", "b"); t.box(Vector3(x, y + .43, .05), Vector3(w - .06, .06, .10), SDS.darkened(.25), "plaster", "btd"); y += .46
	if not zwei: return
	t.box(Vector3(x, (hi + .9 + top - .5) * .5, .07), Vector3(w, top - hi - 1.4, .14), SDS, "plaster", "b")
	for i in 3: t.box(Vector3(x + (i - 1) * w * .26, (hi + 1.5 + top - 1.1) * .5, .155), Vector3(w * .13, top - hi - 2.8, .03), SDS.darkened(.18), "plaster", "b")
	t.box(Vector3(x, top - .75, .12), Vector3(w + .12, .22, .24), SDS.lightened(.08), "plaster", "b"); t.lathe(Vector3(x, hi + 1.2, .14), [Vector2(w * .32, 0), Vector2(w * .24, .07), Vector2(.05, .09), Vector2(0, .09)], SDS.lightened(.06), 12, "plaster", Basis(Vector3.RIGHT, PI / 2))
## Traufgesims mit Konsolen und weisser Rinne
static func _bf_trauf(b: MB, t: MB, x0: float, x1: float, y: float, a := .7) -> void:
	_sims(b, x0, x1, y - .55, [[.14, .10], [.26, .06]], SDS); _kons(t, x0, x1, y - .27, .52, Vector3(.17, .22, .42), SDS.darkened(.06)); b.box(Vector3((x0 + x1) * .5, y - .09, a * .5), Vector3(x1 - x0 + a * 2, .13, a), SDS.lightened(.1), "plaster", "b"); t.box(Vector3((x0 + x1) * .5, y + .04, a + .05), Vector3(x1 - x0 + a * 2 + .1, .15, .14), WHT)
## Fluegelfront: ein Geschoss, Fenster F und Tueren T
static func _bf_front(b: MB, t: MB, L: float, y1: float, xs: Array, art: Array, plz := true) -> void:
	var o := []
	for i in xs.size():
		var x: float = xs[i]; var tuer: bool = art[i] > 0; var y := B0 + (.12 if tuer else 1.22); var h := B0 + 4.55 - y
		o.append([x, y, 1.82, h, .42, .34, WHT, 4 if tuer else 0]); _gew(t, x, y, 1.82, h, .42, .24, .09, SDS, "plaster", true)
		if not tuer: t.box(Vector3(x, B0 + .75, .06), Vector3(1.9, .5, .06), SDS.lightened(.05), "plaster", "b")
	_wand(b, 0, L, B0 - 1.0, y1, o, KLI, "plaster"); var last := 0.0
	for i in xs.size() + 1: # Sockel und Kaempferband zwischen den Tueren
		var stop: bool = i == xs.size() or art[i] > 0
		if not stop: continue
		var e: float = L if i == xs.size() else xs[i] - 1.2
		if e > last + .05: b.box(Vector3((last + e) * .5, B0 - .1, .09), Vector3(e - last, 2.2, .18), SDS.darkened(.06), "stone", "bd"); t.box(Vector3((last + e) * .5, B0 + 1.05, .13), Vector3(e - last, .16, .26), SDS.lightened(.05), "plaster", "b")
		if i < xs.size(): last = xs[i] + 1.2
	last = 0.0
	for i in xs.size() + 1:
		var e: float = L if i == xs.size() else xs[i] - 1.17
		if e > last + .05: t.box(Vector3((last + e) * .5, B0 + 4.0, .05), Vector3(e - last, .28, .10), SDS, "plaster", "b")
		if i < xs.size(): last = xs[i] + 1.17
	if plz:
		t.box(Vector3(L * .5, B0 + 5.25, .06), Vector3(L, .2, .12), SDS, "plaster", "b")
		var n := int(L / 1.6)
		for i in n + 1: t.box(Vector3(clampf(L * i / n, .2, L - .2), (B0 + 5.3 + y1 - .5) * .5, .05), Vector3(.3, y1 - B0 - 5.8, .10), SDS, "plaster", "b")
## Obergeschoss eines Eckpavillons mit geraden Verdachungen und Rolllaeden
static func _bf_ober(b: MB, t: MB, L: float, y1: float, xs: Array) -> void:
	var o := []; var y := B0 + 6.45
	for i in xs.size():
		var x: float = xs[i]; o.append([x, y, 1.12, 2.2, 0.0, .28, WHT, 0]); _gew(t, x, y, 1.12, 2.2, 0, .2, .09, SDS); t.box(Vector3(x, y + 2.5, .13), Vector3(1.75, .24, .26), SDS, "plaster", "b"); t.box(Vector3(x, y + 2.68, .2), Vector3(1.95, .12, .4), SDS.lightened(.08), "plaster", "b"); t.box(Vector3(x - .62, y - .32, .07), Vector3(.2, .4, .14), SDS, "plaster", "b"); t.box(Vector3(x + .62, y - .32, .07), Vector3(.2, .4, .14), SDS, "plaster", "b")
		var rl := .25 + 1.1 * fposmod(x * .37 + L * .11, 1.0)
		for j in int(rl / .1): t.box(Vector3(x, y + 2.2 - .05 - j * .1, -.16), Vector3(1.06, .085, .04), Color(.93, .90, .82), "std", "btd")
	_wand(b, 0, L, B0 + 5.0, y1, o, KLI, "plaster"); t.box(Vector3(L * .5, B0 + 5.3, .1), Vector3(L, .3, .2), SDS, "plaster", "b"); t.box(Vector3(L * .5, B0 + 6.1, .07), Vector3(L, .2, .14), SDS.lightened(.05), "plaster", "b")
static func _kamin(b: MB, p: Vector3, w: float, h: float, c: Color, m := "brick") -> void: b.box(p + Vector3(0, h * .5, 0), Vector3(w, h, w), c, m, "d"); b.box(p + Vector3(0, h + .06, 0), Vector3(w + .16, .12, w + .16), c.darkened(.3)); b.cyl(p + Vector3(0, h + .12, 0), .13, .3, DKG, 7)
static func _bf_haus(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var y2 := 136.5; var y1 := 132.8; var yr := 134.7
	# Pavillons
	for q in 2:
		var u0 := 0.0 if q == 0 else 61.8; var u1 := 12.7 if q == 0 else 74.6; var w0 := -16.2 if q == 0 else -15.3; var L := u1 - u0; var D := -w0
		var F := _sd(Vector2(u0, 0), Vector2(u1, 0)); var R := _sd(Vector2(u1, w0), Vector2(u0, w0)); var S1 := _sd(Vector2(u0, w0), Vector2(u0, 0)); var S2 := _sd(Vector2(u1, 0), Vector2(u1, w0)); var aus := S1 if q == 0 else S2; var inn := S2 if q == 0 else S1
		for X: Transform3D in [F, R, aus]:
			b.xf = X; t.xf = X; var W := D if X == aus else L; var ob := [2.9, 6.3, 9.7]; var ar := [0, 0, 1]
			if X == aus: ob = [2.4, 6.0, 10.2, 13.6]; ar = [0, 1, 0, 0]
			elif q == 1: ob = [3.1, 6.4, 9.7]
			_bf_front(b, t, W, B0 + 5.0, ob, ar, false); _bf_ober(b, t, W, y2, ob); _bf_trauf(b, t, 0, W, y2); _bf_pfeil(t, .55, 1.0, y2, true); _bf_pfeil(t, W - .55, 1.0, y2, true)
			t.rod(Vector3(W - 1.25, B0 + .2, .16), Vector3(W - 1.25, y2 - .5, .16), .055, SDS.darkened(.25), 6)
		b.xf = inn; _q(b, 0, B0 - .5, D, y2, 0, KLI.darkened(.05), "plaster"); t.xf = inn; _bf_trauf(b, t, 0, D, y2); b.xf = Transform3D(); t.xf = Transform3D()
		_walm(b, u0 - .72, u1 + .72, w0 - .72, .72, y2 + .1, 141.7, u0 + L * .5 - .5, u0 + L * .5 + .5, w0 * .5, ZIE)
		_kamin(b, Vector3(u0 + L * .5 - 3.0, 138.9, w0 * .5 - 1.2), .85, 3.2, Color(.22, .23, .25), "std"); _kamin(b, Vector3(u0 + L * .5 + 3.4, 138.6, w0 * .5 + 1.2), .75, 2.9, Color(.55, .27, .17))
		k.box(Vector3((u0 + u1) * .5, 131.2, w0 * .5), Vector3(L, 11.2, D), SDS)
	# Mittelfluegel: zur Strasse links und rechts vom Risalit, hinten durchgehend
	for q: Array in [[Vector2(12.7, 0), Vector2(30.2, 0), [2.4, 5.5, 8.7, 12.0, 15.3], [1, 0, 0, 1, 0]], [Vector2(44.3, 0), Vector2(61.8, 0), [1.9, 5.1, 8.2, 11.6, 14.9], [0, 0, 1, 0, 0]], [Vector2(61.8, -14.6), Vector2(12.7, -14.6), [3, 6.6, 10.2, 13.8, 17.4, 21, 24.6, 28.2, 31.8, 35.4, 39, 42.6, 46.2], [0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 0]]]:
		var a: Vector2 = q[0]; var c: Vector2 = q[1]; b.xf = _sd(a, c); t.xf = b.xf; _bf_front(b, t, (c - a).length(), y1, q[2], q[3]); _bf_trauf(b, t, 0, (c - a).length(), y1, .6)
	b.xf = Transform3D(); t.xf = b.xf; _sattel(b, 12.6, 61.9, -15.3, .7, y1 + .05, 137.3, -7.3, ZIE); k.box(Vector3(37.25, 129.3, -7.2), Vector3(49.2, 7.2, 14.6), SDS)
	for u: float in [16.5, 27.0, 48.0, 56.5]: b.xf = Transform3D(Basis(Vector3.RIGHT, atan2(4.45, 8.0)), Vector3(u, 134.55, -2.45)); b.box(Vector3.ZERO, Vector3(1.0, .14, 1.4), Color(.3, .31, .32), "metal"); b.box(Vector3(0, .08, 0), Vector3(.84, .02, 1.22), Color(.16, .2, .24, .2), "west_gl"); b.xf = Transform3D()
	_bf_ris(n, b, t, k, yr)
	# eingeschossiger Anbau im Suedwesten mit Attika
	for q: Array in [[Vector2(-2.3, -.9), Vector2(0, -.9)], [Vector2(-2.3, -5), Vector2(-2.3, -.9)], [Vector2(0, -5), Vector2(-2.3, -5)]]:
		var a: Vector2 = q[0]; var c: Vector2 = q[1]; var L := (c - a).length(); b.xf = _sd(a, c); t.xf = b.xf; var o := []
		if L < 3: o.append([L * .5, B0 + 1.5, .7, 2.4, 0.0, .25, WHT, 6]); _gew(t, L * .5, B0 + 1.5, .7, 2.4, 0, .16, .08, SDS)
		_wand(b, 0, L, B0 - .5, B0 + 5.2, o, KLI, "plaster"); b.box(Vector3(L * .5, B0 + .4, .08), Vector3(L + .16, 1.6, .16), SDS.darkened(.06), "stone", "bd"); _sims(b, 0, L, B0 + 5.0, [[.15, .12], [.2, .3], [.12, .18]], SDS); b.box(Vector3(L * .5, B0 + 5.95, -.12), Vector3(L, 1.0, .24), SDS, "plaster"); b.box(Vector3(L * .5, B0 + 6.5, -.1), Vector3(L + .1, .14, .4), SDS.lightened(.08), "plaster")
	b.xf = Transform3D(); t.xf = b.xf; b.box(Vector3(-1.15, B0 + 5.5, -2.95), Vector3(2.3, .2, 4.1), Color(.4, .4, .4), "stone"); k.box(Vector3(-1.15, B0 + 2.6, -2.95), Vector3(2.3, 6.2, 4.1), SDS)
	_add(n, b, 700); _add(n, t, 260); _koll(n, k)
## Mittelrisalit mit Portal, Giebel, Uhr und Obelisk
static func _bf_ris(n: Node3D, b: MB, t: MB, k: MB, yr: float) -> void:
	var L := 14.1; var z := .95; b.xf = _sd(Vector2(30.2, z), Vector2(44.3, z)); t.xf = b.xf; var X := b.xf; var cx := L * .5; var H := B0; var o := []
	for x: float in [2.55, L - 2.55]:
		o.append([x, H + 1.22, 2.0, 3.33, .45, .34, WHT, 0]); _gew(t, x, H + 1.22, 2.0, 3.33, .45, .26, .1, SDS, "plaster", true)
		t.box(Vector3(x, H + 7.05, .04), Vector3(2.7, 1.3, .08), SDS, "plaster", "b"); var P := []
		for i in 16: var a := TAU * i / 16; P.append(Vector3(x + signf(cos(a)) * .55 + cos(a) * .3, H + 7.05 + sin(a) * .3, .1))
		for i in 16: var p: Vector3 = P[i]; var q: Vector3 = P[(i + 1) % 16]; t.tri(Vector3(x, H + 7.05, .1), p, q, Color(.13, .16, .18, .3), "west_gl"); t.rod(p, q, .05, SDS.lightened(.08), 5, "plaster")
		_kons(t, x - .7, x + .7, H + 6.5, .28, Vector3(.16, .2, .12), SDS.lightened(.05))
	o.append([cx, H + .1, 3.2, 4.75, .55, .5, WHT, 4]); _gew(t, cx, H + .1, 3.2, 4.75, .55, .42, .3, SDS, "plaster", true)
	_wand(b, 0, L, H - 1, yr, o, KLI, "plaster"); t.box(Vector3(cx, H + 5.25, .06), Vector3(L, .22, .12), SDS, "plaster", "b"); t.box(Vector3(cx, H + 6.05, .08), Vector3(L, .16, .16), SDS, "plaster", "b"); _bf_trauf(b, t, 0, L, yr)
	for q: Array in [[0.0, 4.1], [L - 4.1, L]]: var u: float = q[0]; var v: float = q[1]; b.box(Vector3((u + v) * .5, H - .1, .1), Vector3(v - u, 2.3, .2), SDS.darkened(.06), "stone", "bd")
	_bf_pfeil(t, .5, .95, yr, true); _bf_pfeil(t, L - .5, .95, yr, true)
	# Portal: rosa Sandstein, Pfeiler, Giebel
	var e := .32; var P0 := cx - 2.95; var P1 := cx + 2.95; b.box(Vector3(cx, H + 7.0, e * .5), Vector3(5.9, 3.7, e), SDS, "plaster", "bd"); t.box(Vector3(cx, H + 5.2, e * .5 + .1), Vector3(5.9, .3, e + .2), SDS.lightened(.05), "plaster", "b")
	for q: float in [-1.0, 1.0]:
		var x := cx + q * 2.45; b.box(Vector3(x, H + .5, e * .5 + .12), Vector3(1.05, 1.9, e + .24), SDS.darkened(.05), "stone", "bd"); b.box(Vector3(x, H + 3.3, e * .5 + .06), Vector3(.86, 3.8, e + .12), SDS, "stone", "bd"); b.box(Vector3(x, H + 6.9, e * .5 + .06), Vector3(.8, 2.8, e + .12), SDS, "plaster", "bd")
		for i in 3: t.box(Vector3(x + (i - 1) * .22, H + 7.4, e + .135), Vector3(.1, 1.3, .03), SDS.darkened(.18), "plaster", "b")
		t.box(Vector3(x, H + 8.4, e * .5 + .12), Vector3(1.0, .24, e + .24), SDS.lightened(.08), "plaster", "b"); t.lathe(Vector3(x, H + 6.1, e + .12), [Vector2(.27, 0), Vector2(.2, .06), Vector2(0, .08)], SDS.lightened(.06), 12, "plaster", Basis(Vector3.RIGHT, PI / 2))
		# Kugelvasen
		var v := Vector3(x + q * .2, H + 9.0, .1); b.box(v + Vector3(0, .25, 0), Vector3(.8, .5, .8), SDS, "plaster"); b.lathe(v + Vector3(0, .5, 0), [Vector2(.34, 0), Vector2(.34, .1), Vector2(.18, .2), Vector2(.3, .45), Vector2(.36, .7), Vector2(.2, .86), Vector2(.3, 1.0), Vector2(.3, 1.2), Vector2(.12, 1.42), Vector2(0, 1.46)], SDS.lightened(.05), 12, "plaster")
	_sims(b, P0, P1, H + 8.55, [[.14, .5], [.14, .62], [.12, .72]], SDS.lightened(.05)); var gy := H + 8.95; var gh := 2.75; var gz := e + .1
	b.tri(Vector3(P0 + .2, gy, gz), Vector3(P1 - .2, gy, gz), Vector3(cx, gy + gh - .2, gz), SDS, "plaster"); b.tri(Vector3(P1 - .2, gy, -1), Vector3(P0 + .2, gy, -1), Vector3(cx, gy + gh - .2, -1), SDS, "plaster")
	for q: float in [-1.0, 1.0]:
		var A := Vector3(cx + q * 3.3, gy, 0); var C := Vector3(cx, gy + gh, 0); _balken(b, A + Vector3(0, .05, -.2), C + Vector3(0, .05, -.2), 1.75, .26, SDS.lightened(.05), "plaster"); _balken(b, A + Vector3(0, .24, -.2), C + Vector3(0, .24, -.2), 1.95, .12, WHT.darkened(.05))
		for i in 7: var p := A.lerp(C, (i + .8) / 8.0); t.box(p + Vector3(0, -.22, .52), Vector3(.14, .16, .16), SDS.darkened(.06), "plaster")
	b.box(Vector3(cx, gy + gh + .3, .05), Vector3(.75, .7, .75), SDS, "plaster"); b.box(Vector3(cx, gy + gh + .7, .05), Vector3(.9, .12, .9), SDS.lightened(.08), "plaster"); b.xf = X * _at(Vector3(cx, 0, .05), PI / 4); b.lathe(Vector3(0, gy + gh + .76, 0), [Vector2(.36, 0), Vector2(.2, 1.6), Vector2(0, 1.95)], SDS.lightened(.03), 4, "plaster"); b.xf = X
	_uhr(t, cx, H + 7.5, e, .56); t.torus(Vector3(cx, H + 7.5, e + .05), .7, .07, SDS.lightened(.1), 20, "plaster", Basis(Vector3.RIGHT, PI / 2)); t.lathe(Vector3(cx, H + 6.35, e), [Vector2(.3, 0), Vector2(.26, .1), Vector2(0, .14)], Color(.85, .66, .25), 10, "std", Basis(Vector3.RIGHT, PI / 2)); t.box(Vector3(cx, H + 5.65, e + .03), Vector3(3.6, .5, .06), SDS.lightened(.05), "plaster", "b")
	_txt(n, X, Vector3(cx, H + 5.65, e + .08), "BAHNHOF", .34, SDS.darkened(.55), 90)
	b.xf = Transform3D(); t.xf = b.xf
	for q: Array in [[30.2, -14.6, .95], [44.3, .95, -14.6]]: # Seitenwangen
		var u: float = q[0]; var p: float = q[1]; var v: float = q[2]; b.xf = _sd(Vector2(u, p), Vector2(u, v)); t.xf = b.xf; _q(b, 0, H - .5, 15.55, yr, 0, KLI, "plaster"); _bf_trauf(b, t, 0, 15.55, yr, .6)
	b.xf = Transform3D(); t.xf = b.xf; b.box(Vector3(37.25, 133.8, -14.55), Vector3(14.1, 1.9, .2), KLI, "plaster"); _walm(b, 29.5, 45.0, -15.4, 1.7, yr + .1, 138.1, 35.2, 39.3, -6.9, ZIE); k.box(Vector3(37.25, 130.2, -6.8), Vector3(14.1, 9.2, 15.5), SDS)
	# Freitreppe vor dem Portal
	for i in 3: b.box(Vector3(37.25, H - .16 + i * .12, 1.9 - i * .15), Vector3(9.5 - i * .6, .14, 2.4 - i * .3), Color(.62, .60, .57), "stone")

# ---- Gleise und Bahnsteige. Gleisachsen (OSM) an den Stuetzstellen GX, z-Werte quer zum Bahnhof
const GX := [-235.0, -160.0, -80.0, -20.0, 40.0, 100.0, 152.0]
const GL1 := [-29.0, -27.9, -26.8, -26.2, -25.5, -24.8, -24.0]
const GL2 := [-32.4, -31.6, -30.9, -30.3, -29.7, -28.9, -28.2]
const GL3 := [-45.0, -43.8, -42.6, -41.8, -40.9, -40.3, -39.7]
const GL4 := [-48.7, -47.5, -46.3, -45.3, -44.6, -44.4, -44.3]
const GL5 := [-61.1, -59.9, -58.7, -57.8, -56.9, -56.0, -55.2]
const GL6 := [-65.7, -64.6, -63.6, -62.8, -62.0, -61.3, -60.6]
const GL7 := [-78.7, -77.8, -77.4, -76.9, -75.8, -74.6, -74.0]
const BST := 126.86
static func _g(L: Array, x: float) -> float:
	var i := 0
	while i < GX.size() - 2 and x > GX[i + 1]: i += 1
	var a: float = GX[i]; var c: float = GX[i + 1]; var p: float = L[i]; var q: float = L[i + 1]; return lerpf(p, q, (x - a) / (c - a))
static func _p1(x: float) -> float: return _g(GL1, x) + 1.65
static func _bf_steige(n: Node3D) -> void:
	var S := []
	for L: Array in [GL1, GL2, GL3, GL4, GL5, GL6, GL7]: # Schotter, Schienen, Schwellen
		var b := MB.new(); var r := MB.new(); var x := -235.0
		while x < 151.9:
			var e := minf(x + 21.5, 152.0); var z := _g(L, x); var w := _g(L, e); var y := 126.12
			b.quad(Vector3(x, y, z + 1.45), Vector3(e, y, w + 1.45), Vector3(e, y, w - 1.45), Vector3(x, y, z - 1.45), Color(.50, .46, .42), "carpet")
			b.quad(Vector3(x, y - .7, z + 2.3), Vector3(e, y - .7, w + 2.3), Vector3(e, y, w + 1.45), Vector3(x, y, z + 1.45), Color(.46, .43, .39), "carpet"); b.quad(Vector3(e, y - .7, w - 2.3), Vector3(x, y - .7, z - 2.3), Vector3(x, y, z - 1.45), Vector3(e, y, w - 1.45), Color(.46, .43, .39), "carpet")
			for q: float in [-.75, .75]: _balken(r, Vector3(x, y + .1, z + q), Vector3(e, y + .1, w + q), .07, .17, Color(.45, .36, .30), "metal"); _balken(r, Vector3(x, y + .19, z + q), Vector3(e, y + .19, w + q), .05, .012, Color(.78, .78, .78), "chrome")
			var u := x + .3
			while u < e: S.append(_at(Vector3(u, y + .015, _g(L, u)))); u += .65
			x = e
		_add(n, b, 400, false); _add(n, r, 220, false)
	for q: Array in [[GL1, GL2], [GL3, GL4], [GL5, GL6]]: # Schotter zwischen den Gleisen
		var b := MB.new(); var L: Array = q[0]; var M: Array = q[1]
		for i in GX.size() - 1:
			var x: float = GX[i]; var e: float = GX[i + 1]; b.quad(Vector3(x, 126.1, _g(L, x) - 1.4), Vector3(e, 126.1, _g(L, e) - 1.4), Vector3(e, 126.1, _g(M, e) + 1.4), Vector3(x, 126.1, _g(M, x) + 1.4), Color(.48, .45, .41), "carpet")
		_add(n, b, 400, false)
	for q: Array in [[GL1, GL2], [GL3, GL4], [GL5, GL6]]: # Schotter zwischen den Gleisen
		var b := MB.new(); var L: Array = q[0]; var M: Array = q[1]
		for i in GX.size() - 1:
			var x: float = GX[i]; var e: float = GX[i + 1]; b.quad(Vector3(x, 126.1, _g(L, x) - 1.4), Vector3(e, 126.1, _g(L, e) - 1.4), Vector3(e, 126.1, _g(M, e) + 1.4), Vector3(x, 126.1, _g(M, x) + 1.4), Color(.48, .45, .41), "carpet")
		_add(n, b, 400, false)
	var sw := MB.new(); sw.box(Vector3.ZERO, Vector3(.26, .1, 2.6), Color(.56, .54, .50), "carpet", "d"); _mm(n, sw, S, 110, false, 40.0)
	# Bahnsteige: Kante, weisse Linie, Pflaster
	var k := MB.new()
	for q: Array in [[-80.0, 141.0, 0], [-235.0, 152.0, 1], [-235.0, 152.0, 2], [-225.0, 152.0, 3]]:
		var b := MB.new(); var t := MB.new(); var x0: float = q[0]; var x1: float = q[1]; var a: int = q[2]; var x := x0
		while x < x1 - .1:
			var e := minf(x + 12.3, x1); var A := _bf_r(a, x); var C := _bf_r(a, e)
			b.quad(Vector3(x, BST, A.y), Vector3(e, BST, C.y), Vector3(e, BST, C.x), Vector3(x, BST, A.x), PFL, "tile"); k.quad(Vector3(x, BST, A.y), Vector3(e, BST, C.y), Vector3(e, BST, C.x), Vector3(x, BST, A.x), PFL)
			for s: int in [0, 1]:
				if (a == 0 and s == 1) or (a == 3 and s == 1): continue
				var d := 1.0 if s == 1 else -1.0; var p := A.y if s == 1 else A.x; var g := C.y if s == 1 else C.x; var bt := Color(.68, .66, .62)
				for h: Array in [[0.0, .42, bt, .012], [.75, .12, WHT, .016], [.42, .33, PFL.darkened(.2), .010]]:
					var o: float = h[0]; var w: float = h[1]; var c: Color = h[2]; var y: float = BST + h[3]; var u0 := p - d * o; var u1 := p - d * (o + w); var v0 := g - d * o; var v1 := g - d * (o + w)
					if d > 0: b.quad(Vector3(x, y, u0), Vector3(e, y, v0), Vector3(e, y, v1), Vector3(x, y, u1), c, "stone")
					else: b.quad(Vector3(x, y, u1), Vector3(e, y, v1), Vector3(e, y, v0), Vector3(x, y, u0), c, "stone")
				t.xf = _sd(Vector2(x, p), Vector2(e, g)) if d > 0 else _sd(Vector2(e, g), Vector2(x, p)); k.xf = t.xf; var L := Vector2(e - x, g - p).length(); _q(t, 0, 125.6, L, BST, -.12, bt.darkened(.12), "stone"); t.box(Vector3(L * .5, BST - .09, .0), Vector3(L, .2, .26), bt, "stone"); _q(k, 0, 125.6, L, BST, 0, bt)
				var m := int(L / 1.55)
				for i in m: t.box(Vector3((i + .5) * L / m, 126.2, -.03), Vector3(.18, 1.0, .2), bt, "stone", "bd")
				t.xf = Transform3D(); k.xf = t.xf
			x = e
		for f in 2: # Rampen an den Enden
			var u := x0 if f == 0 else x1; var A := _bf_r(a, u); var o := -7.0 if f == 0 else 7.0; var y := 126.1; var P := [Vector3(u, BST, A.y), Vector3(u + o, y, A.y), Vector3(u + o, y, A.x), Vector3(u, BST, A.x)]
			if f == 0: P.reverse()
			b.quad(P[0], P[1], P[2], P[3], PFL, "tile"); k.quad(P[0], P[1], P[2], P[3], PFL)
		_add(n, b, 500, false); _add(n, t, 160, false)
	# flache Schraege vom Hausbahnsteig zum Vorplatz neben dem Gebaeude
	var h := MB.new()
	for q: Array in [[-80.0, -2.4], [74.8, 141.0]]:
		var x: float = q[0]; var e: float = q[1]; var z := -12.0 if x < 0 else -9.0; h.quad(Vector3(x, 126.28, z), Vector3(e, 126.28, z), Vector3(e, BST, -16.4), Vector3(x, BST, -16.4), PFL, "tile"); k.quad(Vector3(x, 126.28, z), Vector3(e, 126.28, z), Vector3(e, BST, -16.4), Vector3(x, BST, -16.4), PFL)
	_add(n, h, 400, false); _koll(n, k)
## Bahnsteigraender: x = Kante weg vom Haus, y = Kante zum Haus
static func _bf_r(a: int, x: float) -> Vector2:
	if a == 0: return Vector2(_g(GL1, x) + 1.65, -16.4 if x < 12 or x > 62 else -14.6)
	if a == 1: return Vector2(_g(GL3, x) + 1.65, _g(GL2, x) - 1.65)
	if a == 2: return Vector2(_g(GL5, x) + 1.65, _g(GL4, x) - 1.65)
	return Vector2(_g(GL7, x) + 1.65, _g(GL7, x) + 8.6)

## Bahnsteigdaecher: dunkle Stahlbinder auf Gusseisensaeulen, Wellblech
static func _bf_daecher(n: Node3D) -> void:
	var st := Color(.20, .19, .19); var gu := Color(.30, .33, .39); var bl := Color(.55, .54, .52); var k := MB.new()
	for q in 4:
		var x0: float = [-79.0, -78.4, -79.0, -78.7][q]; var x1: float = [141.0, 97.0, 141.0, 98.0][q]; var b := MB.new(); var N := int((x1 - x0) / 9.2); var d := (x1 - x0) / N; var J := []; var gz := []
		for i in N + 1: # Raender
			var x := x0 + d * i; var r := _bf_r(q, x); var c := (r.x + r.y) * .5
			if q == 0: gz.append(Vector3(r.x + .3, -13.7 if x < -2 or x > 76 else r.y + .1, r.x + 3.6))
			else: gz.append(Vector3(r.x + .55, r.y - .55, c))
		for i in N:
			var x := x0 + d * i; var e := x + d; var A: Vector3 = gz[i]; var C: Vector3 = gz[i + 1]; var yh := 130.55; var ya := 131.5; var F := []
			if q == 0: F = [[A.x, C.x, yh, A.y, C.y, 132.0]]
			else: F = [[A.x, C.x, ya, A.z, C.z, yh], [A.z, C.z, yh, A.y, C.y, ya]]
			for f: Array in F: # Wellblech aus schmalen Bahnen
				var z0: float = f[0]; var z1: float = f[1]; var u: float = f[2]; var w0: float = f[3]; var w1: float = f[4]; var v: float = f[5]
				b.quad(Vector3(x, u + .06, w0 if v < u and w0 < z0 else z0), Vector3(x, v + .06, w0), Vector3(e, v + .06, w1), Vector3(e, u + .06, z1), Color(.42, .42, .42), "two"); var m := 18
				for j in m:
					var g := (j + .0) / m; var h := (j + .5) / m; b.quad(Vector3(lerpf(x, e, g), u - .02, lerpf(z0, z1, g)), Vector3(lerpf(x, e, h), u - .02, lerpf(z0, z1, h)), Vector3(lerpf(x, e, h), v - .02, lerpf(w0, w1, h)), Vector3(lerpf(x, e, g), v - .02, lerpf(w0, w1, g)), bl if j % 2 else bl.darkened(.16), "two")
				k.quad(Vector3(x, u, z0), Vector3(e, u, z1), Vector3(e, v, w1), Vector3(x, v, w0), bl)
			var yk := yh if q == 0 else ya
			_balken(b, Vector3(x, yk + .02, A.x), Vector3(e, yk + .02, C.x), .12, .2, STL); _balken(b, Vector3(x, (132.0 if q == 0 else ya) + .02, A.y), Vector3(e, (132.0 if q == 0 else ya) + .02, C.y), .12, .2, STL if q else st)
			for f: float in ([.33, .72] if q == 0 else [.25, .75]): _balken(b, Vector3(x, (lerpf(yh, 132.0, f) if q == 0 else (yh + ya) * .5) - .1, lerpf(A.x, A.y, f)), Vector3(e, (lerpf(yh, 132.0, f) if q == 0 else (yh + ya) * .5) - .1, lerpf(C.x, C.y, f)), .1, .14, st)
			_balken(b, Vector3(x, 130.05, A.z), Vector3(e, 130.05, C.z), .16, .34, st); _balken(b, Vector3(x, 129.45, A.z + .5), Vector3(e, 129.45, C.z + .5), .3, .12, STL.lightened(.12))
		for i in N + 1:
			var x := x0 + d * i; var A: Vector3 = gz[i]
			if q == 0: _balken(b, Vector3(x, yk0(130.4), A.x), Vector3(x, 131.85, A.y), .12, .24, st); J.append(_at(Vector3(x, BST, A.z))); _balken(b, Vector3(x, 129.7, A.z), Vector3(x, 131.0, A.z + 2.2), .08, .1, st)
			else: _balken(b, Vector3(x, 131.38, A.x), Vector3(x, 130.42, A.z), .12, .24, st); _balken(b, Vector3(x, 130.42, A.z), Vector3(x, 131.38, A.y), .12, .24, st)
			if q == 0 and (x < -3 or x > 77): J.append(_at(Vector3(x, 126.4, -13.9)))
			for s: float in [-1.0, 1.0]:
				if q == 0 and s > 0: continue
				var o := 2.6 * s; b.rod(Vector3(x, 129.5, A.z + .1 * s), Vector3(x, 131.0 if q else 130.6, A.z + o), .035, st, 5)
				if q: J.append(_at(Vector3(x, BST, A.z + 1.3 * s)))
		_add(n, b, 500)
		var s := MB.new(); s.box(Vector3(0, .2, 0), Vector3(.42, .4, .42), gu); s.lathe(Vector3.ZERO, [Vector2(.2, .4), Vector2(.2, .5), Vector2(.13, .6), Vector2(.12, 1.3), Vector2(.17, 1.36), Vector2(.17, 1.5), Vector2(.105, 1.58), Vector2(.095, 2.7), Vector2(.15, 2.76), Vector2(.15, 2.9), Vector2(.1, 2.96), Vector2(.17, 3.22), Vector2(.24, 3.34)], gu, 10); s.box(Vector3(0, 3.42, 0), Vector3(.44, .16, .44), gu)
		for f: Array in [[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]]: var fx: float = f[0]; var fz: float = f[1]; s.box(Vector3(fx * .16, 3.2, fz * .16), Vector3(.1, .2, .1), gu.lightened(.12))
		_mm(n, s, J, 200)
		for j: Transform3D in J: k.box(j.origin + Vector3(0, 1.8, 0), Vector3(.3, 3.6, .3), gu, "std", "td")
	_koll(n, k); _bf_moebel(n)
static func yk0(v: float) -> float: return v
## Schilder, Uhren, Anzeiger, Baenke, Vitrinen, Automaten, Treppen zur Unterfuehrung
static func _bf_moebel(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var bk := []; var vi := []; var mk := []
	for q in 4:
		for x: float in ([-62.0, -30.0, 20.0, 50.0, 88.0, 122.0] if q in [0, 2] else [-60.0, -28.0, 24.0, 52.0, 84.0]):
			var r := _bf_r(q, x); var z := r.x + 3.2 if q == 0 else (r.x + r.y) * .5; var i := int(x)
			# Stationsschild, von beiden Seiten lesbar
			var c := Vector3(x + 4.6, 129.0, z + .02); b.box(c, Vector3(3.5, .62, .08), Color(.16, .15, .15)); b.box(c, Vector3(3.36, .5, .1), WHT)
			for s: float in [-1.0, 1.0]: b.rod(c + Vector3(s * 1.5, .3, 0), c + Vector3(s * 1.5, .95, 0), .02, DKG, 5); b.lathe(c + Vector3(s * 1.75, 0, 0), [Vector2(0, -.36), Vector2(.09, -.2), Vector2(.09, .2), Vector2(0, .36)], Color(.16, .15, .15), 6)
			for f: float in [0.0, PI]: _txt(n, _at(c, f), Vector3(0, 0, .06), "BADEN-BADEN", .3, DKG, 90, 700)
			# Wegweiser blau
			var w := Vector3(x - 4.4, 129.15, z); b.box(w, Vector3(2.3, .42, .12), BLAU); b.rod(w + Vector3(0, .2, 0), w + Vector3(0, .85, 0), .03, DKG, 5)
			for f: float in [0.0, PI]: _txt(n, _at(w, f), Vector3(0, 0, .07), ["Gleis 1", "Gleis 2   3", "Gleis 4   5", "Gleis 7"][q] + "    Ausgang", .2, Color.WHITE, 60)
			if q == 0 and absf(x - 20) < 1: _txt(n, _at(w + Vector3(0, 0, .0), PI), Vector3(0, -.5, .07), "Reisezentrum", .16, Color.WHITE, 40)
			bk.append(_at(Vector3(x + .6, BST, z + .9 if q else -17.4 if x < 0 or x > 76 else z + 3.0), 0.0 if i % 2 else PI)); bk.append(_at(Vector3(x + 3.0, BST, z - .9 if q else z + 3.0), PI))
			vi.append(_at(Vector3(x - 1.9, BST, z), PI / 2 if q else 0.0)); mk.append(_at(Vector3(x + 2.0, BST, z + (.0 if q else .7)), 0))
	# Anzeiger und Uhr
	for q: Array in [[0, -8.0], [0, 30.0], [1, 6.0], [2, 6.0], [3, 6.0], [1, 70.0], [2, 70.0]]:
		var a: int = q[0]; var x: float = q[1]; var r := _bf_r(a, x); var z := r.x + 2.6 if a == 0 else (r.x + r.y) * .5
		for s: float in ([-1.0] if a == 0 or a == 3 else [-1.0, 1.0]):
			var X := _at(Vector3(x, 129.2, z + s * .9), 0.0 if s > 0 else PI); b.xf = X; b.box(Vector3.ZERO, Vector3(2.6, .85, .18), BLAU); b.box(Vector3(0, 0, .1), Vector3(2.44, .7, .02), Color(.02, .05, .20), "emit"); b.rod(Vector3(-.9, .4, 0), Vector3(-.9, .95, 0), .03, DKG, 5); b.rod(Vector3(.9, .4, 0), Vector3(.9, .95, 0), .03, DKG, 5)
			var gn := str([1, 0, 0, 7][a]) if a in [0, 3] else str(a * 2 + (0 if s > 0 else 1)); _txt(n, X, Vector3(-1.0, .1, .12), gn, .4, Color.WHITE, 60); _txt(n, X, Vector3(.2, .18, .12), ["RE 2  Karlsruhe Hbf", "ICE  Basel SBB", "S 71  Achern", "S 7  Forbach"][a], .16, Color.WHITE, 45); _txt(n, X, Vector3(.2, -.1, .12), ["über Rastatt", "über Freiburg (Brsg) Hbf", "über Bühl (Baden)", "über Rastatt"][a], .11, Color(.85, .9, 1), 45)
			b.xf = Transform3D()
	for q: Array in [[0, 24.0], [1, -4.0], [2, -4.0]]:
		var a: int = q[0]; var x: float = q[1]; var r := _bf_r(a, x); var z := r.x + 1.9 if a == 0 else (r.x + r.y) * .5
		for f: float in [PI / 2, -PI / 2]: t.xf = _at(Vector3(x, 129.35, z), f); _uhr(t, 0, 0, .06, .36); t.xf = Transform3D()
		b.rod(Vector3(x, 129.7, z), Vector3(x, 130.4, z), .03, DKG, 5)
	# Holzschild "Ausgang zu den Bussen"
	var A := _at(Vector3(-5.0, 129.1, -16.9), PI); b.xf = A; b.box(Vector3.ZERO, Vector3(2.5, .75, .08), Color(.30, .22, .17)); b.box(Vector3(0, 0, .03), Vector3(2.36, .62, .06), Color(.90, .86, .76)); b.xf = Transform3D(); _txt(n, A, Vector3(0, .12, .07), "AUSGANG", .3, DKG, 70, 700); _txt(n, A, Vector3(0, -.16, .07), "ZU DEN BUSSEN", .19, DKG, 60)
	b.rod(Vector3(-5.9, 129.4, -16.9), Vector3(-5.9, 131.2, -16.9), .02, DKG, 5); b.rod(Vector3(-4.1, 129.4, -16.9), Vector3(-4.1, 131.2, -16.9), .02, DKG, 5)
	_add(n, t, 90, false)
	# Baenke mit Drahtgitter, Vitrinen, Muelleimer
	var m := MB.new()
	for i in 4: m.box(Vector3(-.9 + i * .6, .45, 0), Vector3(.52, .04, .44), Color(.48, .17, .14)); m.box(Vector3(-.9 + i * .6, .74, -.23), Vector3(.52, .46, .04), Color(.48, .17, .14))
	m.box(Vector3(0, .38, 0), Vector3(2.4, .07, .07), STL); m.box(Vector3(-.8, .2, 0), Vector3(.07, .38, .4), STL); m.box(Vector3(.8, .2, 0), Vector3(.07, .38, .4), STL); _mm(n, m, bk, 90)
	m = MB.new()
	for i in 2: var u := -.75 + i * 1.5; m.box(Vector3(u, 1.25, 0), Vector3(1.3, 1.9, .12), Color(.55, .57, .6)); m.box(Vector3(u, 1.3, .065), Vector3(1.16, 1.7, .01), [Color(.95, .88, .35), Color(.88, .9, .92)][i], "std"); m.box(Vector3(u, 1.3, -.065), Vector3(1.16, 1.7, .01), [Color(.16, .34, .58), Color(.72, .2, .3)][i], "std")
	for i in 3: m.box(Vector3(-1.5 + i * 1.5, 1.2, 0), Vector3(.08, 2.4, .08), STL)
	_mm(n, m, vi, 110); m = MB.new(); m.cyl(Vector3.ZERO, .2, .85, STL.darkened(.15), 10); m.cyl(Vector3(0, .85, 0), .22, .06, DKG, 10); _mm(n, m, mk, 70)
	# Fahrkartenautomaten und Entwerter
	for x: float in [-11.0, -12.3]: b.box(Vector3(x, BST + .95, -17.6), Vector3(.95, 1.9, .7), Color(.80, .06, .08)); b.box(Vector3(x, BST + 1.35, -17.96), Vector3(.6, .5, .02), Color(.10, .22, .42), "emit"); b.box(Vector3(x, BST + .75, -17.96), Vector3(.7, .3, .02), DKG); k.box(Vector3(x, BST + .95, -17.6), Vector3(.95, 1.9, .7), DKG)
	for q in 4: var r := _bf_r(q, -14.0); var z := r.x + 3.0 if q == 0 else (r.x + r.y) * .5; b.box(Vector3(-14, BST + .6, z), Vector3(.28, 1.2, .22), Color(.93, .78, .10))
	# Treppen zur Unterfuehrung: Bruestung aus rotem Sandstein, Stufen, blaue Wand
	for q in [1, 2, 3]:
		for f: float in [-1.0, 1.0]:
			var x := -16.0 if f < 0 else 12.0; var r := _bf_r(q, x); var z := (r.x + r.y) * .5; var X := _at(Vector3(x, BST, z), 0.0 if f > 0 else PI); b.xf = X; k.xf = X; var rs := Color(.66, .40, .33)
			for s: float in [-1.0, 1.0]: b.box(Vector3(3.5, .5, s * 1.25), Vector3(7.2, 1.0, .22), rs, "stone"); b.box(Vector3(3.5, 1.04, s * 1.25), Vector3(7.3, .1, .32), rs.lightened(.15), "stone"); b.rod(Vector3(.1, .95, s * 1.02), Vector3(7, .95, s * 1.02), .025, STL, 6, "metal"); k.box(Vector3(3.5, .55, s * 1.25), Vector3(7.2, 1.1, .22), rs)
			b.box(Vector3(7.0, .5, 0), Vector3(.22, 1.0, 2.7), rs, "stone"); k.box(Vector3(0, .55, 0), Vector3(.2, 1.1, 2.5), rs); k.box(Vector3(7.0, .55, 0), Vector3(.2, 1.1, 2.5), rs)
			b.quad(Vector3(0, .02, 1.14), Vector3(6.9, .02, 1.14), Vector3(6.9, .02, -1.14), Vector3(0, .02, -1.14), Color(.03, .035, .045)) # dunkler Schacht
			for i in 5: b.box(Vector3(.2 + i * .34, .022 + .002 * i, 0), Vector3(.3, .02, 2.26), Color(.62, .60, .57).darkened(.13 * i), "stone", "d")
			b.xf = Transform3D(); k.xf = b.xf
	_add(n, b, 140); _koll(n, k)

# ---- Gleise und Bahnsteige. Gleisachsen (OSM) an den Stuetzstellen GX, z-Werte quer zum Bahnhof
const GX := [-235.0, -160.0, -80.0, -20.0, 40.0, 100.0, 152.0]
const GL1 := [-29.0, -27.9, -26.8, -26.2, -25.5, -24.8, -24.0]
const GL2 := [-32.4, -31.6, -30.9, -30.3, -29.7, -28.9, -28.2]
const GL3 := [-45.0, -43.8, -42.6, -41.8, -40.9, -40.3, -39.7]
const GL4 := [-48.7, -47.5, -46.3, -45.3, -44.6, -44.4, -44.3]
const GL5 := [-61.1, -59.9, -58.7, -57.8, -56.9, -56.0, -55.2]
const GL6 := [-65.7, -64.6, -63.6, -62.8, -62.0, -61.3, -60.6]
const GL7 := [-78.7, -77.8, -77.4, -76.9, -75.8, -74.6, -74.0]
const BST := 126.86
static func _g(L: Array, x: float) -> float:
	var i := 0
	while i < GX.size() - 2 and x > GX[i + 1]: i += 1
	var a: float = GX[i]; var c: float = GX[i + 1]; var p: float = L[i]; var q: float = L[i + 1]; return lerpf(p, q, (x - a) / (c - a))
static func _p1(x: float) -> float: return _g(GL1, x) + 1.65
static func _bf_steige(n: Node3D) -> void:
	var S := []
	for L: Array in [GL1, GL2, GL3, GL4, GL5, GL6, GL7]: # Schotter, Schienen, Schwellen
		var b := MB.new(); var r := MB.new(); var x := -235.0
		while x < 151.9:
			var e := minf(x + 21.5, 152.0); var z := _g(L, x); var w := _g(L, e); var y := 126.12
			b.quad(Vector3(x, y, z + 1.45), Vector3(e, y, w + 1.45), Vector3(e, y, w - 1.45), Vector3(x, y, z - 1.45), Color(.50, .46, .42), "carpet")
			b.quad(Vector3(x, y - .7, z + 2.3), Vector3(e, y - .7, w + 2.3), Vector3(e, y, w + 1.45), Vector3(x, y, z + 1.45), Color(.46, .43, .39), "carpet"); b.quad(Vector3(e, y - .7, w - 2.3), Vector3(x, y - .7, z - 2.3), Vector3(x, y, z - 1.45), Vector3(e, y, w - 1.45), Color(.46, .43, .39), "carpet")
			for q: float in [-.75, .75]: _balken(r, Vector3(x, y + .1, z + q), Vector3(e, y + .1, w + q), .07, .17, Color(.45, .36, .30), "metal"); _balken(r, Vector3(x, y + .19, z + q), Vector3(e, y + .19, w + q), .05, .012, Color(.78, .78, .78), "chrome")
			var u := x + .3
			while u < e: S.append(_at(Vector3(u, y + .015, _g(L, u)))); u += .65
			x = e
		_add(n, b, 400, false); _add(n, r, 220, false)
	for q: Array in [[GL1, GL2], [GL3, GL4], [GL5, GL6]]: # Schotter zwischen den Gleisen
		var b := MB.new(); var L: Array = q[0]; var M: Array = q[1]
		for i in GX.size() - 1:
			var x: float = GX[i]; var e: float = GX[i + 1]; b.quad(Vector3(x, 126.1, _g(L, x) - 1.4), Vector3(e, 126.1, _g(L, e) - 1.4), Vector3(e, 126.1, _g(M, e) + 1.4), Vector3(x, 126.1, _g(M, x) + 1.4), Color(.48, .45, .41), "carpet")
		_add(n, b, 400, false)
	for q: Array in [[GL1, GL2], [GL3, GL4], [GL5, GL6]]: # Schotter zwischen den Gleisen
		var b := MB.new(); var L: Array = q[0]; var M: Array = q[1]
		for i in GX.size() - 1:
			var x: float = GX[i]; var e: float = GX[i + 1]; b.quad(Vector3(x, 126.1, _g(L, x) - 1.4), Vector3(e, 126.1, _g(L, e) - 1.4), Vector3(e, 126.1, _g(M, e) + 1.4), Vector3(x, 126.1, _g(M, x) + 1.4), Color(.48, .45, .41), "carpet")
		_add(n, b, 400, false)
	var sw := MB.new(); sw.box(Vector3.ZERO, Vector3(.26, .1, 2.6), Color(.56, .54, .50), "carpet", "d"); _mm(n, sw, S, 110, false, 40.0)
	# Bahnsteige: Kante, weisse Linie, Pflaster
	var k := MB.new()
	for q: Array in [[-80.0, 141.0, 0], [-235.0, 152.0, 1], [-235.0, 152.0, 2], [-225.0, 152.0, 3]]:
		var b := MB.new(); var t := MB.new(); var x0: float = q[0]; var x1: float = q[1]; var a: int = q[2]; var x := x0
		while x < x1 - .1:
			var e := minf(x + 12.3, x1); var A := _bf_r(a, x); var C := _bf_r(a, e)
			b.quad(Vector3(x, BST, A.y), Vector3(e, BST, C.y), Vector3(e, BST, C.x), Vector3(x, BST, A.x), PFL, "tile"); k.quad(Vector3(x, BST, A.y), Vector3(e, BST, C.y), Vector3(e, BST, C.x), Vector3(x, BST, A.x), PFL)
			for s: int in [0, 1]:
				if (a == 0 and s == 1) or (a == 3 and s == 1): continue
				var d := 1.0 if s == 1 else -1.0; var p := A.y if s == 1 else A.x; var g := C.y if s == 1 else C.x; var bt := Color(.68, .66, .62)
				for h: Array in [[0.0, .42, bt, .012], [.75, .12, WHT, .016], [.42, .33, PFL.darkened(.2), .010]]:
					var o: float = h[0]; var w: float = h[1]; var c: Color = h[2]; var y: float = BST + h[3]; var u0 := p - d * o; var u1 := p - d * (o + w); var v0 := g - d * o; var v1 := g - d * (o + w)
					if d > 0: b.quad(Vector3(x, y, u0), Vector3(e, y, v0), Vector3(e, y, v1), Vector3(x, y, u1), c, "stone")
					else: b.quad(Vector3(x, y, u1), Vector3(e, y, v1), Vector3(e, y, v0), Vector3(x, y, u0), c, "stone")
				t.xf = _sd(Vector2(x, p), Vector2(e, g)) if d > 0 else _sd(Vector2(e, g), Vector2(x, p)); k.xf = t.xf; var L := Vector2(e - x, g - p).length(); _q(t, 0, 125.6, L, BST, -.12, bt.darkened(.12), "stone"); t.box(Vector3(L * .5, BST - .09, .0), Vector3(L, .2, .26), bt, "stone"); _q(k, 0, 125.6, L, BST, 0, bt)
				var m := int(L / 1.55)
				for i in m: t.box(Vector3((i + .5) * L / m, 126.2, -.03), Vector3(.18, 1.0, .2), bt, "stone", "bd")
				t.xf = Transform3D(); k.xf = t.xf
			x = e
		for f in 2: # Rampen an den Enden
			var u := x0 if f == 0 else x1; var A := _bf_r(a, u); var o := -7.0 if f == 0 else 7.0; var y := 126.1; var P := [Vector3(u, BST, A.y), Vector3(u + o, y, A.y), Vector3(u + o, y, A.x), Vector3(u, BST, A.x)]
			if f == 0: P.reverse()
			b.quad(P[0], P[1], P[2], P[3], PFL, "tile"); k.quad(P[0], P[1], P[2], P[3], PFL)
		_add(n, b, 500, false); _add(n, t, 160, false)
	# flache Schraege vom Hausbahnsteig zum Vorplatz neben dem Gebaeude
	var h := MB.new()
	for q: Array in [[-80.0, -2.4], [74.8, 141.0]]:
		var x: float = q[0]; var e: float = q[1]; var z := -12.0 if x < 0 else -9.0; h.quad(Vector3(x, 126.28, z), Vector3(e, 126.28, z), Vector3(e, BST, -16.4), Vector3(x, BST, -16.4), PFL, "tile"); k.quad(Vector3(x, 126.28, z), Vector3(e, 126.28, z), Vector3(e, BST, -16.4), Vector3(x, BST, -16.4), PFL)
	_add(n, h, 400, false); _koll(n, k)
## Bahnsteigraender: x = Kante weg vom Haus, y = Kante zum Haus
static func _bf_r(a: int, x: float) -> Vector2:
	if a == 0: return Vector2(_g(GL1, x) + 1.65, -16.4 if x < 12 or x > 62 else -14.6)
	if a == 1: return Vector2(_g(GL3, x) + 1.65, _g(GL2, x) - 1.65)
	if a == 2: return Vector2(_g(GL5, x) + 1.65, _g(GL4, x) - 1.65)
	return Vector2(_g(GL7, x) + 1.65, _g(GL7, x) + 8.6)

## Bahnsteigdaecher: dunkle Stahlbinder auf Gusseisensaeulen, Wellblech
static func _bf_daecher(n: Node3D) -> void:
	var st := Color(.20, .19, .19); var gu := Color(.30, .33, .39); var bl := Color(.55, .54, .52); var k := MB.new()
	for q in 4:
		var x0: float = [-79.0, -78.4, -79.0, -78.7][q]; var x1: float = [141.0, 97.0, 141.0, 98.0][q]; var b := MB.new(); var N := int((x1 - x0) / 9.2); var d := (x1 - x0) / N; var J := []; var gz := []
		for i in N + 1: # Raender
			var x := x0 + d * i; var r := _bf_r(q, x); var c := (r.x + r.y) * .5
			if q == 0: gz.append(Vector3(r.x + .3, -13.7 if x < -2 or x > 76 else r.y + .1, r.x + 3.6))
			else: gz.append(Vector3(r.x + .55, r.y - .55, c))
		for i in N:
			var x := x0 + d * i; var e := x + d; var A: Vector3 = gz[i]; var C: Vector3 = gz[i + 1]; var yh := 130.55; var ya := 131.5; var F := []
			if q == 0: F = [[A.x, C.x, yh, A.y, C.y, 132.0]]
			else: F = [[A.x, C.x, ya, A.z, C.z, yh], [A.z, C.z, yh, A.y, C.y, ya]]
			for f: Array in F: # Wellblech aus schmalen Bahnen
				var z0: float = f[0]; var z1: float = f[1]; var u: float = f[2]; var w0: float = f[3]; var w1: float = f[4]; var v: float = f[5]
				b.quad(Vector3(x, u + .06, w0 if v < u and w0 < z0 else z0), Vector3(x, v + .06, w0), Vector3(e, v + .06, w1), Vector3(e, u + .06, z1), Color(.42, .42, .42), "two"); var m := 18
				for j in m:
					var g := (j + .0) / m; var h := (j + .5) / m; b.quad(Vector3(lerpf(x, e, g), u - .02, lerpf(z0, z1, g)), Vector3(lerpf(x, e, h), u - .02, lerpf(z0, z1, h)), Vector3(lerpf(x, e, h), v - .02, lerpf(w0, w1, h)), Vector3(lerpf(x, e, g), v - .02, lerpf(w0, w1, g)), bl if j % 2 else bl.darkened(.16), "two")
				k.quad(Vector3(x, u, z0), Vector3(e, u, z1), Vector3(e, v, w1), Vector3(x, v, w0), bl)
			var yk := yh if q == 0 else ya
			_balken(b, Vector3(x, yk + .02, A.x), Vector3(e, yk + .02, C.x), .12, .2, STL); _balken(b, Vector3(x, (132.0 if q == 0 else ya) + .02, A.y), Vector3(e, (132.0 if q == 0 else ya) + .02, C.y), .12, .2, STL if q else st)
			for f: float in ([.33, .72] if q == 0 else [.25, .75]): _balken(b, Vector3(x, (lerpf(yh, 132.0, f) if q == 0 else (yh + ya) * .5) - .1, lerpf(A.x, A.y, f)), Vector3(e, (lerpf(yh, 132.0, f) if q == 0 else (yh + ya) * .5) - .1, lerpf(C.x, C.y, f)), .1, .14, st)
			_balken(b, Vector3(x, 130.05, A.z), Vector3(e, 130.05, C.z), .16, .34, st); _balken(b, Vector3(x, 129.45, A.z + .5), Vector3(e, 129.45, C.z + .5), .3, .12, STL.lightened(.12))
		for i in N + 1:
			var x := x0 + d * i; var A: Vector3 = gz[i]
			if q == 0: _balken(b, Vector3(x, yk0(130.4), A.x), Vector3(x, 131.85, A.y), .12, .24, st); J.append(_at(Vector3(x, BST, A.z))); _balken(b, Vector3(x, 129.7, A.z), Vector3(x, 131.0, A.z + 2.2), .08, .1, st)
			else: _balken(b, Vector3(x, 131.38, A.x), Vector3(x, 130.42, A.z), .12, .24, st); _balken(b, Vector3(x, 130.42, A.z), Vector3(x, 131.38, A.y), .12, .24, st)
			if q == 0 and (x < -3 or x > 77): J.append(_at(Vector3(x, 126.4, -13.9)))
			for s: float in [-1.0, 1.0]:
				if q == 0 and s > 0: continue
				var o := 2.6 * s; b.rod(Vector3(x, 129.5, A.z + .1 * s), Vector3(x, 131.0 if q else 130.6, A.z + o), .035, st, 5)
				if q: J.append(_at(Vector3(x, BST, A.z + 1.3 * s)))
		_add(n, b, 500)
		var s := MB.new(); s.box(Vector3(0, .2, 0), Vector3(.42, .4, .42), gu); s.lathe(Vector3.ZERO, [Vector2(.2, .4), Vector2(.2, .5), Vector2(.13, .6), Vector2(.12, 1.3), Vector2(.17, 1.36), Vector2(.17, 1.5), Vector2(.105, 1.58), Vector2(.095, 2.7), Vector2(.15, 2.76), Vector2(.15, 2.9), Vector2(.1, 2.96), Vector2(.17, 3.22), Vector2(.24, 3.34)], gu, 10); s.box(Vector3(0, 3.42, 0), Vector3(.44, .16, .44), gu)
		for f: Array in [[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]]: var fx: float = f[0]; var fz: float = f[1]; s.box(Vector3(fx * .16, 3.2, fz * .16), Vector3(.1, .2, .1), gu.lightened(.12))
		_mm(n, s, J, 200)
		for j: Transform3D in J: k.box(j.origin + Vector3(0, 1.8, 0), Vector3(.3, 3.6, .3), gu, "std", "td")
	_koll(n, k); _bf_moebel(n)
static func yk0(v: float) -> float: return v
## Schilder, Uhren, Anzeiger, Baenke, Vitrinen, Automaten, Treppen zur Unterfuehrung
static func _bf_moebel(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var bk := []; var vi := []; var mk := []
	for q in 4:
		for x: float in ([-62.0, -30.0, 20.0, 50.0, 88.0, 122.0] if q in [0, 2] else [-60.0, -28.0, 24.0, 52.0, 84.0]):
			var r := _bf_r(q, x); var z := r.x + 3.2 if q == 0 else (r.x + r.y) * .5; var i := int(x)
			# Stationsschild, von beiden Seiten lesbar
			var c := Vector3(x + 4.6, 129.0, z + .02); b.box(c, Vector3(3.5, .62, .08), Color(.16, .15, .15)); b.box(c, Vector3(3.36, .5, .1), WHT)
			for s: float in [-1.0, 1.0]: b.rod(c + Vector3(s * 1.5, .3, 0), c + Vector3(s * 1.5, .95, 0), .02, DKG, 5); b.lathe(c + Vector3(s * 1.75, 0, 0), [Vector2(0, -.36), Vector2(.09, -.2), Vector2(.09, .2), Vector2(0, .36)], Color(.16, .15, .15), 6)
			for f: float in [0.0, PI]: _txt(n, _at(c, f), Vector3(0, 0, .06), "BADEN-BADEN", .3, DKG, 90, 700)
			# Wegweiser blau
			var w := Vector3(x - 4.4, 129.15, z); b.box(w, Vector3(2.3, .42, .12), BLAU); b.rod(w + Vector3(0, .2, 0), w + Vector3(0, .85, 0), .03, DKG, 5)
			for f: float in [0.0, PI]: _txt(n, _at(w, f), Vector3(0, 0, .07), ["Gleis 1", "Gleis 2   3", "Gleis 4   5", "Gleis 7"][q] + "    Ausgang", .2, Color.WHITE, 60)
			if q == 0 and absf(x - 20) < 1: _txt(n, _at(w + Vector3(0, 0, .0), PI), Vector3(0, -.5, .07), "Reisezentrum", .16, Color.WHITE, 40)
			bk.append(_at(Vector3(x + .6, BST, z + .9 if q else -17.4 if x < 0 or x > 76 else z + 3.0), 0.0 if i % 2 else PI)); bk.append(_at(Vector3(x + 3.0, BST, z - .9 if q else z + 3.0), PI))
			vi.append(_at(Vector3(x - 1.9, BST, z), PI / 2 if q else 0.0)); mk.append(_at(Vector3(x + 2.0, BST, z + (.0 if q else .7)), 0))
	# Anzeiger und Uhr
	for q: Array in [[0, -8.0], [0, 30.0], [1, 6.0], [2, 6.0], [3, 6.0], [1, 70.0], [2, 70.0]]:
		var a: int = q[0]; var x: float = q[1]; var r := _bf_r(a, x); var z := r.x + 2.6 if a == 0 else (r.x + r.y) * .5
		for s: float in ([-1.0] if a == 0 or a == 3 else [-1.0, 1.0]):
			var X := _at(Vector3(x, 129.2, z + s * .9), 0.0 if s > 0 else PI); b.xf = X; b.box(Vector3.ZERO, Vector3(2.6, .85, .18), BLAU); b.box(Vector3(0, 0, .1), Vector3(2.44, .7, .02), Color(.02, .05, .20), "emit"); b.rod(Vector3(-.9, .4, 0), Vector3(-.9, .95, 0), .03, DKG, 5); b.rod(Vector3(.9, .4, 0), Vector3(.9, .95, 0), .03, DKG, 5)
			var gn := str([1, 0, 0, 7][a]) if a in [0, 3] else str(a * 2 + (0 if s > 0 else 1)); _txt(n, X, Vector3(-1.0, .1, .12), gn, .4, Color.WHITE, 60); _txt(n, X, Vector3(.2, .18, .12), ["RE 2  Karlsruhe Hbf", "ICE  Basel SBB", "S 71  Achern", "S 7  Forbach"][a], .16, Color.WHITE, 45); _txt(n, X, Vector3(.2, -.1, .12), ["über Rastatt", "über Freiburg (Brsg) Hbf", "über Bühl (Baden)", "über Rastatt"][a], .11, Color(.85, .9, 1), 45)
			b.xf = Transform3D()
	for q: Array in [[0, 24.0], [1, -4.0], [2, -4.0]]:
		var a: int = q[0]; var x: float = q[1]; var r := _bf_r(a, x); var z := r.x + 1.9 if a == 0 else (r.x + r.y) * .5
		for f: float in [PI / 2, -PI / 2]: t.xf = _at(Vector3(x, 129.35, z), f); _uhr(t, 0, 0, .06, .36); t.xf = Transform3D()
		b.rod(Vector3(x, 129.7, z), Vector3(x, 130.4, z), .03, DKG, 5)
	# Holzschild "Ausgang zu den Bussen"
	var A := _at(Vector3(-5.0, 129.1, -16.9), PI); b.xf = A; b.box(Vector3.ZERO, Vector3(2.5, .75, .08), Color(.30, .22, .17)); b.box(Vector3(0, 0, .03), Vector3(2.36, .62, .06), Color(.90, .86, .76)); b.xf = Transform3D(); _txt(n, A, Vector3(0, .12, .07), "AUSGANG", .3, DKG, 70, 700); _txt(n, A, Vector3(0, -.16, .07), "ZU DEN BUSSEN", .19, DKG, 60)
	b.rod(Vector3(-5.9, 129.4, -16.9), Vector3(-5.9, 131.2, -16.9), .02, DKG, 5); b.rod(Vector3(-4.1, 129.4, -16.9), Vector3(-4.1, 131.2, -16.9), .02, DKG, 5)
	_add(n, t, 90, false)
	# Baenke mit Drahtgitter, Vitrinen, Muelleimer
	var m := MB.new()
	for i in 4: m.box(Vector3(-.9 + i * .6, .45, 0), Vector3(.52, .04, .44), Color(.48, .17, .14)); m.box(Vector3(-.9 + i * .6, .74, -.23), Vector3(.52, .46, .04), Color(.48, .17, .14))
	m.box(Vector3(0, .38, 0), Vector3(2.4, .07, .07), STL); m.box(Vector3(-.8, .2, 0), Vector3(.07, .38, .4), STL); m.box(Vector3(.8, .2, 0), Vector3(.07, .38, .4), STL); _mm(n, m, bk, 90)
	m = MB.new()
	for i in 2: var u := -.75 + i * 1.5; m.box(Vector3(u, 1.25, 0), Vector3(1.3, 1.9, .12), Color(.55, .57, .6)); m.box(Vector3(u, 1.3, .065), Vector3(1.16, 1.7, .01), [Color(.95, .88, .35), Color(.88, .9, .92)][i], "std"); m.box(Vector3(u, 1.3, -.065), Vector3(1.16, 1.7, .01), [Color(.16, .34, .58), Color(.72, .2, .3)][i], "std")
	for i in 3: m.box(Vector3(-1.5 + i * 1.5, 1.2, 0), Vector3(.08, 2.4, .08), STL)
	_mm(n, m, vi, 110); m = MB.new(); m.cyl(Vector3.ZERO, .2, .85, STL.darkened(.15), 10); m.cyl(Vector3(0, .85, 0), .22, .06, DKG, 10); _mm(n, m, mk, 70)
	# Fahrkartenautomaten und Entwerter
	for x: float in [-11.0, -12.3]: b.box(Vector3(x, BST + .95, -17.6), Vector3(.95, 1.9, .7), Color(.80, .06, .08)); b.box(Vector3(x, BST + 1.35, -17.96), Vector3(.6, .5, .02), Color(.10, .22, .42), "emit"); b.box(Vector3(x, BST + .75, -17.96), Vector3(.7, .3, .02), DKG); k.box(Vector3(x, BST + .95, -17.6), Vector3(.95, 1.9, .7), DKG)
	for q in 4: var r := _bf_r(q, -14.0); var z := r.x + 3.0 if q == 0 else (r.x + r.y) * .5; b.box(Vector3(-14, BST + .6, z), Vector3(.28, 1.2, .22), Color(.93, .78, .10))
	# Treppen zur Unterfuehrung: Bruestung aus rotem Sandstein, Stufen, blaue Wand
	for q in [1, 2, 3]:
		for f: float in [-1.0, 1.0]:
			var x := -16.0 if f < 0 else 12.0; var r := _bf_r(q, x); var z := (r.x + r.y) * .5; var X := _at(Vector3(x, BST, z), 0.0 if f > 0 else PI); b.xf = X; k.xf = X; var rs := Color(.66, .40, .33)
			for s: float in [-1.0, 1.0]: b.box(Vector3(3.5, .5, s * 1.25), Vector3(7.2, 1.0, .22), rs, "stone"); b.box(Vector3(3.5, 1.04, s * 1.25), Vector3(7.3, .1, .32), rs.lightened(.15), "stone"); b.rod(Vector3(.1, .95, s * 1.02), Vector3(7, .95, s * 1.02), .025, STL, 6, "metal"); k.box(Vector3(3.5, .55, s * 1.25), Vector3(7.2, 1.1, .22), rs)
			b.box(Vector3(7.0, .5, 0), Vector3(.22, 1.0, 2.7), rs, "stone"); k.box(Vector3(0, .55, 0), Vector3(.2, 1.1, 2.5), rs); k.box(Vector3(7.0, .55, 0), Vector3(.2, 1.1, 2.5), rs)
			b.quad(Vector3(0, .02, 1.14), Vector3(6.9, .02, 1.14), Vector3(6.9, .02, -1.14), Vector3(0, .02, -1.14), Color(.03, .035, .045)) # dunkler Schacht
			for i in 5: b.box(Vector3(.2 + i * .34, .022 + .002 * i, 0), Vector3(.3, .02, 2.26), Color(.62, .60, .57).darkened(.13 * i), "stone", "d")
			b.xf = Transform3D(); k.xf = b.xf
	_add(n, b, 140); _koll(n, k)

# ---- Vorplatz und Busbahnhof
static func _hy(n: Node3D, x: float, z: float) -> float: var p := n.transform * Vector3(x, 0, z); return G.world.height(p.x, p.z)
static func _bf_vorplatz(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var gr := Color(.52, .55, .57)
	# Glasdach des Verbindungsgangs: Doppelstuetzen, gelochte Traeger, Lamellen
	for i in 6:
		var z := -12.0 + i * 6.2
		for x: float in [-14.9, -9.6]:
			for s: float in [-.16, .16]: b.box(Vector3(x + s, 128.2, z), Vector3(.13, 4.6, .16), gr, "metal", "d")
			k.box(Vector3(x, 127.8, z), Vector3(.5, 3.8, .2), gr)
		b.box(Vector3(-12.3, 130.55, z), Vector3(8.4, .3, .12), gr, "metal")
		for j in 9: t.lathe(Vector3(-15.8 + j * .86, 130.55, z + .061), [Vector2(.09, 0), Vector2(0, .001)], DKG, 8, "std", Basis(Vector3.RIGHT, PI / 2)); t.lathe(Vector3(-15.8 + j * .86, 130.55, z - .061), [Vector2(.09, 0), Vector2(0, .001)], DKG, 8, "std", Basis(Vector3.RIGHT, -PI / 2))
	for x: float in [-16.3, -14.9, -12.3, -9.6, -8.3]: b.box(Vector3(x, 130.78, 3.55), Vector3(.1, .18, 34.4), gr, "metal")
	b.box(Vector3(-12.3, 130.92, 3.55), Vector3(8.0, .03, 34.4), Color(.60, .70, .70), "glass")
	for i in 57: t.box(Vector3(-12.3, 130.98, -13.2 + i * .6), Vector3(8.1, .05, .09), gr.lightened(.1), "metal")
	# Fahrrad- und Busdach an den Gleisen, Bussteigdach, Dach vor dem Kiosk, Dach im Nordosten, Westdach
	for q: Array in [[-54.6, -17.1, -10.5, -4.9, 128.85, 6], [-45.4, -16.9, -1.9, 2.1, 129.75, 5], [-46.0, -16.5, 13.1, 17.0, 129.6, 5], [81.4, 87.3, -13.7, 2.7, 129.4, 2], [-64.4, -56.0, -11.1, -4.3, 128.8, 2]]:
		var x0: float = q[0]; var x1: float = q[1]; var z0: float = q[2]; var z1: float = q[3]; var y: float = q[4]; var m: int = q[5]; var cx := (x0 + x1) * .5; var cz := (z0 + z1) * .5; var L := x1 - x0; var D := z1 - z0
		b.box(Vector3(cx, y - .08, cz), Vector3(L, .1, D), Color(.58, .66, .66), "metal"); b.box(Vector3(cx, y - .1, z1), Vector3(L + .1, .24, .1), gr, "metal"); b.box(Vector3(cx, y - .1, z0), Vector3(L + .1, .24, .1), gr, "metal"); b.box(Vector3(x0, y - .1, cz), Vector3(.1, .24, D), gr, "metal"); b.box(Vector3(x1, y - .1, cz), Vector3(.1, .24, D), gr, "metal"); k.box(Vector3(cx, y - .08, cz), Vector3(L, .14, D), gr)
		for i in m:
			var x := x0 + 1.0 + (L - 2.0) * i / (m - 1)
			for f: float in ([.2, .8] if D > 5 or L < 7 else [.5]):
				var z := z0 + D * f; var g := _hy(n, x, z); b.box(Vector3(x, (g + y) * .5 - .15, z), Vector3(.14, y - g, .14), gr, "metal", "td"); k.box(Vector3(x, (g + y) * .5, z), Vector3(.2, y - g, .2), gr)
			b.box(Vector3(x, y - .24, cz), Vector3(.12, .2, D - .1), gr, "metal")
	# Fahrraeder unter dem Dach
	var F := []
	for i in 34:
		if i % 7 != 5: var x := -53.6 + i * .95; F.append(_at(Vector3(x, _hy(n, x, -8.6), -8.6), .12 * sin(i * 3.1)))
	var fr := MB.new(); var ra := Basis(Vector3.FORWARD, PI / 2)
	for z: float in [-.52, .52]: fr.torus(Vector3(0, .34, z), .32, .02, DKG, 14, "rubber", ra)
	for q: Array in [[0, .34, -.52, 0, .52, -.2], [0, .52, -.2, 0, .85, -.25], [0, .52, -.2, 0, .8, .36], [0, .8, .36, 0, .34, .52], [0, .3, -.02, 0, .8, .34], [0, .3, -.02, 0, .82, -.24], [0, .34, -.52, 0, .3, -.02], [-.26, .98, .32, .26, .98, .32], [0, .8, .36, 0, .98, .32]]: fr.rod(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), .017, Color(.25, .33, .5), 5, "paint")
	fr.box(Vector3(0, .9, -.26), Vector3(.13, .06, .26), DKG, "leather"); _mm(n, fr, F, 60)
	# Kiosk mit gewoelbtem Dach
	var y := _hy(n, -31, 16) - .1; b.box(Vector3(-31, y + .5, 19.6), Vector3(20.2, 1.0, 5.6), Color(.68, .67, .64), "stone"); b.box(Vector3(-31, y + 2.0, 19.9), Vector3(20.0, 2.1, 4.9), Color(.30, .33, .35), "metal"); k.box(Vector3(-31, y + 1.6, 19.6), Vector3(20.2, 3.2, 5.6), gr)
	for i in 8:
		var x := -39.7 + i * 2.5; b.box(Vector3(x, y + 1.72, 17.4), Vector3(2.2, 1.35, .06), Color(.20, .22, .22, .6), "west_gl"); b.box(Vector3(x + 1.24, y + 1.9, 17.3), Vector3(.1, 1.9, .12), gr, "metal")
		for j in 9: t.box(Vector3(x - .9 + .22 * j, y + 1.25 + .3 * (j % 3), 17.34), Vector3(.17, .24, .03), [Color(.8, .2, .15), Color(.9, .75, .2), Color(.2, .4, .7), Color(.85, .85, .85), Color(.3, .6, .3)][(i * 3 + j * 2) % 5])
	b.box(Vector3(-31, y + 2.62, 17.3), Vector3(20.2, .36, .1), Color(.12, .13, .14)); b.box(Vector3(-31, y + 1.06, 17.15), Vector3(20.2, .08, .5), STL, "metal"); var X := _at(Vector3(-31, 0, 17.2), PI)
	for q: Array in [[-28.4, "Getränke / Eis"], [-25.2, "Tabakbörse"], [-22.6, "Presse"], [-36.4, "Toni's Grill"]]: var x: float = q[0]; _txt(n, _at(Vector3(x, y + 2.62, 17.24), PI), Vector3.ZERO, q[1], .24, Color(.95, .95, .9), 60)
	for i in 8: # Dachbogen
		var a := PI * i / 8; var c := PI * (i + 1) / 8; var P := Vector3(-41.3, y + 3.0 + sin(a) * 1.15, 19.6 - cos(a) * 3.2); var Q := Vector3(-41.3, y + 3.0 + sin(c) * 1.15, 19.6 - cos(c) * 3.2); var dx := Vector3(20.6, 0, 0); b.quad(P + dx, P, Q, Q + dx, Color(.40, .45, .50), "metal"); b.tri(P, Vector3(-41.3, y + 3.0, 19.6), Q, Color(.38, .42, .46), "metal"); b.tri(Q + dx, Vector3(-20.7, y + 3.0, 19.6), P + dx, Color(.38, .42, .46), "metal")
	for q: Array in [[-25.0, "KIOSK AM BAHNHOF", Color(.88, .07, .08)], [-36.0, "TONI'S GRILL", Color(.12, .35, .18)]]: var x: float = q[0]; var c: Color = q[2]; b.box(Vector3(x, y + 3.95, 16.3), Vector3(4.6, .8, .12), c); _txt(n, _at(Vector3(x, y + 3.95, 16.22), PI), Vector3.ZERO, q[1], .42, Color.WHITE, 140, 800)
	# Haltestellenmasten
	for q: Array in [[-40.0, 3.6, "1"], [-20.0, 3.6, "2"], [-40.0, -3.4, "3"], [-22.0, 11.6, "4"]]:
		var x: float = q[0]; var z: float = q[1]; var g := _hy(n, x, z); b.rod(Vector3(x, g, z), Vector3(x, g + 3.1, z), .04, gr, 6, "metal"); t.box(Vector3(x, g + 2.2, z), Vector3(.5, .7, .06), WHT)
		for f: float in [-1.0, 1.0]:
			var B := Basis(Vector3.RIGHT, PI / 2 * f); t.lathe(Vector3(x, g + 3.0, z), [Vector2(.3, .02), Vector2(.24, .025), Vector2(0, .03)], Color(.98, .82, .05), 16, "std", B); t.lathe(Vector3(x, g + 3.0, z), [Vector2(.33, 0), Vector2(.3, .02)], Color(.03, .45, .2), 16, "std", B); var Y := _at(Vector3(x, g, z), 0.0 if f > 0 else PI); _txt(n, Y, Vector3(0, 3.0, .04), "H", .34, Color(.03, .45, .2), 60, 800); _txt(n, Y, Vector3(0, 2.35, .04), q[2], .3, DKG, 50); _txt(n, Y, Vector3(0, 2.02, .04), "Bahnhof", .1, DKG, 25)
	# Litfasssaeulen
	for q: Array in [[4.5, 9.5, Color(.88, .89, .90)], [-12.5, 24.5, Color(.86, .20, .50)]]:
		var x: float = q[0]; var z: float = q[1]; var c: Color = q[2]; var p := Vector3(x, _hy(n, x, z) - .1, z); b.cyl(p, .82, .55, Color(.55, .54, .51), 20, "stone"); b.cyl(p + Vector3(0, .55, 0), .74, 3.0, c, 20); b.lathe(p, [Vector2(.76, 3.5), Vector2(1.05, 3.6), Vector2(1.05, 3.7), Vector2(.6, 4.05), Vector2(.2, 4.3), Vector2(.2, 4.5), Vector2(0, 4.55)], Color(.22, .26, .30), 20, "metal"); b.ball(p + Vector3(0, 4.68, 0), .09, Color(.85, .66, .25), 8, "metal"); k.cyl(p, .82, 3.6, gr, 8)
	# Fahnenmasten: DB und Regenbogen
	for q in 2:
		var x := 15.5 + q * 3.6; var z := 6.5; var g := _hy(n, x, z); b.rod(Vector3(x, g, z), Vector3(x, g + 9.6, z), .06, WHT, 8, "metal", .04); b.ball(Vector3(x, g + 9.65, z), .09, STL, 8, "metal")
		for i in 8:
			for j in 6:
				var c := WHT if q == 0 else Color.from_hsv([.0, .08, .15, .36, .6, .78][5 - j], .85, .85); var a := Vector3(-.3 * i, .62 * j + .1 * sin(i * .8) - .09 * i, .22 * sin(i * 1.1 + q)); var e := Vector3(-.3 * (i + 1), .62 * j + .1 * sin((i + 1) * .8) - .09 * (i + 1), .22 * sin((i + 1) * 1.1 + q)); var o := Vector3(x, g + 5.7, z); t.quad(o + e, o + a, o + a + Vector3(0, .62, 0), o + e + Vector3(0, .62, 0), c, "two")
		if q == 0:
			for f: float in [0.0, PI]: _txt(n, _at(Vector3(x - 1.2, g + 7.3, z), f), Vector3(0, 0, .3), "DB", .8, Color(.87, .06, .08), 90, 800)
	# Pflanzkuebel, Steinkugeln, Baenke um die Baeume, Fahrradbuegel
	var pk := []; var kg := []; var po := MB.new(); po.lathe(Vector3.ZERO, [Vector2(.38, 0), Vector2(.42, .08), Vector2(.7, .55), Vector2(.76, .62), Vector2(.76, .72), Vector2(.66, .72), Vector2(.62, .6), Vector2(0, .6)], Color(.72, .68, .60), 14, "stone")
	for i in 9: var a := TAU * i / 9; po.ball(Vector3(cos(a) * .4, .72, sin(a) * .4), .2, Color(.20, .36, .14) if i % 3 else Color(.72, .60, .22), 5, "std", Vector3(1, .7, 1))
	for i in 9: var x := -4.0 + i * 5.2; var z := 11.2 + .5 * sin(i * 1.9); pk.append(_at(Vector3(x, _hy(n, x, z), z)))
	for i in 20: var x := -6.4 + i * 2.6; var z := 12.7 + .3 * sin(i * 1.3); kg.append(_at(Vector3(x, _hy(n, x, z) + .24, z)))
	var ku := MB.new(); ku.ball(Vector3.ZERO, .3, Color(.62, .60, .56), 12, "stone"); _mm(n, po, pk, 130); _mm(n, ku, kg, 110)
	for p: Transform3D in pk: k.cyl(p.origin, .7, .7, gr, 7)
	for q: Array in [[9.0, 8.4], [22.5, 9.0], [52.0, 10.5], [68.0, 10.0]]: # runde Baumbank
		var c := Vector3(q[0], _hy(n, q[0], q[1]), q[1])
		for i in 8: var X2 := Transform3D(Basis(Vector3.UP, TAU * i / 8), c); b.xf = X2; b.box(Vector3(0, .45, 1.15), Vector3(.92, .06, .42), Color(.16, .17, .19), "wood"); b.box(Vector3(0, .72, .92), Vector3(.72, .36, .05), Color(.16, .17, .19), "wood"); b.box(Vector3(.4, .22, 1.15), Vector3(.06, .44, .4), DKG, "metal"); b.xf = Transform3D()
	# Leuchten mit vier Fluegeln
	var L4 := []
	for q: Array in [[-2.0, 14.5], [14.0, 14.8], [30.0, 15.2], [46.0, 15.0], [62.0, 14.5], [78.0, 12.0], [-19.0, 9.5], [-50.0, 9.5]]: var x: float = q[0]; var z: float = q[1]; L4.append(_at(Vector3(x, _hy(n, x, z), z), .3 * x)); Sites.lamp(n, Vector3(x, _hy(n, x, z) + 5.2, z), 1.5, 12.0)
	var lm := MB.new(); lm.rod(Vector3.ZERO, Vector3(0, 6.0, 0), .075, Color(.30, .33, .35), 8, "metal", .05); lm.cyl(Vector3(0, 5.0, 0), .12, .35, Color(1, .95, .82), 10, "emit")
	for i in 4: var B := Basis(Vector3.UP, PI / 2 * i); var P := [B * Vector3(.08, 5.62, -.32), B * Vector3(.08, 5.62, .32), B * Vector3(1.0, 5.38, .55), B * Vector3(1.0, 5.38, -.55)]; lm.quad(P[0], P[1], P[2], P[3], Color(.34, .38, .42), "two"); lm.rod(Vector3(0, 5.55, 0), B * Vector3(.95, 5.42, 0), .025, DKG, 5)
	_mm(n, lm, L4, 260)
	# grosse Schirme des Cafes, Tische, gelber Briefkasten, Taxisaeule, Ladesaeule
	for x: float in [48.6, 52.6, 56.6]:
		var z := 3.6; var g := _hy(n, x, z); var P := Vector3(x, g + 3.0, z); b.rod(Vector3(x, g, z), P, .04, DKG, 6)
		for i in 4: var a := PI / 2 * i + PI / 4; var c := PI / 2 * (i + 1) + PI / 4; var u := Vector3(x + cos(a) * 2.5, g + 2.35, z + sin(a) * 2.5); var v := Vector3(x + cos(c) * 2.5, g + 2.35, z + sin(c) * 2.5); b.tri(P, v, u, Color(.36, .37, .37), "two"); b.quad(u, v, v - Vector3(0, .28, 0), u - Vector3(0, .28, 0), Color(.36, .37, .37), "two")
		_txt(n, _at(Vector3(x, g + 2.2, z + 1.8)), Vector3.ZERO, "COFFEE FELLOWS", .2, Color(.92, .92, .9), 60, 700)
		for s: float in [-1.0, 1.0]:
			var c := Vector3(x + s * .95, g, z + .2 * s); t.cyl(c + Vector3(0, .72, 0), .38, .03, Color(.45, .33, .22), 14, "wood"); t.rod(c, c + Vector3(0, .72, 0), .03, DKG, 6)
			for f: float in [-1.0, 1.0]: t.box(c + Vector3(0, .45, f * .68), Vector3(.42, .04, .42), Color(.40, .28, .18), "wood"); t.box(c + Vector3(0, .72, f * .88), Vector3(.42, .45, .04), Color(.40, .28, .18), "wood"); t.box(c + Vector3(-.18, .22, f * .68), Vector3(.03, .44, .38), DKG); t.box(c + Vector3(.18, .22, f * .68), Vector3(.03, .44, .38), DKG)
	var gb := _hy(n, 45.6, 2.2); b.box(Vector3(45.6, gb + .95, 2.2), Vector3(.5, .7, .4), Color(.97, .78, .05)); b.box(Vector3(45.6, gb + .3, 2.2), Vector3(.12, .6, .12), DKG); _txt(n, _at(Vector3(45.6, gb + 1.05, 2.41)), Vector3.ZERO, "Post", .16, DKG, 40)
	var gl := _hy(n, 66.0, 13.0); b.box(Vector3(66, gl + .9, 13), Vector3(.6, 1.8, .4), Color(.08, .42, .72)); _txt(n, _at(Vector3(66, gl + 1.45, 13.21)), Vector3.ZERO, "STADTWERKE", .09, Color.WHITE, 30); k.box(Vector3(66, gl + .9, 13), Vector3(.6, 1.8, .4), gr)
	var gt := _hy(n, 60.0, 9.6); b.rod(Vector3(60, gt, 9.6), Vector3(60, gt + 2.7, 9.6), .035, gr, 6, "metal"); t.box(Vector3(60, gt + 2.45, 9.6), Vector3(.5, .5, .04), Color(.05, .22, .55)); _txt(n, _at(Vector3(60, gt + 2.45, 9.63)), Vector3.ZERO, "TAXI", .17, Color.WHITE, 40, 800)
	# Schilder in den Fenstern: Reisezentrum, DEVK
	for q: Array in [[64.9, "DEVK"], [68.2, "DEVK"]]: var x: float = q[0]; b.box(Vector3(x, 128.9, -.29), Vector3(1.6, .5, .03), Color(.02, .48, .26)); _txt(n, Transform3D(Basis(), Vector3(x, 128.9, -.26)), Vector3.ZERO, "DEVK", .3, Color.WHITE, 60, 800)
	_txt(n, Transform3D(Basis(), Vector3(25.0, 130.0, -.28)), Vector3.ZERO, "Reisezentrum", .2, Color(.87, .06, .08), 50)
	_add(n, b, 260); _add(n, t, 110, false); _koll(n, k)

# ---- Vorplatz und Busbahnhof
static func _hy(n: Node3D, x: float, z: float) -> float: var p := n.transform * Vector3(x, 0, z); return G.world.height(p.x, p.z)
static func _bf_vorplatz(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var gr := Color(.52, .55, .57)
	# Glasdach des Verbindungsgangs: Doppelstuetzen, gelochte Traeger, Lamellen
	for i in 6:
		var z := -12.0 + i * 6.2
		for x: float in [-14.9, -9.6]:
			for s: float in [-.16, .16]: b.box(Vector3(x + s, 128.2, z), Vector3(.13, 4.6, .16), gr, "metal", "d")
			k.box(Vector3(x, 127.8, z), Vector3(.5, 3.8, .2), gr)
		b.box(Vector3(-12.3, 130.55, z), Vector3(8.4, .3, .12), gr, "metal")
		for j in 9: t.lathe(Vector3(-15.8 + j * .86, 130.55, z + .061), [Vector2(.09, 0), Vector2(0, .001)], DKG, 8, "std", Basis(Vector3.RIGHT, PI / 2)); t.lathe(Vector3(-15.8 + j * .86, 130.55, z - .061), [Vector2(.09, 0), Vector2(0, .001)], DKG, 8, "std", Basis(Vector3.RIGHT, -PI / 2))
	for x: float in [-16.3, -14.9, -12.3, -9.6, -8.3]: b.box(Vector3(x, 130.78, 3.55), Vector3(.1, .18, 34.4), gr, "metal")
	b.box(Vector3(-12.3, 130.92, 3.55), Vector3(8.0, .03, 34.4), Color(.60, .70, .70), "glass")
	for i in 57: t.box(Vector3(-12.3, 130.98, -13.2 + i * .6), Vector3(8.1, .05, .09), gr.lightened(.1), "metal")
	# Fahrrad- und Busdach an den Gleisen, Bussteigdach, Dach vor dem Kiosk, Dach im Nordosten, Westdach
	for q: Array in [[-54.6, -17.1, -10.5, -4.9, 128.85, 6], [-45.4, -16.9, -1.9, 2.1, 129.75, 5], [-46.0, -16.5, 13.1, 17.0, 129.6, 5], [81.4, 87.3, -13.7, 2.7, 129.4, 2], [-64.4, -56.0, -11.1, -4.3, 128.8, 2]]:
		var x0: float = q[0]; var x1: float = q[1]; var z0: float = q[2]; var z1: float = q[3]; var y: float = q[4]; var m: int = q[5]; var cx := (x0 + x1) * .5; var cz := (z0 + z1) * .5; var L := x1 - x0; var D := z1 - z0
		b.box(Vector3(cx, y - .08, cz), Vector3(L, .1, D), Color(.58, .66, .66), "metal"); b.box(Vector3(cx, y - .1, z1), Vector3(L + .1, .24, .1), gr, "metal"); b.box(Vector3(cx, y - .1, z0), Vector3(L + .1, .24, .1), gr, "metal"); b.box(Vector3(x0, y - .1, cz), Vector3(.1, .24, D), gr, "metal"); b.box(Vector3(x1, y - .1, cz), Vector3(.1, .24, D), gr, "metal"); k.box(Vector3(cx, y - .08, cz), Vector3(L, .14, D), gr)
		for i in m:
			var x := x0 + 1.0 + (L - 2.0) * i / (m - 1)
			for f: float in ([.2, .8] if D > 5 or L < 7 else [.5]):
				var z := z0 + D * f; var g := _hy(n, x, z); b.box(Vector3(x, (g + y) * .5 - .15, z), Vector3(.14, y - g, .14), gr, "metal", "td"); k.box(Vector3(x, (g + y) * .5, z), Vector3(.2, y - g, .2), gr)
			b.box(Vector3(x, y - .24, cz), Vector3(.12, .2, D - .1), gr, "metal")
	# Fahrraeder unter dem Dach
	var F := []
	for i in 34:
		if i % 7 != 5: var x := -53.6 + i * .95; F.append(_at(Vector3(x, _hy(n, x, -8.6), -8.6), .12 * sin(i * 3.1)))
	var fr := MB.new(); var ra := Basis(Vector3.FORWARD, PI / 2)
	for z: float in [-.52, .52]: fr.torus(Vector3(0, .34, z), .32, .02, DKG, 14, "rubber", ra)
	for q: Array in [[0, .34, -.52, 0, .52, -.2], [0, .52, -.2, 0, .85, -.25], [0, .52, -.2, 0, .8, .36], [0, .8, .36, 0, .34, .52], [0, .3, -.02, 0, .8, .34], [0, .3, -.02, 0, .82, -.24], [0, .34, -.52, 0, .3, -.02], [-.26, .98, .32, .26, .98, .32], [0, .8, .36, 0, .98, .32]]: fr.rod(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), .017, Color(.25, .33, .5), 5, "paint")
	fr.box(Vector3(0, .9, -.26), Vector3(.13, .06, .26), DKG, "leather"); _mm(n, fr, F, 60)
	# Kiosk mit gewoelbtem Dach
	var y := _hy(n, -31, 16) - .1; b.box(Vector3(-31, y + .5, 19.6), Vector3(20.2, 1.0, 5.6), Color(.68, .67, .64), "stone"); b.box(Vector3(-31, y + 2.0, 19.9), Vector3(20.0, 2.1, 4.9), Color(.30, .33, .35), "metal"); k.box(Vector3(-31, y + 1.6, 19.6), Vector3(20.2, 3.2, 5.6), gr)
	for i in 8:
		var x := -39.7 + i * 2.5; b.box(Vector3(x, y + 1.72, 17.4), Vector3(2.2, 1.35, .06), Color(.20, .22, .22, .6), "west_gl"); b.box(Vector3(x + 1.24, y + 1.9, 17.3), Vector3(.1, 1.9, .12), gr, "metal")
		for j in 9: t.box(Vector3(x - .9 + .22 * j, y + 1.25 + .3 * (j % 3), 17.34), Vector3(.17, .24, .03), [Color(.8, .2, .15), Color(.9, .75, .2), Color(.2, .4, .7), Color(.85, .85, .85), Color(.3, .6, .3)][(i * 3 + j * 2) % 5])
	b.box(Vector3(-31, y + 2.62, 17.3), Vector3(20.2, .36, .1), Color(.12, .13, .14)); b.box(Vector3(-31, y + 1.06, 17.15), Vector3(20.2, .08, .5), STL, "metal"); var X := _at(Vector3(-31, 0, 17.2), PI)
	for q: Array in [[-28.4, "Getränke / Eis"], [-25.2, "Tabakbörse"], [-22.6, "Presse"], [-36.4, "Toni's Grill"]]: var x: float = q[0]; _txt(n, _at(Vector3(x, y + 2.62, 17.24), PI), Vector3.ZERO, q[1], .24, Color(.95, .95, .9), 60)
	for i in 8: # Dachbogen
		var a := PI * i / 8; var c := PI * (i + 1) / 8; var P := Vector3(-41.3, y + 3.0 + sin(a) * 1.15, 19.6 - cos(a) * 3.2); var Q := Vector3(-41.3, y + 3.0 + sin(c) * 1.15, 19.6 - cos(c) * 3.2); var dx := Vector3(20.6, 0, 0); b.quad(P + dx, P, Q, Q + dx, Color(.40, .45, .50), "metal"); b.tri(P, Vector3(-41.3, y + 3.0, 19.6), Q, Color(.38, .42, .46), "metal"); b.tri(Q + dx, Vector3(-20.7, y + 3.0, 19.6), P + dx, Color(.38, .42, .46), "metal")
	for q: Array in [[-25.0, "KIOSK AM BAHNHOF", Color(.88, .07, .08)], [-36.0, "TONI'S GRILL", Color(.12, .35, .18)]]: var x: float = q[0]; var c: Color = q[2]; b.box(Vector3(x, y + 3.95, 16.3), Vector3(4.6, .8, .12), c); _txt(n, _at(Vector3(x, y + 3.95, 16.22), PI), Vector3.ZERO, q[1], .42, Color.WHITE, 140, 800)
	# Haltestellenmasten
	for q: Array in [[-40.0, 3.6, "1"], [-20.0, 3.6, "2"], [-40.0, -3.4, "3"], [-22.0, 11.6, "4"]]:
		var x: float = q[0]; var z: float = q[1]; var g := _hy(n, x, z); b.rod(Vector3(x, g, z), Vector3(x, g + 3.1, z), .04, gr, 6, "metal"); t.box(Vector3(x, g + 2.2, z), Vector3(.5, .7, .06), WHT)
		for f: float in [-1.0, 1.0]:
			var B := Basis(Vector3.RIGHT, PI / 2 * f); t.lathe(Vector3(x, g + 3.0, z), [Vector2(.3, .02), Vector2(.24, .025), Vector2(0, .03)], Color(.98, .82, .05), 16, "std", B); t.lathe(Vector3(x, g + 3.0, z), [Vector2(.33, 0), Vector2(.3, .02)], Color(.03, .45, .2), 16, "std", B); var Y := _at(Vector3(x, g, z), 0.0 if f > 0 else PI); _txt(n, Y, Vector3(0, 3.0, .04), "H", .34, Color(.03, .45, .2), 60, 800); _txt(n, Y, Vector3(0, 2.35, .04), q[2], .3, DKG, 50); _txt(n, Y, Vector3(0, 2.02, .04), "Bahnhof", .1, DKG, 25)
	# Litfasssaeulen
	for q: Array in [[4.5, 9.5, Color(.88, .89, .90)], [-12.5, 24.5, Color(.86, .20, .50)]]:
		var x: float = q[0]; var z: float = q[1]; var c: Color = q[2]; var p := Vector3(x, _hy(n, x, z) - .1, z); b.cyl(p, .82, .55, Color(.55, .54, .51), 20, "stone"); b.cyl(p + Vector3(0, .55, 0), .74, 3.0, c, 20); b.lathe(p, [Vector2(.76, 3.5), Vector2(1.05, 3.6), Vector2(1.05, 3.7), Vector2(.6, 4.05), Vector2(.2, 4.3), Vector2(.2, 4.5), Vector2(0, 4.55)], Color(.22, .26, .30), 20, "metal"); b.ball(p + Vector3(0, 4.68, 0), .09, Color(.85, .66, .25), 8, "metal"); k.cyl(p, .82, 3.6, gr, 8)
	# Fahnenmasten: DB und Regenbogen
	for q in 2:
		var x := 15.5 + q * 3.6; var z := 6.5; var g := _hy(n, x, z); b.rod(Vector3(x, g, z), Vector3(x, g + 9.6, z), .06, WHT, 8, "metal", .04); b.ball(Vector3(x, g + 9.65, z), .09, STL, 8, "metal")
		for i in 8:
			for j in 6:
				var c := WHT if q == 0 else Color.from_hsv([.0, .08, .15, .36, .6, .78][5 - j], .85, .85); var a := Vector3(-.3 * i, .62 * j + .1 * sin(i * .8) - .09 * i, .22 * sin(i * 1.1 + q)); var e := Vector3(-.3 * (i + 1), .62 * j + .1 * sin((i + 1) * .8) - .09 * (i + 1), .22 * sin((i + 1) * 1.1 + q)); var o := Vector3(x, g + 5.7, z); t.quad(o + e, o + a, o + a + Vector3(0, .62, 0), o + e + Vector3(0, .62, 0), c, "two")
		if q == 0:
			for f: float in [0.0, PI]: _txt(n, _at(Vector3(x - 1.2, g + 7.3, z), f), Vector3(0, 0, .3), "DB", .8, Color(.87, .06, .08), 90, 800)
	# Pflanzkuebel, Steinkugeln, Baenke um die Baeume, Fahrradbuegel
	var pk := []; var kg := []; var po := MB.new(); po.lathe(Vector3.ZERO, [Vector2(.38, 0), Vector2(.42, .08), Vector2(.7, .55), Vector2(.76, .62), Vector2(.76, .72), Vector2(.66, .72), Vector2(.62, .6), Vector2(0, .6)], Color(.72, .68, .60), 14, "stone")
	for i in 9: var a := TAU * i / 9; po.ball(Vector3(cos(a) * .4, .72, sin(a) * .4), .2, Color(.20, .36, .14) if i % 3 else Color(.72, .60, .22), 5, "std", Vector3(1, .7, 1))
	for i in 9: var x := -4.0 + i * 5.2; var z := 11.2 + .5 * sin(i * 1.9); pk.append(_at(Vector3(x, _hy(n, x, z), z)))
	for i in 20: var x := -6.4 + i * 2.6; var z := 12.7 + .3 * sin(i * 1.3); kg.append(_at(Vector3(x, _hy(n, x, z) + .24, z)))
	var ku := MB.new(); ku.ball(Vector3.ZERO, .3, Color(.62, .60, .56), 12, "stone"); _mm(n, po, pk, 130); _mm(n, ku, kg, 110)
	for p: Transform3D in pk: k.cyl(p.origin, .7, .7, gr, 7)
	for q: Array in [[9.0, 8.4], [22.5, 9.0], [52.0, 10.5], [68.0, 10.0]]: # runde Baumbank
		var c := Vector3(q[0], _hy(n, q[0], q[1]), q[1])
		for i in 8: var X2 := Transform3D(Basis(Vector3.UP, TAU * i / 8), c); b.xf = X2; b.box(Vector3(0, .45, 1.15), Vector3(.92, .06, .42), Color(.16, .17, .19), "wood"); b.box(Vector3(0, .72, .92), Vector3(.72, .36, .05), Color(.16, .17, .19), "wood"); b.box(Vector3(.4, .22, 1.15), Vector3(.06, .44, .4), DKG, "metal"); b.xf = Transform3D()
	# Leuchten mit vier Fluegeln
	var L4 := []
	for q: Array in [[-2.0, 14.5], [14.0, 14.8], [30.0, 15.2], [46.0, 15.0], [62.0, 14.5], [78.0, 12.0], [-19.0, 9.5], [-50.0, 9.5]]: var x: float = q[0]; var z: float = q[1]; L4.append(_at(Vector3(x, _hy(n, x, z), z), .3 * x)); Sites.lamp(n, Vector3(x, _hy(n, x, z) + 5.2, z), 1.5, 12.0)
	var lm := MB.new(); lm.rod(Vector3.ZERO, Vector3(0, 6.0, 0), .075, Color(.30, .33, .35), 8, "metal", .05); lm.cyl(Vector3(0, 5.0, 0), .12, .35, Color(1, .95, .82), 10, "emit")
	for i in 4: var B := Basis(Vector3.UP, PI / 2 * i); var P := [B * Vector3(.08, 5.62, -.32), B * Vector3(.08, 5.62, .32), B * Vector3(1.0, 5.38, .55), B * Vector3(1.0, 5.38, -.55)]; lm.quad(P[0], P[1], P[2], P[3], Color(.34, .38, .42), "two"); lm.rod(Vector3(0, 5.55, 0), B * Vector3(.95, 5.42, 0), .025, DKG, 5)
	_mm(n, lm, L4, 260)
	# grosse Schirme des Cafes, Tische, gelber Briefkasten, Taxisaeule, Ladesaeule
	for x: float in [48.6, 52.6, 56.6]:
		var z := 3.6; var g := _hy(n, x, z); var P := Vector3(x, g + 3.0, z); b.rod(Vector3(x, g, z), P, .04, DKG, 6)
		for i in 4: var a := PI / 2 * i + PI / 4; var c := PI / 2 * (i + 1) + PI / 4; var u := Vector3(x + cos(a) * 2.5, g + 2.35, z + sin(a) * 2.5); var v := Vector3(x + cos(c) * 2.5, g + 2.35, z + sin(c) * 2.5); b.tri(P, v, u, Color(.36, .37, .37), "two"); b.quad(u, v, v - Vector3(0, .28, 0), u - Vector3(0, .28, 0), Color(.36, .37, .37), "two")
		_txt(n, _at(Vector3(x, g + 2.2, z + 1.8)), Vector3.ZERO, "COFFEE FELLOWS", .2, Color(.92, .92, .9), 60, 700)
		for s: float in [-1.0, 1.0]:
			var c := Vector3(x + s * .95, g, z + .2 * s); t.cyl(c + Vector3(0, .72, 0), .38, .03, Color(.45, .33, .22), 14, "wood"); t.rod(c, c + Vector3(0, .72, 0), .03, DKG, 6)
			for f: float in [-1.0, 1.0]: t.box(c + Vector3(0, .45, f * .68), Vector3(.42, .04, .42), Color(.40, .28, .18), "wood"); t.box(c + Vector3(0, .72, f * .88), Vector3(.42, .45, .04), Color(.40, .28, .18), "wood"); t.box(c + Vector3(-.18, .22, f * .68), Vector3(.03, .44, .38), DKG); t.box(c + Vector3(.18, .22, f * .68), Vector3(.03, .44, .38), DKG)
	var gb := _hy(n, 45.6, 2.2); b.box(Vector3(45.6, gb + .95, 2.2), Vector3(.5, .7, .4), Color(.97, .78, .05)); b.box(Vector3(45.6, gb + .3, 2.2), Vector3(.12, .6, .12), DKG); _txt(n, _at(Vector3(45.6, gb + 1.05, 2.41)), Vector3.ZERO, "Post", .16, DKG, 40)
	var gl := _hy(n, 66.0, 13.0); b.box(Vector3(66, gl + .9, 13), Vector3(.6, 1.8, .4), Color(.08, .42, .72)); _txt(n, _at(Vector3(66, gl + 1.45, 13.21)), Vector3.ZERO, "STADTWERKE", .09, Color.WHITE, 30); k.box(Vector3(66, gl + .9, 13), Vector3(.6, 1.8, .4), gr)
	var gt := _hy(n, 60.0, 9.6); b.rod(Vector3(60, gt, 9.6), Vector3(60, gt + 2.7, 9.6), .035, gr, 6, "metal"); t.box(Vector3(60, gt + 2.45, 9.6), Vector3(.5, .5, .04), Color(.05, .22, .55)); _txt(n, _at(Vector3(60, gt + 2.45, 9.63)), Vector3.ZERO, "TAXI", .17, Color.WHITE, 40, 800)
	# Schilder in den Fenstern: Reisezentrum, DEVK
	for q: Array in [[64.9, "DEVK"], [68.2, "DEVK"]]: var x: float = q[0]; b.box(Vector3(x, 128.9, -.29), Vector3(1.6, .5, .03), Color(.02, .48, .26)); _txt(n, Transform3D(Basis(), Vector3(x, 128.9, -.26)), Vector3.ZERO, "DEVK", .3, Color.WHITE, 60, 800)
	_txt(n, Transform3D(Basis(), Vector3(25.0, 130.0, -.28)), Vector3.ZERO, "Reisezentrum", .2, Color(.87, .06, .08), 50)
	_add(n, b, 260); _add(n, t, 110, false); _koll(n, k)

# ---- Kirchen: gemeinsame Teile
const WS := Color(.12, .13, .15)
static func _kfen(b: MB, t: MB, o: Array, x: float, y: float, w: float, h: float, s: float, tc: Color, bw := .28, art := 1) -> void: o.append([x, y, w, h, s, .38, WS, art]); _gew(t, x, y, w, h, s, bw, .07, tc)
## Fensterrose auf der Wand: Ring, Glas, Masswerk
static func _rose(t: MB, x: float, y: float, r: float, tc: Color, k := 8) -> void:
	var ax := Basis(Vector3.RIGHT, PI / 2); t.lathe(Vector3(x, y, .02), [Vector2(r, 0), Vector2(0, .001)], Color(.12, .13, .16, .9), 20, "west_gl", ax); t.torus(Vector3(x, y, .04), r * 1.06, r * .12 + .04, tc, 22, "plaster", ax); t.torus(Vector3(x, y, .03), r * .3, .05, tc, 12, "plaster", ax)
	for i in k: var a := TAU * i / k; t.torus(Vector3(x + cos(a) * r * .66, y + sin(a) * r * .66, .03), r * .22, .045, tc, 10, "plaster", ax)
## schmaler Schlitz oder Lanzettfenster, aufgesetzt
static func _schlitz(t: MB, x: float, y: float, w: float, h: float, tc: Color) -> void: t.box(Vector3(x, y + h * .5, .02), Vector3(w + .28, h + .28, .05), tc, "plaster", "b"); _q(t, x - w * .5, y, x + w * .5, y + h, .05, Color(.05, .055, .065))
static func _eck(t: MB, x: float, y0: float, y1: float, w: float, tc: Color, pr := .05) -> void:
	var y := y0; var i := 0
	while y < y1 - .1: var h := minf(.42, y1 - y); t.box(Vector3(x, y + h * .5, pr * .5), Vector3(w * (1.25 if i % 2 else .85), h - .02, pr), tc, "plaster", "b"); y += .42; i += 1
## Turmhelm: unten quadratisch, dann achteckig bis zur Spitze
static func _helm(b: MB, c: Vector3, a: float, h1: float, r8: float, h2: float, col: Color, m := "std") -> void:
	var Q := []; var O := []
	for i in 4: var w := PI / 4 + PI / 2 * i; Q.append(c + Vector3(cos(w) * a * sqrt(2.0), 0, sin(w) * a * sqrt(2.0)))
	for i in 8: var w := PI / 8 + PI / 4 * i; O.append(c + Vector3(cos(w) * r8, h1, sin(w) * r8))
	for i in 4:
		var p: Vector3 = Q[i]; var q: Vector3 = Q[(i + 1) % 4]; var o0: Vector3 = O[i * 2]; var o1: Vector3 = O[(i * 2 + 1) % 8]; var o2: Vector3 = O[(i * 2 + 2) % 8]; b.tri(p, o0, o1, col.lightened(.03), m); b.quad(q, p, o1, o2, col, m)
	var S := c + Vector3(0, h2, 0); var k := 9
	for i in 8:
		var p: Vector3 = O[i]; var q: Vector3 = O[(i + 1) % 8]
		for j in k: var f := float(j) / k; var g := (j + 1.0) / k; b.quad(q.lerp(S, f), p.lerp(S, f), p.lerp(S, g), q.lerp(S, g), col.lightened(.05 if (i + j) % 2 else 0.0), m)
		b.rod(p, S, .05, col.darkened(.2), 4)
static func _kugelkreuz(b: MB, p: Vector3, h: float, c: Color) -> void: b.lathe(p, [Vector2(.22, 0), Vector2(.14, .3), Vector2(.34, .55), Vector2(.36, .8), Vector2(.14, 1.05), Vector2(0, 1.1)], c, 10, "metal"); _kreuz(b, p + Vector3(0, 1.0, 0), h, c, .07)
## vier Dachschraegen zwischen zwei Rechtecken um c (halbe Seiten)
static func _schraeg(b: MB, c: Vector3, ax: float, az: float, y0: float, bx: float, bz: float, y1: float, col: Color, m := "std") -> void:
	var S := [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)]
	for i in 4: var p: Vector2 = S[i]; var q: Vector2 = S[(i + 1) % 4]; b.quad(Vector3(c.x + p.x * ax, y0, c.z + p.y * az), Vector3(c.x + q.x * ax, y0, c.z + q.y * az), Vector3(c.x + q.x * bx, y1, c.z + q.y * bz), Vector3(c.x + p.x * bx, y1, c.z + p.y * bz), col, m)
## vier Dachschraegen zwischen zwei Rechtecken um c (halbe Seiten)
static func _schraeg(b: MB, c: Vector3, ax: float, az: float, y0: float, bx: float, bz: float, y1: float, col: Color, m := "std") -> void:
	var S := [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)]
	for i in 4: var p: Vector2 = S[i]; var q: Vector2 = S[(i + 1) % 4]; b.quad(Vector3(c.x + p.x * ax, y0, c.z + p.y * az), Vector3(c.x + q.x * ax, y0, c.z + q.y * az), Vector3(c.x + q.x * bx, y1, c.z + q.y * bz), Vector3(c.x + p.x * bx, y1, c.z + p.y * bz), col, m)
static func _viereck(x0: float, x1: float, z0: float, z1: float) -> Array: return [_sd(Vector2(x0, z1), Vector2(x1, z1)), _sd(Vector2(x1, z1), Vector2(x1, z0)), _sd(Vector2(x1, z0), Vector2(x0, z0)), _sd(Vector2(x0, z0), Vector2(x0, z1))]

# ---- St. Dionysius in Oos: rote Sandsteinbasilika, Turm mittig vor dem Schiff. x nach Osten, z nach Sueden
static func _dionys(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var rs := Color(.73, .51, .43); var gs := Color(.86, .77, .62); var g := 129.6; var y1 := 137.2; var y2 := 139.8; var y3 := 142.3
	for s: float in [-1.0, 1.0]: # Seitenschiffe und Obergaden
		var X := _sd(Vector2(0, 10.2), Vector2(32, 10.2)) if s > 0 else _sd(Vector2(32, -10.2), Vector2(0, -10.2)); b.xf = X; t.xf = X; var o := []; var L := [.5, 5.6, 10.8, 16.0, 21.3, 26.5, 31.5]
		for i in 6:
			var c: float = (L[i] + L[i + 1]) * .5
			if s > 0 and i > 3 and i < 6: _schlitz(t, c, 135.3, 1.0, 1.0, gs)
			else: _kfen(b, t, o, c, 132.6, 1.35, 3.5, .67, gs)
		for x: float in L: b.box(Vector3(x, (g + y1) * .5 - .3, .18), Vector3(.95, y1 - g + .4, .36), rs, "stone", "bd"); _eck(t, x - .3, g + 1.0, y1 - .7, .34, gs, .39); b.quad(Vector3(x - .5, y1 - .1, .5), Vector3(x + .5, y1 - .1, .5), Vector3(x + .5, y1 + .15, 0), Vector3(x - .5, y1 + .15, 0), SFR)
		_wand(b, 0, 32, g - 1.5, y1, o, rs, "stone"); b.box(Vector3(16, g + .2, .1), Vector3(32.2, 1.5, .2), rs.darkened(.12), "stone", "bd"); _kons(t, 0, 32, y1 - .55, .42, Vector3(.2, .3, .16), gs); _sims(b, 0, 32, y1 - .4, [[.16, .22], [.14, .4]], gs)
		b.xf = Transform3D()
		if s > 0: _dfl(b, Vector3(-.2, y1 - .1, 10.75), Vector3(32.2, y1 - .1, 10.75), Vector3(32.2, y2, 5.3), Vector3(-.2, y2, 5.3), SFR)
		else: _dfl(b, Vector3(32.2, y1 - .1, -10.75), Vector3(-.2, y1 - .1, -10.75), Vector3(-.2, y2, -5.3), Vector3(32.2, y2, -5.3), SFR)
		X = _sd(Vector2(7.6, 5.3), Vector2(32, 5.3)) if s > 0 else _sd(Vector2(32, -5.3), Vector2(7.6, -5.3)); b.xf = X; t.xf = X; o = []
		for i in 5: var c := 2.6 + i * 4.85; _kfen(b, t, o, c, 140.25, 1.5, 1.15, .75, gs, .24); t.box(Vector3(c + 2.42, 141.0, .06), Vector3(.5, 2.5, .12), rs.lightened(.05), "stone", "b")
		_wand(b, 0, 24.4, y2 - .6, y3, o, rs, "stone"); _kons(t, 0, 24.4, y3 - .5, .42, Vector3(.18, .26, .14), gs); _sims(b, 0, 24.4, y3 - .36, [[.14, .18], [.12, .34]], gs)
	b.xf = Transform3D(); t.xf = b.xf; _sattel(b, 7.5, 32.4, -5.95, 5.95, y3 - .05, 145.6, 0, SFR)
	# Westfront: Stirn der Seitenschiffe, Turmblock mit Portal und Rose
	var W := _sd(Vector2(0, -10.2), Vector2(0, 10.2)); b.xf = W; t.xf = W; var o := []; _kfen(b, t, o, 2.4, 132.4, 1.25, 3.7, .62, gs); _kfen(b, t, o, 18.0, 132.4, 1.25, 3.7, .62, gs)
	_wand(b, 0, 4.9, g - 1.5, y1, [o[0]], rs, "stone"); _wand(b, 15.5, 20.4, g - 1.5, y1, [o[1]], rs, "stone"); b.quad(Vector3(0, y1, 0), Vector3(4.9, y1, 0), Vector3(4.9, y2, 0), Vector3(0, y1 + .01, 0), rs, "stone"); b.quad(Vector3(15.5, y1, 0), Vector3(20.4, y1, 0), Vector3(20.4, y1 + .01, 0), Vector3(15.5, y2, 0), rs, "stone")
	_balken(b, Vector3(-.3, y1 + .1, -.2), Vector3(4.9, y2 + .15, -.2), .9, .22, KUP.darkened(.1), "metal"); _balken(b, Vector3(20.7, y1 + .1, -.2), Vector3(15.5, y2 + .15, -.2), .9, .22, KUP.darkened(.1), "metal")
	for x: float in [.45, 19.95]: b.box(Vector3(x, 133.2, .18), Vector3(.95, 7.8, .36), rs, "stone", "bd"); _eck(t, x, g + 1.0, y1 - .5, .5, gs, .4)
	b.box(Vector3(2.4, g + .2, .1), Vector3(4.8, 1.5, .2), rs.darkened(.12), "stone", "bd"); b.box(Vector3(18.0, g + .2, .1), Vector3(4.8, 1.5, .2), rs.darkened(.12), "stone", "bd")
	W = _sd(Vector2(-.55, -5.4), Vector2(-.55, 5.4)); b.xf = W; t.xf = W; _wand(b, 0, 10.8, g - 1.5, 146.0, [[5.4, g + .15, 2.5, 4.7, 1.25, .9, Color(.33, .22, .15), 3]], rs, "stone")
	for i in 3: _gew(t, 5.4, g + .15, 2.5 + i * .5, 4.7 + i * .25, 1.25 + i * .25, .25, .34 - i * .1, gs.darkened(.06 * (i % 2)))
	_rose(t, 5.4, 138.0, 1.25, gs); b.box(Vector3(2.3, g + .2, .12), Vector3(4.6, 1.5, .24), rs.darkened(.12), "stone", "bd"); b.box(Vector3(8.5, g + .2, .12), Vector3(4.6, 1.5, .24), rs.darkened(.12), "stone", "bd"); b.box(Vector3(5.4, g - .3, .8), Vector3(5, .8, 1.8), Color(.68, .60, .54), "stone")
	b.xf = Transform3D(); t.xf = b.xf
	for q: Transform3D in _viereck(-.55, 7.7, -5.4, 5.4): # Turmblock oben
		b.xf = q; t.xf = q; var L := 10.8 if absf(q.basis.x.z) > .5 else 8.25
		if L < 9 or q.basis.z.x > .5: _q(b, 0, g - 1.5 if L < 9 else y2 - 2.6, L, 146.0, 0, rs, "stone")
		for x: float in [.4, L - .4]: _eck(t, x, y2 + .3, 145.2, .7, gs)
		_kons(t, 0, L, 145.45, .42, Vector3(.2, .3, .16), gs); _sims(b, 0, L, 145.6, [[.16, .22], [.16, .4]], gs); t.box(Vector3(L * .5, 142.1, .07), Vector3(L, .26, .14), gs, "plaster", "b")
		for x: float in ([L * .28, L * .72] if L > 9 else [L * .5]): t.box(Vector3(x, 143.9, .03), Vector3(.24, 1.0, .06), gs, "plaster", "b"); t.box(Vector3(x, 144.0, .03), Vector3(.9, .24, .06), gs, "plaster", "b")
	b.xf = Transform3D(); t.xf = b.xf; var TC := Vector3(3.55, 0, 0); var A := 3.55
	_schraeg(b, TC, 4.5, 5.8, 145.95, A, A, 147.0, SFR)
	for q: Transform3D in _viereck(TC.x - A, TC.x + A, -A, A): # Schaft: zwei Stockwerke Schallarkaden, Uhr
		b.xf = q; t.xf = q; var L := A * 2; o = []; var M := A
		for f: float in [-.75, .75]: _kfen(b, t, o, M + f, 148.0, 1.05, 3.9, .52, gs, .2, 2); _kfen(b, t, o, M + f, 153.1, .85, 2.7, .42, gs, .2, 2)
		_wand(b, 0, L, 146.0, 159.0, o, rs, "stone")
		for y: Array in [[148.0, 3.3], [153.1, 2.2]]: var p: float = y[0]; var h: float = y[1]; t.cyl(Vector3(M, p, -.08), .13, h, gs, 8, "plaster"); t.box(Vector3(M, p + h + .08, -.05), Vector3(.42, .22, .4), gs, "plaster")
		for x: float in [.38, L - .38]: _eck(t, x, 147.0, 158.0, .66, gs)
		t.box(Vector3(M, 152.5, .08), Vector3(L + .16, .24, .16), gs, "plaster", "b"); t.box(Vector3(M, 147.3, .1), Vector3(L + .2, .3, .2), gs, "plaster", "b"); _uhr(t, M, 157.1, .05, .72, Color(.16, .17, .19)); t.torus(Vector3(M, 157.1, .08), .82, .09, gs, 20, "plaster", Basis(Vector3.RIGHT, PI / 2))
		for i in 12: var a := TAU * i / 12; t.box(Vector3(M + sin(a) * .6, 157.1 + cos(a) * .6, .12), Vector3(.05, .05, .02), Color(.9, .75, .35))
		_kons(t, 0, L, 158.45, .38, Vector3(.18, .32, .18), gs); _sims(b, 0, L, 158.65, [[.18, .26], [.18, .46]], gs)
	b.xf = Transform3D(); t.xf = b.xf; b.box(Vector3(3.55, 159.02, 0), Vector3(8.3, .1, 8.3), SFR.darkened(.2)); _helm(b, Vector3(3.55, 159.05, 0), 4.2, 1.9, 2.95, 12.3, SFR); _kugelkreuz(b, Vector3(3.55, 171.0, 0), 1.9, Color(.78, .62, .28))
	# Chor, Sakristei, verputzter Anbau
	var CP := [Vector2(32, 4.4), Vector2(35.4, 4.4), Vector2(38.0, 1.9), Vector2(38.0, -1.9), Vector2(35.4, -4.4), Vector2(32, -4.4)]
	for i in 5:
		var p: Vector2 = CP[i]; var q: Vector2 = CP[i + 1]; b.xf = _sd(p, q); t.xf = b.xf; var L := (q - p).length(); o = []; _kfen(b, t, o, L * .5, 133.4, 1.1, 4.0, .55, gs); _wand(b, 0, L, g - 1.5, 140.0, o, rs, "stone"); _kons(t, 0, L, 139.5, .42, Vector3(.2, .3, .16), gs); _sims(b, 0, L, 139.7, [[.14, .22], [.14, .4]], gs); b.box(Vector3(L * .5, g + .2, .1), Vector3(L + .1, 1.5, .2), rs.darkened(.12), "stone", "bd"); b.xf = Transform3D(); var cc := Vector2(32.6, 0); var u := p + (p - cc).normalized() * .5; var v := q + (q - cc).normalized() * .5; b.tri(Vector3(u.x, 139.95, u.y), Vector3(v.x, 139.95, v.y), Vector3(32.3, 143.4, 0), SFR)
	b.xf = _sd(Vector2(32, 5.3), Vector2(32, -5.3)); t.xf = b.xf; _q(b, 0, g - 1.5, 10.6, y3, 0, rs, "stone"); b.tri(Vector3(-.4, y3, 0), Vector3(11.0, y3, 0), Vector3(5.3, 145.45, 0), rs, "stone"); b.xf = _sd(Vector2(32, 10.2), Vector2(32, 5.3)); b.quad(Vector3(0, g - 1.5, 0), Vector3(4.9, g - 1.5, 0), Vector3(4.9, y2, 0), Vector3(0, y1, 0), rs, "stone"); b.xf = _sd(Vector2(32, -5.3), Vector2(32, -10.2)); b.quad(Vector3(0, g - 1.5, 0), Vector3(4.9, g - 1.5, 0), Vector3(4.9, y1, 0), Vector3(0, y2, 0), rs, "stone"); t.xf = Transform3D()
	for q: Transform3D in _viereck(24.0, 31.9, 10.1, 25.2):
		if q.basis.z.z < -.5: continue
		var L := 7.9 if absf(q.basis.x.x) > .5 else 15.1; b.xf = q; t.xf = q; o = []
		for i in int(L / 3.6): o.append([(i + .5) * L / int(L / 3.6), 130.9, 1.3, 1.5, 0.0, .2, WHT, 0])
		_wand(b, 0, L, g - 1.2, 133.6, o, Color(.90, .84, .68), "plaster")
	b.xf = Transform3D(); _walm(b, 23.3, 32.6, 10.0, 25.9, 133.7, 136.9, 27.9, 28.0, 17.8, SFR, Color(.35, .27, .2)); k.box(Vector3(27.9, 131.5, 17.6), Vector3(7.9, 4.6, 15.1), rs)
	k.box(Vector3(16, 134, 0), Vector3(32, 11.4, 20.4), rs); k.box(Vector3(20, 141, 0), Vector3(24.4, 4, 10.6), rs); k.box(Vector3(3.6, 144, 0), Vector3(8.2, 32, 10.8), rs); k.box(Vector3(35, 134, 0), Vector3(6, 12, 8), rs)
	_add(n, b, 800); _add(n, t, 260); _koll(n, k)

# ---- Kirchen: gemeinsame Teile
const WS := Color(.12, .13, .15)
static func _kfen(b: MB, t: MB, o: Array, x: float, y: float, w: float, h: float, s: float, tc: Color, bw := .28, art := 1) -> void: o.append([x, y, w, h, s, .38, WS, art]); _gew(t, x, y, w, h, s, bw, .07, tc)
## Fensterrose auf der Wand: Ring, Glas, Masswerk
static func _rose(t: MB, x: float, y: float, r: float, tc: Color, k := 8) -> void:
	var ax := Basis(Vector3.RIGHT, PI / 2); t.lathe(Vector3(x, y, .02), [Vector2(r, 0), Vector2(0, .001)], Color(.12, .13, .16, .9), 20, "west_gl", ax); t.torus(Vector3(x, y, .04), r * 1.06, r * .12 + .04, tc, 22, "plaster", ax); t.torus(Vector3(x, y, .03), r * .3, .05, tc, 12, "plaster", ax)
	for i in k: var a := TAU * i / k; t.torus(Vector3(x + cos(a) * r * .66, y + sin(a) * r * .66, .03), r * .22, .045, tc, 10, "plaster", ax)
## schmaler Schlitz oder Lanzettfenster, aufgesetzt
static func _schlitz(t: MB, x: float, y: float, w: float, h: float, tc: Color) -> void: t.box(Vector3(x, y + h * .5, .02), Vector3(w + .28, h + .28, .05), tc, "plaster", "b"); _q(t, x - w * .5, y, x + w * .5, y + h, .05, Color(.05, .055, .065))
static func _eck(t: MB, x: float, y0: float, y1: float, w: float, tc: Color, pr := .05) -> void:
	var y := y0; var i := 0
	while y < y1 - .1: var h := minf(.42, y1 - y); t.box(Vector3(x, y + h * .5, pr * .5), Vector3(w * (1.25 if i % 2 else .85), h - .02, pr), tc, "plaster", "b"); y += .42; i += 1
## Turmhelm: unten quadratisch, dann achteckig bis zur Spitze
static func _helm(b: MB, c: Vector3, a: float, h1: float, r8: float, h2: float, col: Color, m := "std") -> void:
	var Q := []; var O := []
	for i in 4: var w := PI / 4 + PI / 2 * i; Q.append(c + Vector3(cos(w) * a * sqrt(2.0), 0, sin(w) * a * sqrt(2.0)))
	for i in 8: var w := PI / 8 + PI / 4 * i; O.append(c + Vector3(cos(w) * r8, h1, sin(w) * r8))
	for i in 4:
		var p: Vector3 = Q[i]; var q: Vector3 = Q[(i + 1) % 4]; var o0: Vector3 = O[i * 2]; var o1: Vector3 = O[(i * 2 + 1) % 8]; var o2: Vector3 = O[(i * 2 + 2) % 8]; b.tri(p, o0, o1, col.lightened(.03), m); b.quad(q, p, o1, o2, col, m)
	var S := c + Vector3(0, h2, 0); var k := 9
	for i in 8:
		var p: Vector3 = O[i]; var q: Vector3 = O[(i + 1) % 8]
		for j in k: var f := float(j) / k; var g := (j + 1.0) / k; b.quad(q.lerp(S, f), p.lerp(S, f), p.lerp(S, g), q.lerp(S, g), col.lightened(.05 if (i + j) % 2 else 0.0), m)
		b.rod(p, S, .05, col.darkened(.2), 4)
static func _kugelkreuz(b: MB, p: Vector3, h: float, c: Color) -> void: b.lathe(p, [Vector2(.22, 0), Vector2(.14, .3), Vector2(.34, .55), Vector2(.36, .8), Vector2(.14, 1.05), Vector2(0, 1.1)], c, 10, "metal"); _kreuz(b, p + Vector3(0, 1.0, 0), h, c, .07)
static func _viereck(x0: float, x1: float, z0: float, z1: float) -> Array: return [_sd(Vector2(x0, z1), Vector2(x1, z1)), _sd(Vector2(x1, z1), Vector2(x1, z0)), _sd(Vector2(x1, z0), Vector2(x0, z0)), _sd(Vector2(x0, z0), Vector2(x0, z1))]

# ---- St. Dionysius in Oos: rote Sandsteinbasilika, Turm mittig vor dem Schiff. x nach Osten, z nach Sueden
static func _dionys(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var rs := Color(.73, .51, .43); var gs := Color(.86, .77, .62); var g := 129.6; var y1 := 137.2; var y2 := 139.8; var y3 := 142.3
	for s: float in [-1.0, 1.0]: # Seitenschiffe und Obergaden
		var X := _sd(Vector2(0, 10.2), Vector2(32, 10.2)) if s > 0 else _sd(Vector2(32, -10.2), Vector2(0, -10.2)); b.xf = X; t.xf = X; var o := []; var L := [.5, 5.6, 10.8, 16.0, 21.3, 26.5, 31.5]
		for i in 6:
			var c: float = (L[i] + L[i + 1]) * .5
			if s > 0 and i > 3 and i < 6: _schlitz(t, c, 135.3, 1.0, 1.0, gs)
			else: _kfen(b, t, o, c, 132.6, 1.35, 3.5, .67, gs)
		for x: float in L: b.box(Vector3(x, (g + y1) * .5 - .3, .18), Vector3(.95, y1 - g + .4, .36), rs, "stone", "bd"); _eck(t, x - .3, g + 1.0, y1 - .7, .34, gs, .39); b.quad(Vector3(x - .5, y1 - .1, .5), Vector3(x + .5, y1 - .1, .5), Vector3(x + .5, y1 + .15, 0), Vector3(x - .5, y1 + .15, 0), SFR)
		_wand(b, 0, 32, g - 1.5, y1, o, rs, "stone"); b.box(Vector3(16, g + .2, .1), Vector3(32.2, 1.5, .2), rs.darkened(.12), "stone", "bd"); _kons(t, 0, 32, y1 - .55, .42, Vector3(.2, .3, .16), gs); _sims(b, 0, 32, y1 - .4, [[.16, .22], [.14, .4]], gs)
		b.xf = Transform3D()
		if s > 0: _dfl(b, Vector3(-.2, y1 - .1, 10.75), Vector3(32.2, y1 - .1, 10.75), Vector3(32.2, y2, 5.3), Vector3(-.2, y2, 5.3), SFR)
		else: _dfl(b, Vector3(32.2, y1 - .1, -10.75), Vector3(-.2, y1 - .1, -10.75), Vector3(-.2, y2, -5.3), Vector3(32.2, y2, -5.3), SFR)
		X = _sd(Vector2(7.6, 5.3), Vector2(32, 5.3)) if s > 0 else _sd(Vector2(32, -5.3), Vector2(7.6, -5.3)); b.xf = X; t.xf = X; o = []
		for i in 5: var c := 2.6 + i * 4.85; _kfen(b, t, o, c, 140.25, 1.5, 1.15, .75, gs, .24); t.box(Vector3(c + 2.42, 141.0, .06), Vector3(.5, 2.5, .12), rs.lightened(.05), "stone", "b")
		_wand(b, 0, 24.4, y2 - .6, y3, o, rs, "stone"); _kons(t, 0, 24.4, y3 - .5, .42, Vector3(.18, .26, .14), gs); _sims(b, 0, 24.4, y3 - .36, [[.14, .18], [.12, .34]], gs)
	b.xf = Transform3D(); t.xf = b.xf; _sattel(b, 7.5, 32.4, -5.95, 5.95, y3 - .05, 145.6, 0, SFR)
	# Westfront: Stirn der Seitenschiffe, Turmblock mit Portal und Rose
	var W := _sd(Vector2(0, -10.2), Vector2(0, 10.2)); b.xf = W; t.xf = W; var o := []; _kfen(b, t, o, 2.4, 132.4, 1.25, 3.7, .62, gs); _kfen(b, t, o, 18.0, 132.4, 1.25, 3.7, .62, gs)
	_wand(b, 0, 4.9, g - 1.5, y1, [o[0]], rs, "stone"); _wand(b, 15.5, 20.4, g - 1.5, y1, [o[1]], rs, "stone"); b.quad(Vector3(0, y1, 0), Vector3(4.9, y1, 0), Vector3(4.9, y2, 0), Vector3(0, y1 + .01, 0), rs, "stone"); b.quad(Vector3(15.5, y1, 0), Vector3(20.4, y1, 0), Vector3(20.4, y1 + .01, 0), Vector3(15.5, y2, 0), rs, "stone")
	_balken(b, Vector3(-.3, y1 + .1, -.2), Vector3(4.9, y2 + .15, -.2), .9, .22, KUP.darkened(.1), "metal"); _balken(b, Vector3(20.7, y1 + .1, -.2), Vector3(15.5, y2 + .15, -.2), .9, .22, KUP.darkened(.1), "metal")
	for x: float in [.45, 19.95]: b.box(Vector3(x, 133.2, .18), Vector3(.95, 7.8, .36), rs, "stone", "bd"); _eck(t, x, g + 1.0, y1 - .5, .5, gs, .4)
	b.box(Vector3(2.4, g + .2, .1), Vector3(4.8, 1.5, .2), rs.darkened(.12), "stone", "bd"); b.box(Vector3(18.0, g + .2, .1), Vector3(4.8, 1.5, .2), rs.darkened(.12), "stone", "bd")
	W = _sd(Vector2(-.55, -5.4), Vector2(-.55, 5.4)); b.xf = W; t.xf = W; _wand(b, 0, 10.8, g - 1.5, 146.0, [[5.4, g + .15, 2.5, 4.7, 1.25, .9, Color(.33, .22, .15), 3]], rs, "stone")
	for i in 3: _gew(t, 5.4, g + .15, 2.5 + i * .5, 4.7 + i * .25, 1.25 + i * .25, .25, .34 - i * .1, gs.darkened(.06 * (i % 2)))
	_rose(t, 5.4, 138.0, 1.25, gs); b.box(Vector3(2.3, g + .2, .12), Vector3(4.6, 1.5, .24), rs.darkened(.12), "stone", "bd"); b.box(Vector3(8.5, g + .2, .12), Vector3(4.6, 1.5, .24), rs.darkened(.12), "stone", "bd"); b.box(Vector3(5.4, g - .3, .8), Vector3(5, .8, 1.8), Color(.68, .60, .54), "stone")
	b.xf = Transform3D(); t.xf = b.xf
	for q: Transform3D in _viereck(-.55, 7.7, -5.4, 5.4): # Turmblock oben
		b.xf = q; t.xf = q; var L := 10.8 if absf(q.basis.x.z) > .5 else 8.25
		if L < 9 or q.basis.z.x > .5: _q(b, 0, g - 1.5 if L < 9 else y2 - 2.6, L, 146.0, 0, rs, "stone")
		for x: float in [.4, L - .4]: _eck(t, x, y2 + .3, 145.2, .7, gs)
		_kons(t, 0, L, 145.45, .42, Vector3(.2, .3, .16), gs); _sims(b, 0, L, 145.6, [[.16, .22], [.16, .4]], gs); t.box(Vector3(L * .5, 142.1, .07), Vector3(L, .26, .14), gs, "plaster", "b")
		for x: float in ([L * .28, L * .72] if L > 9 else [L * .5]): t.box(Vector3(x, 143.9, .03), Vector3(.24, 1.0, .06), gs, "plaster", "b"); t.box(Vector3(x, 144.0, .03), Vector3(.9, .24, .06), gs, "plaster", "b")
	b.xf = Transform3D(); t.xf = b.xf; var TC := Vector3(3.55, 0, 0); var A := 3.55
	_schraeg(b, TC, 4.5, 5.8, 145.95, A, A, 147.0, SFR)
	for q: Transform3D in _viereck(TC.x - A, TC.x + A, -A, A): # Schaft: zwei Stockwerke Schallarkaden, Uhr
		b.xf = q; t.xf = q; var L := A * 2; o = []; var M := A
		for f: float in [-.75, .75]: _kfen(b, t, o, M + f, 148.0, 1.05, 3.9, .52, gs, .2, 2); _kfen(b, t, o, M + f, 153.1, .85, 2.7, .42, gs, .2, 2)
		_wand(b, 0, L, 146.0, 159.0, o, rs, "stone")
		for y: Array in [[148.0, 3.3], [153.1, 2.2]]: var p: float = y[0]; var h: float = y[1]; t.cyl(Vector3(M, p, -.08), .13, h, gs, 8, "plaster"); t.box(Vector3(M, p + h + .08, -.05), Vector3(.42, .22, .4), gs, "plaster")
		for x: float in [.38, L - .38]: _eck(t, x, 147.0, 158.0, .66, gs)
		t.box(Vector3(M, 152.5, .08), Vector3(L + .16, .24, .16), gs, "plaster", "b"); t.box(Vector3(M, 147.3, .1), Vector3(L + .2, .3, .2), gs, "plaster", "b"); _uhr(t, M, 157.1, .05, .72, Color(.16, .17, .19)); t.torus(Vector3(M, 157.1, .08), .82, .09, gs, 20, "plaster", Basis(Vector3.RIGHT, PI / 2))
		for i in 12: var a := TAU * i / 12; t.box(Vector3(M + sin(a) * .6, 157.1 + cos(a) * .6, .12), Vector3(.05, .05, .02), Color(.9, .75, .35))
		_kons(t, 0, L, 158.45, .38, Vector3(.18, .32, .18), gs); _sims(b, 0, L, 158.65, [[.18, .26], [.18, .46]], gs)
	b.xf = Transform3D(); t.xf = b.xf; b.box(Vector3(3.55, 159.02, 0), Vector3(8.3, .1, 8.3), SFR.darkened(.2)); _helm(b, Vector3(3.55, 159.05, 0), 4.2, 1.9, 2.95, 12.3, SFR); _kugelkreuz(b, Vector3(3.55, 171.0, 0), 1.9, Color(.78, .62, .28))
	# Chor, Sakristei, verputzter Anbau
	var CP := [Vector2(32, 4.4), Vector2(35.4, 4.4), Vector2(38.0, 1.9), Vector2(38.0, -1.9), Vector2(35.4, -4.4), Vector2(32, -4.4)]
	for i in 5:
		var p: Vector2 = CP[i]; var q: Vector2 = CP[i + 1]; b.xf = _sd(p, q); t.xf = b.xf; var L := (q - p).length(); o = []; _kfen(b, t, o, L * .5, 133.4, 1.1, 4.0, .55, gs); _wand(b, 0, L, g - 1.5, 140.0, o, rs, "stone"); _kons(t, 0, L, 139.5, .42, Vector3(.2, .3, .16), gs); _sims(b, 0, L, 139.7, [[.14, .22], [.14, .4]], gs); b.box(Vector3(L * .5, g + .2, .1), Vector3(L + .1, 1.5, .2), rs.darkened(.12), "stone", "bd"); b.xf = Transform3D(); var cc := Vector2(32.6, 0); var u := p + (p - cc).normalized() * .5; var v := q + (q - cc).normalized() * .5; b.tri(Vector3(u.x, 139.95, u.y), Vector3(v.x, 139.95, v.y), Vector3(32.3, 143.4, 0), SFR)
	b.xf = _sd(Vector2(32, 5.3), Vector2(32, -5.3)); t.xf = b.xf; _q(b, 0, g - 1.5, 10.6, y3, 0, rs, "stone"); b.tri(Vector3(-.4, y3, 0), Vector3(11.0, y3, 0), Vector3(5.3, 145.45, 0), rs, "stone"); b.xf = _sd(Vector2(32, 10.2), Vector2(32, 5.3)); b.quad(Vector3(0, g - 1.5, 0), Vector3(4.9, g - 1.5, 0), Vector3(4.9, y2, 0), Vector3(0, y1, 0), rs, "stone"); b.xf = _sd(Vector2(32, -5.3), Vector2(32, -10.2)); b.quad(Vector3(0, g - 1.5, 0), Vector3(4.9, g - 1.5, 0), Vector3(4.9, y1, 0), Vector3(0, y2, 0), rs, "stone"); t.xf = Transform3D()
	for q: Transform3D in _viereck(24.0, 31.9, 10.1, 25.2):
		if q.basis.z.z < -.5: continue
		var L := 7.9 if absf(q.basis.x.x) > .5 else 15.1; b.xf = q; t.xf = q; o = []
		for i in int(L / 3.6): o.append([(i + .5) * L / int(L / 3.6), 130.9, 1.3, 1.5, 0.0, .2, WHT, 0])
		_wand(b, 0, L, g - 1.2, 133.6, o, Color(.90, .84, .68), "plaster")
	b.xf = Transform3D(); _walm(b, 23.3, 32.6, 10.0, 25.9, 133.7, 136.9, 27.9, 28.0, 17.8, SFR, Color(.35, .27, .2)); k.box(Vector3(27.9, 131.5, 17.6), Vector3(7.9, 4.6, 15.1), rs)
	k.box(Vector3(16, 134, 0), Vector3(32, 11.4, 20.4), rs); k.box(Vector3(20, 141, 0), Vector3(24.4, 4, 10.6), rs); k.box(Vector3(3.6, 144, 0), Vector3(8.2, 32, 10.8), rs); k.box(Vector3(35, 134, 0), Vector3(6, 12, 8), rs)
	_add(n, b, 800); _add(n, t, 260); _koll(n, k)

# ---- St. Bernhard in der Weststadt (1914): Kuppelbau aus hellem Muschelkalk. x vom Platz in die Tiefe, z nach rechts, Achse CB
const CB := 1.8
static func _bern(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var g := 153.65; var hl := MUS.lightened(.12); var br := Color(.38, .24, .19)
	# Vorbau: drei Tore, Figurenarkaden, Mosaik
	var F := _sd(Vector2(-1.4, CB - 5.3), Vector2(-1.4, CB + 5.3)); b.xf = F; t.xf = F; var o := []; var c := 5.3
	for f: float in [-3.1, 0.0, 3.1]:
		o.append([c + f, g, 2.15, 4.5, 1.07, .8, Color(.17, .12, .09), 3]); _gew(t, c + f, g, 2.15, 4.5, 1.07, .28, .06, hl); t.box(Vector3(c + f, g + 3.38, -.68), Vector3(2.15, .14, .2), hl, "stone"); t.lathe(Vector3(c + f, g + 3.75, -.74), [Vector2(.34, 0), Vector2(.26, .1), Vector2(0, .16)], hl, 10, "stone", Basis(Vector3.RIGHT, PI / 2))
	_wand(b, 0, 10.6, g - 1.5, 160.2, o, MUS, "stone"); _sims(b, 0, 10.6, 160.1, [[.16, .16], [.12, .28]], hl, "stone"); o = []
	for f: float in [-1.0, 1.0]:
		for r in 2:
			for i in 3: o.append([c + f * (2.72 + i * 1.02), 160.75 + r * 3.35, .84, 2.85, .42, .5, MUS, 7])
	o.append([c, 160.7, 3.5, 7.6, 1.75, .55, MUS, 7]); _wand(b, 0, 10.6, 160.2, 169.2, o, MUS, "stone"); _gew(t, c, 160.7, 3.5, 7.6, 1.75, .3, .09, hl, "plaster", false, 14)
	for q: Array in o:
		var x: float = q[0]; var y: float = q[1]
		if absf(x - c) < .1: continue
		_q(b, x - .42, y, x + .42, y + 2.9, -.49, br, "plaster"); _figur(t, Vector3(x, y + .3, -.24), 2.05, hl, "stone", 6); t.box(Vector3(x, y + .15, -.22), Vector3(.5, .3, .4), hl, "stone"); t.lathe(Vector3(x, y + 2.18, -.38), [Vector2(.22, 0), Vector2(0, .01)], Color(.85, .68, .3), 10, "std", Basis(Vector3.RIGHT, PI / 2)); _gew(t, x, y, .84, 2.85, .42, .08, .05, hl)
		for s: float in [-.5, .5]: t.cyl(Vector3(x + s, y, .03), .08, 2.35, hl, 7, "stone")
	_mosaik(n, b, t, F, c, 160.7)
	b.tri(Vector3(0, 169.2, 0), Vector3(10.6, 169.2, 0), Vector3(c, 173.0, 0), MUS, "stone"); b.quad(Vector3(-.35, 168.6, .02), Vector3(0, 168.6, .02), Vector3(0, 169.3, .02), Vector3(-.35, 169.1, .02), hl, "stone")
	for s: float in [-1.0, 1.0]: _balken(b, Vector3(c + s * 5.75, 169.05, -.2), Vector3(c, 173.25, -.2), .9, .3, hl, "stone"); b.box(Vector3(c + s * 5.4, 168.8, -.1), Vector3(.7, .6, .9), hl, "stone"); t.torus(Vector3(c + s * 2.0, 170.6, .02), .3, .07, hl, 12, "plaster", Basis(Vector3.RIGHT, PI / 2)); t.lathe(Vector3(c + s * 2.0, 170.6, .01), [Vector2(.3, 0), Vector2(0, .01)], DKG, 12, "std", Basis(Vector3.RIGHT, PI / 2)); t.rod(Vector3(c + s * 2.0, 170.6, 0), Vector3(c + s * 2.0, 170.75, .7), .03, WHT, 5)
	b.box(Vector3(c, 173.4, -.1), Vector3(.7, .7, .8), hl, "stone")
	for i in 2: _q(t, c - 2.3 + i * .3, 168.9, c - 2.0 + i * .3, 170.45, .45, [Color(.95, .82, .1), WHT][i], "two")
	for i in 6: _q(t, c + 1.7 + i * .1, 168.8, c + 1.8 + i * .1, 170.45, .45, Color.from_hsv([.0, .08, .15, .36, .6, .78][i], .85, .85), "two")
	b.xf = Transform3D(); t.xf = b.xf
	for q: Array in [[Vector2(-1.4, CB + 5.3), Vector2(12, CB + 5.3)], [Vector2(12, CB - 5.3), Vector2(-1.4, CB - 5.3)]]: b.xf = _sd(q[0], q[1]); _q(b, 0, g - 1.5, 13.4, 169.2, 0, MUS, "stone")
	b.xf = Transform3D(); _sattel(b, -1.1, 12.5, CB - 5.7, CB + 5.7, 169.1, 173.1, CB, KUP, .9)
	# Schraege Fluegel neben dem Vorbau
	for s: float in [-1.0, 1.0]:
		var X := _sd(Vector2(.4, -10), Vector2(.4, CB - 5.3)) if s < 0 else _sd(Vector2(.4, CB + 5.3), Vector2(.4, 13.6)); b.xf = X; t.xf = X; var L := 6.5; _q(b, 0, g - 1.5, L, 160.4, 0, MUS, "stone"); var hi := L if s < 0 else 0.0; var lo := 0.0 if s < 0 else L
		b.tri(Vector3(0, 160.4, 0), Vector3(L, 160.4, 0), Vector3(hi, 164.8, 0), MUS, "stone"); _balken(b, Vector3(lo + s * .3, 160.4, -.2), Vector3(hi, 164.95, -.2), .8, .28, hl, "stone"); b.box(Vector3(L * .5, 160.0, .08), Vector3(L, .2, .16), hl, "stone", "b")
		for i in 2: _schlitz(t, L * .5 + (i - .5) * 1.9, 160.6, .28, 1.35, hl); _schlitz(t, L * .5 + (i - .5) * 1.5, g + 2.6, .5, 1.9, hl)
		b.xf = Transform3D(); t.xf = b.xf; var zo := -10.0 if s < 0 else 13.6; var zi := CB + s * 5.3
		if s < 0: b.xf = _sd(Vector2(9, zo), Vector2(.4, zo))
		else: b.xf = _sd(Vector2(.4, zo), Vector2(9, zo))
		_q(b, 0, g - 3.5, 8.6, 160.4, 0, MUS, "stone"); b.xf = Transform3D()
		if s > 0: _dfl(b, Vector3(.2, 160.35, zo + .3), Vector3(9.5, 160.35, zo + .3), Vector3(9.5, 164.8, zi), Vector3(.2, 164.8, zi), KUP, .9)
		else: _dfl(b, Vector3(9.5, 160.35, zo - .3), Vector3(.2, 160.35, zo - .3), Vector3(.2, 164.8, zi), Vector3(9.5, 164.8, zi), KUP, .9)
	k.box(Vector3(4, 160, CB), Vector3(10.8, 18, 10.6), MUS); k.box(Vector3(4.7, 157, CB), Vector3(8.6, 8, 23.6), MUS)
	# Umgang (Zwoelfeck), Tambour mit Bogenfenstern, Kuppel
	var C := Vector3(21, 0, CB); var N := 12
	for i in N:
		var a := TAU * (i - .5) / N; var e := TAU * (i + .5) / N; var R := 15.0 / cos(PI / N); var r := 11.0 / cos(PI / N)
		var p := Vector2(C.x + cos(e) * R, C.z + sin(e) * R); var q := Vector2(C.x + cos(a) * R, C.z + sin(a) * R); var X := _sd(p, q); var L := (q - p).length(); b.xf = X; t.xf = X; o = []
		_kfen(b, t, o, L * .5, g + 2.0, 2.3, 4.2, 1.15, hl, .3); _wand(b, 0, L, g - 4.0, 160.6, o, MUS, "stone"); _sims(b, 0, L, 160.35, [[.16, .18], [.14, .34]], hl, "stone"); b.box(Vector3(0, 157, .1), Vector3(.9, 7.2, .5), hl, "stone", "bd"); b.box(Vector3(L * .5, g - .4, .12), Vector3(L + .1, 2.2, .24), MUS.darkened(.12), "stone", "bd"); b.xf = Transform3D(); var pr := Vector2(C.x + cos(e) * r, C.z + sin(e) * r); var qr := Vector2(C.x + cos(a) * r, C.z + sin(a) * r)
		_dfl(b, Vector3(p.x, 160.65, p.y), Vector3(q.x, 160.65, q.y), Vector3(qr.x, 163.6, qr.y), Vector3(pr.x, 163.6, pr.y), KUP, .9)
		X = _sd(pr, qr); L = (qr - pr).length(); b.xf = X; t.xf = X; o = []; _kfen(b, t, o, L * .5, 163.9, 3.1, 5.0, 1.55, hl, .34); _wand(b, 0, L, 163, 171.9, o, MUS, "stone"); b.box(Vector3(0, 167.0, .2), Vector3(1.25, 7.6, .9), MUS.lightened(.05), "stone", "bd"); b.box(Vector3(0, 170.9, .1), Vector3(1.4, .3, 1.1), hl, "stone")
		for j in 3: t.box(Vector3(L * .5 + (j - 1) * .78, 165.4, -.3), Vector3(.12, 3.2, .12), WS)
		t.box(Vector3(L * .5, 166.95, -.3), Vector3(3.0, .14, .12), WS); _sims(b, 0, L, 169.65, [[.16, .16]], hl, "stone"); _sims(b, 0, L, 171.55, [[.2, .24], [.18, .5]], hl, "stone")
		for j in 6: _q(t, L * (j + .5) / 6 - .16, 170.2, L * (j + .5) / 6 + .16, 171.1, .015, Color(.07, .07, .08))
		b.xf = Transform3D(); t.xf = b.xf
	var pf := [Vector2(11.5, 171.9), Vector2(11.35, 172.1)]
	for i in 13: var a := PI / 2 * i / 13.0; pf.append(Vector2(11.05 * cos(a), 172.15 + 7.2 * sin(a)))
	b.lathe(C, pf, KUP, 40, "metal")
	for i in 32:
		var w := TAU * i / 32; var v := Vector3(cos(w), 0, sin(w))
		for j in 6: var a := PI / 2 * j / 7.0; var e := PI / 2 * (j + 1) / 7.0; t.rod(C + v * 11.08 * cos(a) + Vector3(0, 172.17 + 7.2 * sin(a), 0), C + v * 11.08 * cos(e) + Vector3(0, 172.17 + 7.2 * sin(e), 0), .055, KUP.darkened(.12), 4, "metal")
	b.lathe(C, [Vector2(3.6, 178.5), Vector2(3.6, 179.2), Vector2(3.1, 179.3), Vector2(3.1, 179.5)], KUP, 24, "metal"); b.lathe(C, [Vector2(2.75, 179.3), Vector2(2.75, 180.9)], Color(.10, .12, .13, .3), 24, "west_gl"); b.lathe(C, [Vector2(3.05, 180.8), Vector2(3.35, 180.9), Vector2(3.35, 181.1), Vector2(1.8, 181.6), Vector2(.3, 181.9), Vector2(0, 181.95)], KUP, 24, "metal")
	for i in 16: var w := TAU * i / 16; b.box(C + Vector3(cos(w) * 2.9, 180.1, sin(w) * 2.9), Vector3(.2, 1.6, .2), KUP.lightened(.08), "metal")
	_kreuz(b, C + Vector3(0, 181.9, 0), 1.7, KUP, .1); k.cyl(C + Vector3(0, 150, 0), 15.2, 10.6, MUS, 12); k.cyl(C + Vector3(0, 160, 0), 11.4, 12, MUS, 12); k.ball(C + Vector3(0, 172, 0), 11.2, MUS, 12, "std", Vector3(1, .65, 1))
	_bern_turm(b, t, k)
	# Chor mit runder Apsis, Seitenapsis, Sakristei
	for q: Array in [[Vector2(33, 7.0), Vector2(47, 7.0)], [Vector2(47, -3.4), Vector2(33, -3.4)]]: b.xf = _sd(q[0], q[1]); t.xf = b.xf; o = []; _kfen(b, t, o, 8.0, 157.5, 1.6, 4.4, .8, hl); _wand(b, 0, 14, g - 2, 164.6, o, MUS, "stone"); _sims(b, 0, 14, 164.3, [[.16, .16], [.14, .34]], hl, "stone")
	b.xf = Transform3D(); t.xf = b.xf; _sattel(b, 31, 47.2, -4.0, 7.6, 164.6, 168.3, CB, KUP, .9); b.xf = _sd(Vector2(47, 7.0), Vector2(47, -3.4)); _q(b, 0, 160, 10.4, 164.6, 0, MUS, "stone"); b.tri(Vector3(-.4, 164.6, 0), Vector3(10.8, 164.6, 0), Vector3(5.2, 168.2, 0), MUS, "stone"); b.xf = Transform3D()
	for q: Array in [[47.0, CB, 4.6, 163.0], [44.0, 10.0, 2.6, 159.0], [11.0, -10.0, 1.9, 158.0], [11.0, 13.6, 1.9, 158.0]]:
		var c0 := Vector3(q[0], 0, q[1]); var r: float = q[2]; var y: float = q[3]; b.lathe(c0, [Vector2(r + .15, g - 3), Vector2(r + .15, g + .6), Vector2(r, g + .7), Vector2(r, y)], MUS, 20, "stone"); b.lathe(c0, [Vector2(r, y - .3), Vector2(r + .3, y - .1), Vector2(r + .3, y + .1), Vector2(0, y + r * .55)], KUP, 20, "metal"); k.cyl(c0 + Vector3(0, 150, 0), r, y - 150, MUS, 8)
	for q: Transform3D in _viereck(30.7, 39.9, 8.0, 19.2):
		b.xf = q; t.xf = q; var L := 9.2 if absf(q.basis.x.x) > .5 else 11.2; o = []
		for i in 3: o.append([(i + .5) * L / 3, g + 1.6, 1.0, 2.2, 0.0, .3, WS, 0]); _gew(t, (i + .5) * L / 3, g + 1.6, 1.0, 2.2, 0, .18, .07, hl)
		_wand(b, 0, L, g - 3, 159.4, o, MUS, "stone"); _sims(b, 0, L, 159.2, [[.14, .14], [.12, .3]], hl, "stone")
	b.xf = Transform3D(); t.xf = b.xf; _walm(b, 30.3, 40.3, 7.6, 19.6, 159.5, 161.8, 35.2, 35.4, 13.6, KUP, hl, .9); k.box(Vector3(35.3, 155.5, 13.6), Vector3(9.2, 8.6, 11.2), MUS); k.box(Vector3(40, 158, CB), Vector3(14, 13.6, 10.4), MUS)
	_add(n, b, 900); _add(n, t, 300); _koll(n, k)
## Christus in der Mandorla auf rotbraunem Grund
static func _mosaik(n: Node3D, b: MB, t: MB, X: Transform3D, c: float, y: float) -> void:
	var z := -.51; _q(b, c - 1.75, y, c + 1.75, y + 5.85, z, Color(.45, .27, .20), "plaster"); var m := Vector2(c, y + 4.1)
	for i in 10: var a := PI * i / 10; var e := PI * (i + 1) / 10; b.tri(Vector3(c, y + 5.85, z), Vector3(c + cos(a) * 1.75, y + 5.85 + sin(a) * 1.75, z), Vector3(c + cos(e) * 1.75, y + 5.85 + sin(e) * 1.75, z), Color(.50, .30, .22), "plaster")
	for q: Array in [[1.28, 2.95, Color(.80, .66, .34), .01], [1.16, 2.80, Color(.80, .76, .62), .02], [1.02, 2.6, Color(.70, .66, .52), .03]]: # Mandorla: zwei Kreisboegen
		var w: float = q[0]; var h: float = q[1]; var co: Color = q[2]; var d: float = q[3]; var P := []
		for i in 9: var f := float(i) / 8; P.append(Vector2(w * (1.0 - pow(absf(f * 2 - 1), 1.7)), h * (f * 2 - 1)))
		for i in 8: var p: Vector2 = P[i]; var r: Vector2 = P[i + 1]; t.quad(Vector3(m.x - p.x, m.y + p.y, z + d), Vector3(m.x + p.x, m.y + p.y, z + d), Vector3(m.x + r.x, m.y + r.y, z + d), Vector3(m.x - r.x, m.y + r.y, z + d), co)
	_christus(t, m, z + .04)
	_txt(n, X, Vector3(c, y + .62, z + .05), "ICH BIN", .26, Color(.86, .74, .45), 60); _txt(n, X, Vector3(c, y + .28, z + .05), "DER ANFANG UND DAS ENDE", .2, Color(.86, .74, .45), 60); t.box(Vector3(c, y - .06, -.2), Vector3(3.9, .16, .7), Color(.74, .72, .66), "stone")
static func _christus(t: MB, m: Vector2, z: float) -> void:
	var ax := Basis(Vector3.RIGHT, PI / 2); var gw := Color(.88, .86, .80); var ln := Color(.50, .46, .40)
	t.quad(Vector3(m.x - .62, m.y - 1.7, z), Vector3(m.x + .62, m.y - 1.7, z), Vector3(m.x + .52, m.y - .4, z), Vector3(m.x - .52, m.y - .4, z), gw); t.quad(Vector3(m.x - .5, m.y - .4, z), Vector3(m.x + .5, m.y - .4, z), Vector3(m.x + .3, m.y + .95, z), Vector3(m.x - .3, m.y + .95, z), gw)
	for i in 5: t.box(Vector3(m.x - .42 + i * .21, m.y - 1.0, z + .005), Vector3(.03, 1.2, .01), ln); t.box(Vector3(m.x - .28 + i * .14, m.y + .2, z + .005), Vector3(.025, .9, .01), ln)
	t.lathe(Vector3(m.x, m.y + 1.3, z), [Vector2(.48, 0), Vector2(0, .004)], Color(.86, .68, .28), 16, "std", ax); t.lathe(Vector3(m.x, m.y + 1.25, z + .01), [Vector2(.24, 0), Vector2(0, .01)], Color(.82, .64, .50), 12, "std", ax); t.torus(Vector3(m.x, m.y + 1.3, z), .27, .05, Color(.36, .22, .14), 14, "std", ax, TAU)
	t.box(Vector3(m.x + .62, m.y + .25, z + .01), Vector3(.5, .62, .03), Color(.92, .90, .84)); t.box(Vector3(m.x + .62, m.y + .25, z + .03), Vector3(.36, .06, .01), ln); t.rod(Vector3(m.x - .32, m.y + .6, z), Vector3(m.x - .72, m.y + .95, z), .08, gw, 6); t.ball(Vector3(m.x - .76, m.y + 1.0, z), .1, Color(.82, .64, .50), 7)
static func _bern_turm(b: MB, t: MB, k: MB) -> void:
	var hl := MUS.lightened(.1); var C := Vector3(39.75, 0, -6.5)
	for q: Transform3D in _viereck(35.65, 43.85, -10.45, -2.55):
		b.xf = q; t.xf = q; var L := 8.2 if absf(q.basis.x.x) > .5 else 7.9; var o := []; var M := L * .5
		for i in 5: o.append([M + (i - 2) * .98, 181.6, .74, 8.6, .37, .7, KUP.darkened(.45), 2]); _gew(t, M + (i - 2) * .98, 181.6, .74, 8.6, .37, .09, .05, hl)
		_wand(b, 0, L, 149.5, 180.0, [], MUS.darkened(.06), "stone"); _wand(b, .12, L - .12, 180.0, 192.0, o, MUS, "stone"); _sims(b, 0, L, 179.8, [[.2, .12], [.2, .22]], hl, "stone"); b.box(Vector3(M, 151.5, .15), Vector3(L + .3, 5, .3), MUS.darkened(.14), "stone", "bd")
		for y: float in [159.0, 165.0, 171.0]: _schlitz(t, M, y, .3, 1.5, hl)
		_uhr(t, M, 176.6, .02, 1.45, Color(.30, .38, .36))
		for i in 12: var a := TAU * i / 12; t.box(Vector3(M + sin(a) * 1.22, 176.6 + cos(a) * 1.22, .1), Vector3(.1, .1, .02), Color(.86, .72, .36))
		t.rod(Vector3(M, 176.6, .14), Vector3(M + .75, 177.2, .14), .05, Color(.86, .72, .36), 5); t.rod(Vector3(M, 176.6, .14), Vector3(M - .4, 177.5, .14), .06, Color(.86, .72, .36), 5)
		_sims(b, 0, L, 191.6, [[.2, .14], [.2, .3], [.18, .5]], hl, "stone"); b.box(Vector3(M, 192.35, .3), Vector3(L + .9, .3, .25), hl, "stone"); b.box(Vector3(M, 193.35, .3), Vector3(L + .9, .2, .3), hl, "stone")
		for i in 12: t.lathe(Vector3(.1 + i * (L - .2) / 11, 192.5, .3), [Vector2(.1, 0), Vector2(.14, .25), Vector2(.07, .5), Vector2(.12, .78)], hl, 6, "stone")
		b.box(Vector3(M, 194.0, -.75), Vector3(L - 1.4, 3.6, .3), MUS, "stone")
		for i in 3: t.box(Vector3(M + (i - 1) * 1.6, 194.6, -.58), Vector3(.8, .8, .06), MUS.darkened(.2), "stone")
		b.xf = Transform3D(); t.xf = b.xf
	for x: float in [-4.35, 4.35]:
		for z: float in [-4.2, 4.2]: b.box(C + Vector3(x, 193.0, z), Vector3(.8, 1.4, .8), hl, "stone"); _figur(b, C + Vector3(x, 193.7, z), 1.5, hl)
	b.box(C + Vector3(0, 195.85, 0), Vector3(7.5, .3, 7.2), hl, "stone"); _schraeg(b, C, 3.85, 3.7, 196.0, .45, .45, 198.4, KUP, "metal"); b.box(C + Vector3(0, 198.7, 0), Vector3(.95, .7, .95), KUP, "metal"); _figur(b, C + Vector3(0, 199.0, 0), 3.4, KUP, "metal", 10); k.box(C + Vector3(0, 174, 0), Vector3(8.4, 48, 8.1), MUS)
	for a: float in [-1.0, 1.0]: b.rod(C + Vector3(0, 201.3, .45 * a), C + Vector3(.35, 200.5, .55 * a), .12, KUP, 6, "metal")
## Freitreppe, Rundbastionen mit Pergola, Heiligensaeulen
static func _bern_vor(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var st := Color(.50, .48, .45); var bt := Color(.80, .78, .72); var z0 := CB - 4.7; var z1 := CB + 4.7
	for i in 22: var x := -20.8 + i * .42; b.box(Vector3(x + .5, 150.12 + i * .16, CB), Vector3(1.0, .16, z1 - z0 + 2.6), st if i % 2 else st.lightened(.05), "stone", "bd"); b.box(Vector3(x + .04, 150.17 + i * .16, CB), Vector3(.1, .05, z1 - z0 + 2.6), st.lightened(.16), "stone", "d")
	b.box(Vector3(-6.5, 153.3, CB), Vector3(10.4, .84, 9.6), Color(.62, .60, .55), "tile"); k.box(Vector3(-6.5, 153.3, CB), Vector3(10.4, .84, 9.6), st); k.quad(Vector3(-21.2, 150.0, z1 + 1.3), Vector3(-11.6, 153.7, z1 + 1.3), Vector3(-11.6, 153.7, z0 - 1.3), Vector3(-21.2, 150.0, z0 - 1.3), st)
	for f: float in [-.12, .12]: # weisses Gelaender in der Mitte
		b.rod(Vector3(-20.8, 151.15, CB + f), Vector3(-11.6, 154.62, CB + f), .035, WHT, 8, "metal")
	for i in 7: var x := -20.6 + i * 1.5; b.rod(Vector3(x, 150.0 + (x + 20.8) * .37, CB), Vector3(x, 151.15 + (x + 20.8) * .377, CB), .035, WHT, 7, "metal")
	for s: float in [-1.0, 1.0]:
		var c := Vector3(-13.2, 0, CB + s * 9.35); var yb := 149.3; b.lathe(c, [Vector2(5.0, yb), Vector2(4.9, 151), Vector2(4.85, 154.6), Vector2(5.0, 154.7), Vector2(5.0, 154.95), Vector2(4.5, 154.95), Vector2(4.5, 154.1), Vector2(0, 154.1)], bt, 36, "plaster"); k.cyl(c + Vector3(0, yb, 0), 4.95, 154.9 - yb, bt, 16)
		for i in 9:
			var a := PI * .5 + PI * 2 * (i / 9.0); var v := Vector3(cos(a), 0, sin(a)); var X := Transform3D(Basis(Vector3(-v.z, 0, v.x), Vector3.UP, v), c); b.xf = X; b.box(Vector3(0, 155.5, 5.05), Vector3(.42, 4.6, .38), bt.lightened(.05), "plaster"); b.box(Vector3(0, 153.2, 5.0), Vector3(.52, .3, .5), bt, "plaster"); b.ball(Vector3(0, 158.35, 5.0), .27, bt.lightened(.05), 10, "plaster"); t.box(Vector3(0, 153.4, 4.92 if i % 2 else 4.86), Vector3(.02, .02, .02), bt)
			var w := a + PI / 9; b.xf = Transform3D(Basis(Vector3(-sin(w), 0, cos(w)), Vector3.UP, Vector3(cos(w), 0, sin(w))), c); t.xf = b.xf; t.box(Vector3(0, 153.9, 4.88), Vector3(.4, .7, .06), DKG); t.box(Vector3(0, 153.9, 4.9), Vector3(.06, .7, .06), bt); b.xf = Transform3D(); t.xf = b.xf
		b.lathe(c, [Vector2(4.78, 157.75), Vector2(5.2, 157.75), Vector2(5.2, 158.1), Vector2(4.78, 158.1), Vector2(4.78, 157.75)], bt.lightened(.05), 36, "plaster")
		# Saeule mit Heiligem
		b.lathe(c, [Vector2(.85, 154.1), Vector2(.85, 154.7), Vector2(.7, 154.8), Vector2(.72, 155.0), Vector2(.52, 155.2), Vector2(.5, 157), Vector2(.42, 161.2), Vector2(.5, 161.3), Vector2(.46, 161.5), Vector2(.7, 162.0)], MUS.lightened(.1), 16, "stone"); b.box(c + Vector3(0, 162.12, 0), Vector3(1.5, .26, 1.5), MUS.lightened(.1), "stone"); _figur(b, c + Vector3(0, 162.25, 0), 2.9, MUS.lightened(.05), "stone", 10); b.torus(c + Vector3(0, 164.95, 0), .34, .035, Color(.88, .70, .28), 14, "metal", Basis(Vector3.FORWARD, PI / 2))
		# Wange zwischen Treppe und Bastion
		b.box(Vector3(-9.0, 152.6, CB + s * 7.0), Vector3(3.2, 2.6, .5), bt, "plaster"); k.box(Vector3(-9.0, 152.6, CB + s * 7.0), Vector3(3.2, 2.6, .5), bt)
	for i in 9: var z := -14.0 + i * 4.0; b.cyl(Vector3(-27.5, _hy(n, -27.5, z), z), .07, 1.0, Color(.25, .27, .29), 8, "metal"); b.ball(Vector3(-27.5, _hy(n, -27.5, z) + 1.0, z), .08, Color(.25, .27, .29), 7, "metal")
	_add(n, b, 500); _add(n, t, 120, false); _koll(n, k)

# ---- Dreieichenkapelle: neugotisch, rosa Sandstein, Turm rechts neben dem Giebel. x vom Giebel nach hinten, z nach rechts
static func _drei(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var g := 145.4; var c := RSS; var gs := GSS; var y1 := 151.1; var yr := 162.6; var m := -1.8; var z0 := -6.7; var z1 := 3.1; var df := Color(.30, .25, .24)
	var X := _sd(Vector2(0, z0), Vector2(0, z1)); b.xf = X; t.xf = X; var cx := 4.9 # Giebelfront mit Portal, Rose und Lanzetten
	_wand(b, 0, 9.8, g - 1.2, y1, [[cx, g + .1, 2.3, 5.0, 2.0, .95, Color(.34, .22, .14), 3]], c, "stone")
	for i in 3: _gew(t, cx, g + .1, 2.3 + i * .5, 5.0 + i * .3, 2.0 + i * .3, .25, .36 - i * .1, gs.darkened(.07 * (i % 2)))
	b.tri(Vector3(0, y1, 0), Vector3(9.8, y1, 0), Vector3(cx, yr, 0), c, "stone"); _rose(t, cx, 153.6, 1.35, gs)
	for i in 3: _schlitz(t, cx + (i - 1) * .52, 157.0 + (.35 if i == 1 else 0.0), .2, 1.5, gs)
	for f: float in [-1.0, 1.0]:
		_balken(b, Vector3(cx + f * 5.35, y1 - .2, -.15), Vector3(cx, yr + .35, -.15), .75, .32, gs, "stone"); b.box(Vector3(cx + f * 5.2, y1 - .25, -.05), Vector3(.8, .7, .9), gs, "stone")
		for q: Array in [[2.4, .9, 0.0], [2.0, .6, 2.6]]: var h: float = q[0]; var d: float = q[1]; var y: float = q[2]; b.box(Vector3(cx + f * 4.5, g + y + 1.2 - .3, d * .5), Vector3(.85, 3.0, d), c, "stone", "b"); b.quad(Vector3(cx + f * 4.5 - .45, g + y + 2.4, d + .04), Vector3(cx + f * 4.5 + .45, g + y + 2.4, d + .04), Vector3(cx + f * 4.5 + .45, g + y + 2.4 + d * .9, 0), Vector3(cx + f * 4.5 - .45, g + y + 2.4 + d * .9, 0), gs, "stone")
	b.box(Vector3(cx, yr + .6, -.15), Vector3(.5, .7, .5), gs, "stone"); _kreuz(b, Vector3(cx, yr + .9, -.15), 1.2, gs, .14); b.box(Vector3(cx, g - .1, .9), Vector3(4, .5, 1.8), gs.darkened(.1), "stone")
	# Langseiten
	for q: Array in [[Vector2(20, z0), Vector2(0, z0), 1], [Vector2(6.6, 7.0), Vector2(20, 7.0), 0]]:
		var p0: Vector2 = q[0]; var p1: Vector2 = q[1]; var links: bool = q[2] == 1; X = _sd(p0, p1); b.xf = X; t.xf = X; var L := (p1 - p0).length(); var o := []; var top := y1 if links else 148.9
		if links:
			for i in 4: _kfen(b, t, o, 2.55 + i * 4.65, g + 1.6, 1.15, 3.4, 1.0, gs, .22)
			for i in 5: var x := clampf(.35 + i * 4.6, .4, L - .4); b.box(Vector3(x, g + 1.3, .5), Vector3(.7, 3.6, 1.0), c, "stone", "b"); b.quad(Vector3(x - .38, g + 3.05, 1.04), Vector3(x + .38, g + 3.05, 1.04), Vector3(x + .38, g + 4.4, 0), Vector3(x - .38, g + 4.4, 0), gs, "stone")
		else:
			for i in 3: # Zwerchgiebel mit Rundfenstern
				var x := 2.3 + i * 4.4; b.tri(Vector3(x - 1.9, top, .02), Vector3(x + 1.9, top, .02), Vector3(x, top + 3.4, .02), c, "stone"); b.quad(Vector3(x - 1.9, 146.6, .02), Vector3(x + 1.9, 146.6, .02), Vector3(x + 1.9, top + .01, .02), Vector3(x - 1.9, top + .01, .02), c, "stone"); _rose(t, x, 149.6, .72, gs, 6); _kfen(b, t, o, x, g + .9, .5, 1.5, .4, gs, .14)
				for f: float in [-1.0, 1.0]: _balken(b, Vector3(x + f * 2.1, top - .1, .02), Vector3(x, top + 3.65, .02), .5, .2, gs, "stone")
				_kreuz(b, Vector3(x, top + 3.6, .02), .8, gs, .09); b.quad(Vector3(x, top + 3.4, 0), Vector3(x - 1.9, top, 0), Vector3(x - 1.9, top, -2.6), Vector3(x, top + 3.4, -4.4), df, "two"); b.quad(Vector3(x + 1.9, top, 0), Vector3(x, top + 3.4, 0), Vector3(x, top + 3.4, -4.4), Vector3(x + 1.9, top, -2.6), df, "two")
		_wand(b, 0, L, g - 1.2, top, o, c, "stone"); b.box(Vector3(L * .5, g - .1, .08), Vector3(L, 1.6, .16), c.darkened(.12), "stone", "bd"); _sims(b, 0, L, top - .2, [[.14, .16], [.12, .3]], gs, "stone")
	b.xf = Transform3D(); t.xf = b.xf; _dfl(b, Vector3(6.4, 148.95, 7.3), Vector3(20.2, 148.95, 7.3), Vector3(20.2, y1 + .5, 2.9), Vector3(6.4, y1 + .5, 2.9), df, .36); _sattel(b, .1, 20.0, z0 - .4, z1 + .4, y1 - .05, yr, m, df, .36); b.xf = _sd(Vector2(20, 7), Vector2(20, 3.1)); b.quad(Vector3(0, g - 1, 0), Vector3(3.9, g - 1, 0), Vector3(3.9, y1, 0), Vector3(0, 148.9, 0), c, "stone"); b.xf = _sd(Vector2(6.6, 3.1), Vector2(6.6, 7)); b.quad(Vector3(0, g - 1, 0), Vector3(3.9, g - 1, 0), Vector3(3.9, 148.9, 0), Vector3(0, y1, 0), c, "stone"); b.xf = _sd(Vector2(0, z1), Vector2(6.6, z1)); _q(b, 0, g - 1, 6.6, y1, 0, c, "stone"); b.xf = Transform3D()
	# Chorpolygon
	var P := [Vector2(20, z1 - .3), Vector2(22.6, z1 - .3), Vector2(24.6, .3), Vector2(24.6, -3.9), Vector2(22.6, z0 + .3), Vector2(20, z0 + .3)]
	for i in 5:
		var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]; b.xf = _sd(p, q); t.xf = b.xf; var L := (q - p).length(); var o := []; _kfen(b, t, o, L * .5, g + 1.7, 1.0, 3.3, .95, gs, .2); _wand(b, 0, L, g - 1.2, y1, o, c, "stone"); _sims(b, 0, L, y1 - .2, [[.14, .16], [.12, .3]], gs, "stone"); b.box(Vector3(0, g + 1.6, .3), Vector3(.6, 4.4, .8), c, "stone", "d"); b.xf = Transform3D(); t.xf = b.xf; var cc := Vector2(20, m); var u := p + (p - cc).normalized() * .4; var v := q + (q - cc).normalized() * .4; _dfl(b, Vector3(u.x, y1, u.y), Vector3(v.x, y1, v.y), Vector3(20, yr - .1, m), Vector3(20, yr - .1, m), df, .4)
	# Turm: rosa Schaft, gelber Glockenstuhl mit vier Giebeln und Uhren, Steinhelm
	var tx := 4.75; var tz := 5.05; var A := 1.85
	for q: Transform3D in _viereck(tx - A, tx + A, tz - A, tz + A):
		b.xf = q; t.xf = q; var L := A * 2; var o := []; _q(b, 0, g - 1.2, L, 161.8, 0, c, "stone"); b.box(Vector3(A, g - .1, .1), Vector3(L + .2, 1.8, .2), c.darkened(.12), "stone", "bd"); _sims(b, 0, L, 154.3, [[.16, .12]], c.darkened(.08), "stone"); _sims(b, 0, L, 161.7, [[.16, .16], [.14, .28]], gs, "stone")
		for y: Array in [[149.4, 1.2], [152.2, 1.0], [157.4, 1.6]]: _schlitz(t, A, y[0], .22, y[1], gs)
		_kfen(b, t, o, A, 163.0, 1.35, 3.9, 1.15, gs.darkened(.05), .24, 2); _wand(b, .12, L - .12, 161.9, 168.0, o, gs, "stone"); b.tri(Vector3(.05, 168.0, .04), Vector3(L - .05, 168.0, .04), Vector3(A, 171.7, .04), gs, "stone"); _uhr(t, A, 168.7, .06, .62, Color(.16, .17, .19))
		for i in 12: var a := TAU * i / 12; t.box(Vector3(A + sin(a) * .5, 168.7 + cos(a) * .5, .13), Vector3(.05, .05, .02), Color(.9, .75, .35))
		for f: float in [-1.0, 1.0]: _balken(b, Vector3(A + f * 2.0, 167.8, .1), Vector3(A, 171.95, .1), .3, .2, gs.lightened(.06), "stone")
		b.rod(Vector3(0, 167.8, 0), Vector3(-.75, 167.75, .75), .13, gs, 6, "stone", .08); b.xf = Transform3D(); t.xf = b.xf
	var H := []
	for i in 8: var w := PI / 8 + PI / 4 * i; H.append(Vector3(tx + cos(w) * 1.95, 168.0, tz + sin(w) * 1.95))
	var S := Vector3(tx, 179.0, tz)
	for i in 8:
		var p: Vector3 = H[i]; var q: Vector3 = H[(i + 1) % 8]
		for j in 14: var f := j / 14.0; var e := (j + 1) / 14.0; b.quad(q.lerp(S, f), p.lerp(S, f), p.lerp(S, e), q.lerp(S, e), gs.darkened(.04 + .05 * (j % 2)), "stone")
		b.rod(p, S, .07, gs.lightened(.05), 5, "stone")
	b.lathe(S - Vector3(0, .9, 0), [Vector2(.18, 0), Vector2(.42, .2), Vector2(.2, .45), Vector2(.2, .7), Vector2(.5, 1.0), Vector2(.22, 1.35), Vector2(.36, 1.6), Vector2(.1, 2.0), Vector2(0, 2.2)], gs, 8, "stone")
	# Kreuzstein und niedrige Mauer vor der Kapelle
	k.box(Vector3(10, 150, m), Vector3(20, 12, 9.8), c); k.box(Vector3(13.3, 147, 5), Vector3(13.4, 6, 4), c); k.box(Vector3(tx, 158, tz), Vector3(3.7, 28, 3.7), c); k.box(Vector3(22, 149, m), Vector3(4.6, 10, 7), c); _add(n, b, 800); _add(n, t, 220); _koll(n, k)

# ---- Friedenskirche: weisser Putz, steiles rotes Ziegeldach, Dachreiter am Nordende. x vom Turmende nach Sueden, z nach Westen
static func _fried(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var c := Color(.94, .92, .85); var g := 131.9; var y1 := 136.0; var yr := 144.8; var rot := Color(.62, .30, .19); var gr := Color(.62, .64, .65); var m := -.2; var o := []
	b.xf = _sd(Vector2(6.95, -6.35), Vector2(-8.9, -6.35)); t.xf = b.xf
	for i in 5: _kfen(b, t, o, 5.0 + i * 1.72, 132.75, .82, 2.75, .62, c.darkened(.08), .1)
	_wand(b, 0, 15.85, g - 1.5, y1, o, c, "plaster"); b.box(Vector3(7.9, y1 - .02, .32), Vector3(15.9, .2, .22), gr, "metal"); t.rod(Vector3(15.5, g, .12), Vector3(15.5, y1, .12), .06, gr, 7, "metal")
	b.xf = _sd(Vector2(-8.9, 5.9), Vector2(6.95, 5.9)); t.xf = b.xf; o = []
	for i in 4: _kfen(b, t, o, 2.2 + i * 2.2, 132.75, .82, 2.75, .62, c.darkened(.08), .1)
	_wand(b, 0, 15.85, g - 1.5, y1, o, c, "plaster"); b.box(Vector3(7.9, y1 - .02, .32), Vector3(15.9, .2, .22), gr, "metal")
	for q: Array in [[Vector2(-8.9, -6.35), Vector2(-8.9, 5.9), 1], [Vector2(6.95, 5.9), Vector2(6.95, -6.35), 0]]:
		var L := 12.25; b.xf = _sd(q[0], q[1]); t.xf = b.xf; o = []; var cx := L * .5
		if q[2] == 1: o.append([cx, g + .5, 2.0, 2.7, 0.0, .5, Color(.32, .20, .13), 3]); _gew(t, cx, g + .5, 2.0, 2.7, 0, .22, .1, gr); b.box(Vector3(cx, g + .1, 1.0), Vector3(3.6, .8, 2.0), Color(.6, .6, .58), "stone"); b.box(Vector3(cx, g - .15, 2.3), Vector3(4.2, .8, .7), Color(.6, .6, .58), "stone"); _kfen(b, t, o, cx, g + 3.35, .001 + .9, .7, .0, gr, .08)
		_wand(b, 0, L, g - 1.5, y1, o, c, "plaster"); b.tri(Vector3(0, y1, 0), Vector3(L, y1, 0), Vector3(cx, yr, 0), c, "plaster")
		for f: float in [-1.0, 1.0]: _balken(b, Vector3(cx + f * 6.55, y1 - .3, -.1), Vector3(cx, yr + .55, -.1), .5, .5, c, "plaster"); _balken(b, Vector3(cx + f * 6.6, y1 - .02, -.1), Vector3(cx, yr + .84, -.1), .62, .08, gr, "metal")
		if q[2] == 1: _rose(t, cx, 139.0, .7, gr, 6)
	b.xf = Transform3D(); t.xf = b.xf; _sattel(b, -8.7, 6.8, -6.75, 6.3, y1 + .05, yr, m, rot, .3); _kamin(b, Vector3(6.4, 144.2, m), .6, 1.7, gr, "stone")
	# Chor und flacher Anbau
	for q: Array in [[Vector2(10.2, -3.3), Vector2(6.95, -3.3)], [Vector2(6.95, 6.0), Vector2(10.2, 6.0)], [Vector2(10.2, 6.0), Vector2(10.2, -3.3)]]:
		b.xf = _sd(q[0], q[1]); var L: float = (q[1] - q[0]).length(); _q(b, 0, g - 1.5, L, 135.2, 0, c, "plaster")
		if L > 5: b.tri(Vector3(0, 135.2, 0), Vector3(L, 135.2, 0), Vector3(L * .5, 140.1, 0), c, "plaster")
	b.xf = Transform3D(); _sattel(b, 6.95, 10.1, -3.7, 6.4, 135.2, 140.1, 1.35, rot, .3)
	for f: float in [-1.0, 1.0]: _balken(b, Vector3(10.15, 134.9, 1.35 + f * 5.1), Vector3(10.15, 140.6, 1.35), .5, .5, c, "plaster"); _balken(b, Vector3(10.15, 135.2, 1.35 + f * 5.2), Vector3(10.15, 140.9, 1.35), .6, .08, gr, "metal")
	b.box(Vector3(6.35, 133.4, 7.4), Vector3(6.3, 4.2, 3.0), c, "plaster"); b.box(Vector3(6.35, 135.55, 7.45), Vector3(6.6, .22, 3.3), gr, "metal"); k.box(Vector3(6.35, 133.4, 7.4), Vector3(6.3, 4.2, 3.0), c)
	# Dachreiter
	var tx := -7.4; b.box(Vector3(tx, 145.4, m), Vector3(2.0, 4.2, 2.0), WHT, "plaster", "d"); b.box(Vector3(tx, 147.55, m), Vector3(2.15, .14, 2.15), gr)
	for y: float in [144.6, 145.6, 146.6]: b.box(Vector3(tx, y, m), Vector3(2.04, .04, 2.04), WHT.darkened(.2))
	for x: float in [-.88, -.3, .3, .88]:
		for z: float in [-.88, .88]: b.box(Vector3(tx + x, 148.2, m + z), Vector3(.2, 1.3, .2), WHT); b.box(Vector3(tx + z, 148.2, m + x), Vector3(.2, 1.3, .2), WHT)
	b.lathe(Vector3(tx, 147.75, m), [Vector2(.5, 0), Vector2(.42, .3), Vector2(.28, .7), Vector2(.12, .85), Vector2(0, .9)], Color(.52, .38, .18), 12, "metal"); b.box(Vector3(tx, 148.95, m), Vector3(3.0, .16, 3.0), DKG); _schraeg(b, Vector3(tx, 0, m), 1.55, 1.55, 149.0, .8, .8, 149.6, Color(.45, .48, .5), "metal"); _schraeg(b, Vector3(tx, 0, m), .8, .8, 149.6, .05, .05, 152.1, Color(.45, .48, .5), "metal"); b.rod(Vector3(tx, 152, m), Vector3(tx, 155.2, m), .035, DKG, 5, "metal"); b.box(Vector3(tx, 154.6, m), Vector3(.07, .07, .9), DKG, "metal")
	k.box(Vector3(-1, 137, m), Vector3(15.9, 12, 12.2), c); k.box(Vector3(8.6, 134, 1.35), Vector3(3.3, 7, 9.3), c); _add(n, b, 700); _add(n, t, 200); _koll(n, k)

# ---- Autobahnkirche St. Christophorus (1978): Zeltdach-Pyramide mit Betonrippen ueber einem Bruchsteinsockel
static func _auto(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var bt := Color(.66, .62, .56); var g := 125.9; var ys := 146.6; var a := 16.3; var zi := Color(.43, .29, .25); var S := Vector3(0, ys, 0); var gl := []
	for i in 4:
		var w := PI / 4 + PI / 2 * i; var e := Vector3(cos(w) * a * sqrt(2.0), g, sin(w) * a * sqrt(2.0)); _balken(b, e + Vector3(0, -.3, 0), S, .75, 1.3, bt, "stone"); b.box(Vector3(e.x, 126.2, e.z), Vector3(1.6, 1.0, 1.6), bt, "stone"); _balken(b, e + Vector3(0, .5, 0), S + Vector3(0, .7, 0), .16, .1, Color(.80, .80, .78), "metal")
		var kr := e.lerp(S, .3); k.box(kr - Vector3(0, 2, 0), Vector3(1.2, 4, 1.2), bt)
	for i in 4:
		var X := Transform3D(Basis(Vector3.UP, PI / 2 * i), Vector3.ZERO); b.xf = X; t.xf = X; k.xf = X
		var hb := _pyr(a, g, ys, 132.5); var ht := _pyr(a, g, ys, 144.4)
		# Ziegeldach, Betonkranz, dunkle Fuge, Glasspitze
		_dfl(b, Vector3(-hb, 132.5, hb), Vector3(hb, 132.5, hb), Vector3(ht, 144.4, ht), Vector3(-ht, 144.4, ht), zi, .3); b.quad(Vector3(-hb + .5, 132.45, hb - .5), Vector3(-hb, 132.45, hb), Vector3(hb, 132.45, hb), Vector3(hb - .5, 132.45, hb - .5), DKG, "two")
		b.quad(Vector3(-hb - .75, 131.55, hb + .8), Vector3(hb + .75, 131.55, hb + .8), Vector3(hb + .1, 132.2, hb + .1), Vector3(-hb - .1, 132.2, hb + .1), bt.lightened(.12), "stone"); b.quad(Vector3(-hb + .9, 131.5, hb - .9), Vector3(-hb - .75, 131.5, hb + .8), Vector3(hb + .75, 131.5, hb + .8), Vector3(hb - .9, 131.5, hb - .9), bt, "two"); b.box(Vector3(0, 132.3, hb - .15), Vector3(hb * 2, .35, .1), Color(.20, .15, .14))
		b.quad(Vector3(-ht, 144.4, ht), Vector3(ht, 144.4, ht), Vector3(.05, ys, .05), Vector3(-.05, ys, .05), Color(.62, .72, .76, .3), "west_gl"); _balken(t, Vector3(0, 144.4, ht), Vector3(0, ys, .05), .08, .08, WHT, "metal"); _balken(t, Vector3(-ht, 144.45, ht), Vector3(ht, 144.45, ht), .2, .2, bt)
		for y: float in [136.0, 139.6]:
			var h2 := _pyr(a, g, ys, y)
			for j in int(h2 * 2 / 1.3): t.box(Vector3(-h2 + .8 + j * 1.3, y + .12, h2 + .03), Vector3(.14, .1, .16), DKG)
		var h3 := _pyr(a, g, ys, 133.3); t.rod(Vector3(-h3 + .5, 133.45, h3 + .25), Vector3(h3 - .5, 133.45, h3 + .25), .05, Color(.5, .5, .5), 5, "metal")
		# Glaswand mit Betonstuetzen, bunte Platten neben den Stuetzen
		var d := 10.0; b.xf = X * Transform3D(Basis(), Vector3(-d, 0, d)); t.xf = b.xf; var o := []
		for j in 5:
			var x := 2.1 + j * 3.95
			if j == 1 or j == 3: o.append([x + (.4 if j == 1 else -.4), 129.05, 1.7, 2.55, 0.0, .2, Color(.36, .25, .18), 3])
			else: o.append([x, 129.35, 3.3, 2.35, 0.0, .15, Color(.72, .72, .70), 6])
		_wand(b, 0, d * 2, 128.0, 132.4, o, bt, "stone")
		for j in 6: b.box(Vector3(clampf(.12 + j * 3.95, .2, d * 2 - .2), 130.4, .25), Vector3(.5, 3.2, .55), bt.lightened(.05), "stone")
		for j in 2:
			var x := 2.1 + (1.0 + j * 2) * 3.95 + (-1.15 if j == 0 else 1.15); t.box(Vector3(x, 130.3, .05), Vector3(1.05, 2.5, .06), WHT)
			for r in 7: var q := _rd(r + i * 3.0, j + 1.0) * 2.1; t.box(Vector3(x - .36 + .12 * r, 129.3 + r * .33, .09), Vector3(.2 + q * .3, .2 + .2 * q, .02), [Color(.85, .15, .12), Color(.95, .78, .1), Color(.1, .25, .6), Color(.1, .1, .12)][(r + i + j) % 4])
		b.xf = X; t.xf = X
		# Terrasse, Bruestung, schraeger Bruchsteinsockel, Treppe
		var A := 13.6; var B := 15.2; var sx := 6.4; var sw := 1.5
		b.quad(Vector3(-A, 129.0, A), Vector3(A, 129.0, A), Vector3(9.5, 129.0, 9.5), Vector3(-9.5, 129.0, 9.5), bt, "tile"); k.quad(Vector3(-A, 129.0, A), Vector3(A, 129.0, A), Vector3(9.5, 129.0, 9.5), Vector3(-9.5, 129.0, 9.5), bt)
		for q: Array in [[-A, sx - sw], [sx + sw, A]]:
			var u: float = q[0]; var v: float = q[1]; var u2 := -B if u < -A + .1 else u; var v2 := B if v > A - .1 else v; b.quad(Vector3(u2, 125.6, B), Vector3(v2, 125.6, B), Vector3(v, 128.7, A), Vector3(u, 128.7, A), Color(.66, .58, .48), "stone"); b.box(Vector3((u + v) * .5, 129.1, A), Vector3(v - u, .85, .4), bt.darkened(.18), "stone"); k.box(Vector3((u + v) * .5, 128.0, A), Vector3(v - u, 4.2, .5), bt)
			t.rod(Vector3(u, 130.0, A), Vector3(v, 130.0, A), .035, WHT, 6, "metal")
			for j in int((v - u) / 1.8) + 1: t.rod(Vector3(u + j * 1.8, 129.5, A), Vector3(u + j * 1.8, 130.0, A), .025, WHT, 5, "metal")
			for j in int((v - u) * 3.2): # einzelne Bruchsteine
				var r0 := _rd(j * 1.7 + i, 3.0) * 2.0; var r1 := _rd(j * 2.3, 5.0 + i) * 2.0; var y := 126.1 + 2.3 * r0; gl.append(X * Transform3D(Basis(Vector3(0, r1, 1).normalized(), r1 * 6.0).scaled(Vector3(.8 + r1 * .5, .7 + r0 * .4, .8)), Vector3(u + (v - u) * ((j + .5) / ((v - u) * 3.2)), y, B - (y - 125.6) / 3.1 * (B - A))))
		for j in 16: b.box(Vector3(sx, 126.0 + j * .188, 18.4 - j * .32), Vector3(sw * 2, .2, .7), bt.lightened(.05 if j % 2 else 0.0), "stone", "bd")
		k.quad(Vector3(sx - sw, 125.9, 18.8), Vector3(sx + sw, 125.9, 18.8), Vector3(sx + sw, 129.0, 13.4), Vector3(sx - sw, 129.0, 13.4), bt)
		for f: float in [-1.0, 1.0]: var x := sx + f * (sw + .15); b.box(Vector3(x, 126.6, 16.0), Vector3(.35, 2.0, 4.6), bt, "stone", "d"); _balken(b, Vector3(x, 126.7, 18.6), Vector3(x, 129.35, 13.8), .45, .4, bt.darkened(.1), "stone"); t.rod(Vector3(x, 127.6, 18.5), Vector3(x, 130.2, 13.8), .035, WHT, 6, "metal"); t.rod(Vector3(x, 126.6, 18.5), Vector3(x, 127.6, 18.5), .03, WHT, 6, "metal"); k.box(Vector3(x, 127.3, 16.0), Vector3(.35, 3.0, 4.6), bt)
		k.box(Vector3(0, 130.8, d), Vector3(d * 2, 4.2, .4), bt); k.quad(Vector3(-hb, 132.4, hb), Vector3(hb, 132.4, hb), S, S, bt)
	b.xf = Transform3D(); t.xf = b.xf; k.xf = b.xf; b.ball(Vector3(0, 147.4, 0), .28, Color(.8, .8, .8), 10, "metal"); _kreuz(b, Vector3(0, 147.5, 0), 1.6, Color(.8, .8, .8), .07)
	var ge := MB.new(); ge.ball(Vector3.ZERO, .2, Color(.74, .66, .55), 6, "stone", Vector3(1, .75, .5)); _mm(n, ge, gl, 90, false)
	# Glockentraeger-Schaukasten am Weg
	var y0 := _hy(n, 21, 21); b.box(Vector3(21, y0 + 1.5, 21), Vector3(1.4, 1.5, .14), STL, "metal"); b.box(Vector3(21, y0 + 1.5, 21.08), Vector3(1.2, 1.3, .02), Color(.3, .45, .65)); b.rod(Vector3(20.4, y0, 21), Vector3(20.4, y0 + 1, 21), .04, STL, 6, "metal"); b.rod(Vector3(21.6, y0, 21), Vector3(21.6, y0 + 1, 21), .04, STL, 6, "metal")
	_add(n, b, 700); _add(n, t, 160, false); _koll(n, k)
static func _pyr(a: float, g: float, ys: float, y: float) -> float: return a * (1.0 - (y - g) / (ys - g)) - .1

# ---- Flughafen: Aussenhuelle des Terminals (Innenraum und Eingang aus sites.gd bleiben frei). x laengs der Front, z zur Vorfahrt
const T0 := 123.18
static func _term(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var gr := Color(.56, .58, .60); var dk := Color(.24, .23, .23); var pan := Color(.66, .70, .71); var y := T0
	# Glasraster links und rechts der betretbaren Halle, davor schmale Pfosten auch an der Halle
	for q: Array in [[-88.8, -38.3], [38.3, 115.5]]:
		var u: float = q[0]; var v: float = q[1]; var m := roundi((v - u) / 1.95); var d := (v - u) / m; b.box(Vector3((u + v) * .5, y + 2.4, .06), Vector3(v - u, 4.95, .12), dk)
		for i in m:
			var x := u + d * (i + .5); var w := d - .12; b.box(Vector3(x, y + .45, .16), Vector3(w, .75, .06), Color(.30, .31, .32)); b.box(Vector3(x, y + 1.28, .16), Vector3(w, .75, .06), pan, "paint"); b.box(Vector3(x, y + 2.08, .16), Vector3(w, .72, .06), pan.lightened(.06), "paint"); _q(b, x - w * .5, y + 2.52, x + w * .5, y + 3.55, .17, Color(.16, .20, .23, .6), "west_gl"); _q(b, x - w * .5, y + 3.67, x + w * .5, y + 4.6, .17, Color(.13, .16, .18, .6), "west_gl")
			for f: float in [.86, 1.68, 2.48, 3.61, 4.65]: t.box(Vector3(x, y + f, .2), Vector3(d, .09, .1), gr, "metal")
			t.box(Vector3(u + d * i, y + 2.4, .21), Vector3(.1, 4.7, .14), gr, "metal")
			if i % 3 == 1:
				for j in 3: t.box(Vector3(x + (j - 1) * .19, y + 2.17, .2), Vector3(.17, .13, .012), [Color(.98, .80, .05), Color(.84, .10, .10), Color(.98, .80, .05)][j])
				t.box(Vector3(x, y + 2.03, .2), Vector3(.8, .035, .012), Color(.45, .47, .5))
	for q: Array in [[-33.0, -5.0], [5.0, 33.0]]:
		var u: float = q[0]
		for i in 15: t.box(Vector3(u + i * 2.0, y + 2.25, .2), Vector3(.09, 3.9, .12), gr, "metal")
		for f: float in [.3, 1.1, 1.9, 3.1, 4.15]: t.box(Vector3(u + 14, y + f, .2), Vector3(28, .08, .1), gr, "metal")
	# auskragendes Vordach, zur Kante hin ansteigend, mit konischen Stahltraegern
	for q: Array in [[-97.0, 117.3, 1.0], [-88.7, 117.4, -1.0]]:
		var u: float = q[0]; var v: float = q[1]; var s: float = q[2]; var zw := .05 if s > 0 else -54.75; var zk := zw + s * 4.5; var y0 := y + 5.05; var y1 := y + 5.85; var L := v - u; var m := int(L / 7.3); var d := L / m
		b.quad(Vector3(u, y0 + .32, zw), Vector3(v, y0 + .32, zw), Vector3(v, y1 + .3, zk), Vector3(u, y1 + .3, zk), Color(.50, .52, .54), "two"); b.box(Vector3((u + v) * .5, y1 + .12, zk), Vector3(L, .62, .14), gr.lightened(.12), "metal"); b.box(Vector3((u + v) * .5, y1 + .46, zk), Vector3(L, .1, .34), gr.darkened(.1), "metal"); b.box(Vector3((u + v) * .5, y0 + .1, zw + s * .08), Vector3(L, .5, .2), dk)
		for x: float in [u, v]: b.quad(Vector3(x, y0, zw), Vector3(x, y1 - .15, zk), Vector3(x, y1 + .4, zk), Vector3(x, y0 + .35, zw), gr, "two")
		for i in 15: var f := i / 15.0; var g := (i + .5) / 15.0; var h := (i + 1.0) / 15.0; t.quad(Vector3(u, lerpf(y0, y1, f) + .16, lerpf(zw, zk, f)), Vector3(v, lerpf(y0, y1, f) + .16, lerpf(zw, zk, f)), Vector3(v, lerpf(y0, y1, g) + .10, lerpf(zw, zk, g)), Vector3(u, lerpf(y0, y1, g) + .10, lerpf(zw, zk, g)), Color(.86, .83, .77), "two"); t.quad(Vector3(u, lerpf(y0, y1, g) + .10, lerpf(zw, zk, g)), Vector3(v, lerpf(y0, y1, g) + .10, lerpf(zw, zk, g)), Vector3(v, lerpf(y0, y1, h) + .16, lerpf(zw, zk, h)), Vector3(u, lerpf(y0, y1, h) + .16, lerpf(zw, zk, h)), Color(.70, .67, .62), "two")
		for i in m + 1:
			var x := clampf(u + d * i, u + .15, v - .15); var z2 := zk - s * .1
			for q2: float in [-.05, .05]: b.quad(Vector3(x + q2, y0 - .42, zw), Vector3(x + q2, y1 - .1, z2), Vector3(x + q2, y1 + .12, z2), Vector3(x + q2, y0 + .14, zw), dk, "two")
			_balken(b, Vector3(x, y0 - .42, zw), Vector3(x, y1 - .1, z2), .2, .04, dk)
			if absf(x) > 2.9 and s > 0:
				b.rod(Vector3(x, y, .55), Vector3(x, y0 + .1, .55), .06, gr.lightened(.1), 8, "metal")
				if i % 2: b.box(Vector3(x + 2.2, y1 - .28, zk - .7), Vector3(.5, .1, .3), DKG)
		if s < 0: _q_wand(b, n, u, v, zw, y)
	k.box(Vector3(10, T0 + 5.7, 2.2), Vector3(214, .5, 4.5), gr)
	# Portal: schwarze Tafel, graues Band mit Logo
	var X := Transform3D(); b.box(Vector3(0, y + 3.6, .3), Vector3(6.0, .66, .14), Color(.02, .02, .025)); b.box(Vector3(0, y + 3.05, .3), Vector3(6.0, .4, .12), Color(.36, .38, .40)); _txt(n, X, Vector3(-1.9, y + 3.6, .38), "Abflug", .52, Color.WHITE, 90, 700); _txt(n, X, Vector3(1.75, y + 3.6, .38), "Departures", .36, Color.WHITE, 90, 600); _txt(n, X, Vector3(.35, y + 3.05, .37), "Flughafen Karlsruhe / Baden-Baden", .2, Color(.92, .93, .94), 60)
	for j in 3: b.box(Vector3(-2.6 + j * .22, y + 3.05, .37), Vector3(.19, .17, .02), [Color(.98, .80, .05), Color(.84, .10, .10), Color(.98, .80, .05)][j])
	b.box(Vector3(.0, y + 3.6, .38), Vector3(.03, .5, .01), WHT); t.box(Vector3(-.35, y + 3.6, .38), Vector3(.36, .36, .01), WHT); _balken(t, Vector3(-.48, y + 3.5, .39), Vector3(-.22, y + 3.7, .39), .06, .012, DKG)
	for q: Array in [[-52.0, "Ankunft", "Arrivals"], [58.0, "Check-in", "Schalter 1-10"]]:
		var x: float = q[0]; b.box(Vector3(x, y + 4.0, 2.4), Vector3(2.8, .6, .12), Color(.03, .03, .035))
		for f: float in [-1.0, 1.0]: b.rod(Vector3(x + f * 1.3, y + 4.3, 2.4), Vector3(x + f * 1.3, y + 5.4, 2.4), .025, gr, 5); _txt(n, _at(Vector3(x, 0, 2.4), 0.0 if f > 0 else PI), Vector3(0, y + 4.0, .07), q[1] + "  " + q[2], .24, Color.WHITE, 60)
	_term_vor(n, b, t, k)
	_add(n, b, 700); _add(n, t, 220); _koll(n, k)
## Vorfeldseite: helle Paneelwand mit Toren und Bandfenster
static func _q_wand(b: MB, n: Node3D, u: float, v: float, z: float, y: float) -> void:
	b.xf = _sd(Vector2(v, z + .1), Vector2(u, z + .1)); var L := v - u; b.box(Vector3(L * .5, y + 2.4, .04), Vector3(L - 2, 5.0, .08), Color(.70, .73, .75), "metal")
	for i in int(L / 9.0):
		var x := 5.0 + i * 9.0; _q(b, x - 3.4, y + 2.6, x + 3.4, y + 4.2, .1, Color(.14, .18, .2, .6), "west_gl"); b.box(Vector3(x, y + 4.3, .12), Vector3(7, .1, .08), STL)
		if i % 2: b.box(Vector3(x, y + 1.15, .1), Vector3(2.4, 2.3, .06), Color(.32, .35, .38), "metal"); var g := 1 + int(i / 2.0); b.box(Vector3(x, y + 2.9, .2), Vector3(.9, .7, .1), Color(.98, .80, .05)); _txt(n, b.xf, Vector3(x, y + 2.9, .27), str(g), .55, DKG, 110, 800)
	b.xf = Transform3D()
static func _term_vor(n: Node3D, b: MB, t: MB, k: MB) -> void:
	var gr := Color(.66, .68, .70); var y := T0; var ml := MB.new()
	# Gelaender zwischen Gehweg und Busspur mit Luecken an den Eingaengen
	for q: Array in [[-86.0, -56.0], [-48.0, -8.0], [8.0, 54.0], [62.0, 112.0]]:
		var u: float = q[0]; var v: float = q[1]; var m := roundi((v - u) / 2.0)
		for f: float in [.55, 1.02]: t.rod(Vector3(u, y + f - .1, 1.7), Vector3(v, y + f - .1, 1.7), .03, gr, 6, "metal")
		for i in m + 1: t.rod(Vector3(u + (v - u) * i / m, y - .15, 1.7), Vector3(u + (v - u) * i / m, y + .92, 1.7), .03, gr, 6, "metal")
	b.box(Vector3(10, y - .16, 5.0), Vector3(212, .24, .25), Color(.62, .61, .59), "stone")
	# Fahrbahn: Busspur, Striche, gelbe Sperrflaechen (liegt knapp ueber dem Gelaende)
	for i in 42:
		var x := -88.0 + i * 4.8; _boden(n, ml, x, x + 2.0, 8.9, 9.05, WHT)
		if i % 3 == 0: _boden(n, ml, x, x + 3.2, 5.45, 5.57, WHT)
	for x: float in [-60.0, -20.0, 24.0, 74.0]: _boden(n, ml, x - 6, x + 6, 6.0, 6.12, Color(.93, .78, .1)); _boden(n, ml, x - 6, x + 6, 8.5, 8.62, Color(.93, .78, .1)); var l := Label3D.new(); l.text = "BUS"; l.font = Kit.font(800); l.font_size = 96; l.pixel_size = 2.0 / 96.0; l.shaded = true; l.outline_size = 0; l.visibility_range_end = 90; l.modulate = WHT; l.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(x, _hy(n, x, 7.2) + .07, 7.2)); n.add_child(l)
	for q: Array in [[-6.0, 6.0], [50.0, 60.0], [-58.0, -48.0]]:
		for i in 8: var x0: float = q[0]; var x1: float = q[1]; var x := lerpf(x0, x1, i / 8.0); _boden(n, ml, x, x + .75, 9.6, 15.0, Color(.93, .76, .1))
	for i in 34: # Stellplaetze
		var x := -84.0 + i * 5.6
		if absf(x) > 8 and absf(x - 55) > 7 and absf(x + 53) > 7: _boden(n, ml, x, x + .12, 17.5, 22.5, WHT)
	_add(n, ml, 140, false)
	# Abfalleimer blau, Leuchten, Parkbuegel
	for x: float in [-70.0, -44.0, -4.2, 4.2, 30.0, 66.0, 96.0]: b.cyl(Vector3(x, y - .1, 1.2), .24, .75, Color(.45, .47, .49), 12, "metal"); b.cyl(Vector3(x, y + .65, 1.2), .27, .2, Color(.08, .55, .80), 12)
	var L := []
	for i in 9: var x := -86.0 + i * 25.0; L.append(_at(Vector3(x, _hy(n, x, 16.4), 16.4)))
	for i in 7: var x := -70.0 + i * 25.0; L.append(_at(Vector3(x, _hy(n, x, 36.0), 36.0)))
	var lm := MB.new(); lm.rod(Vector3.ZERO, Vector3(0, 5.6, 0), .08, gr, 8, "metal", .05); lm.cyl(Vector3(0, 5.3, 0), .13, .35, Color(1, .95, .85), 10, "emit"); lm.lathe(Vector3(0, 5.7, 0), [Vector2(.1, 0), Vector2(.62, .14), Vector2(.62, .2), Vector2(0, .24)], gr, 12, "two"); _mm(n, lm, L, 300)
	for i in 5: var x := -76.0 + i * 38.0; Sites.lamp(n, Vector3(x, y + 4.6, 2.6), 1.6, 14.0)
	# Kassenautomat (OSM/Panoramax-Standort suedoestlich der Vorfahrt)
	var kx := -26.6; var kz := 40.0 + 14.0; var ky := _hy(n, kx, kz); b.xf = _at(Vector3(kx, ky, kz), .35); k.xf = b.xf
	for x: float in [-1.7, 1.7]:
		for z: float in [-.8, .8]: b.box(Vector3(x, 1.25, z), Vector3(.1, 2.5, .1), Color(.30, .32, .34), "metal")
	b.box(Vector3(0, 2.55, 0), Vector3(3.8, .16, 2.0), Color(.45, .47, .5), "metal"); b.box(Vector3(0, 2.98, .92), Vector3(3.8, .72, .1), Color(.16, .20, .31)); b.box(Vector3(0, 1.25, -.8), Vector3(3.3, 2.3, .03), Color(.6, .7, .72), "glass"); b.box(Vector3(-1.7, 1.25, 0), Vector3(.03, 2.3, 1.5), Color(.6, .7, .72), "glass"); b.box(Vector3(.1, .9, -.2), Vector3(1.0, 1.8, .7), Color(.05, .50, .82)); b.box(Vector3(.1, 1.25, .16), Vector3(.66, .6, .03), DKG); b.box(Vector3(.1, 1.32, .18), Vector3(.4, .3, .02), Color(.3, .5, .7), "emit"); k.box(Vector3(.1, 1.1, -.4), Vector3(3.6, 2.2, 1.0), gr)
	_txt(n, b.xf, Vector3(.25, 3.06, .98), "KASSENAUTOMAT", .34, WHT, 90, 700); _txt(n, b.xf, Vector3(1.1, 2.76, .98), "PAY STATION", .16, WHT, 50); b.box(Vector3(-1.45, 3.05, .98), Vector3(.5, .26, .02), WHT); b.box(Vector3(-1.35, 2.85, .99), Vector3(.5, .12, .02), WHT); b.xf = Transform3D(); k.xf = b.xf
	# Findlinge, Baenke, Gepaeckwagen
	var st := []; var bk := []; var gw := []
	for i in 26: var x := -80.0 + i * 7.1 + 2.0 * sin(i * 2.3); var z := 44.0 + 2.0 * sin(i * 1.7); st.append(Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3(1.0 + .4 * sin(i * 5.1), .8, .9)), Vector3(x, _hy(n, x, z) + .15, z)))
	for i in 5: var x := -40.0 + i * 19.0; bk.append(_at(Vector3(x, _hy(n, x, 47.5), 47.5), PI))
	for i in 9: gw.append(_at(Vector3(12.0 + i * .34, y - .1, 1.0), PI / 2)); gw.append(_at(Vector3(-14.0 + i * .34, y - .1, 1.0), PI / 2))
	var fe := MB.new(); fe.ball(Vector3.ZERO, .55, Color(.52, .49, .46), 6, "stone", Vector3(1.2, .75, .9)); _mm(n, fe, st, 160)
	var ba := MB.new()
	for i in 4: ba.box(Vector3(0, .46, -.18 + i * .12), Vector3(1.8, .03, .07), DKG, "metal"); ba.box(Vector3(0, .58 + i * .1, -.26 - i * .02), Vector3(1.8, .06, .03), DKG, "metal")
	for x: float in [-.7, .7]: ba.box(Vector3(x, .23, 0), Vector3(.06, .46, .45), DKG, "metal")
	_mm(n, ba, bk, 100); var w := MB.new(); w.box(Vector3(0, .22, .1), Vector3(.55, .04, .95), STL, "metal"); w.box(Vector3(0, .5, -.38), Vector3(.55, .5, .03), STL, "metal")
	for x: float in [-.27, .27]: w.rod(Vector3(x, .2, -.38), Vector3(x, 1.0, -.5), .018, STL, 5, "metal"); w.cyl(Vector3(x, .0, -.3), .07, .12, DKG, 7); w.cyl(Vector3(x * .7, .0, .5), .07, .12, DKG, 7)
	w.rod(Vector3(-.29, 1.0, -.5), Vector3(.29, 1.0, -.5), .025, Color(.84, .1, .1), 6); w.box(Vector3(0, .85, -.47), Vector3(.5, .18, .02), Color(.98, .8, .05)); _mm(n, w, gw, 60)
static func _boden(n: Node3D, b: MB, x0: float, x1: float, z0: float, z1: float, c: Color) -> void:
	var h := .035; b.quad(Vector3(x0, _hy(n, x0, z1) + h, z1), Vector3(x1, _hy(n, x1, z1) + h, z1), Vector3(x1, _hy(n, x1, z0) + h, z0), Vector3(x0, _hy(n, x0, z0) + h, z0), c)

## Kontrollturm: Metallpaneele, Umgang, Kanzel mit gruenlichem, nach aussen geneigtem Glas, Antennen
static func _tower(n: Node3D) -> void:
	var b := MB.new(); var t := MB.new(); var k := MB.new(); var g := 122.6; var pa := Color(.84, .86, .88); var dk := Color(.16, .17, .18); var hx := 2.75; var hz := 2.6; var yb := 139.4; var i0 := 0
	for q: Transform3D in _viereck(-hx, hx, -hz, hz):
		b.xf = q; t.xf = q; var L := hx * 2 if absf(q.basis.x.x) > .5 else hz * 2; var o := []; var wx := L * .72; var logo := i0 % 2 == 0
		for y: float in ([124.2, 127.6, 131.0, 137.4] if logo else [125.4, 132.2]): o.append([wx, y, .85, 1.5, 0.0, .18, dk, 0])
		_wand(b, 0, L, g, yb, o, pa, "metal")
		for i in 19: t.box(Vector3(L * .5, 123.2 + i * .85, .012), Vector3(L, .025, .024), pa.darkened(.45))
		for x: float in [.0, L * .36, L]: t.box(Vector3(x, (g + yb) * .5, .01), Vector3(.03, yb - g, .03), pa.darkened(.4))
		if logo:
			b.box(Vector3(wx - .15, 134.2, .04), Vector3(2.5, 1.45, .08), dk); _q(b, wx + .15, 133.65, wx + .95, 134.75, .09, Color(.14, .18, .2, .3), "west_gl")
			for j in 3: t.box(Vector3(wx - .55 + j * .42, 136.05, .04), Vector3(.38, .42, .05), [Color(.98, .80, .05), Color(.84, .10, .10), Color(.98, .80, .05)][j])
			_txt(n, q, Vector3(L * .55, 135.45, .05), "KARLSRUHE / BADEN-BADEN", .3, Color(.25, .27, .30), 260, 600); _txt(n, q, Vector3(L * .62, 132.95, .05), "FKB / EDSB", .32, Color(.25, .27, .30), 260, 600)
		i0 += 1
	b.xf = Transform3D(); t.xf = b.xf
	# Umgang mit Gelaender
	b.box(Vector3(0, yb + .1, 0), Vector3(hx * 2 + 2.6, .3, hz * 2 + 2.6), dk, "metal"); b.box(Vector3(0, yb - .15, 0), Vector3(hx * 2 + 1.0, .25, hz * 2 + 1.0), Color(.4, .42, .44), "metal"); k.box(Vector3(0, yb + .1, 0), Vector3(hx * 2 + 2.6, .3, hz * 2 + 2.6), dk)
	for q: Array in [[hx + 1.25, hz + 1.25, yb + .25, 1.1], [hx + .75, hz + .75, 144.5, 1.15]]:
		var ax: float = q[0]; var az: float = q[1]; var y: float = q[2]; var h: float = q[3]
		for w: Transform3D in _viereck(-ax, ax, -az, az):
			t.xf = w; var L := ax * 2 if absf(w.basis.x.x) > .5 else az * 2
			for f: float in [.36, .72, 1.0]: t.rod(Vector3(0, y + h * f, 0), Vector3(L, y + h * f, 0), .028, Color(.35, .37, .39), 5, "metal")
			for i in 7: t.rod(Vector3(L * i / 6, y, 0), Vector3(L * i / 6, y + h, 0), .03, Color(.35, .37, .39), 5, "metal")
			if y < 141: b.xf = w; b.box(Vector3(L * .5, y + .45, -.03), Vector3(L, .8, .03), Color(.22, .23, .25), "metal"); b.xf = Transform3D()
	t.xf = Transform3D()
	# Kanzel: Bruestung, geneigte Scheiben, Dach
	_schraeg(b, Vector3.ZERO, hx - .1, hz - .1, yb + .25, hx, hz, yb + 1.45, dk, "metal"); _schraeg(b, Vector3.ZERO, hx, hz, yb + 1.45, hx + .75, hz + .75, 143.9, Color(.10, .30, .28, .3), "west_gl")
	var E := [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)]
	for i in 4:
		var p: Vector2 = E[i]; var q: Vector2 = E[(i + 1) % 4]
		for j in 3: var f := j / 3.0; var r := p.lerp(q, f); b.rod(Vector3(r.x * hx, yb + 1.45, r.y * hz), Vector3(r.x * (hx + .77), 143.9, r.y * (hz + .77)), .07 if j == 0 else .04, dk, 5)
	b.box(Vector3(0, 144.15, 0), Vector3(hx * 2 + 2.3, .5, hz * 2 + 2.3), dk, "metal"); b.box(Vector3(0, 144.43, 0), Vector3(hx * 2 + 1.9, .1, hz * 2 + 1.9), Color(.4, .41, .42)); k.box(Vector3(0, 133.6, 0), Vector3(hx * 2, 22.0, hz * 2), dk)
	for i in 11: var x := -3.2 + fposmod(i * 2.17, 6.4); var z := -3.0 + fposmod(i * 3.71, 6.0); var h := 1.6 + fposmod(i * 1.37, 3.4); b.rod(Vector3(x, 144.5, z), Vector3(x, 144.5 + h, z), .03, Color(.3, .31, .32), 5, "metal", .012)
	b.rod(Vector3(.2, 144.5, 0), Vector3(.2, 151.2, 0), .07, Color(.4, .42, .44), 7, "metal", .03); b.ball(Vector3(-3.0, 145.9, 2.8), .3, WHT, 10); b.ball(Vector3(.2, 151.2, 0), .12, Color(1, .15, .1), 8, "emit")
	# Steigleiter an der Rueckseite
	for f: float in [-.25, .25]: t.rod(Vector3(-hx - .25, 123.5, f), Vector3(-hx - .25, yb + 1.3, f), .025, STL, 5, "metal")
	for i in 44: t.rod(Vector3(-hx - .25, 123.7 + i * .37, -.25), Vector3(-hx - .25, 123.7 + i * .37, .25), .015, STL, 4, "metal")
	for i in 12: t.torus(Vector3(-hx - .6, 126.0 + i * 1.15, 0), .4, .015, STL, 12, "metal")
	_add(n, b, 1400); _add(n, t, 350, false); _koll(n, k)
