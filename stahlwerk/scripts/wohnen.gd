class_name Wohnen
## Eigene Wohnungen einrichten: Moebel, Farben und Boeden zum Aussuchen, gespeichert je Wohnung
const ART := {
	"sofa": ["Couch", [["Alte Stoffcouch", 0], ["Graues Ecksofa", 450], ["Chesterfield aus Leder", 1200], ["Paletten-Couch", 180], ["Weiße Lounge", 2400], ["Grünes Samtsofa", 900]]],
	"bett": ["Bett", [["Matratze am Boden", 0], ["Holzbett", 250], ["Boxspringbett", 900], ["Himmelbett", 1600]]],
	"wand": ["Wandfarbe", [["Creme", 0], ["Weiß", 60], ["Salbeigrün", 60], ["Dunkelblau", 60], ["Terrakotta", 60], ["Anthrazit", 60]]],
	"boden": ["Boden", [["Alte Dielen", 0], ["Helles Parkett", 700], ["Dunkles Parkett", 900], ["Fliesen", 600], ["Teppichboden", 300]]],
	"teppich": ["Teppich", [["Keiner", 0], ["Rot", 80], ["Grau", 80], ["Blau", 120], ["Sand", 150]]],
	"tisch": ["Couchtisch", [["Getränkekiste", 0], ["Holztisch", 90], ["Glastisch", 250], ["Marmortisch", 600]]],
	"licht": ["Lampen", [["Nackte Birne", 0], ["Pendellampe", 70], ["Ringleuchter", 380]]],
	"deko": ["Deko", [["Nichts", 0], ["Pflanzen", 60], ["Boxsack-Ecke", 220], ["Gaming-Ecke", 1500]]]}
const WAND := [Color(.80, .76, .66), Color(.92, .92, .90), Color(.60, .68, .57), Color(.16, .22, .34), Color(.72, .42, .30), Color(.20, .21, .23)]
const BODEN := [[Color(.50, .36, .24), "wood"], [Color(.80, .62, .42), "wood"], [Color(.30, .19, .12), "wood"], [Color(.72, .71, .68), "tile"], [Color(.46, .44, .42), "carpet"]]
static func st(k: String, w: String) -> int:
	var d := {"loft": {"sofa": 2, "bett": 2, "wand": 1, "boden": 2, "teppich": 2, "tisch": 2, "licht": 1, "deko": 1}, "villa": {"sofa": 4, "bett": 3, "wand": 1, "boden": 3, "teppich": 3, "tisch": 3, "licht": 2, "deko": 1}, "victoria": {"sofa": 5, "bett": 2, "wand": 1, "boden": 1, "teppich": 4, "tisch": 3, "licht": 2, "deko": 1}}
	return int(G.S.get("moeb", {}).get(k, {}).get(w, d.get(k, {}).get(w, 0)))
static func menu(k: String) -> void:
	var o := []; for w in ART: o.append(["%s: %s" % [ART[w][0], ART[w][1][st(k, w)][0]], _wahl.bind(k, w)])
	o.append(Story.bye("Fertig")); Story.say("Wohnung einrichten", "Was willst du ändern? Du hast %s." % G.eur(G.S.money), o)
static func _wahl(k: String, w: String) -> void:
	var o := []; var hat: Array = G.S.get("moeb_hat", [])
	for i in ART[w][1].size():
		var q: Array = ART[w][1][i]; var da: bool = i == st(k, w); var frei: bool = q[1] == 0 or (k + w + str(i)) in hat
		o.append(["%s  (%s)" % [q[0], "steht schon da" if da else ("gehört dir" if frei else G.eur(q[1]))], _nimm.bind(k, w, i, 0.0 if frei else float(q[1]))])
	o.append(["Zurück", menu.bind(k)]); Story.say(ART[w][0], "Such dir was aus.", o)
static func _nimm(k: String, w: String, i: int, p: float) -> void:
	if i != st(k, w):
		if G.S.money < p: G.toast.emit("Dafür reicht dein Geld nicht."); return
		G.S.money -= p; if not G.S.has("moeb"): G.S.moeb = {}
		if not G.S.has("moeb_hat"): G.S.moeb_hat = []
		if not G.S.moeb.has(k): G.S.moeb[k] = {}
		G.S.moeb[k][w] = i; if p > 0: G.S.moeb_hat.append(k + w + str(i))
		Sfx.play("pop"); G.main.sites.redo(); G.changed.emit(); G.save(true)
	menu(k)
