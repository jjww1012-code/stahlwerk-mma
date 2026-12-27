class_name Freunde extends Node3D
## Leute aus der Stadt mit eigener Art und eigenem Spezialschlag. Aussehen ist vorlaeufig, bis Fotos da sind.
# Schlag: n Name, h Treffer [Clip, Tempo, Schaden, Zone, Stoss nach vorn, Stoss nach oben], r Reichweite, leap Sprung, spin Drehung, slow Zeitlupe
const SP := {
	"Alex": {"n": "Superman Punch", "h": [["cross", 1.0, 34, "kopf", 3.0, 1.2]], "r": 1.5, "leap": 5.5},
	"Branko": {"n": "Abrissbirne", "h": [["cross", .8, 44, "kopf", 4.5, 1.0]], "r": 1.4},
	"Adrian": {"n": "360-Grad-Kick", "h": [["sideR", 1.05, 38, "rumpf", 6.0, 1.4]], "r": 1.7, "spin": true},
	"Santiago": {"n": "Wirbelfaust", "h": [["hookR", 1.05, 34, "kopf", 3.0, .6]], "r": 1.4, "spin": true},
	"Elias": {"n": "Blitz-Kombo", "h": [["jab", 2.2, 8, "kopf", .3, 0], ["cross", 2.2, 9, "kopf", .3, 0], ["jab", 2.4, 8, "kopf", .3, 0], ["cross", 2.4, 9, "kopf", .3, 0], ["hookL", 1.8, 16, "kopf", 2.6, .8]], "r": 1.45},
	"Silas": {"n": "Die Sense", "h": [["lowR", 1.0, 28, "bein", 1.0, 1.6]], "r": 1.5},
	"Ama": {"n": "High Kick", "h": [["roundR", 1.25, 40, "kopf", 3.0, .8]], "r": 1.6},
	"Levon": {"n": "Kopfnuss", "h": [["", 1.0, 36, "kopf", 3.4, .4]], "r": 1.1, "leap": 2.5},
	"Netschko": {"n": "Rammbock", "h": [["", .7, 32, "rumpf", 8.0, 1.6]], "r": 1.2, "leap": 7.0},
	"Mark": {"n": "Leberhaken", "h": [["hookL", 1.2, 40, "rumpf", 1.2, .2]], "r": 1.3},
	"Neo": {"n": "Zeitlupen-Uppercut", "h": [["upperR", 1.0, 40, "kopf", 1.6, 5.0]], "r": 1.4, "slow": true},
	"Ahmed": {"n": "Doppelhaken", "h": [["hookL", 1.5, 18, "kopf", .4, 0], ["hookR", 1.4, 26, "kopf", 3.0, .6]], "r": 1.35},
	"Luis": {"n": "Fliegendes Knie", "h": [["frontR", 1.2, 42, "kopf", 3.4, 2.2]], "r": 1.4, "leap": 5.0},
	"Fortune": {"n": "Glückstreffer", "h": [["cross", 1.4, -1, "kopf", 4.0, 1.4]], "r": 1.4},
	"Gabriel": {"n": "Himmelfahrt", "h": [["upperL", 1.1, 36, "kopf", 1.2, 6.5]], "r": 1.35},
	"Sam": {"n": "Spartaner-Tritt", "h": [["frontL", 1.1, 30, "rumpf", 10.0, 1.8]], "r": 1.75},
	"Florent": {"n": "Savate-Kick", "h": [["roundL", 1.3, 36, "kopf", 3.2, .8]], "r": 1.6},
	"Nikita": {"n": "Hüftwurf", "h": [["hookL", .9, 30, "rumpf", -2.6, 4.2]], "r": 1.2},
	"Florian": {"n": "Doppelkick", "h": [["lowR", 1.5, 14, "bein", .2, 0], ["roundR", 1.35, 32, "kopf", 3.2, .8]], "r": 1.6},
	"Shahin": {"n": "Ellenbogen-Kombo", "h": [["hookR", 1.6, 20, "kopf", .3, 0], ["hookL", 1.6, 20, "kopf", .3, 0], ["upperR", 1.3, 22, "kopf", 2.4, 1.6]], "r": 1.2},
	"Maximilian": {"n": "Der Maximale", "h": [["hookR", .7, 55, "kopf", 6.0, 1.8]], "r": 1.4}}
