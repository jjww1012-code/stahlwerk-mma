class_name Human extends Node3D
## Mensch: zur Laufzeit aus Reglern geformt, eigenes Skelett, Animation, IK, Ragdoll.  Blickrichtung = +Z
const F := "res://data/human/"
static var B: Dictionary = {}
static var mx := Mutex.new()
static var assets := {}
static var texc := {}
static func data() -> Dictionary:
	mx.lock()
	if B.is_empty():
		var p := Pack.open(F + "base.bin"); var t := Pack.open(F + "targets.bin"); var m := Pack.open(F + "masks.bin"); var a := Pack.open(F + "anims.bin"); var d := {}
		d.v = p.v3("v"); d.rv = p.i32("rv"); d.uv = p.v2("uv"); d.i = p.i32("i"); d.j = p.i32("j"); d.bi = p.i32("bi"); d.bw = p.f32("bw"); d.bones = p.meta["bones"]; d.par = p.meta["par"]
		d.t = t.meta["t"]; d.ti = t.i32("i"); d.td = t.v3("d"); d.m = m.raw("m"); d.so = m.f32("so"); d.go = m.f32("go"); d.n0 = m.v3("n"); d.fs = m.i32("fs"); d.fg = m.i32("fg"); d.fh = m.i32("fh"); d.fb = m.i32("fb"); d.nohead = m.i32("nohead")
		d.clips = a.meta["clips"]; var q := a.f32("q"); var qq: Array[Quaternion] = []; qq.resize(q.size() / 4)
		for i in qq.size(): qq[i] = Quaternion(q[i * 4], q[i * 4 + 1], q[i * 4 + 2], q[i * 4 + 3])
		d.q = qq; d.p = a.v3("p"); var bx := PackedInt32Array(); for n in a.meta["bones"]: bx.append(d.bones.find(n))
		d.ab = bx; d.idx = {}; for i in d.bones.size(): d.idx[d.bones[i]] = i
		var n: int = d.rv.size(); var sb := PackedInt32Array(); var sw := PackedFloat32Array(); sb.resize(n * 4); sw.resize(n * 4); var c0 := PackedFloat32Array(); c0.resize(n * 3); var c1 := PackedByteArray(); c1.resize(n * 4); var cn := PackedColorArray(); cn.resize(n)
		for i in n:
			var b: int = d.rv[i]
			for k in 4: sb[i * 4 + k] = d.bi[b * 4 + k]; sw[i * 4 + k] = d.bw[b * 4 + k]
			var v: Vector3 = d.v[b]; c0[i * 3] = v.x; c0[i * 3 + 1] = v.y; c0[i * 3 + 2] = v.z; c1[i * 4] = d.m[b * 8]; c1[i * 4 + 1] = maxi(maxi(d.m[b * 8 + 1], d.m[b * 8 + 2]), maxi(d.m[b * 8 + 3], d.m[b * 8 + 4])); c1[i * 4 + 2] = 0; c1[i * 4 + 3] = d.m[b * 8 + 6]; var nn: Vector3 = d.n0[b] * .5 + Vector3(.5, .5, .5); cn[i] = Color(nn.x, nn.y, nn.z)
		d.sb = sb; d.sw = sw; d.c0 = c0; d.c1 = c1; d.cn = cn; B = d
	mx.unlock(); return B
static func asset(n: String) -> Pack:
	mx.lock()
	if not assets.has(n): assets[n] = Pack.open(F + "a_" + n + ".bin")
	var r: Pack = assets[n]; mx.unlock(); return r
static func tex(n: String) -> Texture2D:
	mx.lock()
	if not texc.has(n): texc[n] = World.load_tex(F + "tex/" + n)
	var r: Texture2D = texc[n]; mx.unlock(); return r
# ---------------------------------------------------------------- Aussehen
const DEF := {"name": "Kämpfer", "sex": 0.0, "age": .15, "muscle": .7, "weight": .5, "cm": 180.0, "eth": [1.0, 0.0, 0.0], "shape": "", "t": {}, "skin": "young_caucasian_male", "tint": [1.0, 1.0, 1.0], "eye": "brown_eye", "brow": "brow1", "hair": "", "hairc": [.05, .032, .022], "grey": 0.0, "buzz": .8, "hlen": 0.0, "curl": 0.0, "fade": 0.0,
	"beard": {"stub": 0.3, "chin": 0.0, "jaw": 0.0, "mus": 0.0, "side": 0.0, "dens": .9}, "beardc": [.05, .032, .022], "tat": [], "tattext": "", "bodyhair": 0.0, "freckles": 0.0, "scar": 0.0, "shorts": [.05, .05, .06], "shorts2": [.8, .1, .08], "pat": 1, "hem": .62, "gloves": [.05, .05, .05], "outfit": "fight", "top": [1.0, 1.0, 1.0], "toptint": 0.0, "pants": [.2, .25, .35], "pantstint": 0.0, "shoes": "shoes01", "hat": "", "lefty": false}
static func full(a: Dictionary) -> Dictionary:
	var r := DEF.duplicate(true)
	for k in a: r[k] = a[k].duplicate(true) if a[k] is Dictionary or a[k] is Array else a[k]
	return r
const ZONES := {"Brust": [0, Vector3(0, .42, .12), Vector3(1, 0, 0), Vector3(0, 1, 0), .13], "Brust links": [0, Vector3(.075, .44, .11), Vector3(1, 0, 0), Vector3(0, 1, 0), .06], "Brust rechts": [0, Vector3(-.075, .44, .11), Vector3(1, 0, 0), Vector3(0, 1, 0), .06], "Bauch": [0, Vector3(0, .20, .11), Vector3(1, 0, 0), Vector3(0, 1, 0), .10], "Rücken": [0, Vector3(0, .40, -.08), Vector3(-1, 0, 0), Vector3(0, 1, 0), .16], "Nacken": [0, Vector3(0, .575, -.06), Vector3(-1, 0, 0), Vector3(0, 1, 0), .05],
	"Hals links": [0, Vector3(.055, .61, .02), Vector3(0, 0, -1), Vector3(0, 1, 0), .04], "Hals rechts": [0, Vector3(-.055, .61, .02), Vector3(0, 0, 1), Vector3(0, 1, 0), .04], "Oberarm links": [1, Vector3(.240, .437, .014), Vector3(.636, -.772, -.009), Vector3(.77, .636, 0), .10], "Oberarm rechts": [1, Vector3(-.240, .437, .014), Vector3(-.636, -.772, -.009), Vector3(-.77, .636, 0), .10],
	"Unterarm links": [1, Vector3(.372, .297, .095), Vector3(.519, -.457, .721), Vector3(.72, .69, -.08), .10], "Unterarm rechts": [1, Vector3(-.372, .297, .095), Vector3(-.519, -.457, .721), Vector3(-.72, .69, -.08), .10], "Hand links": [0, Vector3(.455, .225, .225), Vector3(.45, -.52, -.72), Vector3(-.35, .63, -.69), .035], "Hand rechts": [0, Vector3(-.455, .225, .225), Vector3(.45, .52, .72), Vector3(.35, .63, -.69), .035],
	"Oberschenkel links": [1, Vector3(.137, -.24, .02), Vector3(.114, -.993, .047), Vector3(0, .05, 1), .12], "Oberschenkel rechts": [1, Vector3(-.137, -.24, .02), Vector3(-.114, -.993, .047), Vector3(0, .05, 1), .12], "Wade links": [1, Vector3(.19, -.55, .01), Vector3(.163, -.982, -.086), Vector3(0, -.09, 1), .13], "Wade rechts": [1, Vector3(-.19, -.55, .01), Vector3(-.163, -.982, -.086), Vector3(0, -.09, 1), .13], "Gesicht links": [0, Vector3(.045, .698, .125), Vector3(.8, 0, -.6), Vector3(0, 1, 0), .013], "Gesicht rechts": [0, Vector3(-.045, .698, .125), Vector3(.8, 0, .6), Vector3(0, 1, 0), .013], "Stirn": [0, Vector3(0, .775, .15), Vector3(1, 0, 0), Vector3(0, 1, 0), .028]}