# ---------------------------------------------------------------- Moebel (Ursprung am Boden, Blick nach +z)
static func _kis(b: MB, p: Vector3, s: Vector3, c: Color, m := "carpet") -> void: Gear.bev(b, p, s, minf(.05, s[s.min_axis_index()] * .35), c, m)
static func sofa(b: MB, k: int, w := 2.0) -> void:
	match k:
		0: Furn.sofa(b, w, Color(.30, .27, .20))
		1:
			var c := Color(.44, .45, .47); _kis(b, Vector3(0, .22, 0), Vector3(w + .3, .26, .92), c); _kis(b, Vector3(0, .58, -.38), Vector3(w + .3, .52, .20), c); _kis(b, Vector3(w * .5 + .02, .22, .75), Vector3(.88, .26, .9), c); _kis(b, Vector3(-w * .5 - .06, .42, 0), Vector3(.2, .42, .92), c)
			for i in 3: _kis(b, Vector3(-w * .5 + .36 + i * (w - .1) / 3.0, .42, .06), Vector3((w - .1) / 3.0 - .02, .16, .74), c.lightened(.06)); _kis(b, Vector3(-w * .5 + .36 + i * (w - .1) / 3.0, .66, -.24), Vector3((w - .1) / 3.0 - .04, .40, .18), c.lightened(.04))
			_kis(b, Vector3(w * .5 + .02, .42, .78), Vector3(.84, .15, .82), c.lightened(.06))
		2:
			var c := Color(.33, .13, .06); _kis(b, Vector3(0, .24, .02), Vector3(w, .24, .86), c, "leather"); for i in 3: _kis(b, Vector3((i - 1) * (w - .4) / 3.0, .42, .08), Vector3((w - .4) / 3.0 - .015, .17, .70), c.lightened(.04), "leather")
			_kis(b, Vector3(0, .56, -.36), Vector3(w - .1, .56, .16), c, "leather"); b.rod(Vector3(-w * .5, .82, -.38), Vector3(w * .5, .82, -.38), .11, c, 14, "leather")
			for s: float in [-1.0, 1.0]: b.rod(Vector3(s * (w * .5 - .02), .66, -.40), Vector3(s * (w * .5 - .02), .66, .42), .11, c, 14, "leather"); b.cyl(Vector3(s * (w * .5 - .02), .55, .42), .0, .01, c, 6, "leather"); b.box(Vector3(s * (w * .5 - .02), .40, .02), Vector3(.18, .48, .84), c, "leather"); for z: float in [-.34, .38]: b.cyl(Vector3(s * (w * .5 - .1), 0, z), .035, .12, Color(.12, .07, .04), 10, "wood")
			for i in 9: for j in 2: b.ball(Vector3(-w * .5 + .22 + i * (w - .44) / 8.0, .60 + j * .13, -.275), .016, c.darkened(.4), 6, "leather", Vector3(1, 1, .5))
		3:
			for i in 3: for j in 2: b.box(Vector3(-w / 3.0 + i * w / 3.0, .05 + j * .13, 0), Vector3(w / 3.0 - .03, .022, .85), Color(.70, .52, .32), "wood"); for z: float in [-.36, 0, .36]: b.box(Vector3(-w / 3.0 + i * w / 3.0, .105 + j * .13, z), Vector3(w / 3.0 - .05, .09, .09), Color(.62, .45, .27), "wood")
			_kis(b, Vector3(0, .33, .02), Vector3(w - .04, .16, .8), Color(.24, .34, .46)); for i in 3: b.xf = b.xf * Transform3D(); _kis(b, Vector3((i - 1) * w / 3.0, .60, -.30), Vector3(w / 3.0 - .05, .42, .18), [Color(.75, .52, .18), Color(.24, .34, .46), Color(.60, .22, .16)][i])
		4:
			var c := Color(.86, .85, .82); _kis(b, Vector3(0, .20, 0), Vector3(w + .4, .22, 1.0), c, "leather"); for i in 2: _kis(b, Vector3((i - .5) * (w + .3) * .5, .38, .06), Vector3((w + .3) * .5 - .02, .18, .86), c.lightened(.05), "leather"); _kis(b, Vector3((i - .5) * (w + .3) * .5, .62, -.36), Vector3((w + .3) * .5 - .04, .38, .20), c, "leather")
			for s: float in [-1.0, 1.0]: _kis(b, Vector3(s * (w * .5 + .12), .40, 0), Vector3(.16, .30, 1.0), c, "leather"); for z: float in [-.4, .4]: b.rod(Vector3(s * w * .45, 0, z), Vector3(s * w * .45, .1, z), .018, Furn.CH, 8, "chrome")
		_:
			var c := Color(.07, .26, .18); _kis(b, Vector3(0, .28, 0), Vector3(w, .16, .82), c); _kis(b, Vector3(0, .43, .04), Vector3(w - .3, .16, .74), c.lightened(.05)); for i in 7: _kis(b, Vector3((i - 3) * (w - .1) / 7.0, .68, -.34), Vector3((w - .1) / 7.0 - .008, .54, .15), c)
			for s: float in [-1.0, 1.0]: _kis(b, Vector3(s * (w * .5 - .07), .52, 0), Vector3(.15, .32, .80), c); for z: float in [-.32, .32]: b.cyl(Vector3(s * (w * .5 - .16), 0, z), .012, .2, Color(.75, .58, .28), 8, "metal", .024)
