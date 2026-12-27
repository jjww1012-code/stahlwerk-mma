class_name Roads
## Strassennetz der geladenen Kacheln: naechste Strasse, Wegsuche, Weiterfahrt an Kreuzungen
const DRV := ["motorway", "motorway_link", "trunk", "trunk_link", "primary", "primary_link", "secondary", "secondary_link", "tertiary", "tertiary_link", "unclassified", "residential", "living_street"]
static var E := {}        # Schluessel -> Kante {p:PackedVector3Array, a, b, o, s, w, len, cum, drv, t}
static var N := {}        # Knoten -> [[Schluessel, Richtung]]
static var _sig := 0
static var GR := {}       # Raster 32 m -> [[Schluessel, Segment]]
const GS := 32.0
## laeuft im Ladefaden der Kachel: Kanten und Raster vorbereiten
static func prep(graph: Array) -> Dictionary:
	var ed := {}; var gr := {}
	for g in graph:
		var key := "%s_%s_%s" % [g.i, g.a, g.b]
		if ed.has(key): continue
		var P := PackedVector3Array(); var f: Array = g.p
		for i in range(0, f.size(), 3): P.append(Vector3(f[i], f[i + 1], f[i + 2]))
		if P.size() < 2: continue
		var c := PackedFloat32Array([0.0]); for i in P.size() - 1: c.append(c[i] + P[i].distance_to(P[i + 1]))
		ed[key] = {"p": P, "a": g.a, "b": g.b, "o": int(g.o) if g.o != null else 0, "s": clampf(float(g.s) if g.s else 50.0, 7, 130), "w": float(g.w), "len": c[-1], "cum": c, "drv": g.h in DRV, "h": g.h, "t": g.t if g.t else "", "l": int(g.l) if g.l else 0}
		for i in P.size() - 1:
			var n := maxi(1, ceili(P[i].distance_to(P[i + 1]) / 20.0)); var last := Vector2i(1 << 30, 0)
			for j in n + 1:
				var q := P[i].lerp(P[i + 1], j / float(n)); var k := Vector2i(floori(q.x / GS), floori(q.z / GS)); if k == last: continue
				last = k
				if not gr.has(k): gr[k] = []
				gr[k].append([key, i])
	return {"e": ed, "g": gr}
static func refresh() -> void:
	var w := G.world; var sig := 0
	for k in w.chunks: if w.chunks[k].near: sig += hash(k)
	if sig == _sig: return
	_sig = sig; E = {}; N = {}; GR = {}
	for k in w.chunks:
		if not w.chunks[k].near or w.chunks[k].roads.is_empty(): continue
		var rd: Dictionary = w.chunks[k].roads; E.merge(rd.e)
		for c in rd.g: if GR.has(c): GR[c] = GR[c] + rd.g[c]
		else: GR[c] = rd.g[c]
	for key in E:
		var e: Dictionary = E[key]; if not e.drv: continue
		if not N.has(e.a): N[e.a] = []
		if not N.has(e.b): N[e.b] = []
		if e.o >= 0: N[e.a].append([key, 1])
		if e.o <= 0: N[e.b].append([key, -1])
static func at(e: Dictionary, s: float) -> Array:
	var c: PackedFloat32Array = e.cum; var P: PackedVector3Array = e.p; s = clampf(s, 0, e.len); var i := clampi(c.bsearch(s) - 1, 0, P.size() - 2); var d := P[i + 1] - P[i]; var L := maxf(c[i + 1] - c[i], .01); return [P[i] + d * ((s - c[i]) / L), d / L]
static func nearest(p: Vector3, md := 80.0, drv := true) -> Dictionary:
	refresh(); var best := {}; var bd := md; var c := Vector2i(floori(p.x / GS), floori(p.z / GS)); var R := ceili(md / GS); var p2 := Vector2(p.x, p.z)
	for r in R + 1:
		if best.size() and (r - 1) * GS > bd: break
		for dz in range(-r, r + 1): for dx in range(-r, r + 1):
			if maxi(absi(dx), absi(dz)) != r or not GR.has(c + Vector2i(dx, dz)): continue
			for q in GR[c + Vector2i(dx, dz)]:
				var e: Dictionary = E[q[0]]; if e.drv != drv: continue
				var A: Vector3 = e.p[q[1]]; var B: Vector3 = e.p[q[1] + 1]; var a := Vector2(A.x, A.z); var x := Geometry2D.get_closest_point_to_segment(p2, a, Vector2(B.x, B.z)); var d := x.distance_to(p2)
				if d < bd: bd = d; best = {"k": q[0], "e": e, "s": e.cum[q[1]] + x.distance_to(a), "d": d}
	if best.size(): var t := at(best.e, best.s); best.pos = t[0]; best.dir = t[1]
	return best