static func weights(a: Dictionary) -> Array:
	var w := []; var sx: float = a.sex; var m: float = clampf(a.muscle, 0, 1); var g: float = clampf(a.weight, 0, 1.3); var age: float = a.age; var hm = (a.cm - 176.0) / 34.0
	var mb := {"min": maxf(0, 1 - 2 * m), "max": maxf(0, 2 * m - 1)}; mb["average"] = 1.0 - mb["min"] - mb["max"]; var gb := {"min": maxf(0, 1 - 2 * g), "max": maxf(0, 2 * g - 1)}; gb["average"] = 1.0 - gb["min"] - minf(1.0, gb["max"])
	for s in [["male", 1.0 - sx], ["female", sx]]:
		if s[1] < .01: continue
		for y in [["young", 1.0 - age], ["old", age]]:
			for k in mb: for q in gb:
				var f: float = s[1] * y[1] * mb[k] * gb[q]; if f < .004: continue
				var kk: String = "average" if s[0] == "female" and k == "max" else k; var yy: String = "young" if s[0] == "female" else y[0]; w.append(["mac/%s-%s-%s-%s" % [s[0], yy, kk, q], f])
				w.append(["hgt/%s-%s-%s-%s" % [s[0], kk, q, "max" if hm > 0 else "min"], f * clampf(absf(hm), 0, 1.0)])
		var e: Array = a.eth; var es: float = maxf(.001, e[0] + e[1] + e[2])
		for i in 3: for y in [["young", 1.0 - age], ["old", age]]: w.append(["eth/%s-%s-%s" % [["caucasian", "african", "asian"][i], s[0], y[0]], e[i] / es * s[1] * y[1]])
	for k in a.t:
		var v: float = a.t[k]; if absf(v) < .01: continue
		var pr: Array = PAIRS.get(k, []); if pr.is_empty(): continue
		w.append([pr[1] if v > 0 else pr[0], absf(v)])
	return w