static func bett(b: MB, k: int, w := 1.5) -> void:
	match k:
		0: Furn.bed(b, w, Color(.18, .22, .32), true)
		1: Furn.bed(b, w, Color(.62, .60, .55))
		2:
			var c := Color(.40, .41, .43); _kis(b, Vector3(0, .20, 0), Vector3(w + .1, .32, 2.08), c); _kis(b, Vector3(0, .46, 0), Vector3(w + .06, .20, 2.04), Color(.93, .92, .90)); _kis(b, Vector3(0, .59, .30), Vector3(w + .14, .10, 1.4), Color(.20, .24, .32)); for s: float in [-1.0, 1.0]: _kis(b, Vector3(s * w * .24, .64, -.76), Vector3(w * .42, .15, .42), Color(.95, .95, .94))
			for i in 4: _kis(b, Vector3((i - 1.5) * (w + .2) / 4.0, .72, -1.09), Vector3((w + .2) / 4.0 - .01, 1.15, .12), c)
		_:
			Furn.bed(b, w, Color(.55, .10, .12)); for s: float in [-1.0, 1.0]: for z: float in [-1.02, 1.02]: b.rod(Vector3(s * (w * .5 + .04), 0, z), Vector3(s * (w * .5 + .04), 2.15, z), .035, Color(.24, .13, .07), 10, "wood"); b.ball(Vector3(s * (w * .5 + .04), 2.18, z), .055, Color(.24, .13, .07), 10, "wood")
			for z: float in [-1.02, 1.02]: b.box(Vector3(0, 2.1, z), Vector3(w + .1, .06, .05), Color(.24, .13, .07), "wood")
			for s: float in [-1.0, 1.0]: b.box(Vector3(s * (w * .5 + .04), 2.1, 0), Vector3(.05, .06, 2.05), Color(.24, .13, .07), "wood"); for i in 5: b.rod(Vector3(s * (w * .5 + .04), .3, -.98 + i * .06), Vector3(s * (w * .5 + .04), 2.08, -.98 + i * .06), .035, Color(.88, .84, .76), 6, "carpet")
			b.box(Vector3(0, 2.14, 0), Vector3(w + .1, .02, 2.04), Color(.88, .84, .76), "carpet")
static func tisch(b: MB, k: int) -> void:
	match k:
		0: b.box(Vector3(0, .15, 0), Vector3(.42, .30, .32), Color(.55, .12, .08)); for i in 6: b.cyl(Vector3(-.13 + (i % 3) * .13, .28, -.07 + (i / 3) * .14), .032, .06, Color(.12, .25, .10), 10, "glass")
		1: Furn.table(b, 1.1, .6, .42)
		2: Furn.table(b, 1.2, .7, .38, Color(.1, .1, .1), "dglass"); b.box(Vector3(.2, .40, 0), Vector3(.22, .02, .3), Color(.7, .2, .15))
		_: b.lathe(Vector3.ZERO, [Vector2(.34, 0), Vector2(.10, .06), Vector2(.07, .30), Vector2(.12, .34), Vector2(.56, .35), Vector2(.57, .39), Vector2(0, .395)], Color(.88, .87, .85), 28, "stone")