# Ort, Aussehen, Sprueche
const L := {
	"Alex": ["pedro", {"cm": 183.0, "muscle": .7, "hair": "short02", "outfit": "male_casualsuit01", "top": [.05, .05, .06], "shoes": "shoes03"}, ["Bruder, ich flieg erst und denk danach.", "Hast du meinen Superman Punch gesehen? Der Typ da drüben auch nicht. Bis er am Boden lag."]],
	"Branko": ["pedro", {"cm": 190.0, "muscle": .9, "weight": .8, "hair": "", "buzz": .6, "beard": {"stub": 1.0, "chin": .8, "jaw": .6, "mus": .6, "side": .4, "dens": 1.0}, "outfit": "male_casualsuit06", "top": [.12, .13, .15]}, ["Ich hau einmal. Mehr brauch ich nicht.", "Essen, schlafen, Abrissbirne. So sieht mein Tag aus."]],
	"Luis": ["pedro", {"cm": 176.0, "muscle": .55, "weight": .4, "hair": "short04", "outfit": "male_casualsuit04", "top": [.75, .78, .8]}, ["Ich spring dir über den Augustabrunnen, wenn du willst.", "Knie hoch, Bruder. Immer Knie hoch."]],
	"Sam": ["pedro", {"cm": 185.0, "muscle": .75, "hair": "short03", "outfit": "male_casualsuit02", "top": [.45, .04, .05]}, ["Das hier ist AUGUSTAPLATZ!", "Stell dich mal genau da hin. Ja, vor den Brunnen. Perfekt."]],
	"Adrian": ["leo", {"cm": 180.0, "muscle": .62, "hair": "short01", "outfit": "male_casualsuit03", "top": [.08, .16, .34]}, ["Wenn ich mich drehe, geh lieber zwei Schritte zurück.", "Leo ist mein Revier. Jeder Bus hier kennt mich."]],
	"Santiago": ["leo", {"cm": 178.0, "muscle": .6, "hair": "short02", "outfit": "male_casualsuit05", "top": [.85, .55, .1]}, ["Ich guck weg, und du liegst trotzdem.", "Komm, wir holen uns was zu essen. Du zahlst."]],
	"Gabriel": ["leo", {"cm": 187.0, "muscle": .68, "hair": "short04", "outfit": "male_casualsuit01", "top": [.9, .9, .9]}, ["Einmal Himmel und zurück, kostet nichts.", "Ich bin eigentlich voll lieb. Frag die, die wieder gelandet sind."]],
	"Neo": ["leo", {"cm": 182.0, "muscle": .5, "weight": .35, "hair": "short03", "hairc": [.02, .018, .016], "outfit": "male_elegantsuit01", "top": [.02, .02, .02], "toptint": .95}, ["Ich seh alles in Zeitlupe. Auch wie du gerade guckst.", "Es gibt keinen Block. Nur Timing."]],
	"Elias": ["gym", {"cm": 174.0, "muscle": .6, "weight": .35, "hair": "short02", "outfit": "male_casualsuit02", "top": [.1, .35, .2]}, ["Zähl mit. Zu spät.", "Fünf Schläge, eine Sekunde. Oleg sagt, ich soll atmen."]],
	"Mark": ["gym", {"cm": 184.0, "muscle": .82, "weight": .6, "hair": "", "buzz": .8, "outfit": "male_casualsuit06", "top": [.2, .2, .22]}, ["Kopf ist für Anfänger. Ich nehm die Leber.", "Drei Sekunden warten. Dann merken sie es."]],
	"Shahin": ["gym", {"cm": 181.0, "muscle": .78, "hair": "short01", "beard": {"stub": 1.0, "chin": .5, "jaw": .4, "mus": .4, "side": .3, "dens": 1.0}, "outfit": "male_casualsuit04", "top": [.06, .06, .07]}, ["Komm ruhig näher. Noch näher.", "Ellenbogen sind auch nur Fäuste, die es eilig haben."]],
	"Nikita": ["gym", {"cm": 179.0, "muscle": .85, "weight": .65, "hair": "", "buzz": .5, "outfit": "male_casualsuit03", "top": [.5, .08, .08]}, ["Stehen ist überbewertet.", "Ich werf dich ganz sanft. Der Boden ist das Problem."]],
	"Ama": ["home", {"cm": 175.0, "muscle": .55, "weight": .35, "hair": "short03", "outfit": "male_casualsuit05", "top": [.35, .12, .5]}, ["Mein Fuß ist schneller als dein Handy.", "Wohnst du nicht hier in der Merkurstraße? Mach mal Musik leiser."]],
	"Levon": ["home", {"cm": 183.0, "muscle": .75, "weight": .6, "hair": "short01", "beard": {"stub": 1.0, "chin": .3, "jaw": .3, "mus": .3, "side": .3, "dens": 1.0}, "outfit": "male_casualsuit01", "top": [.22, .16, .1]}, ["Ich benutz halt meinen Kopf.", "Hände sind zum Essen da."]],
	"Silas": ["netto", {"cm": 186.0, "muscle": .55, "weight": .35, "hair": "short04", "outfit": "male_casualsuit02", "top": [.6, .62, .64]}, ["Beine sind Vertrauenssache. Deine wackeln.", "Hol mir was aus dem Netto mit, ja?"]],
	"Netschko": ["netto", {"cm": 181.0, "muscle": .95, "weight": .9, "hair": "", "buzz": .7, "outfit": "male_casualsuit06", "top": [.08, .1, .2]}, ["Ich bremse nicht. Kann ich gar nicht.", "Tür zu? Ist mir egal."]],
	"Fortune": ["fsh", {"cm": 180.0, "muscle": .6, "hair": "short02", "outfit": "male_casualsuit04", "top": [.8, .65, .1]}, ["Manchmal kitzelt es, manchmal gehen die Lichter aus. Schicksal.", "Heute ist mein Glückstag. Deiner vielleicht nicht."]],
	"Florent": ["fsh", {"cm": 182.0, "muscle": .58, "weight": .4, "hair": "short04", "outfit": "male_elegantsuit01", "top": [.12, .14, .22], "toptint": .8}, ["Treten ja, aber bitte mit Stil.", "Im Festspielhaus trage ich Lackschuhe. Tut mehr weh."]],
	"Maximilian": ["fsh", {"cm": 194.0, "muscle": .9, "weight": .75, "hair": "short03", "outfit": "male_casualsuit03", "top": [.1, .1, .11]}, ["Ich hol weit aus. Du hast Zeit wegzulaufen.", "Maximal oder gar nicht."]],
	"Ahmed": ["rest", {"cm": 179.0, "muscle": .7, "hair": "short02", "outfit": "male_casualsuit05", "top": [.07, .3, .32]}, ["Links, rechts, gute Nacht.", "Hier gibt's gutes Essen. Erst Hunger verdienen."]],
	"Florian": ["rest", {"cm": 184.0, "muscle": .65, "hair": "short01", "outfit": "male_casualsuit01", "top": [.25, .4, .6]}, ["Erst unten, dann oben. Jeder guckt nach unten.", "Nach dem Essen trete ich langsamer. Ein bisschen."]]}