static func _p(b: String, lo := "decr", hi := "incr") -> Array: return [b + "-" + lo, b + "-" + hi]
static var PAIRS := {
	"Kopfbreite": _p("head/head-scale-horiz"), "Kopfhöhe": _p("head/head-scale-vert"), "Kopftiefe": _p("head/head-scale-depth"), "Gesichtsfett": _p("head/head-fat"), "Rund / Eckig": ["head/head-round", "head/head-square"], "Oval / Kantig": ["head/head-oval", "head/head-rectangular"], "Dreieck / V-Form": ["head/head-triangular", "head/head-invertedtriangular"], "Hinterkopf": _p("head/head-back-scale-depth"), "Gesichtsalter": _p("head/head-age"),
	"Stirnhöhe": _p("forehead/forehead-scale-vert"), "Stirnwölbung": _p("forehead/forehead-nubian"), "Schläfen": _p("forehead/forehead-temple"), "Stirn vor": ["forehead/forehead-trans-backward", "forehead/forehead-trans-forward"],
	"Brauenwinkel": ["eyebrows/eyebrows-angle-down", "eyebrows/eyebrows-angle-up"], "Brauenhöhe": ["eyebrows/eyebrows-trans-down", "eyebrows/eyebrows-trans-up"], "Brauenwulst": ["eyebrows/eyebrows-trans-backward", "eyebrows/eyebrows-trans-forward"],
	"Augengröße": _p("eyes/eye-scale"), "Augenabstand": ["eyes/eye-trans-in", "eyes/eye-trans-out"], "Augenhöhe": ["eyes/eye-trans-down", "eyes/eye-trans-up"], "Lidöffnung": _p("eyes/eye-height2"), "Lidöffnung innen": _p("eyes/eye-height1"), "Lidöffnung außen": _p("eyes/eye-height3"), "Innenwinkel": ["eyes/eye-corner1-down", "eyes/eye-corner1-up"], "Außenwinkel": ["eyes/eye-corner2-down", "eyes/eye-corner2-up"], "Schlupflid": ["eyes/eye-eyefold-up", "eyes/eye-eyefold-down"], "Lidfalte": ["eyes/eye-eyefold-concave", "eyes/eye-eyefold-convex"], "Mandelform": ["eyes/eye-epicanthus-out", "eyes/eye-epicanthus-in"], "Tränensäcke": _p("eyes/eye-bag"), "Augentiefe": ["eyes/eye-push1-out", "eyes/eye-push1-in"],
	"Nasenlänge": _p("nose/nose-scale-vert"), "Nasenbreite": _p("nose/nose-scale-horiz"), "Nasentiefe": _p("nose/nose-scale-depth"), "Nasenvolumen": _p("nose/nose-volume"), "Nasenhöcker": _p("nose/nose-hump"), "Nasenkrümmung": ["nose/nose-curve-concave", "nose/nose-curve-convex"], "Nasenrücken oben": _p("nose/nose-width1"), "Nasenrücken Mitte": _p("nose/nose-width2"), "Nasenrücken unten": _p("nose/nose-width3"), "Nasenspitze": ["nose/nose-point-down", "nose/nose-point-up"], "Nasenspitze breit": _p("nose/nose-point-width"), "Nasenflügel": _p("nose/nose-flaring"), "Nasenlöcher": _p("nose/nose-nostrils-width"), "Nasenwurzel": _p("nose/nose-greek"), "Nasenbasis": ["nose/nose-base-down", "nose/nose-base-up"], "Nasenhöhe": ["nose/nose-trans-down", "nose/nose-trans-up"], "Boxernase": ["nose/nose-compression-uncompress", "nose/nose-compression-compress"],
	"Mundbreite": _p("mouth/mouth-scale-horiz"), "Mundhöhe": ["mouth/mouth-trans-down", "mouth/mouth-trans-up"], "Lippen gesamt": _p("mouth/mouth-scale-vert"), "Oberlippe": _p("mouth/mouth-upperlip-volume"), "Unterlippe": _p("mouth/mouth-lowerlip-volume"), "Oberlippe Höhe": _p("mouth/mouth-upperlip-height"), "Unterlippe Höhe": _p("mouth/mouth-lowerlip-height"), "Mundwinkel": ["mouth/mouth-angles-down", "mouth/mouth-angles-up"], "Amorbogen": _p("mouth/mouth-cupidsbow"), "Grübchen": ["mouth/mouth-dimples-out", "mouth/mouth-dimples-in"], "Lachfalten": ["mouth/mouth-laugh-lines-out", "mouth/mouth-laugh-lines-in"], "Mund vor": ["mouth/mouth-trans-backward", "mouth/mouth-trans-forward"],
	"Wangenknochen": _p("cheek/cheek-bones"), "Wangenvolumen": _p("cheek/cheek-volume"), "Wangen innen": _p("cheek/cheek-inner"), "Wangenhöhe": ["cheek/cheek-trans-down", "cheek/cheek-trans-up"],
	"Kinnbreite": _p("chin/chin-width"), "Kinnhöhe": _p("chin/chin-height"), "Kinn vor": _p("chin/chin-prominent"), "Unterbiss": _p("chin/chin-prognathism"), "Kieferknochen": _p("chin/chin-bones"), "Kinngrübchen": _p("chin/chin-cleft"), "Kieferlinie": _p("chin/chin-jaw-drop"),
	"Ohrgröße": _p("ears/ear-scale"), "Abstehend": _p("ears/ear-wing"), "Ohrläppchen": _p("ears/ear-lobe"), "Blumenkohlohr": ["ears/ear-shape-pointed", "ears/ear-shape-round"], "Ohrhöhe": ["ears/ear-trans-down", "ears/ear-trans-up"],
	"Halsbreite": _p("neck/neck-scale-horiz"), "Halslänge": _p("neck/neck-scale-vert"), "Halstiefe": _p("neck/neck-scale-depth"), "Doppelkinn": _p("neck/neck-double"),
	"Schulterbreite": _p("torso/torso-scale-horiz"), "V-Form": _p("torso/torso-vshape"), "Brustmuskeln": _p("torso/torso-muscle-pectoral"), "Latissimus": _p("torso/torso-muscle-dorsi"), "Oberkörpertiefe": _p("torso/torso-scale-depth"), "Oberkörperlänge": _p("torso/torso-scale-vert"), "Bauch straff": _p("stomach/stomach-tone"), "Bauch dick": _p("stomach/stomach-pregnant"), "Hüftbreite": _p("hip/hip-scale-horiz"), "Gesäß": _p("buttocks/buttocks-volume"),
	"Bizeps / Trizeps": _p("armslegs/upperarm-muscle"), "Schultermuskeln": _p("armslegs/upperarm-shoulder-muscle"), "Oberarmfett": _p("armslegs/upperarm-fat"), "Oberarmlänge": _p("armslegs/upperarm-scale-vert"), "Unterarmmuskeln": _p("armslegs/lowerarm-muscle"), "Unterarmlänge": _p("armslegs/lowerarm-scale-vert"), "Handgröße": _p("armslegs/hand-scale"), "Oberschenkelmuskeln": _p("armslegs/upperleg-muscle"), "Oberschenkelfett": _p("armslegs/upperleg-fat"), "Oberschenkellänge": _p("armslegs/upperlegs-height"), "Wadenmuskeln": _p("armslegs/lowerleg-muscle"), "Unterschenkellänge": _p("armslegs/lowerlegs-height"), "Beinstellung": _p("armslegs/leg-valgus"), "Fußgröße": _p("armslegs/foot-scale")}
const EXPR := [["ex/eye-left-closure", "ex/eye-right-closure"], ["ex/eyebrows-left-down", "ex/eyebrows-right-down", "ex/mouth-retraction", "ex/nose-compression", "ex/eye-left-slit", "ex/eye-right-slit"], ["ex/mouth-open"], ["ex/mouth-corner-puller"]]
static func _morph(v: PackedVector3Array, w: Array) -> void:
	var d := data(); var ti: PackedInt32Array = d.ti; var td: PackedVector3Array = d.td
	for e in w:
		var s = d.t.get(e[0]); if s == null: continue
		var f: float = e[1]; if absf(f) < .003: continue
		for i in range(int(s[0]), int(s[0]) + int(s[1])): v[ti[i]] += td[i] * f
