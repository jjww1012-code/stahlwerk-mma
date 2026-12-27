def sub(f,L):
    s=open(f).read()
    for a,b in L: assert s.count(a)==1,(s.count(a),a[:80]); s=s.replace(a,b)
    open(f,'w').write(s)
sub('bahn_a.gd',[
("## Dachrinne ringsum","""## Fluegeldach, das an die Hallenwand (z = zw) stoesst und darueber ins Hauptdach laeuft; Spitze bei (ax, az), az < zw
static func _fluegel(b: MB, x0: float, x1: float, zw: float, z1: float, y: float, h: float, ax: float, az: float, c: Color, grat: Color, fc: Color) -> void:
	var m := "bahn_dach"; var a := Vector3(x0, y, z1); var e := Vector3(x1, y, z1); var r := Vector3(ax, y + h, az); var t := (z1 - zw) / (z1 - az); var k := 2.45 / h
	b.tri(a, e, r, c, m)
	for s: float in [0.0, 1.0]:
		var p := a if s < .5 else e; var q := p.lerp(r, t); var w := Vector3(p.x, y, zw); var u := Vector3(lerpf(p.x, ax, k), y + 2.45, zw); var v := Vector3(u.x, u.y, minf(zw, maxf(az, 2.6)))
		if s < .5: b.tri(w, p, q, c, m); b.quad(v, u, q, r, c, m)
		else: b.tri(p, w, q, c, m); b.quad(u, v, r, q, c, m)
		b.rod(p, q, .08, grat, 5); b.rod(Vector3(p.x + (s - .5) * .1, y - .03, zw), Vector3(p.x + (s - .5) * .1, y - .03, z1), .065, VERZ, 6, "zinc")
	b.box(Vector3((x0 + x1) * .5, y - .09, (zw + z1) * .5), Vector3(x1 - x0, .17, z1 - zw), fc, "std", "t"); b.rod(Vector3(x0, y - .03, z1 + .05), Vector3(x1, y - .03, z1 + .05), .065, VERZ, 6, "zinc")
## Dachrinne ringsum"""),
("for i in 9:\n\t\tvar s := lerpf(612.0, s1 - .3, i / 8.0)","for i in 9:\n\t\tvar s := lerpf(607.4, s1 - .3, i / 8.0)"),
])
sub('bahn_b.gd',[
("_walm(b, -16.2, -4.9, 1.6, 10.05, 3.42, 4.7, -10.55, -10.55, 2.0, DACH, DACH.lightened(.1), GEW)","_fluegel(b, -16.2, -4.9, 3.62, 10.05, 3.42, 4.7, -10.55, 2.0, DACH, DACH.lightened(.1), GEW)"),
("_walm(b, -19.75, -8.05, -7.45, -1.9, 3.42, 3.5, -14.0, -14.0, -2.2, DACH, DACH.lightened(.1), GEW)","b.xf = t * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); _fluegel(b, 8.05, 19.75, 3.72, 7.45, 3.42, 3.5, 14.0, 2.2, DACH, DACH.lightened(.1), GEW); b.xf = t"),
("\t_add(n, b, 900); _add(n, d, 320, false)\n\tvar l := Sites.sign_(n, Vector3.ZERO, \"BAHNHOF","\t_bx(d, -18.35, -18.19, 3.95, 4.25, 3.62, 3.80, Color(1, .84, .55), \"emit\"); _bx(d, -18.40, -18.14, 4.25, 4.32, 3.60, 3.85, EIS); _bx(d, -18.30, -18.24, 3.6, 3.95, 3.60, 3.68, EIS)\n\t_add(n, b, 900); _add(n, d, 320, false)\n\tvar l := Sites.sign_(n, Vector3.ZERO, \"BAHNHOF"),
])
sub('bahn_c.gd',[
("b.xf = t\n\t_dach_berg(b, d)","b.xf = t; d.xf = t\n\t_dach_berg(b, d)"),
("[[8.2, 9.2, 1.1, 2.5]]","[[8.9, 10.0, 1.0, 2.4]]"),
("[[2.9, 3.8, 1.0, 2.35], [6.3, 7.2, 1.0, 2.35]], Color(.86, .81, .70), \"plaster\"); b.xf = t; d.xf = t","[[4.25, 5.25, .9, 2.25], [7.65, 8.65, .9, 2.25]], Color(.86, .81, .70), \"plaster\")\n\tfor x: float in [4.25, 7.65]: _lb(b, x, x + 1.0, .9, 2.25, .15, Color(.86, .81, .70))\n\t# Pavillon von innen\n\tvar IP := Color(.86, .81, .70); b.xf = _sd(t, 23.7, 9.96, 12.95, 9.86); _iw(b, 0, 3.55, .75, 1.22); _iw(b, 3.55, 7.2, -.0, 1.22); _iw(b, 7.2, 10.75, .75, 1.22); b.xf = _sd(t, 13.27, 10.2, 13.37, 3.7); _iw(b, 0, 3.25, .75, 1.12); _iw(b, 3.25, 6.5, .75, 1.12); b.xf = _sd(t, 23.6, 7.0, 23.6, 10.2); _fq(b, 0, 0, 3.2, 3.3, 0, IP, \"plaster\"); b.xf = t; d.xf = t"),
("static func _dach_berg(","static func _iw(b: MB, x0: float, x1: float, y0: float, r: float) -> void:\n\tvar c := Color(.86, .81, .70); b.arch_wall(x0, x1, y0, 3.3, 0, r, 1.75, .06, c, \"plaster\", 12)\n\tif y0 > .1: _fq(b, x0, 0, x1, y0, 0, c, \"plaster\")\nstatic func _dach_berg("),
("_bx(b, X0 - .4, X0, -8.0, .12, Z0, Z1 + .4, FELS","_bx(b, X0 - .4, X0, -8.0, .12, Z0 - .16, Z1 + .4, FELS"),
("Vector3(-.45, 3.75, 3.55) if oben else Vector3(-.45, .62, -3.65)","Vector3(-.45, 3.85, 4.15) if oben else Vector3(-.45, .48, -4.15)"),
("var h := NEI * z + .62; b.box(Vector3(0, h - .04, z), Vector3(2.24, .08, 1.5), Color(.33, .33, .34)); b.box(Vector3(0, h - .3, z - .75), Vector3(2.24, .6, .03), Color(.60, .60, .58)); b.box(Vector3(.0,","var h := NEI * z + .62; var zz := clampf(z, -3.70, 3.70); b.box(Vector3(0, h - .04, zz), Vector3(2.24, .08, 1.5 if absf(z) < 3.0 else 1.4), Color(.33, .33, .34))\n\t\tif i > 0: b.box(Vector3(0, h - .3, z - .75), Vector3(2.24, .6, .03), Color(.60, .60, .58))\n\t\tb.box(Vector3(.0,"),
])