## naechste Kante am Ende; to: bevorzugte Himmelsrichtung oder ZERO
static func next(k: String, dr: int, seed_: int) -> Array:
	var e: Dictionary = E[k]; var n = e.b if dr > 0 else e.a; var o: Array = N.get(n, []); var c := []; var back := []
	for q in o: if q[0] == k: back.append(q)
	else: c.append(q)
	if c.is_empty(): return back[0] if back.size() else []
	return c[posmod(seed_, c.size())]
## A* von p nach q -> Punkte
static func path(p: Vector3, q: Vector3) -> PackedVector3Array:
	var A := nearest(p, 200); var B := nearest(q, 200); var out := PackedVector3Array(); if A.is_empty() or B.is_empty(): return out
	if A.k == B.k: return _cut(A.e, A.s, B.s)
	var H := []; var g := {}; var from := {}; var pos := {}
	if A.e.o >= 0: _push(H, A.e.len - A.s, A.e.b); g[A.e.b] = A.e.len - A.s; from[A.e.b] = [null, A.k, 1]
	if A.e.o <= 0: _push(H, A.s, A.e.a); g[A.e.a] = A.s; from[A.e.a] = [null, A.k, -1]
	var done := {}; var goal = null; var it := 0
	while H.size() and it < 5000:
		it += 1; var u = _pop(H); if done.has(u): continue
		done[u] = true
		if u == B.e.a and B.e.o >= 0 or u == B.e.b and B.e.o <= 0: goal = u; break
		for c in N.get(u, []):
			var e: Dictionary = E[c[0]]; var v = e.b if c[1] > 0 else e.a; if done.has(v): continue
			var ng: float = g[u] + e.len * (50.0 / e.s if e.s < 50 else 1.0); if ng < g.get(v, INF): g[v] = ng; from[v] = [u, c[0], c[1]]; var vp: Vector3 = e.p[-1] if c[1] > 0 else e.p[0]; _push(H, ng + vp.distance_to(B.pos), v)
	if goal == null: return out
	var seg := []; var u = goal
	while u != null: var f: Array = from[u]; seg.push_front(f); u = f[0]
	for i in seg.size():
		var e: Dictionary = E[seg[i][1]]; var a: float = A.s if i == 0 else (0.0 if seg[i][2] > 0 else e.len); out.append_array(_cut(e, a, e.len if seg[i][2] > 0 else 0.0))
	out.append_array(_cut(B.e, 0.0 if goal == B.e.a else B.e.len, B.s)); return out
static func _push(H: Array, f: float, v) -> void:
	H.append([f, v]); var i := H.size() - 1
	while i > 0:
		var j := (i - 1) >> 1; if H[j][0] <= H[i][0]: break
		var t = H[i]; H[i] = H[j]; H[j] = t; i = j
static func _pop(H: Array) -> Variant:
	var r = H[0][1]; var l = H.pop_back(); if H.is_empty(): return r
	H[0] = l; var i := 0; var n := H.size()
	while true:
		var c := i * 2 + 1; if c >= n: break
		if c + 1 < n and H[c + 1][0] < H[c][0]: c += 1
		if H[i][0] <= H[c][0]: break
		var t = H[i]; H[i] = H[c]; H[c] = t; i = c
	return r
static func _cut(e: Dictionary, a: float, b: float) -> PackedVector3Array:
	var o := PackedVector3Array([at(e, a)[0]]); var c: PackedFloat32Array = e.cum
	if b > a: for i in c.size(): if c[i] > a + .5 and c[i] < b - .5: o.append(e.p[i])
	if b < a: for i in range(c.size() - 1, -1, -1): if c[i] < a - .5 and c[i] > b + .5: o.append(e.p[i])
	o.append(at(e, b)[0]); return o
static func lane(e: Dictionary, dr: int) -> float: return minf(e.w * .5, 1.9) if e.o == 0 else 0.0