## Thread-sicher: rechnet alle Netze. o = {fp, expr, low}
static func compute(a: Dictionary, o := {}) -> Dictionary:
	var d := data(); var v: PackedVector3Array = d.v.duplicate(); _morph(v, weights(a)); var I: PackedInt32Array = d.i; var rv: PackedInt32Array = d.rv; var out := {}
	var lo := 1e9; var hi := -1e9; for i in range(0, 13380, 3): lo = minf(lo, v[i].y); hi = maxf(hi, v[i].y)
	var sc: float = a.cm * .01 / (hi - lo); var off := Vector3(0, -lo, 0)
	for i in v.size(): v[i] = (v[i] + off) * sc
	var n := PackedVector3Array(); n.resize(v.size())
	for i in range(0, I.size(), 3):
		var x := rv[I[i]]; var y := rv[I[i + 1]]; var z := rv[I[i + 2]]; var c := (v[z] - v[x]).cross(v[y] - v[x]); n[x] += c; n[y] += c; n[z] += c
	for i in n.size(): n[i] = n[i].normalized()
	var J := PackedVector3Array(); for b in d.bones.size():
		var s := Vector3.ZERO; var k := 0
		for q in 8: var ix: int = d.j[b * 8 + q]; if ix >= 0: s += v[ix]; k += 1
		J.append(s / k)
	out.J = J; out.h = (hi - lo) * sc; out.v = v
	var ex := []; var EV := []
	if o.get("expr", false):
		for e in EXPR:
			var w := []; for t in e: w.append([t, 1.0])
			var q := PackedVector3Array(); q.resize(v.size()); _morph(q, w); for i in q.size(): q[i] = v[i] + q[i] * sc
			EV.append(q)
	# Koerper
	var N := rv.size(); var pv := PackedVector3Array(); var pn := PackedVector3Array(); pv.resize(N); pn.resize(N)
	for i in N: var b := rv[i]; pv[i] = v[b]; pn[i] = n[b]
	for q in EV:
		var r := PackedVector3Array(); r.resize(N); for i in N: r[i] = q[rv[i]]
		var e := []; e.resize(3); e[0] = r; e[1] = pn; ex.append(e)
	var idx: PackedInt32Array = I; var dele := {}; var L := []; var cl: Array = outfit(a)
	for c in cl: L.append([c, asset(c)]); for q in asset(c).i32("dl"): dele[q] = true
	if o.get("fp", false): idx = d.nohead
	if dele.size():
		var k := PackedInt32Array(); for i in range(0, idx.size(), 3): if not (dele.has(rv[idx[i]]) or dele.has(rv[idx[i + 1]]) or dele.has(rv[idx[i + 2]])): k.append(idx[i]); k.append(idx[i + 1]); k.append(idx[i + 2])
		idx = k
	if o.get("both", false):
		var k := PackedInt32Array(); var nh: PackedInt32Array = d.nohead; for i in range(0, nh.size(), 3): if not (dele.has(rv[nh[i]]) or dele.has(rv[nh[i + 1]]) or dele.has(rv[nh[i + 2]])): k.append(nh[i]); k.append(nh[i + 1]); k.append(nh[i + 2])
		out.bodyfp = _arr(pv, pn, d.uv, k, d.sb, d.sw, d.c0, d.c1, d.cn)
	out.body = _arr(pv, pn, d.uv, idx, d.sb, d.sw, d.c0, d.c1, d.cn); out.ex = ex; var fight: bool = a.outfit in ["fight", "gym"]
	if fight: out.shorts = _shell(d.fs, d.so, v, n, sc, d, 1.0)
	if a.outfit == "fight" or a.outfit == "gym" and a.get("wrap", false): out.gloves = _shell(d.fg, d.go, v, n, sc, d, 1.0)
	if not o.get("fp", false):
		for e in [["eyes", "eyes"], ["brow", a.brow], ["lash", "lash"], ["hair", a.hair], ["hat", a.hat]]:
			if e[1] == "" or e[1] == null or e[0] == "hair" and a.hat != "": continue
			var pk := asset(e[1]); if pk: out[e[0]] = _fit(pk, v); if EV.size() and e[0] != "hair" and e[0] != "hat": out[e[0] + "_ex"] = EV.map(func(q): var r := []; r.resize(3); r[0] = _fit(pk, q)[0]; r[1] = out[e[0]][1]; return r)
		if a.hair == "" and a.hlen > .02 and a.hat == "": out.fur = _fur(d.fh, func(b: int) -> float: return d.m[b * 8] / 255.0, func(b: int) -> float: var y: float = d.v[b].y; return a.hlen * lerpf(1.0, smoothstep(.72, .80, y), a.fade), .045, v, n, sc, d, o.get("layers", 14))
		var bb: Dictionary = a.beard
		if maxf(maxf(bb.chin, bb.jaw), maxf(bb.mus, bb.side)) > .02:
			out.beard = _fur(d.fb, func(b: int) -> float: return maxf(maxf(minf(1, bb.chin * 12) * d.m[b * 8 + 1], minf(1, bb.jaw * 12) * d.m[b * 8 + 2]), maxf(minf(1, bb.mus * 12) * d.m[b * 8 + 3], minf(1, bb.side * 12) * d.m[b * 8 + 4])) / 255.0,
				func(b: int) -> float: return maxf(maxf(bb.chin * d.m[b * 8 + 1], bb.jaw * d.m[b * 8 + 2] * .8), maxf(bb.mus * d.m[b * 8 + 3] * .45, bb.side * d.m[b * 8 + 4] * .5)) / 255.0, .055, v, n, sc, d, o.get("layers", 14))
	for c in L: out["c_" + c[0]] = _fit(c[1], v)
	return out
static func outfit(a: Dictionary) -> Array:
	if a.outfit == "fight": return []
	if a.outfit == "gym": return [a.shoes] if a.shoes != "" else []
	var r := [a.outfit]; if a.shoes != "": r.append(a.shoes)
	return r
static func _arr(v, n, uv, i, sb, sw, c0 = null, c1 = null, col = null) -> Array:
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_INDEX] = i; r[Mesh.ARRAY_BONES] = sb; r[Mesh.ARRAY_WEIGHTS] = sw
	if c0 != null: r[Mesh.ARRAY_CUSTOM0] = c0
	if c1 != null: r[Mesh.ARRAY_CUSTOM1] = c1
	if col != null: r[Mesh.ARRAY_COLOR] = col
	return r
static func _shell(fi: PackedInt32Array, off: PackedFloat32Array, v: PackedVector3Array, n: PackedVector3Array, sc: float, d: Dictionary, k: float) -> Array:
	var m := {}; var pv := PackedVector3Array(); var pn := PackedVector3Array(); var uv := PackedVector2Array(); var sb := PackedInt32Array(); var sw := PackedFloat32Array(); var c0 := PackedFloat32Array(); var ix := PackedInt32Array()
	for f in fi:
		var b: int = d.rv[f]
		if not m.has(b):
			m[b] = pv.size(); pv.append(v[b] + n[b] * off[b] * k * sc); pn.append(n[b]); uv.append(d.uv[f]); for q in 4: sb.append(d.bi[b * 4 + q]); sw.append(d.bw[b * 4 + q])
			var r: Vector3 = d.v[b]; c0.append(r.x); c0.append(r.y); c0.append(r.z)
		ix.append(m[b])
	return _arr(pv, pn, uv, ix, sb, sw, c0)
static func _fur(fi: PackedInt32Array, mask: Callable, len: Callable, maxl: float, v: PackedVector3Array, n: PackedVector3Array, sc: float, d: Dictionary, layers: int) -> Array:
	var m := {}; var vs := PackedInt32Array(); var ix := PackedInt32Array()
	for f in fi: var b: int = d.rv[f]; if not m.has(b): m[b] = vs.size(); vs.append(b)
	var pv := PackedVector3Array(); var pn := PackedVector3Array(); var uv := PackedVector2Array(); var sb := PackedInt32Array(); var sw := PackedFloat32Array(); var c0 := PackedFloat32Array(); var c1 := PackedByteArray(); var col := PackedColorArray(); var K := vs.size(); var M := PackedFloat32Array(); var Ls := PackedFloat32Array(); var hi := 0.0
	for b in vs: M.append(mask.call(b)); var l: float = len.call(b); Ls.append(l); hi = maxf(hi, l)
	var nl := clampi(int(4 + hi * layers * 1.4), 4, layers)
	for l in nl:
		var t := float(l) / (nl - 1)
		for q in K:
			var b := vs[q]; var e := n[b] * Ls[q] * maxl * t * sc; e.y -= Ls[q] * Ls[q] * maxl * t * t * sc * .55 # Haare haengen
			pv.append(v[b] + e + n[b] * .0004); pn.append(n[b]); uv.append(Vector2.ZERO); var r: Vector3 = d.v[b]; c0.append(r.x); c0.append(r.y); c0.append(r.z); var r1: Vector3 = d.n0[b] * 127.0; c1.append(int(r1.x + 128)); c1.append(int(r1.y + 128)); c1.append(int(r1.z + 128)); c1.append(255); col.append(Color(t, M[q], Ls[q])); for k in 4: sb.append(d.bi[b * 4 + k]); sw.append(d.bw[b * 4 + k])
		for f in fi: ix.append(m[d.rv[f]] + l * K)
	return _arr(pv, pn, uv, ix, sb, sw, c0, c1, col)
