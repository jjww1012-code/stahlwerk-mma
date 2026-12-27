def sub(p,L):
    s=open(p).read()
    for a,b in L:
        assert s.count(a)==1,(p,s.count(a),a[:90]); s=s.replace(a,b)
    open(p,"w").write(s)
sub("scripts/human.gd",[('''	for k in ik: if k[2] > .01: _ik(k[0], k[1], k[2])
''','''	for k in ik: if k[2] > .01: _ik(k[0], k[1], k[2])
	for k in grip: _greif(k, grip[k][0], grip[k][1])
'''),('''## Stand: andere Koerpergroessen''','''## Hand ausrichten: Finger zeigen nach f, Handflaeche nach p (global)
var grip := {}
func _greif(n: String, f: Vector3, p: Vector3) -> void:
	var s := n.substr(4); var i := B.idx[n] as int; var h: Vector3 = J[i]; var fd: Vector3 = (J[B.idx["f31" + s]] - h).normalized(); var a: Vector3 = (J[B.idx["f21" + s]] - J[B.idx["f51" + s]]).normalized(); var pm := fd.cross(a).normalized(); if pm.dot(J[B.idx["f12" + s]] - J[B.idx["f31" + s]]) < 0: pm = -pm
	pm = (pm - fd * pm.dot(fd)).normalized(); var inv := sk.global_basis.orthonormalized().inverse(); var F := (inv * f).normalized(); var Q := inv * p; Q = (Q - F * Q.dot(F)).normalized()
	var g := Basis(F, Q, F.cross(Q)) * Basis(fd, pm, fd.cross(pm)).inverse(); var pb := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized(); sk.set_bone_pose_rotation(i, (pb.inverse() * g).get_rotation_quaternion())
## Stand: andere Koerpergroessen''')])
sub("scripts/street.gd",[
('''Gear.bev(b, Vector3(0, .108, .02), Vector3(.032, .042, .066), .006, bk); b.cyl(Vector3(0, .108, -.013), .012, .001, Color(.3, .05, .04), 12); mz''','''b.box(Vector3(0, .090, .02), Vector3(.030, .008, .050), bk, "metal"); b.torus(Vector3(0, .114, .02), .019, .0028, bk, 24, "metal", Basis(Vector3.RIGHT, PI / 2)); b.ball(Vector3(0, .114, .02), .0011, Color(1, .06, .03), 6, "emit"); b.box(Vector3(0, .092, -.50), Vector3(.004, .024, .006), bk); mz'''),
('''gripL = Vector3(0, .012, -.35)''','''gripL = Vector3(0, .012, -.30)'''),('''gripL = Vector3(0, .028, -.26)''','''gripL = Vector3(0, .030, -.25)'''),
('''-.083 if cur != "gewehr" else -.112, -.40 if cur == "pistole" else -.24)''','''-.086 if cur != "gewehr" else -.114, -.42 if cur == "pistole" else -.33)'''),
('''-.44 if cur == "pistole" else -.30)''','''-.44 if cur == "pistole" else -.33)'''),
('''ads.y = -.076''','''ads.y = -.080'''),
('''5.0 if fl_t > 0''','''1.4 if fl_t > 0'''),
('''	if cur == "faust":
		var w := 0.0;''','''	h.grip.clear(); var zu := 1.0 if cur != "faust" or up_t > 0 else .35; if h.fist != zu: h._fist(zu)
	if cur == "faust":
		var w := 0.0;'''),
('''g := smoothstep(0.0, .5, up_t); h.fist = 1.0
''','''g := smoothstep(0.0, .5, up_t)
'''),
('''				h.ik.append([s[0], t, g])
''','''				h.ik.append([s[0], t, g]); if g > .6: h.grip[s[0]] = [bs * Vector3(0, .12, -1), bs * Vector3(.55 if s[0] == "handL" else -.55, -.8, 0)]
'''),
])
s=open("scripts/street.gd").read(); i=s.index("; h.fist = .85\n"); s=s[:i]+'''
	var M := model.global_transform; var B_ := M.basis; var fr := B_ * (Vector3(0, -1, 0) if cur == "bat" else Vector3(0, -.12, -1)); var pr := B_ * Vector3(-1, 0, 0); var fl := B_ * {"bat": Vector3(0, -1, 0), "pistole": Vector3(.15, -.25, -1)}.get(cur, Vector3(.55, .25, -.8)); var pl := B_ * (Vector3(1, 0, 0) if cur in ["bat", "pistole"] else Vector3(-.1, 1, .1))
	h.ik.append(["handR", M * Vector3(0, -.020 if cur != "bat" else 0.0, .020 if cur != "bat" else -.04) - fr.normalized() * .078 - pr * .030, 1.0]); h.ik.append(["handL", M * gripL - fl.normalized() * .078 - pl.normalized() * .030, 1.0]); h.grip = {"handR": [fr, pr], "handL": [fl, pl]}
'''; open("scripts/street.gd","w").write(s)
sub("test/strasse.gd",[('''await warte(.17 if w''','''var e2 := InputEventAction.new(); e2.action = e.action; e2.pressed = false; await warte(.17 if w'''),('''			await warte(.35); var v''','''			Input.parse_input_event(e2); await warte(.35); var v''')])
s=open("test/strasse.gd").read(); s=s.replace('''		await warte(.5); await foto(); n += 1''','''		await warte(.5); await foto(); n += 1
		if S.W[w].has("mag"): var z2 := InputEventAction.new(); z2.action = "hitR"; z2.pressed = true; Input.parse_input_event(z2); await warte(.4); await foto(); var z3 := InputEventAction.new(); z3.action = "hitR"; z3.pressed = false; Input.parse_input_event(z3)'''); open("test/strasse.gd","w").write(s)
