exec(open('fix1_bahn.py').read().split("sub('bahn_a.gd'")[0])
sub('bahn_a.gd',[
("return x > 602.0 and x < 644.0","return x > 602.0 and x < 646.5"),
("\t_add(n, b, 900); _add(n, r, 320, false, false)","\tfor q: float in [603.0, 647.0]:\n\t\tif q > a - .01 and q < e: b.xf = _quer(q, 0, 0, false); b.box(Vector3(.0, -.88, 0), Vector3(.12, 1.7, 5.2), BET.darkened(.15), \"stone\"); b.xf = Transform3D()\n\t_add(n, b, 900); _add(n, r, 320, false, false)"),
("""var p := gl(s); var y := maxf(G.world.height(p.x, p.z) + .22, p.y + 4.95); P.append([s, y - p.y])
""","""var y := []
		for o: float in [-3.3, -1.65, 0.0, 1.65, 3.3]:
			var p := at(s, o); y.append([o, maxf(G.world.height(p.x, p.z) + .14, p.y + 4.95) - p.y])
		y.push_front([-3.6, float(y[0][1]) - 2.5]); y.append([3.6, float(y[5][1]) - 2.5]); P.append([s, y])
"""),
("""var y: float = P[i][1]; var z: float = P[i + 1][1]; _band(b, s, t, [[-3.7, y - 2.5], [-3.5, y - .12], [-2.6, y], [2.6, y], [3.5, y - .12], [3.7, y - 2.5]], [[-3.7, z - 2.5], [-3.5, z - .12], [-2.6, z], [2.6, z], [3.5, z - .12], [3.7, z - 2.5]], [MOOS, MOOS, Color(.52, .45, .36), MOOS, MOOS], "stone")""","""var y: Array = P[i][1]; var z: Array = P[i + 1][1]; _band(b, s, t, y, z, [Color(.36, .37, .21)], "stone")"""),
("var P := []\n\tfor i in 9:","var P := []\n\tfor i in 13:"),("s1 - .3, i / 8.0)","s1 - .3, i / 12.0)"),
("\tfor i in 8:\n\t\tvar s: float = P[i][0]","\tfor i in 12:\n\t\tvar s: float = P[i][0]"),
])
sub('bahn_b.gd',[
("b.tri(Vector3(.45, 6.5, 0), Vector3(6.85, 6.5, 0), Vector3(3.65, 10.2, 0), BEI, \"two\")","b.tri(Vector3(.15, 6.5, 0), Vector3(7.15, 6.5, 0), Vector3(3.65, 10.44, 0), BEI, \"two\")"),
("\tb.tri(Vector3(0, EV, 0), Vector3(7.3, EV, 0), Vector3(3.65, 10.2, 0)","\tb.tri(Vector3(-.2, EV, 0), Vector3(7.5, EV, 0), Vector3(3.65, 10.42, 0)"),
("\t# Rueckwand mit grossem Bogen","\tb.xf = t; _bx(b, -15.8, -15.6, 0, EV, 3.17, 3.61, BEI, \"plaster\")\n\t# Rueckwand mit grossem Bogen"),
])
sub('bahn_c.gd',[
("\tfor x: float in [4.25, 7.65]: _lb(b, x, x + 1.0,","\tfor q: float in [4.25, 7.65]: _lb(b, q, q + 1.0,"),
("_fq(b, 0, 0, 3.2, 3.3, 0, IP, \"plaster\"); b.xf = t; d.xf = t","_fq(b, 0, 0, 3.2, 3.3, 0, IP, \"plaster\"); b.xf = t; d.xf = t; _bx(b, 13.02, 13.45, .0, 3.3, 3.60, 3.80, IP, \"plaster\"); _bx(b, 23.5, 23.8, .0, 3.3, 6.95, 7.25, IP, \"plaster\")\n\t# Schalter, Baenke und Tuer zur Gaststube\n\t_bx(b, 15.0, 17.6, 0, 1.05, -6.9, -6.2, HOLZ.darkened(.2), \"wood\"); _bx(b, 14.9, 17.7, 1.05, 1.11, -7.0, -6.1, HOLZ.lightened(.1), \"wood\"); _bx(b, 19.4, 22.0, .42, .48, -7.05, -6.6, HOLZ, \"wood\"); _bx(b, 19.6, 19.7, 0, .42, -7.0, -6.65, DUN); _bx(b, 21.7, 21.8, 0, .42, -7.0, -6.65, DUN)\n\t_bx(b, 23.58, 23.74, 0, 2.3, -4.0, -2.0, HOLZ.darkened(.35), \"wood\"); _bx(b, 23.54, 23.58, .1, 2.2, -3.92, -3.03, HOLZ, \"wood\"); _bx(b, 23.54, 23.58, .1, 2.2, -2.97, -2.08, HOLZ, \"wood\")\n\tfor q: float in [-3.475, -2.525]: _bx(b, 23.52, 23.54, 1.0, 2.0, q - .3, q + .3, GLA, \"dglass\"); _bx(b, 23.48, 23.54, .95, 1.0, q + (.3 if q < -3.0 else -.42), q + (.42 if q < -3.0 else -.3), VERZ, \"chrome\")"),
("Sites.act(n, t * Vector3(23.5, 2.2, 2.4)","Sites.act(n, t * Vector3(23.5, 1.2, -3.0), Vector3(.5, 2.2, 2.0), \"Merkurstüble: Speisekarte\", func(): Story.menu()); var ms := Sites.sign_(n, Vector3.ZERO, \"Merkurstüble\", .24, Color(.25, .15, .08), 0, false); ms.transform = t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(23.72, 2.62, -3.0)); ms.visibility_range_end = 40\n\tSites.act(n, t * Vector3(23.5, 2.2, 2.4)"),
("Vector3(.153, .86, .05)","Vector3(.166, .86, .05)"),
("float(j) / k) + .004, lerpf(z0, z1, float(j + 1) / k) - .004,","float(j) / k), lerpf(z0, z1, float(j + 1) / k),"),
])