static func _fit(p: Pack, v: PackedVector3Array) -> Array:
	mx.lock()
	if not p.meta.has("cc"): p.meta["cc"] = {"rf": p.i32("rf"), "wt": p.f32("wt"), "of": p.f32("of"), "rv": p.i32("rv"), "uv": p.v2("uv"), "i": p.i32("i"), "bi": p.i32("bi"), "bw": p.f32("bw")}
	var c: Dictionary = p.meta["cc"]; mx.unlock(); var s := Vector3.ONE * .1; var r: Array = p.meta["scr"]
	if r[0] != null: s = Vector3(absf(v[r[0][0]].x - v[r[0][1]].x) / r[0][2], absf(v[r[1][0]].y - v[r[1][1]].y) / r[1][2], absf(v[r[2][0]].z - v[r[2][1]].z) / r[2][2]) * 1.0
	else: s = Vector3(p.meta["sc"][0], p.meta["sc"][1], p.meta["sc"][2])
	s *= .1 if r[0] != null and s.x > .5 else 1.0
	var rf: PackedInt32Array = c.rf; var wt: PackedFloat32Array = c.wt; var of: PackedFloat32Array = c.of; var n := rf.size() / 3; var q := PackedVector3Array(); q.resize(n)
	for i in n: var a := i * 3; q[i] = v[rf[a]] * wt[a] + v[rf[a + 1]] * wt[a + 1] + v[rf[a + 2]] * wt[a + 2] + Vector3(of[a] * s.x, of[a + 1] * s.y, of[a + 2] * s.z)
	var rv: PackedInt32Array = c.rv; var I: PackedInt32Array = c.i; var bn := PackedVector3Array(); bn.resize(n)
	for i in range(0, I.size(), 3): var x := rv[I[i]]; var y := rv[I[i + 1]]; var z := rv[I[i + 2]]; var e := (q[z] - q[x]).cross(q[y] - q[x]); bn[x] += e; bn[y] += e; bn[z] += e
	var N := rv.size(); var pv := PackedVector3Array(); var pn := PackedVector3Array(); var sb := PackedInt32Array(); var sw := PackedFloat32Array(); pv.resize(N); pn.resize(N); sb.resize(N * 4); sw.resize(N * 4)
	var c0 := PackedFloat32Array(); c0.resize(N * 3)
	for i in N:
		var b := rv[i]; pv[i] = q[b]; c0[i * 3 + 1] = q[b].y / 1.7; pn[i] = bn[b].normalized(); for k in 4: sb[i * 4 + k] = c.bi[b * 4 + k]; sw[i * 4 + k] = c.bw[b * 4 + k]
	return _arr(pv, pn, c.uv, I, sb, sw, c0)
# ---------------------------------------------------------------- Knoten
var A: Dictionary = {}
var opt := {}
var sk: Skeleton3D
var skin: Skin
var mats := {}
var mi := {}
var J: PackedVector3Array
var hgt := 1.8
var ready_ := false
var ragdoll := false
signal built
## Laeuft im Hintergrund-Thread und kennt die Figur nur ueber ihre Nummer: sie darf waehrenddessen verschwinden
static func _arbeit(num: int, a: Dictionary, o: Dictionary, id: int) -> void: var r := compute(a, o); _fertig.bind(num, r, id).call_deferred()
static func _fertig(num: int, r: Dictionary, id: int) -> void:
	var h = instance_from_id(num)
	if h is Human and not h.is_queued_for_deletion(): h._apply(r, id)
func setup(a: Dictionary, o := {}, threaded := true) -> Human:
	A = full(a); opt = o
	if threaded: _tid += 1; WorkerThreadPool.add_task(Human._arbeit.bind(get_instance_id(), A.duplicate(true), opt.duplicate(true), _tid))
	else: _apply(compute(A, opt), _tid)
	return self
var _tid := 0
func _c(a) -> Color: return Color(a[0], a[1], a[2])
func _v3(a) -> Vector3: return Vector3(a[0], a[1], a[2])
func _apply(r: Dictionary, id: int) -> void:
	if id != _tid: return
	var d := data(); J = r.J; hgt = r.h
	if not sk:
		sk = Skeleton3D.new(); add_child(sk); for i in d.bones.size(): sk.add_bone(d.bones[i]); if d.par[i] >= 0: sk.set_bone_parent(i, int(d.par[i]))
	for i in d.bones.size():
		var p := J[i] - (J[int(d.par[i])] if d.par[i] >= 0 else Vector3.ZERO); sk.set_bone_rest(i, Transform3D(Basis(), p)); sk.set_bone_pose_position(i, p)
	skin = sk.create_skin_from_rest_transforms()
	for k in mi: mi[k].queue_free()
	mi.clear(); mats.clear(); var nz: Texture2D = World.load_tex("res://assets/noise.png")
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/skin.gdshader"); mats["skin"] = m; m.set_shader_parameter("nz", nz); m.set_shader_parameter("tat", World.load_tex("res://assets/tattoos.png")); m.set_shader_parameter("tex", tex("skin_%s.wtx" % A.skin)); looks(); _add("body", r.body, m, r.ex)
	if r.has("bodyfp"): _add("bodyfp", r.bodyfp, m)
	for k in ["shorts", "gloves"]:
		if r.has(k):
			var c := ShaderMaterial.new(); c.shader = load("res://shaders/cloth.gdshader"); c.set_shader_parameter("nz", nz); c.set_shader_parameter("mode", 1 if k == "shorts" else 2); c.set_shader_parameter("col", _c(A.shorts if k == "shorts" else A.gloves)); c.set_shader_parameter("col2", _c(A.shorts2)); c.set_shader_parameter("pat", A.pat); c.set_shader_parameter("hem", A.hem); c.set_shader_parameter("txt", text_tex("STAHLWERK")); mats[k] = c; _add(k, r[k], c)
	if r.has("eyes"): var e := StandardMaterial3D.new(); e.albedo_texture = tex("eye_%s.wtx" % A.eye); e.roughness = .06; e.metallic_specular = .6; e.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; e.alpha_scissor_threshold = .5; _add("eyes", r.eyes, e, r.get("eyes_ex", []))
	for k in ["brow", "lash", "hair"]:
		if r.has(k):
			var n: String = A[k] if k != "lash" else "lash"; var h := ShaderMaterial.new(); h.shader = load("res://shaders/hair.gdshader"); h.set_shader_parameter("tex", tex(n + ".wtx")); h.set_shader_parameter("col", _c(A.hairc).linear_to_srgb().lerp(Color(.6, .6, .6), A.grey if k == "hair" else 0.0) if k != "lash" else Color(.05, .04, .04)); h.set_shader_parameter("thr", .4 if k == "hair" else .3); mats[k] = h; _add(k, r[k], h, r.get(k + "_ex", []))
	if r.has("hat"): var h := StandardMaterial3D.new(); h.albedo_texture = tex(A.hat + ".wtx"); h.cull_mode = BaseMaterial3D.CULL_DISABLED; _add("hat", r.hat, h)
	for k in ["fur", "beard"]:
		if r.has(k): var h := ShaderMaterial.new(); h.shader = load("res://shaders/fur.gdshader"); h.set_shader_parameter("nz", nz); h.set_shader_parameter("col", _c(A.hairc if k == "fur" else A.beardc).linear_to_srgb()); h.set_shader_parameter("dens", 1.0 if k == "fur" else A.beard.dens); h.set_shader_parameter("curl", A.curl if k == "fur" else .5); h.set_shader_parameter("grey", A.grey); mats[k] = h; _add(k, r[k], h)
	for k in r:
		if k.begins_with("c_"):
			var n: String = k.substr(2); var c := ShaderMaterial.new(); c.shader = load("res://shaders/cloth.gdshader"); c.set_shader_parameter("nz", nz); c.set_shader_parameter("tex", tex(str(asset(n).meta["tex"]).get_basename() + ".wtx")); 
			if not n.begins_with("shoes"): c.set_shader_parameter("col", _c(A.top)); c.set_shader_parameter("tintamt", A.toptint); c.set_shader_parameter("col2", _c(A.pants)); c.set_shader_parameter("tint2", A.pantstint)
			_add(k, r[k], c)
	if opt.get("both", false): head(headon)
	ready_ = true; _fist(fist); built.emit()
