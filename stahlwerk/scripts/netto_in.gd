class_name NettoIn
## Netto von innen: Regale mit einzelnen Packungen, Kuehlwand, Truhen, Obst, Brot, Kassen, Pfand
const GE := Color(.96, .82, .05)
const RD := Color(.80, .07, .05)
const WE := Color(.93, .93, .91)
const GR := Color(.62, .63, .64)
const DK := Color(.10, .10, .11)
const HZ := Color(.55, .37, .21)
const CODE := """
shader_type spatial;
varying flat vec4 ic;
float h1(float x) { return fract(sin(x * 12.9898) * 43758.5453); }
int digit(int d) {
	if (d == 0) return 31599;
	if (d == 1) return 11415;
	if (d == 2) return 29671;
	if (d == 3) return 29647;
	if (d == 4) return 23497;
	if (d == 5) return 31183;
	if (d == 6) return 31215;
	if (d == 7) return 29330;
	if (d == 8) return 31727;
	return 31695;
}
float glyph(vec2 p, int d) {
	if (p.x < 0.0 || p.x >= 1.0 || p.y < 0.0 || p.y >= 1.0) return 0.0;
	int c = int(p.x * 3.0);
	int r = int(p.y * 5.0);
	return float((digit(d) >> (14 - r * 3 - c)) & 1);
}
vec3 pack(vec2 u, vec3 m, float s, float f) {
	vec3 acc = 0.5 + 0.45 * cos(6.283 * (s * 3.7 + vec3(0.0, 0.33, 0.67)));
	vec3 pale = mix(vec3(0.97, 0.96, 0.92), m, 0.12);
	float k = floor(s * 3.999);
	vec3 c = m;
	if (k == 1.0) c = mix(pale, m, step(0.45, u.y));
	if (k == 2.0) c = mix(m, pale, step(0.62, u.y + 0.25 * (u.x - 0.5)));
	if (k == 3.0) c = mix(pale, m, step(0.5, abs(u.x - 0.5) * 2.0 + 0.15));
	vec2 q = (u - vec2(0.5, 0.64)) * vec2(1.0, 0.9);
	float blob = 1.0 - smoothstep(0.20, 0.22, length(q));
	c = mix(c, acc, blob * 0.9);
	c = mix(c, acc * 0.55 + 0.4, 1.0 - smoothstep(0.08, 0.10, length(q + vec2(0.06, 0.05))));
	float band = step(0.10, u.y) * step(u.y, 0.36) * step(0.07, u.x) * step(u.x, 0.93);
	vec3 bc = k < 2.0 ? vec3(0.96) : acc * 0.6;
	c = mix(c, bc, band);
	float n = 5.0 + floor(h1(s * 7.0) * 4.0);
	float a = (u.x - 0.12) / 0.76 * n;
	float id = floor(a);
	float g = step(0.2, fract(a)) * step(0.15, u.y) * step(u.y, 0.31) * step(0.0, a) * step(a, n);
	float hole = step(0.45, fract(a)) * step(fract(a), 0.75) * step(0.19 + 0.05 * h1(id + s), u.y) * step(u.y, 0.27);
	vec3 tc = k < 2.0 ? m * 0.55 : vec3(0.97);
	c = mix(c, tc, mix(0.45 * band, g * (1.0 - hole), f));
	float ln = step(0.90, u.y) * step(u.y, 0.95) * step(0.12, u.x) * step(u.x, 0.45 + 0.4 * h1(s));
	return mix(c, vec3(0.15), ln * 0.7 * f);
}
void vertex() { ic = INSTANCE_CUSTOM; }
void fragment() {
	float role = COLOR.a;
	vec3 c = COLOR.rgb;
	float f = 1.0 - smoothstep(0.03, 0.12, fwidth(UV.x));
	ROUGHNESS = 0.42;
	if (role > 0.9) c = pack(UV, ic.rgb, ic.a, f);
	else if (role > 0.7) ROUGHNESS = 0.3;
	else if (role > 0.55) { c = ic.rgb * COLOR.rgb; ROUGHNESS = 0.28; }
	else if (role > 0.45) {
		float u = fract(UV.x * 2.0);
		vec3 acc = 0.5 + 0.45 * cos(6.283 * (ic.a * 3.7 + vec3(0.0, 0.33, 0.67)));
		c = mix(vec3(0.95, 0.94, 0.90), ic.rgb, step(0.5, fract(ic.a * 5.0)));
		c = mix(c, acc, step(0.25, u) * step(u, 0.75));
		float a = (u - 0.3) * 12.0;
		c = mix(c, vec3(0.97), step(0.3, fract(a)) * step(0.0, a) * step(a, 4.8) * 0.8 * f);
	} else {
		float p = floor(ic.a * 899.0);
		vec2 u = UV;
		c = ic.rgb;
		float g = glyph((u - vec2(0.10, 0.22)) / vec2(0.20, 0.60), int(floor(p / 100.0)));
		g += glyph((u - vec2(0.42, 0.22)) / vec2(0.20, 0.60), int(mod(floor(p / 10.0), 10.0)));
		g += glyph((u - vec2(0.67, 0.22)) / vec2(0.20, 0.60), 9);
		g += step(0.33, u.x) * step(u.x, 0.38) * step(0.72, u.y) * step(u.y, 0.90);
		c = mix(c, vec3(0.08), clamp(g, 0.0, 1.0) * mix(0.35, 1.0, f));
		ROUGHNESS = 0.7;
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
}
"""
static var _mat: ShaderMaterial
static func mat() -> ShaderMaterial:
	if _mat: return _mat
	var sh := Shader.new()
	sh.code = CODE
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	return _mat
static func ro(a: float, g := 1.0) -> Color:
	return Color(g, g, g, a)