var da := {}       # Name -> Npc
var ort := {}      # Name -> [Vector3, yaw]
var _t := 0.0
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or not is_instance_valid(G.player) or G.world.region != "bb" or not G.main.sites: return
	_t = .35; var c := G.player.global_position; var neu := false; var i := 0
	for n in L:
		i += 1; var p0 = G.main.sites.pos.get(L[n][0]) if L[n][0] != "leo" else Vector3(131, 160, -122); if p0 == null: continue
		var d := Vector2(p0.x - c.x, p0.z - c.z).length(); var st: Street = G.main.street
		if da.has(n):
			if not is_instance_valid(da[n]): da.erase(n)
			elif d > 130 and not st.st(da[n].hum).get("crew", false) and da[n].global_position.distance_to(c) > 90: st.V.erase(da[n].hum.get_instance_id()); da[n].queue_free(); da.erase(n)
		elif d < 85 and not neu:
			if not ort.has(n): ort[n] = _platz(p0, i)
			if ort[n].is_empty(): ort.erase(n); continue
			neu = true; var lk := {"name": n, "sex": 0.0, "age": .14, "toptint": .85}; lk.merge(L[n][1], true); if lk.hair == "": lk.hlen = 0.0
			var x := Npc.make(self, n, Looks.mk(700 + i, lk), ort[n][0], ort[n][1], ["idle", "talk", "idle"][i % 3], _reden.bind(n)); da[n] = x; var o := st.st(x.hum); o.mut = true; o.hp = 130.0; o.spez = n