func _add(n: String, ar: Array, m: Material, ex := []) -> void:
	if ar.is_empty() or ar[Mesh.ARRAY_INDEX].size() == 0: return
	var me := ArrayMesh.new(); var fl := 0
	if ar[Mesh.ARRAY_CUSTOM0] != null: fl |= Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if ar[Mesh.ARRAY_CUSTOM1] != null: fl |= Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	for i in ex.size(): me.add_blend_shape("e%d" % i)
	if ex.size(): me.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, ex, {}, fl); me.custom_aabb = AABB(Vector3(-1.4, -.6, -1.4), Vector3(2.8, 3.0, 2.8))
	var x := MeshInstance3D.new(); x.mesh = me; x.material_override = m; x.skin = skin; sk.add_child(x); x.skeleton = NodePath(".."); mi[n] = x
	x.visibility_range_end = 150.0
	if n in ["brow", "lash", "eyes", "fur", "beard"]: x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.visibility_range_end = 40.0 if n != "fur" else 80.0
## Kopf aus- oder einblenden (Ego-Sicht); der Schatten behaelt den Kopf
var headon := true
func head(on: bool) -> void:
	headon = on; if not mi.has("bodyfp"): return
	mi.bodyfp.visible = not on; mi.bodyfp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for k in ["eyes", "brow", "lash", "hair", "hat", "fur", "beard"]: if mi.has(k): mi[k].visible = on
func expr(i: int, w: float) -> void:
	for k in ["body", "eyes", "brow", "lash"]: if mi.has(k) and mi[k].mesh.get_blend_shape_count() > i: mi[k].set_blend_shape_value(i, w)
static var _tt := {}
static func text_tex(s: String) -> Texture2D:
	if _tt.has(s): return _tt[s]
	if G.is_inside_tree() == false: return null
	var vp := SubViewport.new(); vp.size = Vector2i(512, 128) if s.length() > 3 else Vector2i(256, 256); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.transparent_bg = false; var bg := ColorRect.new(); bg.color = Color.BLACK; bg.size = vp.size; vp.add_child(bg); var l := Label.new(); l.text = s; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size = vp.size; l.add_theme_font_size_override("font_size", int(minf(vp.size.y * .8, vp.size.x * 1.65 / maxi(1, s.length())))); vp.add_child(l); G.add_child(vp); _tt[s] = vp.get_texture(); return _tt[s]
## nur Shader-Werte (ohne Neuberechnung der Form)
func looks() -> void:
	var m: ShaderMaterial = mats["skin"]; m.set_shader_parameter("tint", _v3(A.tint)); m.set_shader_parameter("hairc", _v3(A.beardc) if A.beard.stub > 0 else _v3(A.hairc)); m.set_shader_parameter("stubble", A.beard.stub); m.set_shader_parameter("buzz", A.buzz if A.hair == "" else .55); m.set_shader_parameter("bodyhair", A.bodyhair); m.set_shader_parameter("freckles", A.freckles); m.set_shader_parameter("scar", A.scar)
	var a := PackedVector4Array(); var b := PackedVector4Array(); var c := PackedVector4Array(); var e := PackedVector4Array()
	for t in A.tat:
		if a.size() >= 8 or not ZONES.has(t.z): continue
		var z: Array = ZONES[t.z]; var s: float = t.get("s", 1.0); var u: Vector3 = z[2]; var w: Vector3 = z[3]; var p: Vector3 = z[1]; var r: float = deg_to_rad(t.get("r", 0.0)); var ox: float = t.get("x", 0.0); var oy: float = t.get("y", 0.0); var asp := .25 if int(t.i) >= 16 else 1.0
		if z[0] == 0: 
			var nn := u.cross(w).normalized(); u = u.normalized(); w = nn.cross(u); p += u * ox * z[4] * 2 + w * oy * z[4] * 2; u = u.rotated(nn, r); w = w.rotated(nn, r); a.append(Vector4(p.x, p.y, p.z, 0)); b.append(Vector4(u.x, u.y, u.z, z[4] * s)); c.append(Vector4(w.x, w.y, w.z, z[4] * s * asp))
		else:
			u = u.normalized(); w = (w - u * u.dot(w)).normalized().rotated(u, ox * PI + r); p += u * oy * -z[4] * 1.5; a.append(Vector4(p.x, p.y, p.z, 1)); u = -u; w = w; b.append(Vector4(u.x, u.y, u.z, z[4] * s * (1.0 if asp == 1.0 else .5))); c.append(Vector4(w.x, w.y, w.z, float(maxi(1, int(t.get("n", 1))))))
		e.append(Vector4(float(t.i), t.get("o", .9), 1.0 if t.get("c", 0) == 1 else 0.0, 1.0 if t.get("c", 0) == 2 else 0.0))
	m.set_shader_parameter("nt", a.size()); while a.size() < 8: a.append(Vector4()); b.append(Vector4(1, 0, 0, 1)); c.append(Vector4(0, 1, 0, 1)); e.append(Vector4())
	for x in [["ta", a], ["tb", b], ["tc", c], ["td", e]]: m.set_shader_parameter(x[0], x[1])
	if A.tattext != "": m.set_shader_parameter("txt", text_tex(A.tattext))