## Grundformen der Waren, Vorderseite zeigt nach +z
static func form(k: String) -> ArrayMesh:
	var b := MB.new()
	match k:
		"box":
			b.quad(Vector3(-.5, 0, .5), Vector3(.5, 0, .5), Vector3(.5, 1, .5), Vector3(-.5, 1, .5), ro(1.0))
			b.quad(Vector3(.5, 0, .5), Vector3(.5, 0, -.5), Vector3(.5, 1, -.5), Vector3(.5, 1, .5), ro(.6, .85))
			b.quad(Vector3(-.5, 0, -.5), Vector3(-.5, 0, .5), Vector3(-.5, 1, .5), Vector3(-.5, 1, -.5), ro(.6, .85))
			b.quad(Vector3(-.5, 1, .5), Vector3(.5, 1, .5), Vector3(.5, 1, -.5), Vector3(-.5, 1, -.5), ro(.6))
		"bag":
			b.quad(Vector3(-.5, 0, .4), Vector3(.5, 0, .4), Vector3(.47, .92, .12), Vector3(-.47, .92, .12), ro(1.0))
			b.quad(Vector3(-.47, .92, .12), Vector3(.47, .92, .12), Vector3(.5, 1, .02), Vector3(-.5, 1, .02), ro(.6, .8))
			b.quad(Vector3(.5, 0, .4), Vector3(.5, 0, -.4), Vector3(.5, 1, 0), Vector3(.47, .92, .12), ro(.6, .8))
			b.quad(Vector3(-.5, 0, -.4), Vector3(-.5, 0, .4), Vector3(-.47, .92, .12), Vector3(-.5, 1, 0), ro(.6, .8))
		"bottle":
			b.lathe(Vector3.ZERO, [Vector2(.04, 0), Vector2(.04, .055)], ro(.6), 6)
			b.lathe(Vector3.ZERO, [Vector2(.041, .055), Vector2(.041, .16)], ro(.5), 6)
			b.lathe(Vector3.ZERO, [Vector2(.04, .16), Vector2(.015, .262)], ro(.6), 6)
			b.lathe(Vector3.ZERO, [Vector2(.018, .262), Vector2(.015, .3)], Color(.85, .15, .12, .8), 6)
		"can":
			b.lathe(Vector3.ZERO, [Vector2(.036, 0), Vector2(.036, .112)], ro(.5), 7)
			b.lathe(Vector3.ZERO, [Vector2(.036, .112), Vector2(0, .12)], Color(.72, .73, .75, .8), 7)
		"jar":
			b.lathe(Vector3.ZERO, [Vector2(.04, 0), Vector2(.042, .07)], ro(.5), 7)
			b.lathe(Vector3.ZERO, [Vector2(.042, .07), Vector2(.036, .108)], ro(.6), 7)
			b.lathe(Vector3.ZERO, [Vector2(.039, .108), Vector2(.036, .135)], Color(.82, .68, .25, .8), 7)
		"ball": b.lathe(Vector3.ZERO, [Vector2(.44, -.25), Vector2(.46, .2), Vector2(0, .5)], ro(.6), 6)
		"tag": b.quad(Vector3(-.5, -.5, 0), Vector3(.5, -.5, 0), Vector3(.5, .5, 0), Vector3(-.5, .5, 0), ro(.4))
		"cart":
			for s: float in [-1.0, 1.0]:
				b.rod(Vector3(s * .24, .12, -.4), Vector3(s * .24, .12, .4), .014, GR, 5, "chrome")
				b.rod(Vector3(s * .24, .12, -.4), Vector3(s * .27, 1.0, -.42), .014, GR, 5, "chrome")
				for z: float in [-.36, .36]: b.cyl(Vector3(s * .24 - .015, .0, z), .05, .1, DK, 6, "rubber")
				for i in 5: b.rod(Vector3(s * .22, .42 + i * .11, .42 + i * .012), Vector3(s * .27, .5 + i * .11, -.4), .005, GR, 3, "chrome")
				for i in 5: b.rod(Vector3(s * .23, .42, .4 - i * .19), Vector3(s * .26, .94, .42 - i * .2), .005, GR, 3, "chrome")
			for i in 6: b.rod(Vector3(-.23 + i * .092, .42, .42), Vector3(-.25 + i * .1, .92, .47), .005, GR, 3, "chrome")
			for i in 6: b.rod(Vector3(-.23 + i * .092, .42, .42), Vector3(-.23 + i * .092, .46, -.4), .005, GR, 3, "chrome")
			b.rod(Vector3(-.28, 1.0, -.44), Vector3(.28, 1.0, -.44), .02, RD, 7)
			b.box(Vector3(0, 1.0, -.44), Vector3(.12, .06, .06), GE)
		"crate":
			b.box(Vector3(0, .02, 0), Vector3(.58, .02, .38), Color(.06, .16, .08), "std", "d")
			for s: float in [-1.0, 1.0]:
				b.box(Vector3(0, .08, s * .19), Vector3(.6, .16, .015), Color(.08, .24, .12), "std", "d")
				b.box(Vector3(s * .295, .08, 0), Vector3(.015, .16, .38), Color(.08, .24, .12), "std", "fbd")
	return b.mesh()

## Sammelt alle Waren nach Form und Ladendrittel, daraus werden MultiMeshes
class Stock:
	var d := {}
	var r := RandomNumberGenerator.new()
	func put(k: String, t: Transform3D, c: Color) -> void:
		var z := clampi(int((t.origin.x + 19.6) / 9.8), 0, 3)
		var key := k + "|" + str(z)
		if not d.has(key): d[key] = [[], []]
		var e: Array = d[key]
		e[0].append(t)
		e[1].append(c)
	func emit(n: Node3D) -> void:
		for key: String in d:
			var e: Array = d[key]
			var xs: Array = e[0]
			var cs: Array = e[1]
			var k: String = key.split("|")[0]
			var plain := k == "cart" or k == "crate"
			var m := MultiMesh.new()
			m.transform_format = MultiMesh.TRANSFORM_3D
			m.use_custom_data = not plain
			m.mesh = NettoIn.form(k)
			m.instance_count = xs.size()
			for i in xs.size():
				m.set_instance_transform(i, xs[i])
				if not plain: m.set_instance_custom_data(i, cs[i])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = m
			if not plain: mi.material_override = NettoIn.mat()
			mi.visibility_range_end = 22.0 if k == "tag" else 48.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(mi)

static func ort(p: Vector3, yaw: float, s: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(s), p)
static func bunt(r: RandomNumberGenerator, a := 0.0, e := 1.0) -> Color:
	var c := Color.from_hsv(fposmod(r.randf_range(a, e), 1.0), r.randf_range(.55, .95), r.randf_range(.45, .95))
	c.a = r.randf()
	return c
## Eine Regalreihe: o = linkes Ende am Boden der Reihe (von vorn gesehen), yaw = Blickrichtung
static func line(st: Stock, o: Vector3, yaw: float, w: float, hmax: float, dep: float, sorts: Array, hue: Vector2, tag := -.03) -> void:
	var r := st.r
	var bs := Basis(Vector3.UP, yaw)
	var x := .03
	while x < w - .12:
		var k: String = sorts[r.randi_range(0, sorts.size() - 1)]
		var c := bunt(r, hue.x, hue.y)
		var pw := .09
		var s := Vector3.ONE
		if k == "box":
			pw = r.randf_range(.09, .2)
			s = Vector3(pw * .95, minf(hmax, r.randf_range(.14, .29)), dep * .85)
		elif k == "bag":
			pw = r.randf_range(.15, .22)
			s = Vector3(pw * .97, minf(hmax, r.randf_range(.2, .29)), dep * .6)
		elif k == "bottle":
			var q := minf(hmax / .3, r.randf_range(.88, 1.1))
			s = Vector3(q, q, q)
			pw = .102 * q
			c = [Color(.10, .32, .14, c.a), Color(.55, .75, .85, c.a), Color(.30, .13, .05, c.a), Color(.85, .45, .08, c.a), Color(.60, .08, .08, c.a)][r.randi_range(0, 4)]
		elif k == "can":
			s = Vector3(1.05, minf(1.1, hmax / .12), 1.05)
			pw = .088
		else:
			s = Vector3(1.05, minf(1.15, hmax / .137), 1.05)
			pw = .108
			c = [Color(.62, .10, .05, c.a), Color(.75, .50, .12, c.a), Color(.32, .42, .12, c.a), Color(.40, .18, .08, c.a), Color(.88, .82, .62, c.a)][r.randi_range(0, 4)]
		var num := r.randi_range(2, 5)
		var x0 := x
		for i in num:
			if x + pw > w: break
			if r.randf() > .035:
				var z := -dep * .5 if k == "box" or k == "bag" else -.05
				st.put(k, Transform3D(bs * Basis.from_scale(s), o + bs * Vector3(x + pw * .5, 0, z)), c)
				var hh := .12 * s.y
				if k == "can" and i % 2 == 0 and hmax > hh * 2.05: st.put(k, Transform3D(bs * Basis.from_scale(s), o + bs * Vector3(x + pw * .5, hh, z)), c)
			x += pw
		if tag < 0.0:
			var tc := Color(.98, .97, .92, r.randf()) if r.randf() > .22 else Color(1.0, .85, .10, r.randf())
			st.put("tag", Transform3D(bs * Basis.from_scale(Vector3(.075, .042, 1)), o + bs * Vector3((x0 + x) * .5, tag, .034)), tc)
		x += .015
