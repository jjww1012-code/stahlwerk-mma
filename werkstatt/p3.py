def sub(p,L):
    s=open(p).read()
    for a,b in L:
        assert s.count(a)==1,(p,s.count(a),a[:90]); s=s.replace(a,b)
    open(p,"w").write(s)
sub("scripts/sfx.gd",[('''func _gen() -> void:
''','''## Stimme: Stimmband-Saegezahn durch Formantfilter (Schreie, Schmerzlaute)
func _stimme(f0: float, len: float, form: Array, hoch: float, rau: float, seed_: int) -> AudioStreamWAV:
	var r := RandomNumberGenerator.new(); r.seed = seed_; var n := int(len * R); var b := PackedByteArray(); b.resize(n * 2); var ph := 0.0; var y := []; for q in form: y.append([0.0, 0.0])
	var o := PackedFloat32Array(); o.resize(n); var mx := .001; var ji := 0.0
	for i in n:
		var t := float(i) / R; var u := t / len; ji = lerpf(ji, r.randf() * 2 - 1, .01); var f := f0 * (1.0 + hoch * sin(PI * minf(1, u * 1.25)) - .22 * u * u) * (1.0 + .018 * sin(TAU * 7.5 * t) + ji * rau * .5); ph = fmod(ph + f / R, 1.0)
		var x := (1.0 - 2.0 * ph) * .6 + (r.randf() * 2 - 1) * (.10 + rau * .5); var a := 0.0
		for k in form.size():
			var q: Array = form[k]; var rr := exp(-PI * q[1] / R); var v: float = x * (1 - rr) + 2 * rr * cos(TAU * q[0] / R) * y[k][0] - rr * rr * y[k][1]; y[k][1] = y[k][0]; y[k][0] = v; a += v * q[2]
		o[i] = a * minf(1, t * 28) * pow(maxf(0, 1 - u), .55); mx = maxf(mx, absf(o[i]))
	for i in n: b.encode_s16(i * 2, int(clampf(o[i] / mx * 1.25, -.95, .95) * 32000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = R; w.data = b; return w
func _gen() -> void:
'''),('''	# Schleifen
''','''	for i in 3: # Schreie und Schmerzlaute, Maenner und Frauen
		o["schreiM%d" % i] = _stimme([300.0, 255.0, 345.0][i], [.95, 1.25, .75][i], [[780, 110, 1.0], [1180, 120, .8], [2600, 200, .5], [3500, 300, .25]], .34, .16, 31 + i); o["schreiW%d" % i] = _stimme([560.0, 640.0, 500.0][i], [1.05, .8, 1.35][i], [[950, 130, 1.0], [1500, 150, .8], [3000, 240, .6], [4100, 350, .3]], .42, .10, 41 + i)
		o["auM%d" % i] = _stimme([170.0, 145.0, 195.0][i], [.30, .38, .24][i], [[620, 110, 1.0], [1050, 130, .7], [2450, 220, .25]], .12, .30, 51 + i); o["auW%d" % i] = _stimme([290.0, 330.0, 265.0][i], [.28, .24, .36][i], [[760, 120, 1.0], [1300, 150, .7], [2800, 240, .3]], .18, .22, 61 + i)
	# Schleifen
''')])
sub("scripts/street.gd",[
('''var hurt_t := 0.0
''','''var hurt_t := 0.0
var schrei_t := 0.0
var fleck: ImageTexture
'''),
('''	add_child(cl); cl.layer = 2
''','''	add_child(cl); cl.layer = 2; _fleck()
'''),
('''func _blut(p: Vector3, f: Vector3) -> void: _wolke(p, -f + Vector3(0, .4, 0), Color(.28, .01, .01), 9, .022)
''','''func _blut(p: Vector3, f: Vector3, viel := 1.0) -> void:
	_wolke(p, -f + Vector3(0, .4, 0), Color(.28, .01, .01), int(9 * viel), .020); _wolke(p, f, Color(.24, .005, .005), int(12 * viel), .014)
	var r := _wall(p + f * .5, (f + Vector3(0, -.9, 0)).normalized(), 3.0); if r.size() and not r.collider is CharacterBody3D: _boden(r.position, r.normal, randf_range(.20, .42) * viel, 0.0)
func _fleck() -> void:
	# unregelmaessiger Blutfleck mit Spritzern
	var n := FastNoiseLite.new(); n.seed = 9; n.frequency = .035; var im := Image.create(96, 96, true, Image.FORMAT_RGBA8); var r := RandomNumberGenerator.new(); r.seed = 4; var tr := []
	for i in 22: var w := r.randf() * TAU; var d := r.randf_range(24, 44); tr.append([Vector2(48 + cos(w) * d, 48 + sin(w) * d), r.randf_range(1.0, 3.6)])
	for y in 96:
		for x in 96:
			var v := Vector2(x, y); var a := smoothstep(27.0, 22.0, v.distance_to(Vector2(48, 48)) + n.get_noise_2d(x, y) * 26.0)
			for q in tr: a = maxf(a, smoothstep(q[1] + .8, q[1] - .8, v.distance_to(q[0])))
			im.set_pixel(x, y, Color(.20, .004, .004, a * .94))
	im.generate_mipmaps(); fleck = ImageTexture.create_from_image(im)
func _dek(s: Vector3) -> Decal:
	var d := Decal.new(); d.texture_albedo = fleck; d.size = s; d.upper_fade = .05; d.lower_fade = .05; d.distance_fade_enabled = true; d.distance_fade_begin = 45; d.distance_fade_length = 10; return d
func _quer(n: Vector3) -> Basis: var x := (Vector3.RIGHT if absf(n.x) < .9 else Vector3.BACK).cross(n).normalized(); return Basis(x, n, x.cross(n)) * Basis(Vector3.UP, randf() * TAU)
func _boden(p: Vector3, n: Vector3, s: float, wachs: float) -> void:
	var d := _dek(Vector3(s, .22, s)); d.top_level = true; add_child(d); d.global_transform = Transform3D(_quer(n), p); holes.append(d)
	if wachs > 0: create_tween().tween_property(d, "size", Vector3(wachs, .22, wachs), 7.0)
	if holes.size() > 60: holes.pop_front().queue_free()
## Blut auf Kleidung und Haut, haengt am Knochen
func _wunde(h: Human, b: String, p: Vector3, f: Vector3, s: float) -> void:
	if not h.sk or not h.B.idx.has(b): return
	var o := st(h); if o.wund.size() > 7: o.wund.pop_front().queue_free()
	var a := BoneAttachment3D.new(); h.sk.add_child(a); a.bone_idx = h.B.idx[b]; var d := _dek(Vector3(s, .20, s)); a.add_child(d); d.global_transform = Transform3D(_quer(-f), p + f * .05); o.wund.append(a)
	o.wo = [b, h.bone(b).affine_inverse() * p]
func laut(h: Human, w: String) -> void:
	if schrei_t > 0 and w == "schrei": return
	if w == "schrei": schrei_t = .22
	Sfx.at("%s%s%d" % [w, "W" if h.A.get("sex", 0.0) > .5 else "M", randi() % 3], h.bpos("head"), 2 if w == "schrei" else -3, randf_range(.94, 1.06))
'''),
('"v": Vector3.ZERO, "zu": 0.0}','"v": Vector3.ZERO, "wund": [], "wo": []}'),
('* (1.0 if z == "kopf" else .6); o.zu = 1.0\n','* (1.0 if z == "kopf" else .6)\n	if o.hp > 0 and d > 5: laut(h, "schrei" if art == "schuss" or art == "auto" or d > 45 else "au"); h.expr(0, .7)\n'),
('			_blut(q.p, f); var k: int','			_blut(q.p, f); _wunde(q.h, q.b, q.p, f, .10 if cur == "flinte" else .17); var k: int'),
('if q.z == "kopf": _blut(q.p, -p.cam.global_basis.z)','if q.z == "kopf": _blut(q.p, -p.cam.global_basis.z); _wunde(q.h, q.b, q.p, -p.cam.global_basis.z, .15)'),
('p.shake = .12; wound(q.h, q.z, q.b, d, f, "faust")','p.shake = .12; if q.z == "kopf" and d > 13: _blut(q.p, f, .5); _wunde(q.h, q.b, q.p, f, .07)\n	wound(q.h, q.z, q.b, d, f, "faust")'),
('	if hurt_t > 0: hurt_t -= dt\n','''		o.h.ik.clear()
		if o.wo.size() and o.wo[0] == "chest" and o.hp < 80 and not o.h.ragdoll and o.s in ["", "taumel", "heim"] and o.h.sk: o.h.ik.append(["handR", o.h.bone("chest") * o.wo[1] + o.h.global_basis.z * .06, .9]) # haelt sich die Wunde
	if hurt_t > 0: hurt_t -= dt
	schrei_t -= dt
'''),
('		_flieh(h, p, randf_range(7, 13))\n','		_flieh(h, p, randf_range(7, 13)); if randf() < .4: get_tree().create_timer(randf_range(.05, .9)).timeout.connect(func(): if is_instance_valid(h) and not busy(h): laut(h, "schrei"))\n'),
('Vector3(.17, -.20, -.44 if cur == "pistole" else -.33)','Vector3(.17, -.20, -.44) if cur == "pistole" else Vector3(.115, -.20, -.23)'),
('-.42 if cur == "pistole" else -.33)','-.42 if cur == "pistole" else -.25)'),
('gripL = Vector3(0, .012, -.30)','gripL = Vector3(0, .012, -.265)'),('gripL = Vector3(0, .030, -.25)','gripL = Vector3(0, .030, -.20)'),
])
s=open("scripts/street.gd").read(); i=s.index("func _lache("); j=s.index("# ----",i); s=s[:i]+'''func _lache(p: Vector3) -> void:
	var r := _wall(p + Vector3(0, .5, 0), Vector3.DOWN, 2.5); if r.size(): _boden(r.position, r.normal, .25, randf_range(1.2, 1.8))
'''+s[j:]; open("scripts/street.gd","w").write(s)
