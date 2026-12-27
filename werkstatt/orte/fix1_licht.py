import sys,re
p=sys.argv[1]; s=open(p).read()
def r(a,b,n=1):
    global s
    assert s.count(a)>=1,a[:80]
    s=s.replace(a,b) if n==0 else s.replace(a,b,n)
# Figur
i=s.index('static func _figur('); j=s.index('static func _kreuz(')
s=s[:i]+'''static func _figur(t: MB, p: Vector3, h: float, c: Color, m := "stone") -> void:
	t.lathe(p, [Vector2(.17 * h, 0), Vector2(.155 * h, .05 * h), Vector2(.145 * h, .30 * h), Vector2(.12 * h, .52 * h), Vector2(.10 * h, .60 * h), Vector2(.13 * h, .70 * h), Vector2(.145 * h, .76 * h), Vector2(.10 * h, .82 * h), Vector2(.04 * h, .845 * h), Vector2(.038 * h, .87 * h)], c, 12, m, Basis.from_scale(Vector3(1, 1, .82))); t.ball(p + Vector3(0, .925 * h, .008 * h), .068 * h, c, 9, m, Vector3(.88, 1.15, .95))
	for x: float in [-1.0, 1.0]: t.rod(p + Vector3(x * .135 * h, .76 * h, 0), p + Vector3(x * .15 * h, .60 * h, .05 * h), .036 * h, c, 6, m); t.rod(p + Vector3(x * .15 * h, .60 * h, .05 * h), p + Vector3(x * .02 * h, .62 * h, .15 * h), .032 * h, c, 6, m)
	for i in 5: var x := (i - 2) * .055 * h; t.rod(p + Vector3(x * 1.25, .01 * h, .125 * h - absf(x) * .35), p + Vector3(x * .7, .50 * h, .092 * h - absf(x) * .3), .016 * h, c.darkened(.08), 4, m)
'''+s[j:]
# Kellerfenster
r('if keller: o.append_array(_reihe(x0, x1, k, 183.5, .85, .50, "keller"))','if keller: o.append_array([])')
s=s.replace(', keller := true) -> Array:',') -> Array:').replace('\tif keller: o.append_array([])\n','').replace('"abtei", false)','"abtei")')
r('static func _sockel(B: Dictionary, l: float, luecken := []) -> void:','static func _keller(B: Dictionary, x0: float, x1: float, k: int, y: float, z: float, w := .95, c := Color(.52, .32, .30)) -> void:\n\tvar t: MB = B["t"]\n\tfor i in k:\n\t\tvar x := lerpf(x0, x1, (i + .5) / k); t.box(Vector3(x, y, z), Vector3(w + .26, .66, .10), c, "stone", "b"); _fq(t, x - w * .5, y - .20, x + w * .5, y + .20, z + .055, Color(.07, .07, .08))\n\t\tfor j in 5: _fq(t, x - w * .5 + w * (j + .5) / 5.0 - .012, y - .20, x - w * .5 + w * (j + .5) / 5.0 + .012, y + .20, z + .062, Color(.30, .29, .29))\nstatic func _sockel(B: Dictionary, l: float, luecken := []) -> void:')
s=re.sub(r'(_stock\(([\d.]+), ([\d.]+), (\d+)\), GELB\); _sockel\(B, [\d.]+\))',lambda m:m[1]+'; _keller(B, %s, %s, %s, 183.75, .10)'%(m[2],m[3],m[4]),s)
r('; o.append([x, 183.5, .8, .5, "keller"])','; _keller2.append(x)')
r('var l := b2.distance_to(c1); var o: Array = []\n','var l := b2.distance_to(c1); var o: Array = []; var _keller2: Array = []\n')
s=s.replace('_keller2','kx')
r('_wand(B, b2, c1, y, ye, o, GELB); _sockel(B, l);','_wand(B, b2, c1, y, ye, o, GELB); _sockel(B, l); for x: float in kx: _keller(B, x - 1.0, x + 1.0, 1, 183.75, .10, .85)\n\t')
# Farben Risalit
r('196',"196",1) if '196' in s else None
r('1.35, .55, ROTD, "r")','1.35, .55, rd, "r")'); r('	for q: Array in [[1252.83, 1263.02], [1280.57, 1291.08]]:','	var rd := Color(.52, .29, .23)\n	for q: Array in [[1252.83, 1263.02], [1280.57, 1291.08]]:')
# Muehle
r('i == 2 or i == 5','i == 3',0); r('_band(B, 0, l, y - 1.0, y + .15, .08, sk)','_band(B, 0, l * .5 - 1.3, y - 1.0, y + .75, .08, sk); _band(B, l * .5 + 1.3, l, y - 1.0, y + .75, .08, sk)')
r('y + 1.05, 1.75 if','y + 1.2, 1.75 if'); r('ROTD.lerp(Color(.55, .22, .20), .4))','Color(.50, .26, .25))')
r('_gaube(B, l * .5, ye, 2.6, -.04, 3.0, 2.7, Color(.56, .30, .28), ROTD, 1)\n','_gaube(B, l * .5, ye, 2.6, -.04, 3.0, 2.7, Color(.56, .36, .37), Color(.50, .26, .25), 1); var t: MB = B["t"]; var pl := Color(.56, .36, .37)\n\tfor i in 12:\n\t\tvar x := l * .5 - 1.375 + i * .25; var mi := i > 3 and i < 8; t.box(Vector3(x, ye + (.30 if mi else 1.25), .12), Vector3(.235, .6 if mi else 2.5, .05), pl.lightened(.03 * (i % 2)), "wood", "b")\n\t\tif mi: t.box(Vector3(x, ye + 2.3, .12), Vector3(.235, .42, .05), pl, "wood", "b")\n\tt.box(Vector3(l * .5, ye + 1.36, .15), Vector3(1.16, .07, .08), WEISS); t.box(Vector3(l * .5, ye + .62, .15), Vector3(1.16, .08, .10), WEISS); t.box(Vector3(l * .5, ye + 2.08, .15), Vector3(1.16, .08, .08), WEISS)\n\tfor x: float in [-.54, 0.0, .54]: t.box(Vector3(l * .5 + x, ye + 1.36, .15), Vector3(.08, 1.44, .08), WEISS)\n')
r('_welt(B); var t: MB = B["t"]\n	for q: Array in [[1235.6','_welt(B)\n	for q: Array in [[1235.6'); r('.5, Color(.50, .24, .20), ROTD)','.5, Color(.50, .28, .27), Color(.50, .26, .25))')
# Bonifatius
s=s.replace('Color(.72, .44, .35); var h := Color(.68, .39, .31)','Color(.75, .52, .44); var h := Color(.70, .46, .39)').replace('Color(.71, .43, .34); var h := Color(.66, .38, .30)','Color(.75, .52, .44); var h := Color(.69, .45, .38)')
r('h.lightened(.06), 18, "stone", .22)','h.lightened(.22), 18, "stone", .22)')
# Loewe
s=s.replace('; o.append([x, 187.35, .8, .5, "keller"])','')
r('_band(B, 0, l, y, 188.2, .05, sk, "stone"); _band(B, 0, l, 191.35','_band(B, 0, l, y, 188.2, .05, sk, "stone"); for x: float in xs: _keller(B, x - 1.0, x + 1.0, 1, 187.65, .08, .75, sk.lightened(.08))\n\t_band(B, 0, l, 191.35')
# Backstein EG
r('	_band(B, 0, L, 190.3, 191.2, .12, st, "plaster")','	for i: int in [1, 2, 3, 5, 6, 7, 8]: var x := L * (i + .5) / 9.0; _band(B, x - 1.35, x + 1.35, y, g + .72, .09, st, "stone")\n	_band(B, 0, L, 189.95, 190.3, .10, st, "stone"); _band(B, 0, L, 190.3, 191.2, .12, st, "plaster")')
r('_auf(B, a, p); _baluster(','_auf(B, p + ins * .5, a + ins * .5); b.arch_wall(0, x0, y, 191.0, 0, 1.45, 188.9, .02, st, "stone", 10); _auf(B, a, p); _baluster(')
# Schule: Mittelfeld aus Sandstein
i=s.index('o.append([15.5, 183.7, 4.0, 2.7, "steinb"])'); j=s.index('_band(B, 0, 9.4, y - 1.0',i)
s=s[:i]+'''o.append([15.5, 183.7, 4.0, 2.7, "steinb"]); o.append([10.6, y + .75, 1.7, 3.1, "rundtuer"]); var r1 := (c - a) / l; var t: MB = B["t"]
	for q: Array in [[0.0, 8.4, y - 1.0, ye, pc], [8.4, 18.1, y - 1.0, 190.35, st], [8.4, 18.1, 190.35, ye, pc], [18.1, l, y - 1.0, ye, pc]]:
		var x0: float = q[0]; var x1: float = q[1]; var y0: float = q[2]; var y1: float = q[3]; var wc: Color = q[4]; var oo: Array = []
		for e1: Array in o:
			var ex: float = e1[0]; var ey: float = e1[1]
			if ex > x0 and ex < x1 and ey > y0 and ey < y1: oo.append([ex - x0, ey, e1[2], e1[3], e1[4]])
		_wand(B, a + r1 * x0, a + r1 * x1, y0, y1, oo, wc, "stone" if wc == st else "plaster")
	_auf(B, a, c); '''+s[j:]
i=s.index('	for u: Array in [[8.55, 12.6'); j=s.index('\n',i); s=s[:i]+'	for yy: float in [186.95, 190.3]: _band(B, 8.4, 18.1, yy, yy + .22, .12, st.lightened(.06), "stone")\n	_band(B, 8.4, 8.75, y - 1.0, ye - .3, .10, st, "stone"); _band(B, 17.75, 18.1, y - 1.0, ye - .3, .10, st, "stone")'+s[j:]
# Brahms Stuetzmauer
i=s.index('	var M := [Vector2(1651.6'); j=s.index('static func _schuerze')
s=s[:i]+'''	var M := [Vector2(1651.6, 1668.0), Vector2(1655.2, 1676.6), Vector2(1659.4, 1685.4), Vector2(1663.4, 1693.8), Vector2(1665.6, 1698.4), Vector2(1671.6, 1697.6)]; var ms := Color(.50, .44, .42); var gt := Color(.80, .79, .77); var gr := Color(.27, .36, .17); var weg := 0.0; var gb := 31.0; var vo := Vector3.ZERO; var vi := Vector3.ZERO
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
'''+s[j:]
open(p,'w').write(s)