static func teppich(b: MB, k: int, w: float, d: float) -> void: if k > 0: Furn.rug(b, w, d, [Color.WHITE, Color(.42, .08, .07), Color(.36, .37, .40), Color(.10, .18, .36), Color(.70, .60, .45)][k])
static func lampe(n: Node3D, b: MB, k: int, p: Vector3, h: float) -> void:
	if k == 0: b.rod(p + Vector3(0, h, 0), p + Vector3(0, h - .45, 0), .006, Furn.DK, 5); b.ball(p + Vector3(0, h - .5, 0), .045, Color(1, .88, .66), 10, "emit3")
	elif k == 1: Furn.at(b, p, 0, func(): Furn.lampc(b, h, .20, .6))
	else: b.torus(p + Vector3(0, h - .6, 0), .36, .02, Color(.75, .6, .3), 28, "metal"); b.torus(p + Vector3(0, h - .615, 0), .36, .012, Color(1, .9, .72), 28, "emit3"); for i in 3: b.rod(p + Vector3(cos(TAU * i / 3) * .36, h - .6, sin(TAU * i / 3) * .36), p + Vector3(0, h, 0), .005, Furn.DK, 4)
	Sites.lamp(n, p + Vector3(0, h - .85, 0), 1.0, 6.5, Color(1, .87, .68))
static func deko(b: MB, k: int, h: float) -> void:
	match k:
		1: Furn.plant(b, 1.5); Furn.at(b, Vector3(.45, 0, .1), .5, func(): Furn.plant(b, .8))
		2: b.xf = b.xf * Transform3D(Basis(), Vector3(0, .1, 0)); Furn.bag(b, h - .1)
		3:
			Furn.table(b, 1.4, .65, .74, Color(.08, .08, .09))
			for q: float in [-.33, .33]: Furn.at(b, Vector3(q, 1.05, -.15), -q * .45, func(): Furn.tv(b, .62))
			b.box(Vector3(0, .755, .14), Vector3(.45, .02, .15), Color(.1, .1, .12)); b.box(Vector3(.55, .30, -.05), Vector3(.22, .48, .46), Color(.05, .05, .06), "dglass"); b.torus(Vector3(.55, .40, .19), .08, .012, Color(.2, .6, 1), 16, "emit3", Basis(Vector3.RIGHT, PI / 2)); _kis(b, Vector3(0, .46, .72), Vector3(.5, .1, .5), Color(.6, .06, .05), "leather"); _kis(b, Vector3(0, .88, .96), Vector3(.48, .78, .1), Color(.1, .1, .11), "leather"); b.cyl(Vector3(0, .05, .72), .035, .4, Furn.CH, 8, "chrome"); for i in 5: b.rod(Vector3(0, .07, .72), Vector3(sin(TAU * i / 5) * .3, .04, .72 + cos(TAU * i / 5) * .3), .02, Furn.DK, 6)
# ---------------------------------------------------------------- Haus-Bausteine
## stellt die Wandebene ein: a links, e rechts, von aussen gesehen; z zeigt nach aussen
static func eb(b: MB, o: Transform3D, a: Vector2, e: Vector2) -> float:
	var x := (e - a).normalized(); b.xf = o * Transform3D(Basis(Vector3(x.x, 0, x.y), Vector3.UP, Vector3(-x.y, 0, x.x)), Vector3(a.x, 0, a.y)); return a.distance_to(e)
## Wand mit zwei Seiten und Loechern [x0, x1, y0, y1], Dicke t
static func wand(b: MB, L: float, y0: float, y1: float, holes: Array, t: float, c1: Color, m1: String, c2: Color, m2: String, leib := Color(.85, .83, .79)) -> void:
	Furn.wall(b, 0, L, y0, y1, 0, 1, holes, c1, m1); Furn.wall(b, 0, L, y0, y1, -t, -1, holes, c2, m2)
	for h in holes:
		var A := Vector3(h[0], h[2], 0); var B := Vector3(h[1], h[2], 0); var C := Vector3(h[1], h[3], 0); var D := Vector3(h[0], h[3], 0); var d := Vector3(0, 0, -t)
		b.quad(A, A + d, D + d, D, leib, "plaster"); b.quad(B + d, B, C, C + d, leib, "plaster"); b.quad(D + d, C + d, C, D, leib, "plaster"); b.quad(A, B, B + d, A + d, leib, "plaster")
static func flaeche(b: MB, P: Array, y: float, c: Color, m: String, oben := true) -> void:
	for i in range(1, P.size() - 1):
		var a := Vector3(P[0].x, y, P[0].y); var q := Vector3(P[i].x, y, P[i].y); var r := Vector3(P[i + 1].x, y, P[i + 1].y); var auf := (q - a).cross(r - a).y > 0
		if auf == oben: b.tri(a, q, r, c, m)
		else: b.tri(a, r, q, c, m)
