exec(open('fix1_bahn.py').read().split("sub('bahn_a.gd'")[0])
sub('bahn_a.gd',[
("return x > 602.0 and x < 646.5","return x > 600.0 and x < 646.5"),
("for q: float in [603.0, 647.0]:","for q: float in [601.0, 647.0]:"),
("var a := gl(606.5); var b := gl(640.0); var u := (b - a)","var a := gl(604.5); var b := gl(640.0); var u := (b - a)"),
("\t_add(n, b, 700)\n\tfor s: float in [612.0, 622.0, 632.0]","""	# Fluegelmauern vor beiden Portalen
	for e: Array in [[602.4, 607.2], [636.8, 643.2]]:
		for o: float in [-2.6, 2.6]:
			for i in 6:
				var s := lerpf(e[0], e[1], i / 6.0); var t := lerpf(e[0], e[1], (i + 1) / 6.0); var p := at(s, o * 1.08); var q := at(t, o * 1.08); var y := clampf(G.world.height(p.x, p.z) - p.y + .2, .12, 6.0); var z := clampf(G.world.height(q.x, q.z) - q.y + .2, .12, 6.0)
				_band(b, s, t, [[o - .17, -1.2], [o - .17, y], [o + .17, y], [o + .17, -1.2]], [[o - .17, -1.2], [o - .17, z], [o + .17, z], [o + .17, -1.2]], [bc.darkened(.1), bc.lightened(.08), bc.darkened(.1)], "stone")
	_add(n, b, 700)
	for s: float in [612.0, 622.0, 632.0]"""),
])