func fx(n: String, v) -> void: if mats.has("skin"): mats["skin"].set_shader_parameter(n, v)
# ---------------------------------------------------------------- Animation
var base := "idle"
var base_t := 0.0
var base_sp := 1.0
var prev := ""
var prev_t := 0.0
var fade := 1.0
var fade_d := .2
var act := ""
var act_t := 0.0
var act_sp := 1.0
var act_w := 1.0
var act_hold := false
var act_up := false
var fist := 1.0
var look := Vector2.ZERO        # Kopf yaw,pitch
var lean := Vector3.ZERO        # Zusatz Oberkoerper (x vor/zurueck, y drehen, z seitlich)
var hip_off := Vector3.ZERO
var ik: Array = []              # [knochen "handL".., ziel(global), gewicht]
var mirror := false
var flinch := Vector3.ZERO
var _blink := 2.0
var pose_only := false
signal act_done(n)
var snapQ: Array[Quaternion] = []
var snapP := Vector3.ZERO
var snap_t := 1.0
var snap_d := .45
## aktuelle Haltung merken und weich in die Animation zurueckblenden
func snap(d := .45) -> void:
	if not ready_: return
	snap_d = d
	snapQ.clear(); for i in 21: snapQ.append(sk.get_bone_pose_rotation(B.ab[i]))
	snapP = sk.global_transform * sk.get_bone_pose_position(0); snap_t = 0.0
func play(n: String, sp := 1.0, f := .22) -> void:
	if n == base: base_sp = sp; return
	data()
	prev = base; prev_t = base_t; base = n; base_t = 0.0 if B.clips[n][2] < .5 else randf() * .01; base_sp = sp; fade = 0.0; fade_d = maxf(f, .001)
func do(n: String, sp := 1.0, upper := false, hold := false) -> float:
	act = n; act_t = 0.0; act_sp = sp; act_up = upper; act_hold = hold; return clip_len(n) / sp
static func clip_len(n: String) -> float: var c: Array = data().clips[n]; return (c[1] - 1) / 30.0
static func contact(n: String) -> float: return data().clips[n][3]
func loco(v: float, dt_sp := 1.0) -> void:
	if v < .15: play("idle")
	elif v < 2.4: play("walk", v / 1.35 * dt_sp)
	else: play("run", clampf(v / 3.9, .7, 1.7) * dt_sp)
func _process(dt: float) -> void:
	if not ready_ or ragdoll or not is_visible_in_tree(): return
	step(dt)
var _skip := 0
var _acc := 0.0
func step(dt: float) -> void:
	_acc += dt; var cam := get_viewport().get_camera_3d()
	if cam and not opt.get("fp", false):
		var ds := cam.global_position.distance_squared_to(global_position); _skip -= 1; if _skip > 0: return
		_skip = 1 if ds < 400 else 2 if ds < 1600 else 5
	dt = _acc; _acc = 0.0; pose(dt)
	if mi.has("lash"):
		_blink -= dt; if _blink < 0: _blink = randf_range(1.5, 5.0)
		expr(0, clampf(1.0 - absf(_blink - .08) / .08, 0, 1) if _blink < .16 else 0.0)
var Qs: Array[Quaternion] = []
func pose(dt: float) -> void:
	var d := B; var Q: Array[Quaternion] = d.q; var ab: PackedInt32Array = d.ab; base_t += dt * base_sp; if Qs.size() != 21: Qs.resize(21)
	var c: Array = d.clips[base]; var P := _samp(c, base_t, Qs); 
	if fade < 1.0 and prev != "":
		fade += dt / fade_d; var o: Array[Quaternion] = []; o.resize(21); prev_t += dt; var p2 := _samp(d.clips[prev], prev_t, o); var f := smoothstep(0, 1, fade); for i in 21: Qs[i] = o[i].slerp(Qs[i], f)
		P = p2.lerp(P, f)
	if act != "":
		act_t += dt * act_sp; var ac: Array = d.clips[act]; var L: float = (ac[1] - 1) / 30.0; var w := smoothstep(0, .09, act_t / act_sp) * (1.0 if act_hold else 1.0 - smoothstep(L - .20 * act_sp, L, act_t)); w *= act_w; var o: Array[Quaternion] = []; o.resize(21); var p2 := _samp(ac, minf(act_t, L - .001), o)
		for i in 21:
			if act_up and (i == 0 or i >= 9 and i < 13 or i >= 17): continue
			Qs[i] = Qs[i].slerp(o[i], w)
		if not act_up: P = P.lerp(p2, w)
		if act_t >= L and not act_hold: var n := act; act = ""; act_done.emit(n)
	if act == "" and base in ["idle", "talk", "look"]: Qs[9] = Quaternion(Vector3.BACK, .11) * Qs[9]; Qs[17] = Quaternion(Vector3.BACK, -.11) * Qs[17]; Qs[11] = Quaternion(Vector3.BACK, -.10) * Qs[11]; Qs[19] = Quaternion(Vector3.BACK, .10) * Qs[19]
	if mirror: _mir()
	var s := hgt / 1.7; var hp := J[0] + (P * Vector3(-1, 1, 1) if mirror else P) * s + hip_off
	if lean != Vector3.ZERO or flinch != Vector3.ZERO: 
		var l := (lean + flinch) * .5; var e := Quaternion.from_euler(l); Qs[1] = e * Qs[1]; Qs[2] = e * Qs[2]
	if look != Vector2.ZERO: var h := Quaternion.from_euler(Vector3(-look.y * .5, look.x * .5, 0)); Qs[3] = h * Qs[3]; Qs[4] = h * Qs[4]
	if flinch != Vector3.ZERO: Qs[4] = Quaternion.from_euler(flinch * 1.1) * Qs[4]
	if snap_t < 1.0 and snapQ.size() == 21: snap_t += dt / snap_d; var f := smoothstep(0, 1, snap_t); hp = (sk.global_transform.affine_inverse() * snapP).lerp(hp, f); for i in 21: Qs[i] = snapQ[i].slerp(Qs[i], f)
	sk.set_bone_pose_position(0, hp)
	for i in 21: sk.set_bone_pose_rotation(ab[i], Qs[i])
	_stand(dt)
	for k in ik: if k[2] > .01: _ik(k[0], k[1], k[2])
	for k in grip: _greif(k, grip[k][0], grip[k][1])
	if gw > .01: for n in ["footL", "footR"]: _sole(n)
## Hand ausrichten: Finger zeigen nach f, Handflaeche nach p (global)
var grip := {}
func _greif(n: String, f: Vector3, p: Vector3) -> void:
	var s := n.substr(4); var i := B.idx[n] as int; var h: Vector3 = J[i]; var fd: Vector3 = (J[B.idx["f31" + s]] - h).normalized(); var a: Vector3 = (J[B.idx["f21" + s]] - J[B.idx["f51" + s]]).normalized(); var pm := fd.cross(a).normalized(); if pm.dot(J[B.idx["f12" + s]] - J[B.idx["f31" + s]]) < 0: pm = -pm
	pm = (pm - fd * pm.dot(fd)).normalized(); var inv := sk.global_basis.orthonormalized().inverse(); var F := (inv * f).normalized(); var Q := inv * p; Q = (Q - F * Q.dot(F)).normalized()
	var g := Basis(F, Q, F.cross(Q)) * Basis(fd, pm, fd.cross(pm)).inverse(); var pb := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized(); sk.set_bone_pose_rotation(i, (pb.inverse() * g).get_rotation_quaternion())