func _exit_tree() -> void: da.clear()
## freier Platz auf dem Gehweg beim Treffpunkt
func _platz(p: Vector3, i: int) -> Array:
	var a := Roads.nearest(p, 60.0); if a.is_empty(): a = Roads.nearest(p, 60.0, false)
	if a.is_empty(): return []
	var e: Dictionary = a.e; var sp := get_world_3d().direct_space_state
	for k in 26:
		var s := clampf(a.s + ((i * 7) % 11 - 5) * 2.0 + (k + 1) / 2 * 1.5 * (1 if k % 2 else -1), 2, maxf(2, e.len - 2)); var q := Roads.at(e, s); var d: Vector3 = q[1]; var n := Vector3(-d.z, 0, d.x).normalized(); var sg := 1.0 if (p - q[0]).dot(n) >= 0 else -1.0; if k > 15: sg = -sg
		for off in ([2.0, 1.5, 2.6] if e.drv else [-.2, .5, 1.2]):
			var z: Vector3 = q[0] + n * sg * (e.w + off); z.y = G.world.height(z.x, z.z); var frei := true; for o in ort.values(): if (o[0] as Vector3).distance_to(z) < 1.5: frei = false
			var r := PhysicsRayQueryParameters3D.create(z + Vector3(0, 2.2, 0), z - Vector3(0, 1.5, 0), 1 | 4); var t := sp.intersect_ray(r); if t.is_empty() or t.position.y > z.y + .5: continue
			var f := PhysicsShapeQueryParameters3D.new(); var c := SphereShape3D.new(); c.radius = .42; f.shape = c; f.transform.origin = t.position + Vector3(0, 1.0, 0); f.collision_mask = 1 | 4 | 8 | 16
			if frei and sp.intersect_shape(f, 1).is_empty(): return [t.position, atan2(-n.x * sg, -n.z * sg)]
	return []
func _reden(n: String) -> void:
	var s: Street = G.main.street; var h: Human = da[n].hum; var o := s.st(h); if o.s not in ["", "folgt"]: return
	var k: int = G.S.met.get(n, 0); G.S.met[n] = k + 1; var kann: bool = n in G.S.get("spez", []); var l := []
	if o.get("crew", false): l.append(["Bleib mal hier", func(): G.ui.close(); o.crew = false; s._los(o, G.player.global_position)])
	elif crew() < 3: l.append(["Komm mit", func(): G.ui.close(); o.crew = true; o.s = "folgt"; o.t = 0; da[n].set_process(false); G.toast.emit(n + " kommt mit und hilft dir.")])
	l.append(["Zeig mir: %s" % SP[n].n, func(): G.ui.close(); s.duell(h)])
	if kann: l.append(["Deinen Schlag benutzen (Taste R)", func(): G.ui.close(); G.S.sp = n; G.toast.emit("Taste R: " + SP[n].n)])
	l.append(Story.bye()); Story.say(n, L[n][2][k % L[n][2].size()], l)
func crew() -> int: return da.values().filter(func(x): return is_instance_valid(x) and G.main.street.st(x.hum).get("crew", false)).size()