## Gondelregal, laeuft in z, beidseitig bestueckt
static func gondel(b: MB, n: Node3D, st: Stock, x: float, zc: float, l: float, sorts: Array, hue: Vector2) -> void:
	b.box(Vector3(x, .95, zc), Vector3(.05, 1.9, l), Color(.80, .80, .78), "std", "d")
	b.box(Vector3(x, .07, zc), Vector3(.86, .14, l), Color(.30, .30, .31), "std", "d")
	for s: float in [-1.0, 1.0]:
		var yaw := s * PI * .5
		for k in 5:
			var y := .15 + k * .36
			var dep := .40 if k < 2 else .35
			b.box(Vector3(x + s * (.025 + dep * .5), y, zc), Vector3(dep, .022, l), Color(.86, .86, .84), "std")
			b.box(Vector3(x + s * (.03 + dep), y - .012, zc), Vector3(.012, .05, l), GE, "std", "td")
			line(st, Vector3(x + s * (.022 + dep), y + .012, zc + s * l * .5), yaw, l, .30, dep, sorts, hue, -.024)
		for i in 6: b.box(Vector3(x + s * .03, .95, zc - l * .5 + l * i / 5.0), Vector3(.03, 1.9, .04), GR, "std", "td")
	# Stirnseiten: weisses Blech mit gelb-rotem Band
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(x, .98, zc + s * (l * .5 + .015)), Vector3(.92, 1.96, .03), WE, "std", "d")
		b.box(Vector3(x, 1.86, zc + s * (l * .5 + .035)), Vector3(.92, .2, .02), GE)
		b.box(Vector3(x, 1.73, zc + s * (l * .5 + .035)), Vector3(.92, .04, .02), RD)
	Sites._wall(n, Vector3(x, .98, zc), Vector3(.92, 1.96, l + .08))
## Haengeschild ueber dem Gang
static func hang(b: MB, n: Node3D, x: float, y: float, z: float, w: float, t: String, back := false) -> void:
	b.box(Vector3(x, y, z), Vector3(w, .42, .04), GE)
	b.box(Vector3(x, y - .235, z), Vector3(w, .05, .045), RD)
	for s: float in [-1.0, 1.0]: b.rod(Vector3(x + s * w * .4, y + .2, z), Vector3(x + s * w * .4, 3.55, z), .006, DK, 4)
	Sites.sign_(n, Vector3(x, y, z + .025), t, .19, DK, 0, false)
	if back: Sites.sign_(n, Vector3(x, y, z - .025), t, .19, DK, PI, false)
## Rot-gelbes Angebotsschild
static func offer(b: MB, n: Node3D, p: Vector3, t: String, price: String, ry := 0.0) -> void:
	var o := b.xf
	b.xf = o * Transform3D(Basis(Vector3.UP, ry), p)
	b.box(Vector3.ZERO, Vector3(.78, .56, .02), GE)
	b.box(Vector3(0, .19, .003), Vector3(.78, .18, .022), RD)
	b.xf = o
	var bs := Basis(Vector3.UP, ry)
	Sites.sign_(n, p + bs * Vector3(0, .19, .018), t, .10, Color(1, .95, .85), ry, false)
	Sites.sign_(n, p + bs * Vector3(0, -.08, .015), price, .26, RD, ry, false)