## Stand: andere Koerpergroessen und Beinlaengen duerfen weder schweben noch einsinken
const STANDS := ["idle", "walk", "talk", "look", "stance", "guard", "cheer", "curl", "victory"]
var gy := 0.0
var gw := 0.0
var gfirst := true
func _stand(dt: float) -> void:
	var on := base in STANDS; gw = move_toward(gw, 1.0 if on and act == "" else 0.0, dt * 6)
	if act == "" or not on:
		var want := 0.0
		if on: want = clampf(J[B.idx["footL"]].y - minf(sk.get_bone_global_pose(B.idx["footL"]).origin.y, sk.get_bone_global_pose(B.idx["footR"]).origin.y) + minf(hip_off.y, 0.0), -.16, .16)
		gy = want if gfirst and on else lerpf(gy, want, minf(1, dt * 9)); if on: gfirst = false
	if absf(gy) > .001: sk.set_bone_pose_position(0, sk.get_bone_pose_position(0) + Vector3(0, gy, 0))
## Fusssohle flach auf den Boden, solange der Fuss unten ist
func _sole(n: String) -> void:
	var i := B.idx[n] as int; var g := sk.get_bone_global_pose(i); var w := gw * (1.0 - smoothstep(.02, .07, g.origin.y - J[i].y)); if w < .01: return
	var b := g.basis.orthonormalized(); var f := Quaternion().slerp(Quaternion(b.y, Vector3.UP), w); var pb := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (pb.inverse() * (Basis(f) * b)).get_rotation_quaternion())
func _samp(c: Array, t: float, o: Array[Quaternion]) -> Vector3:
	var n := int(c[1]); var f := t * 30.0; f = fposmod(f, float(n - 1)) if c[2] > .5 else clampf(f, 0, n - 1.001); var a := int(f); var u := f - a; var Q: Array[Quaternion] = B.q; var b0 := (int(c[0]) + a) * 21; var b1 := b0 + 21
	for i in 21: o[i] = Q[b0 + i].slerp(Q[b1 + i], u)
	return (B.p[int(c[0]) + a] as Vector3).lerp(B.p[int(c[0]) + a + 1], u)
func _mir() -> void:
	var q := Qs.duplicate()
	for i in 21:
		var j: int = i if i < 5 else (i + 8 if i < 13 else i - 8); var e: Quaternion = q[j]; Qs[i] = Quaternion(e.x, -e.y, -e.z, e.w)
func _fist(f: float) -> void:
	fist = f; if not sk: return
	for s in ["L", "R"]:
		var a: Vector3 = (J[B.idx["f21" + s]] - J[B.idx["f51" + s]]).normalized(); var h: Vector3 = J[B.idx["hand" + s]]; var fd: Vector3 = (J[B.idx["f31" + s]] - h).normalized(); var palm: Vector3 = fd.cross(a); var th: Vector3 = (J[B.idx["f12" + s]] - J[B.idx["f31" + s]]); if palm.dot(th) < 0: palm = -palm
		var ax := fd.cross(palm).normalized()
		for i in range(2, 6): for k in range(1, 4): sk.set_bone_pose_rotation(B.idx["f%d%d%s" % [i, k, s]], Quaternion(ax, [1.35, 1.5, .9][k - 1] * f + .12))
		var tb: Vector3 = J[B.idx["f12" + s]] - J[B.idx["f11" + s]]; tb = tb.normalized(); var goal := (fd * .55 + palm * .75 - a * .28).normalized(); var qa := Quaternion(tb, goal); sk.set_bone_pose_rotation(B.idx["f11" + s], Quaternion().slerp(qa, .8 * f))
		var g2 := (-a * .9 + palm * .35 + fd * .1).normalized(); var qb := Quaternion(goal, g2); var inv := Quaternion().slerp(qa, .8 * f).inverse(); var loc := inv * qb * inv.inverse()
		sk.set_bone_pose_rotation(B.idx["f12" + s], Quaternion().slerp(loc, .62 * f)); sk.set_bone_pose_rotation(B.idx["f13" + s], Quaternion().slerp(loc, .40 * f))
func bone(n: String) -> Transform3D: return sk.global_transform * sk.get_bone_global_pose(B.idx[n])
func bpos(n: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(B.idx[n]).origin if sk else global_position + Vector3(0, 1.4, 0)
## Zwei-Knochen-IK: Endknochen (handL, footR...) auf globales Ziel ziehen
func _ik(e: String, tg: Vector3, w: float) -> void:
	var c := B.idx[e] as int; var b := sk.get_bone_parent(c); var a := sk.get_bone_parent(b); var inv := sk.global_transform.affine_inverse(); var T := inv * tg
	var ga := sk.get_bone_global_pose(a); var gb := sk.get_bone_global_pose(b); var gc := sk.get_bone_global_pose(c); T = gc.origin.lerp(T, w)
	var l1 := ga.origin.distance_to(gb.origin); var l2 := gb.origin.distance_to(gc.origin); var d := T - ga.origin; var L := clampf(d.length(), absf(l1 - l2) + .02, l1 + l2 - .004); d = d.normalized()
	var pole := (gb.origin - ga.origin) - d * d.dot(gb.origin - ga.origin); if pole.length() < .01: pole = Vector3(0, -1, 0) if e.begins_with("hand") else Vector3(0, 0, 1); pole -= d * d.dot(pole)
	pole = pole.normalized(); var ca := clampf((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1); var nb := ga.origin + d * ca * l1 + pole * sqrt(1 - ca * ca) * l1; var nc := ga.origin + d * L
	var ra := Quaternion((gb.origin - ga.origin).normalized(), (nb - ga.origin).normalized()); var na := Basis(ra) * ga.basis; var gp := sk.get_bone_global_pose(sk.get_bone_parent(a)).basis; sk.set_bone_pose_rotation(a, (gp.inverse() * na).get_rotation_quaternion())
	var gb2 := na * (ga.basis.inverse() * gb.basis); var cur := gb2 * (gb.basis.inverse() * (gc.origin - gb.origin)); var rb := Quaternion(cur.normalized(), (nc - nb).normalized()); var nbb := Basis(rb) * gb2; sk.set_bone_pose_rotation(b, (na.inverse() * nbb).get_rotation_quaternion()); var hq := (nbb.inverse() * gc.basis).get_rotation_quaternion()
	if e.begins_with("hand"): hq = hq.slerp(Quaternion(), .85 * w)
	sk.set_bone_pose_rotation(c, hq)