static func build(S: Sites, n: Node3D, s: Dictionary) -> void:
	var h: float = s.h
	var st := Stock.new()
	st.r.seed = 77
	huelle(S, n, s, h)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	var b := MB.new()
	regale(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	kuehlwand(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	truhen(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	b = kleben(b, n)
	obst(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	brot(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	aktion(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	getraenke(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	b = kleben(b, n)
	kassen(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	eingang(b, n, st)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	kleben(b, n)
	st.emit(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	leute(n)
static func kleben(b: MB, n: Node3D) -> MB:
	var m := Sites.fin(n, b, false)
	m.visibility_range_end = 75.0
	return MB.new()

static func huelle(S: Sites, n: Node3D, s: Dictionary, h: float) -> void:
	var b := MB.new()
	var ops: Array = s.op
	Furn.shell(b, -19.6, 19.6, 15.2, h, ops, Color(.93, .92, .88), "plaster", Color(.82, .81, .77), "tile", Color(.90, .90, .89))
	# Ladenschild aussen
	b.box(Vector3(2, 3.45, .1), Vector3(33, .95, .14), GE)
	b.box(Vector3(2, 2.96, .1), Vector3(33, .10, .16), RD)
	Sites.fin(n, b)
	b = MB.new()
	# Deckenraster 1,2 m
	for i in 32: b.box(Vector3(-18.6 + i * 1.2, h - .012, -7.7), Vector3(.03, .024, 15.0), Color(.74, .74, .73), "std", "tfb")
	for i in 12: b.box(Vector3(0, h - .010, -1.1 - i * 1.2), Vector3(39.2, .02, .03), Color(.74, .74, .73), "std", "trl")
	for z: float in [-2.9, -6.0, -9.3, -13.2]:
		b.box(Vector3(0, h - .06, z), Vector3(38.0, .07, .26), WE, "std", "td")
		b.box(Vector3(0, h - .10, z), Vector3(37.8, .015, .17), Color(1, .985, .95), "emit3", "t")
	# Lueftungsgitter und Sprinkler
	for i in 5:
		b.box(Vector3(-15.6 + i * 7.8, h - .03, -7.7), Vector3(.6, .03, .6), Color(.62, .62, .62), "metal", "t")
		b.rod(Vector3(-12.0 + i * 6.0, h, -4.4), Vector3(-12.0 + i * 6.0, h - .12, -4.4), .012, GR, 5, "metal")
	# umlaufendes Farbband und Sockelleiste
	b.box(Vector3(0, 2.75, -15.17), Vector3(39.2, .5, .03), GE, "std", "b")
	b.box(Vector3(0, 2.47, -15.16), Vector3(39.2, .07, .04), RD, "std", "b")
	for q: float in [-19.57, 19.57]:
		b.box(Vector3(q, 2.75, -7.7), Vector3(.03, .5, 14.9), GE, "std", "fb")
		b.box(Vector3(q, 2.47, -7.7), Vector3(.04, .07, 14.9), RD, "std", "fb")
		b.box(Vector3(q, .06, -7.7), Vector3(.04, .12, 14.9), Color(.35, .35, .36), "std", "fb")
	b.box(Vector3(13.0, .012, -1.4), Vector3(2.5, .02, 1.7), Color(.13, .13, .14), "carpet", "d")
	var m := Sites.fin(n, b, false)
	m.visibility_range_end = 75.0
	for i in 5: Sites.lamp(n, Vector3(-16 + i * 8, h - .5, -7.5), 2.2, 12, Color(.97, .98, 1.0))
	Sites.probe(n, Vector3(0, h / 2, -7.6), Vector3(39.5, h, 15.4), Color(.6, .6, .6))
	Sites.sign_(n, Vector3(-5, 3.45, .19), "Netto", .95, RD)
	Sites.sign_(n, Vector3(9, 3.45, .19), "Marken-Discount", .42, Color(.12, .12, .12))
	S.door(n, 13, 2.6, 2.6, Furn.DK, true)

static func regale(b: MB, n: Node3D, st: Stock) -> void:
	var cat := ["Brot & Backwaren", "Grundnahrung", "Süßes & Snacks", "Fertiggerichte", "Grundnahrung"]
	var ti := ["Brot & Frühstück", "Grundnahrung", "Süßes & Snacks", "Fertiggerichte", "Konserven & Saucen"]
	var so := [["box", "box", "bag", "jar"], ["bag", "box", "box", "bottle"], ["bag", "bag", "box", "box"], ["box", "can", "box", "bag"], ["can", "jar", "box", "jar", "can", "box"]]
	var hu := [Vector2(.02, .16), Vector2(0, 1), Vector2(.75, 1.2), Vector2(-.05, .35), Vector2(0, .4)]
	for i in 5:
		var x := -15.7 + i * 3.3
		gondel(b, n, st, x, -9.3, 6.0, so[i], hu[i])
		hang(b, n, x, 2.5, -6.3, 1.9, ti[i])
		var c: String = cat[i]
		Sites.act(n, Vector3(x, 1, -9.3), Vector3(1.1, 2, 6.1), "Regal: " + c, func(): Story.shelf(c))
	for i in 2:
		var x := 11.6 + i * 3.6
		gondel(b, n, st, x, -9.3, 6.0, ["bottle", "box", "box", "can"] if i == 0 else ["box", "box", "bottle", "box"], Vector2(0, 1))
		hang(b, n, x, 2.5, -6.3, 1.7, "Getränke" if i == 0 else "Säfte & Wasser")
		Sites.act(n, Vector3(x, 1, -9.3), Vector3(1.1, 2, 6.1), "Regal: Getränke", func(): Story.shelf("Getränke"))

## Kuehlwand mit Glastueren an der Rueckwand
static func kuehlwand(b: MB, n: Node3D, st: Stock) -> void:
	var L := 30.0
	var x0 := -19.2
	var xc := x0 + L * .5
	b.box(Vector3(xc, .11, -14.78), Vector3(L, .22, .78), Color(.16, .16, .17), "std", "bd")
	b.box(Vector3(xc, 2.18, -14.78), Vector3(L, .3, .80), WE, "std", "b")
	b.box(Vector3(xc, 2.18, -14.375), Vector3(L, .22, .02), GE, "std", "b")
	b.box(Vector3(xc, 1.15, -15.12), Vector3(L, 1.8, .03), Color(.90, .92, .93), "std", "b")
	b.box(Vector3(xc, 2.0, -14.52), Vector3(L - .1, .03, .05), Color(.93, .97, 1.0), "emit3", "t")
	for i in 7: b.box(Vector3(x0 + i * 5.0, 1.13, -14.78), Vector3(.06, 1.82, .76), WE, "std", "bd")
	for k in 5:
		var y := .24 + k * .345
		b.box(Vector3(xc, y, -14.86), Vector3(L, .018, .5), Color(.82, .85, .87), "metal", "b")
		b.box(Vector3(xc, y - .008, -14.602), Vector3(L, .045, .01), WE, "std", "b")
	b.box(Vector3(xc, 1.13, -14.405), Vector3(L, 1.8, .012), Color(.85, .92, .94), "glass", "tdrl")
	for i in 37: b.box(Vector3(x0 + i * L / 36.0, 1.13, -14.40), Vector3(.035, 1.8, .035), Color(.24, .25, .26), "metal", "btd")
	for q: float in [.24, 2.02]: b.box(Vector3(xc, q, -14.40), Vector3(L, .035, .035), Color(.24, .25, .26), "metal", "b")
	for i in 36:
		var hx := x0 + (i + (.86 if i % 2 == 0 else .14)) * L / 36.0
		b.box(Vector3(hx, 1.15, -14.365), Vector3(.022, .5, .03), Color(.75, .76, .78), "chrome", "b")
	for i in 6:
		var drink := i == 1 or i == 4
		for k in 5:
			var y := .25 + k * .345
			var so := ["box", "box", "jar", "bag"]
			if drink: so = ["bottle", "box", "can", "box"]
			line(st, Vector3(x0 + i * 5.0 + .05, y, -14.6), 0, 4.9, .29, .36, so, Vector2(.45, .75) if i % 2 == 0 else Vector2(-.05, .2), -.008)
		var c := "Getränke" if drink else "Frisches"
		var x := x0 + 2.5 + i * 5.0
		Sites.act(n, Vector3(x, 1.1, -14.7), Vector3(4.8, 2.1, .9), "Kühlregal: " + c, func(): Story.shelf(c))
		var ti: String = ["Milch & Joghurt", "Kalte Getränke", "Käse", "Wurst & Fleisch", "Kalte Getränke", "Salate & Feinkost"][i]
		Sites.sign_(n, Vector3(x, 2.18, -14.362), ti, .16, DK, 0, false)
	Sites._wall(n, Vector3(xc, 1.2, -14.8), Vector3(L, 2.4, .84))

## Tiefkuehltruhen als Inseln mit Glasdeckeln
static func truhen(b: MB, n: Node3D, st: Stock) -> void:
	for j in 2:
		var x := 1.2 + j * 3.6
		var z := -9.3
		for s: float in [-1.0, 1.0]:
			b.box(Vector3(x + s * .91, .45, z), Vector3(.08, .86, 6.0), WE, "std", "d")
			b.box(Vector3(x, .45, z + s * 2.96), Vector3(1.74, .86, .08), WE, "std", "d")
			b.box(Vector3(x + s * .955, .60, z), Vector3(.012, .16, 6.0), GE, "std", "td")
			b.box(Vector3(x + s * .955, .49, z), Vector3(.012, .04, 6.0), RD, "std", "td")
			b.box(Vector3(x + s * .955, .07, z), Vector3(.012, .14, 6.0), DK, "std", "td")
			b.box(Vector3(x + s * .46, .90, z), Vector3(.84, .012, 5.9), Color(.86, .93, .95), "glass")
			for i in 6: b.box(Vector3(x + s * .46, .905, z - 2.95 + i * 1.18), Vector3(.86, .03, .035), Color(.55, .57, .6), "metal", "d")
			for i in 5: b.box(Vector3(x + s * .82, .93, z - 2.36 + i * 1.18), Vector3(.03, .025, .4), DK, "rubber", "d")
			# liegende Packungen, Druck nach oben
			for i in 12:
				for k in 3:
					if st.r.randf() < .06: continue
					var c := bunt(st.r, .5, .72) if (i + j) % 3 > 0 else bunt(st.r, -.05, .15)
					var bs := Basis(Vector3.UP, s * PI * .5) * Basis(Vector3.RIGHT, -PI * .5) * Basis.from_scale(Vector3(.42, .26, .12))
					var p := Vector3(x + s * (.76 - k * .27) + s * .13, .52 + .05 * st.r.randf(), z - 2.72 + i * .49)
					st.put("box", Transform3D(bs, p), c)
		b.box(Vector3(x, .30, z), Vector3(1.8, .04, 5.9), Color(.88, .91, .93), "std", "d")
		b.box(Vector3(x, .62, z), Vector3(.05, .62, 5.9), WE, "std", "d")
		# Aufsatzbord ueber der Mitte
		for i in 3: b.box(Vector3(x, 1.25, z - 2.9 + i * 2.9), Vector3(.05, .7, .05), GR, "metal", "d")
		b.box(Vector3(x, 1.55, z), Vector3(.5, .03, 5.9), Color(.86, .86, .84), "std")
		for s: float in [-1.0, 1.0]:
			b.box(Vector3(x + s * .256, 1.545, z), Vector3(.012, .05, 5.9), GE, "std", "td")
			line(st, Vector3(x + s * .245, 1.567, z + s * 2.95), s * PI * .5, 5.9, .28, .22, ["box", "bag", "jar"], Vector2(0, .5), -.022)
		hang(b, n, x, 2.5, -6.3, 1.7, "Tiefkühl" if j == 0 else "Eis & Pizza")
		Sites.act(n, Vector3(x, .8, z), Vector3(2.0, 1.6, 6.1), "Tiefkühltruhe: Fertiggerichte", func(): Story.shelf("Fertiggerichte"))
		Sites._wall(n, Vector3(x, .8, z), Vector3(1.94, 1.6, 6.0))

## Kisten mit Obst und Gemuese; yaw = Blickrichtung der Schraege
static func kisten(b: MB, st: Stock, x0: float, z: float, yaw: float, num: int, off: int) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var ti := Basis(Vector3.RIGHT, .30)
	var fr := [[Color(.78, .08, .05), .085, 0], [Color(.95, .78, .12), .10, 1], [Color(.40, .62, .12), .085, 0], [Color(.95, .48, .05), .085, 0], [Color(.24, .46, .10), .19, 2], [Color(.75, .10, .06), .07, 0], [Color(.62, .44, .24), .08, 0], [Color(.90, .82, .20), .075, 0], [Color(.18, .36, .10), .10, 1], [Color(.32, .10, .24), .10, 1], [Color(.92, .42, .10), .08, 1]]
	for i in num:
		for k in 2:
			var o := Vector3(x0 + (i + .5) * .62, 0, z) + bs * Vector3(0, .98 - k * .16, -.18 + k * .42)
			var t := Transform3D(bs * ti, o)
			st.put("crate", t, WE)
			var f: Array = fr[(i + k * 4 + off) % fr.size()]
			var c: Color = f[0]
			var d: float = f[1]
			var mode: int = f[2]
			var cx := int(.54 / d)
			var cz := int(.34 / d)
			var sc := Vector3(d, d, d)
			if mode == 1:
				sc = Vector3(d * .5, d * .5, .30)
				cx = 9
				cz = 1
			for a in mini(cx, 7):
				for e in mini(cz, 4):
					var nx := mini(cx, 7)
					var nz := mini(cz, 4)
					var p := Vector3(-.27 + .54 * (a + .5) / nx, .13 + st.r.randf() * .025, -.17 + .34 * (e + .5) / nz)
					var cc := c.lightened(st.r.randf() * .15) if st.r.randf() > .4 else c.darkened(st.r.randf() * .18)
					st.put("ball", t * Transform3D(Basis(Vector3.UP, st.r.randf() * .5) * Basis.from_scale(sc), p), cc)
			st.put("tag", Transform3D(bs * ti * Basis.from_scale(Vector3(.13, .075, 1)), t * Vector3(0, .13, .205)), Color(1.0, .88, .15, st.r.randf()))
static func obst(b: MB, n: Node3D, st: Stock) -> void:
	# Wandtisch unter dem Fenster
	b.box(Vector3(-14.4, .36, -.72), Vector3(7.0, .72, .95), HZ, "wood", "d")
	b.box(Vector3(-14.4, .76, -.72), Vector3(7.1, .08, 1.0), HZ.darkened(.3), "wood")
	kisten(b, st, -17.8, -.70, PI, 11, 0)
	Sites._wall(n, Vector3(-14.4, .55, -.75), Vector3(7.1, 1.1, 1.05))
	# Insel, von zwei Seiten
	b.box(Vector3(-14.4, .36, -3.75), Vector3(6.3, .72, 1.6), HZ, "wood", "d")
	b.box(Vector3(-14.4, .76, -3.75), Vector3(6.4, .08, 1.66), HZ.darkened(.3), "wood")
	b.box(Vector3(-14.4, 1.12, -3.75), Vector3(6.3, .55, .05), HZ, "wood", "d")
	kisten(b, st, -17.5, -3.33, 0, 10, 3)
	kisten(b, st, -17.5, -4.17, PI, 10, 6)
	Sites._wall(n, Vector3(-14.4, .6, -3.75), Vector3(6.4, 1.2, 1.7))
	hang(b, n, -14.4, 2.5, -3.75, 2.6, "Obst & Gemüse", true)
	# Waage
	b.box(Vector3(-10.7, .45, -.6), Vector3(.5, .9, .5), WE, "std", "d")
	b.box(Vector3(-10.7, .94, -.62), Vector3(.4, .06, .4), Color(.7, .71, .72), "chrome")
	b.box(Vector3(-10.7, 1.2, -.45), Vector3(.36, .26, .05), DK)
	b.box(Vector3(-10.7, 1.2, -.478), Vector3(.31, .21, .01), Color(.35, .62, .40), "emit", "f")
	Sites._wall(n, Vector3(-10.7, .6, -.6), Vector3(.5, 1.2, .5))
	for q: float in [-.9, -3.75]: Sites.act(n, Vector3(-14.4, .8, q), Vector3(7, 1.4, 1.3 if q > -2 else 1.9), "Obst & Gemüse", func(): Story.shelf("Obst & Gemüse"))

## Backstation: Klappenregal an der linken Wand
static func brot(b: MB, n: Node3D, st: Stock) -> void:
	var o := b.xf
	b.xf = o * Transform3D(Basis(Vector3.UP, PI * .5), Vector3(-19.58, 0, -6.4))
	# x laeuft jetzt nach -z, +z zeigt in den Laden
	var w := 7.2
	b.box(Vector3(w * .5, .33, .33), Vector3(w, .66, .66), HZ, "wood", "bd")
	b.box(Vector3(w * .5, 1.35, .03), Vector3(w, 1.5, .05), HZ.darkened(.25), "wood", "bd")
	b.box(Vector3(w * .5, 2.16, .34), Vector3(w + .06, .18, .72), HZ, "wood", "b")
	b.box(Vector3(w * .5, 2.05, .5), Vector3(w - .1, .025, .06), Color(1, .84, .58), "emit3", "t")
	for i in 10: b.box(Vector3(w * i / 9.0, 1.35, .33), Vector3(.035, 1.46, .64), HZ, "wood", "bd")
	for k in 4: b.box(Vector3(w * .5, .68 + k * .355, .33), Vector3(w, .025, .62), HZ.lightened(.1), "wood", "b")
	for i in 9:
		for k in 4:
			var cx := w * (i + .5) / 9.0
			var y := .68 + k * .355
			# Klappe aus Acryl mit Griff und Zange
			b.quad(Vector3(cx - .37, y + .03, .66), Vector3(cx + .37, y + .03, .66), Vector3(cx + .37, y + .30, .60), Vector3(cx - .37, y + .30, .60), Color(.92, .95, .95), "glass")
			b.box(Vector3(cx, y + .055, .672), Vector3(.7, .035, .02), Color(.2, .2, .2), "std", "b")
			b.box(Vector3(cx, y - .01, .652), Vector3(.72, .06, .012), WE, "std", "b")
			var kind := (i * 2 + k * 3) % 4
			var col := [Color(.62, .38, .16), Color(.48, .27, .12), Color(.76, .54, .27), Color(.55, .28, .10)][kind] as Color
			var num := [6, 3, 8, 6][kind] as int
			for a in num:
				var fx := cx - .3 + .6 * (a % 4 + .5) / 4.0 if num > 3 else cx - .24 + a * .24
				var sc := Vector3(.12, .08, .13) if num > 3 else Vector3(.2, .13, .36)
				if kind == 3: sc = Vector3(.07, .06, .34)
				if kind == 3: fx = cx - .28 + a * .11
				var fz := .46 if num < 8 or a < 4 else .3
				if kind == 0 and a > 3: fz = .3
				st.put("ball", b.xf * Transform3D(Basis(Vector3.UP, st.r.randf_range(-.2, .2)) * Basis.from_scale(sc), Vector3(fx, y + .02 + sc.y * .5, fz)), col.lightened(st.r.randf() * .12))
			st.put("tag", b.xf * Transform3D(Basis.from_scale(Vector3(.13, .05, 1)), Vector3(cx, y - .01, .662)), Color(1.0, .9, .35, st.r.randf()))
	# Tueten und Handschuhe
	b.box(Vector3(w + .3, .55, .3), Vector3(.45, 1.1, .5), HZ, "wood", "bd")
	b.box(Vector3(w + .3, 1.2, .3), Vector3(.3, .2, .3), Color(.72, .55, .36), "std", "bd")
	b.xf = o
	b.box(Vector3(-18.86, 2.16, -10.0), Vector3(.02, .15, 7.2), GE, "std", "l")
	Sites.sign_(n, Vector3(-18.84, 2.16, -10.0), "Backstation – ofenfrisch", .14, DK, PI * .5, false)
	Sites.act(n, Vector3(-19.2, 1.1, -10.0), Vector3(.9, 2.2, 7.2), "Backstation: Brot & Backwaren", func(): Story.shelf("Brot & Backwaren"))
	Sites._wall(n, Vector3(-19.24, 1.1, -10.15), Vector3(.7, 2.2, 7.6))

## Aktionspaletten und Wuehltische
static func aktion(b: MB, n: Node3D, st: Stock) -> void:
	var wa := ["Kaffee Bergkrone", "Nudeln Nonnina"]
	var pr := ["4,99 €", "0,79 €"]
	for j in 2:
		var x := -8.2 + j * 3.7
		var z := -3.0
		for i in 3: b.box(Vector3(x, .05, z - .33 + i * .33), Vector3(1.2, .10, .1), HZ, "wood", "d")
		b.box(Vector3(x, .125, z), Vector3(1.2, .03, .8), HZ.lightened(.1), "wood")
		var c := [Color(.42, .16, .08), Color(.10, .28, .62)][j] as Color
		for k in 4:
			for i in 6:
				for s in 2:
					if k == 3 and st.r.randf() < .35: continue
					c.a = .13 + .3 * j
					var yaw := 0.0 if s == 0 else PI
					st.put("box", ort(Vector3(x - .5 + i * .2, .14 + k * .25, z + (.2 if s == 0 else -.2)), yaw, Vector3(.19, .245, .38)), c)
		b.rod(Vector3(x, .1, z), Vector3(x, 1.95, z), .016, GR, 6, "metal")
		offer(b, n, Vector3(x, 1.75, z + .03), wa[j], pr[j])
		b.box(Vector3(x, 1.75, z + .005), Vector3(.78, .56, .02), RD)
		Sites._wall(n, Vector3(x, .6, z), Vector3(1.2, 1.2, .82))
	# Aktionstische mit Wochenware
	for j in 3:
		var z := -7.5 - j * 1.75
		b.box(Vector3(8.4, .7, z), Vector3(1.9, .05, 1.7), WE)
		for s: float in [-1.0, 1.0]:
			b.box(Vector3(8.4 + s * .95, .78, z), Vector3(.03, .2, 1.7), GE)
			b.box(Vector3(8.4, .78, z + s * .85), Vector3(1.9, .2, .03), GE)
			for q: float in [-.75, .75]: b.box(Vector3(8.4 + s * .85, .34, z + q), Vector3(.05, .68, .05), GR, "metal", "td")
		for i in 26:
			var k: String = ["box", "bag", "box"][i % 3]
			var sc := Vector3(st.r.randf_range(.16, .3), st.r.randf_range(.12, .22), st.r.randf_range(.1, .16))
			st.put(k, Transform3D(Basis(Vector3.UP, st.r.randf() * TAU) * Basis(Vector3.RIGHT, -st.r.randf_range(.6, 1.5)) * Basis.from_scale(sc), Vector3(8.4 + st.r.randf_range(-.72, .72), .78 + st.r.randf() * .1, z + st.r.randf_range(-.62, .62))), bunt(st.r))
		Sites._wall(n, Vector3(8.4, .45, z), Vector3(1.95, .9, 1.75))
	offer(b, n, Vector3(8.4, 1.75, -6.7), "AKTION", "2,49 €")
	b.rod(Vector3(8.4, .7, -6.72), Vector3(8.4, 2.0, -6.72), .014, GR, 6, "metal")
	hang(b, n, 8.4, 2.5, -9.3, 1.9, "Angebote der Woche", true)

## Getraenkekisten an der rechten Wand, Lagertuer
static func getraenke(b: MB, n: Node3D, st: Stock) -> void:
	var pal := [Color(.10, .30, .16), Color(.65, .10, .08), Color(.12, .20, .52), Color(.72, .50, .08), Color(.30, .16, .08)]
	for i in 21:
		var c: Color = pal[int(i / 3.0) % 5]
		for k in 5 - (i * 7) % 3:
			for d in 2:
				if d == 1 and k < 2: continue
				c.a = .3 + .1 * float(int(i / 3.0) % 5)
				st.put("box", ort(Vector3(19.0 - .3 * (1 - d) + .22 * d, .02 + k * .3, -5.4 - i * .43), -PI * .5, Vector3(.41, .29, .32)), c)
	b.box(Vector3(19.05, .01, -9.7), Vector3(1.0, .02, 9.3), Color(.35, .35, .36), "std", "d")
	Sites._wall(n, Vector3(19.05, .8, -9.7), Vector3(1.05, 1.6, 9.3))
	Sites.act(n, Vector3(19.0, .9, -9.7), Vector3(1.1, 1.7, 9.3), "Getränkekisten: Getränke", func(): Story.shelf("Getränke"))
	Sites.sign_(n, Vector3(19.54, 2.75, -9.7), "Getränkemarkt", .30, RD, -PI * .5, false)
	# Lagertuer, Feuerloescher
	b.box(Vector3(12.4, 1.08, -15.14), Vector3(1.2, 2.16, .08), GR, "metal", "b")
	b.box(Vector3(12.4, 1.05, -15.11), Vector3(1.05, 2.08, .08), Color(.80, .81, .82), "std", "b")
	b.box(Vector3(12.4, 1.55, -15.07), Vector3(.3, .4, .03), DK, "dglass", "b")
	b.rod(Vector3(12.82, 1.0, -15.03), Vector3(12.68, 1.0, -15.03), .015, GR, 6, "chrome")
	Sites.sign_(n, Vector3(12.4, 1.9, -15.06), "Nur Personal", .10, DK, 0, false)
	b.cyl(Vector3(13.6, .75, -15.05), .08, .5, RD, 10, "paint")
	b.box(Vector3(13.6, 1.75, -15.15), Vector3(.25, .25, .02), RD, "emit", "b")
	# Rollbehaelter
	for j in 2:
		var x := 15.2 + j * 1.5
		for s: float in [-1.0, 1.0]:
			for i in 4: b.rod(Vector3(x + s * .4, .12, -14.9 + i * .22), Vector3(x + s * .4, 1.7, -14.9 + i * .22), .01, GR, 4, "chrome")
		b.box(Vector3(x, .14, -14.57), Vector3(.84, .04, .7), GR, "metal")
		for k in 3: st.put("box", ort(Vector3(x + .02 * k, .16 + k * .42, -14.57), 0, Vector3(.7, .4, .55)), Color(.66, .48, .30, .30 + .2 * k))
		Sites._wall(n, Vector3(x, .85, -14.57), Vector3(.86, 1.7, .72))

## Kasse, Kunden laufen auf der linken Seite (-x) nach vorn (+z)
static func kasse(b: MB, st: Stock, x: float, z: float, nr: int) -> void:
	var o := b.xf
	b.xf = o * Transform3D(Basis(), Vector3(x, 0, z))
	b.box(Vector3(0, .40, 0), Vector3(.70, .80, 2.8), Color(.88, .88, .86), "std", "d")
	b.box(Vector3(-.36, .55, 0), Vector3(.02, .22, 2.8), GE, "std", "r")
	b.box(Vector3(-.365, .41, 0), Vector3(.02, .05, 2.8), RD, "std", "r")
	b.box(Vector3(0, .82, 0), Vector3(.76, .05, 2.84), Color(.60, .61, .62), "metal")
	# Band mit Rollen
	b.box(Vector3(-.04, .852, -.62), Vector3(.50, .02, 1.5), Color(.05, .05, .055), "rubber", "d")
	for q: float in [-1.38, .14]: b.rod(Vector3(-.29, .845, q), Vector3(.21, .845, q), .022, GR, 8, "chrome")
	for q: float in [-.32, .24]: b.box(Vector3(q, .87, -.62), Vector3(.035, .06, 1.52), Color(.70, .71, .72), "metal", "d")
	# Warentrenner
	for q: float in [-.85, -.2]:
		b.box(Vector3(-.04, .885, q), Vector3(.46, .045, .045), GE)
		b.box(Vector3(-.04, .885, q), Vector3(.2, .05, .05), RD)
	# Scanner, Waage, Ablage
	b.box(Vector3(-.04, .853, .42), Vector3(.42, .012, .40), Color(.75, .76, .78), "chrome", "d")
	b.box(Vector3(-.04, .862, .42), Vector3(.2, .006, .16), Color(.10, .02, .02), "dglass", "d")
	b.box(Vector3(-.04, .855, .98), Vector3(.60, .012, .7), Color(.72, .73, .74), "metal", "d")
	# Bildschirm fuer die Kassenkraft und Kundenanzeige
	b.rod(Vector3(.2, .84, .74), Vector3(.2, 1.26, .74), .018, DK, 6)
	b.box(Vector3(.22, 1.32, .72), Vector3(.035, .26, .36), DK)
	b.box(Vector3(.241, 1.32, .72), Vector3(.006, .22, .32), Color(.30, .50, .72), "emit", "l")
	for i in 3: b.box(Vector3(.246, 1.38 - i * .05, .70), Vector3(.004, .02, .22 - i * .05), Color(.95, .95, .95), "emit", "l")
	b.box(Vector3(.17, 1.42, .72), Vector3(.03, .1, .24), DK)
	b.box(Vector3(.153, 1.42, .72), Vector3(.006, .07, .2), Color(.25, .85, .45), "emit", "r")
	# Kartengeraet und Bondrucker
	b.rod(Vector3(-.28, .84, .72), Vector3(-.28, 1.02, .72), .014, GR, 6, "metal")
	b.box(Vector3(-.29, 1.07, .72), Vector3(.05, .17, .085), DK)
	b.box(Vector3(-.317, 1.115, .72), Vector3(.005, .05, .065), Color(.45, .75, .85), "emit", "r")
	for i in 3: b.box(Vector3(-.317, 1.065 - i * .02, .72), Vector3(.005, .012, .06), GR, "std", "r")
	b.box(Vector3(.22, .91, 1.02), Vector3(.18, .14, .2), DK)
	b.box(Vector3(.22, 1.0, 1.0), Vector3(.08, .06, .005), Color(.96, .96, .94))
	# Kassenlade
	b.box(Vector3(.36, .70, .5), Vector3(.03, .14, .42), DK)
	# Nummer am Mast
	b.rod(Vector3(.3, .84, -1.3), Vector3(.3, 2.35, -1.3), .02, GR, 6, "chrome")
	b.box(Vector3(.3, 2.42, -1.3), Vector3(.34, .34, .12), Color(.95, .82, .15) if nr == 2 else Color(.45, .42, .3), "emit" if nr == 2 else "std")
	# Rueckwand der Kassenbox mit Suesswarenregal zur naechsten Gasse
	b.box(Vector3(1.32, .62, -.05), Vector3(.03, 1.24, 2.5), WE, "std", "d")
	for k in 4:
		b.box(Vector3(1.44, .12 + k * .29, -.05), Vector3(.22, .018, 2.5), Color(.85, .85, .83), "std")
		b.box(Vector3(1.556, .115 + k * .29, -.05), Vector3(.01, .045, 2.5), GE, "std", "td")
	b.box(Vector3(.85, .02, .35), Vector3(.8, .04, 1.4), Color(.12, .12, .13), "rubber", "d")
	if nr != 2:
		b.cyl(Vector3(.85, .5, .35), .2, .06, DK, 12, "leather")
		b.rod(Vector3(.85, .04, .35), Vector3(.85, .5, .35), .03, GR, 6, "chrome")
		b.box(Vector3(-.75, .95, -1.3), Vector3(.75, .05, .02), RD)
	b.xf = o
	for k in 4: line(st, Vector3(x + 1.545, .132 + k * .29, z + 1.2), PI * .5, 2.5, .2, .2, ["box", "bag", "box", "can"], Vector2(.8, 1.3), -.018)
	if nr == 2:
		for i in 6: st.put(["box", "bottle", "bag", "can", "box", "jar"][i], ort(Vector3(x - .1 + .06 * (i % 3), .864, z - 1.25 + i * .19 + (.1 if i > 2 else 0.0)), -.8 + i * .5, Vector3(.12, .2, .08) if i % 2 == 0 else Vector3.ONE), bunt(st.r))
static func kassen(b: MB, n: Node3D, st: Stock) -> void:
	for i in 3:
		var x := 1.6 + i * 3.6
		var z := -3.15
		kasse(b, st, x, z, i + 1)
		Sites.sign_(n, Vector3(x + .3, 2.42, z - 1.365), str(i + 1), .26, DK, PI, false)
		Sites._wall(n, Vector3(x, .5, z), Vector3(.76, 1.0, 2.84))
		Sites._wall(n, Vector3(x + 1.43, .6, z - .05), Vector3(.26, 1.2, 2.5))
	for i in 3: Sites.act(n, Vector3(1.6 + i * 3.6, 1.0, -3.15), Vector3(.9, 1.2, 2.8), "Bezahlen" if i == 1 else "Kasse %d" % (i + 1), func(): Story.kasse(i))
	# Kassenschild
	hang(b, n, 5.4, 2.95, -4.75, 5.2, "Kasse – bitte Trenner benutzen", true)

## Koerbe, Einkaufswagen, Pfandautomat
static func eingang(b: MB, n: Node3D, st: Stock) -> void:
	for j in 2:
		var x := 15.0 + j * .52
		for k in 7:
			var y := .06 + k * .075
			b.box(Vector3(x, y + .1, -.62), Vector3(.44 + k * .002, .055, .32), RD if k % 2 == 0 else RD.darkened(.15), "std", "d")
		b.box(Vector3(x, .71, -.62), Vector3(.38, .01, .26), DK, "std", "d")
		b.rod(Vector3(x - .2, .74, -.62), Vector3(x + .2, .74, -.62), .012, DK, 6)
	Sites._wall(n, Vector3(15.26, .4, -.62), Vector3(1.0, .8, .4))
	for i in 9: st.put("cart", ort(Vector3(16.6 + i * .27, 0, -.75), PI * .5, Vector3.ONE), WE)
	b.rod(Vector3(16.2, .55, -.36), Vector3(19.4, .55, -.36), .025, GR, 8, "chrome")
	for q: float in [16.2, 19.4]: b.rod(Vector3(q, 0, -.36), Vector3(q, .55, -.36), .025, GR, 8, "chrome")
	Sites._wall(n, Vector3(17.7, .55, -.72), Vector3(3.2, 1.1, .66))
	# Pfandautomat an der rechten Wand
	b.box(Vector3(19.15, 1.05, -3.1), Vector3(.84, 2.1, 1.3), Color(.82, .83, .84), "std", "rd")
	b.box(Vector3(18.725, 1.86, -3.1), Vector3(.02, .42, 1.3), GE, "std", "r")
	b.box(Vector3(18.725, 1.62, -3.1), Vector3(.02, .05, 1.3), RD, "std", "r")
	var o := b.xf
	b.xf = o * Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(18.73, 0, -3.1))
	b.torus(Vector3(-.2, 1.22, .01), .17, .03, Color(.25, .75, .35), 20, "emit", Basis(Vector3.RIGHT, PI * .5))
	b.lathe(Vector3(-.2, 1.22, -.02), [Vector2(.16, .03), Vector2(.13, -.0), Vector2(0, .005)], Color(.03, .03, .035), 18, "two", Basis(Vector3.RIGHT, PI * .5))
	b.box(Vector3(.33, 1.32, .01), Vector3(.34, .24, .02), DK)
	b.box(Vector3(.33, 1.32, .023), Vector3(.30, .20, .005), Color(.25, .50, .70), "emit", "b")
	b.box(Vector3(.33, 1.08, .015), Vector3(.1, .06, .03), Color(.2, .7, .3), "emit", "b")
	b.box(Vector3(.33, .95, .01), Vector3(.14, .03, .02), DK)
	b.box(Vector3(0, .45, .01), Vector3(1.1, .7, .02), Color(.70, .71, .72), "metal", "b")
	b.box(Vector3(-.2, .45, .02), Vector3(.5, .4, .02), Color(.05, .05, .06), "std", "b")
	b.xf = o
	Sites.sign_(n, Vector3(18.71, 1.87, -3.1), "PFAND", .30, RD, -PI * .5, false)
	Sites._wall(n, Vector3(19.15, 1.05, -3.1), Vector3(.88, 2.1, 1.34))
	# Tuete mit Leergut
	b.box(Vector3(18.6, .22, -4.1), Vector3(.3, .44, .4), Color(.15, .35, .62), "std", "d")
	for i in 4: st.put("bottle", ort(Vector3(18.52 + .1 * (i % 2), .22, -4.2 + .1 * i), 0, Vector3.ONE), Color(.55, .75, .85, .2 * i))
	# Prospektstaender
	b.box(Vector3(10.4, .7, -.55), Vector3(.5, 1.4, .25), GE, "std", "d")
	for k in 3: st.put("box", ort(Vector3(10.4, .3 + k * .36, -.68), PI, Vector3(.4, .3, .03)), Color(.85, .12, .08, .1 + .3 * k))
	Sites._wall(n, Vector3(10.4, .7, -.55), Vector3(.5, 1.4, .3))

static func leute(n: Node3D) -> void:
	Npc.make(n, "Netto-Kassierer", Looks.cast("Kassierer"), Vector3(6.05, 0, -2.8), -PI / 2, "idle", func(): Story.talk("Kassierer"), "Bezahlen / reden")
	var ps := [Vector3(-13.45, 0, -8.0), Vector3(-11.35, 0, -10.4), Vector3(-3.6, 0, -7.6), Vector3(-15.6, 0, -5.15)]
	var ya := [PI * .5, -PI * .5, PI * .5, 0.0]
	for i in 4:
		var p: Vector3 = ps[i]
		var y: float = ya[i]
		var c := Npc.make(n, "", Looks.rnd(400 + i, "npc"), p, y, "look")
		c.face = false
		c.collision_layer = 0 # Kunden versperren die Gaenge nicht
