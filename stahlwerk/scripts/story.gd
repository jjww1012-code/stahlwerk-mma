class_name Story
## Karriere, Gespraeche, Laeden, Training
## [Name, Kampfname, Saat, Stil, Staerke 0-100, Ort, Boerse]
const ROSTER := [["Kevin Brandl", "Der Praktikant", 1001, "box", 9, "gym", 150], ["Murat Eisen", "Hammer von Haueneberstein", 1002, "box", 14, "gym", 250], ["Toni Ferguzzon", "El Kuckuck", 1003, "kick", 20, "gym", 420], ["Max Hollowey", "Der Gesegnete", 1004, "box", 27, "fsh", 1500], ["Dustin Poirée", "Der Diamant", 1005, "box", 34, "fsh", 3200], ["Naid Diaß", "Stockton-Schelle", 1006, "box", 40, "fsh", 5500], ["Charly Olivera", "Do Schwarzwald", 1007, "grap", 47, "fsh", 9000], ["Cyril Gahn", "Bon Garçon", 1008, "kick", 54, "paris", 26000], ["Israel Adesanje", "Der letzte Stilbieger", 1009, "kick", 60, "fsh", 38000], ["Alex Pereiro", "Steinhand", 1010, "kick", 67, "fsh", 60000], ["Conner McGregger", "Der Berüchtigte", 1011, "box", 73, "paris", 120000], ["Kabib Nurmagomedoff", "Der Adler", 1012, "grap", 81, "fsh", 200000], ["Jon Jonas", "Knochen", 1013, "mma", 89, "fsh", 400000]]
const HOMES := {"loft": ["Loft Sophienstraße 4", 45000.0], "villa": ["Villa Lichtentaler Allee 1", 350000.0], "victoria": ["Haus Victoria am Leopoldsplatz", 180000.0]}
const CATS := {"Obst & Gemüse": ["Banane", "Apfel", "Salat"], "Brot & Backwaren": ["Vollkornbrot", "Brezel"], "Grundnahrung": ["Reis", "Nudeln", "Eier (10er)"], "Süßes & Snacks": ["Schokolade", "Chips", "Protein-Riegel"], "Fertiggerichte": ["Tiefkühlpizza"], "Getränke": ["Wasser", "Apfelschorle", "Iso-Drink", "Cola", "Energy-Drink"], "Frisches": ["Milch", "Magerquark", "Hähnchenbrust"]}
static var basket := {}
static func st() -> int: return int(G.S.q.get("stage", 0))
static func adv(n: int) -> void: if st() < n: G.S.q.stage = n; G.changed.emit(); G.save(true)
static func opp(i: int) -> Dictionary: var r: Array = ROSTER[i]; return {"name": r[0], "nick": r[1], "look": foe(i), "style": r[3], "lvl": float(r[4]), "purse": r[6], "place": r[5]}
static func foe(i: int) -> Dictionary: var r: Array = ROSTER[i]; var a := Looks.rnd(r[2], "any"); a.name = r[0]; a.outfit = "fight"; a.muscle = clampf(.5 + r[4] / 170.0, 0, 1); return a
## aktuelles Ziel: [Text, Ort]
static func goal() -> Array:
	match st():
		0: return ["Geh ins Stahlwerk und sprich mit Simon", "gym"]
		1: return ["Sprich mit Trainer Oleg", "gym"]
		2: return ["Trainiere im Stahlwerk (%d/3)" % int(G.S.q.get("tr", 0)), "gym"]
		3: return ["Mach Sparring mit Denis im Ring", "gym"]
		4: return ["Sprich mit Oleg über deinen ersten Kampf", "gym"]
	if G.S.rank >= ROSTER.size(): return ["Du bist Champion! Verteidige den Gürtel oder spiel Turniere", "fsh"]
	var o := opp(G.S.rank); if G.S.food < 25 or G.S.drink < 25: return ["Iss und trink etwas (Netto oder Restaurant)", "netto"]
	if o.place == "paris" and G.world.region == "bb": return ["Flieg nach Paris zum Kampf gegen %s" % o.name, "term"]
	if o.place != "paris" and G.world.region == "paris": return ["Flieg zurück nach Baden-Baden (Shuttle an der Pyramide)", "term"]
	return ["Kampf gegen %s im %s" % [o.name, {"gym": "Stahlwerk", "fsh": "Festspielhaus", "paris": "Louvre"}[o.place]], o.place]
static func tv() -> String: return ["Baden TV: Morgen Sonne am Merkur, abends Gewitter.", "Sport heute: %s führt die UFB-Rangliste an." % ROSTER[12][0], "Werbung: Stahlwerk Baden-Baden, Probetraining kostenlos!", "Lokalzeit: Der Michaelstunnel bleibt heute offen.", "Leon Falkner im Interview: \"Baden-Baden wird das neue Las Vegas.\""].pick_random()
static func sleep() -> void: G.ui.sleep()
static func wardrobe() -> void: G.main.edit_look("Kleiderschrank", ["Kampf-Outfit", "Straße"])
static func mirror() -> void: G.main.edit_look("Spiegel", [])
static func say(who: String, t: String, o := []) -> void: G.ui.dialog(who, t, o)
static func bye(s := "Bis dann") -> Array: return [s, func(): G.ui.close()]
# ---- Gespraeche
static func talk(who: String) -> void:
	var n: int = G.S.met.get(who, 0); G.S.met[who] = n + 1; var me: String = G.S.look.get("name", "Kämpfer")
	match who:
		"Simon":
			if st() == 0: say("Simon", "Na, neu hier? Ich bin Simon, mir gehört das Stahlwerk. Du siehst aus, als hättest du Hunger. Nicht nur auf Essen.", [["Ich will Kämpfer werden.", func(): say("Simon", "Das sagen viele. Den ersten Monat schenk ich dir, danach kostet es 30 € für 30 Tage. Dafür gibst du hier alles. Oleg steht hinten bei den Säcken, der sagt dir, was du taugst.", [["Danke, Simon!", func(): G.S.member = 30; adv(1); G.ui.close()]])], ["Ich schau mich nur um.", func(): G.ui.close()]])
			elif G.S.member <= 0: say("Simon", "%s, dein Monat ist rum. 30 € und du bist wieder drin." % me, [["30 € zahlen", func(): _buy(30, "Mitgliedschaft", func(): G.S.member = 30)], bye("Später")])
			else: say("Simon", ["Lass die Hanteln nicht fallen, der Boden war teuer.", "%d Siege. Langsam hängen wir dein Poster auf." % G.S.w, "Wenn du oben bist, vergiss nicht, wo du angefangen hast.", "Früher war das hier ein Stahllager. Deshalb der Name."][n % 4], [["Wie lange läuft mein Beitrag?", func(): say("Simon", "Noch %d Tage." % G.S.member, [bye()])], ["Hast du Arbeit für mich?", func(): _job("Simon", "Matten schrubben, zwei Stunden, 25 €. Deal?", 25, 2)], bye()])
		"Oleg":
			match st():
				0: say("Oleg", "Erst zu Simon. Ordnung muss sein.", [bye("Okay")])
				1: say("Oleg", "Ich bin Oleg. Zeig Hände. Hm, weich. Egal, wird Stahl. Mach drei Einheiten: Sack, Hantel, Laufband, was du willst. Dann reden wir.", [["Mach ich, Coach.", func(): adv(2); G.ui.close()]])
				2: say("Oleg", "Nicht reden. Trainieren. Noch %d Einheiten." % maxi(0, 3 - int(G.S.q.get("tr", 0))), [bye("Ja, Coach")])
				3: say("Oleg", "Gut. Jetzt Ring. Denis wartet. Hände oben, Kinn runter. Blocken mit Leertaste oder mittlerer Maustaste.", [["Ich geh rein.", func(): G.ui.close(); sparring()], bye("Gleich")])
				4: say("Oleg", "Du fällst nicht gleich um. Das ist gut. Freitag ist Fight Night hier im Stahlwerk. Gegner: %s. 150 €, wenn du gewinnst." % ROSTER[0][0], [["Ich bin dabei!", func(): adv(5); G.ui.close(); events()], ["Noch nicht.", func(): G.ui.close()]])
				_: say("Oleg", ["Wer müde ist, verliert. Schlaf ist Training.", "Du ziehst den Jab nicht zurück. Zurück! Immer zurück zum Kinn!", "Merkur hochlaufen. Zweimal. Dann kannst du atmen wie Bär.", "Gegen Ringer: Abstand halten und mit F den Takedown abwehren."][n % 4], [["Neue Technik lernen", func(): G.ui.phone("Technik")], ["Nächster Kampf?", func(): events()], ["Pratzentraining", func(): G.ui.close(); train("bag", G.player.global_position)], bye("Danke, Coach")])
		"Pedro":
			var j := ["Ey, %s! Der Brunnen da, der ist älter als mein Humor. Und der ist schon alt." % me, "Ich sag dir was: Bomsch hat mal gegen eine Taube verloren. In zwei Runden!", "Augustaplatz ist mein Wohnzimmer, Bruder. Schuhe bitte anlassen.", "Wenn du in Paris kämpfst, bring mir ein Croissant mit. Ach was, zehn.", "Ich hab auf dich gewettet. Also gewinn, sonst muss Bomsch mein Abendessen zahlen."]
			var o := [["Was gibt's Neues?", func(): say("Pedro", ["Die Polizei fährt heute viel Streife. Also Helm auf beim Wheelie.", "Vom Merkur springen sie jetzt mit Gleitschirmen. Ich nicht, ich hab gegessen.", "Bus 201 fährt direkt an uns vorbei. Ich winke immer. Der Fahrer nie."].pick_random(), [bye("Haha, bis dann")])], bye()]
			if not G.S.q.has("pedro"): o.push_front(["Wettrennen? Wer zuerst am Leopoldsplatz ist!", func(): G.ui.close(); G.main.race()])
			say("Pedro", j[n % j.size()], o)
		"Bomsch":
			var j := ["Moin. Ich bin Bomsch. Mehr musst du nicht wissen.", "Hunger? Ich hab Wurst. Wurst löst neunzig Prozent aller Probleme.", "Pedro redet viel. Ich esse viel. So hat jeder sein Talent.", "Gestern hab ich deinen Kampf geguckt. Hab dabei die Pommes vergessen. Das passiert mir sonst nie.", "Die Taube war sehr groß, okay? Frag nicht."]
			say("Bomsch", j[n % j.size()], [["Eine Currywurst, bitte (4,50 €)", func(): _eat(4.5, "Currywurst", {"f": 38, "e": 5, "c": -.4})], ["Kannst du mir was leihen?", func(): _lend()], bye("Mach's gut, Bomsch")])
		"Kassierer":
			if basket.size(): pay_basket(); return
			say("Netto-Kassierer", ["Sammeln Sie Punkte? Nein? Schade.", "Kasse drei macht nicht auf. Kasse drei macht nie auf.", "Sie sind doch der aus dem Käfig! Der Bon bleibt trotzdem hier.", "Piep. Piep. Piep. Manchmal träume ich davon."][n % 4], [["Gibt's hier einen Job?", func(): _job("Netto-Kassierer", "Regale einräumen, drei Stunden, 39 €. Interesse?", 39, 3)], ["Überfall! Kasse her!", func(): ueberfall()], bye("Schönen Tag noch")])
		"Manager":
			if G.S.w < 3: say("Viktor Lang", "Viktor Lang, Manager. Ich vertrete Gewinner. Komm wieder, wenn du drei Siege hast.", [bye("Wir sehen uns")]); return
			if not G.S.q.has("mgr"): say("Viktor Lang", "%d Siege! Du brauchst jemanden, der verhandelt. Ich nehme 10 Prozent, dafür bekommst du 35 Prozent mehr Börse und Kämpfe im Ausland." % G.S.w, [["Deal, Viktor.", func(): G.S.q.mgr = 1; G.toast.emit("Viktor Lang ist jetzt dein Manager"); G.ui.close()], bye("Ich überleg's mir")]); return
			say("Viktor Lang", "In Paris lieben sie dich. Gekämpft wird im Hof vom Louvre, unter der Glaspyramide. Der Flieger steht bereit.", [["Flug buchen", func(): fly()], ["Wie steht meine Karriere?", func(): G.ui.phone("Karriere")], bye()])
		"Leon":
			var t := "Leon Falkner, Chef der UFB. Das hier ist mein Haus. Wer hier kämpfen will, muss sich im Stahlwerk beweisen." if G.S.rank < 3 else "Da ist er ja, %s! Die Halle ist voll, die Leute wollen Knockouts. Liefere mir eine Show." % me if G.S.rank < ROSTER.size() else "Champion! Du hast mir dieses Haus vollgemacht. Was brauchst du?"
			say("Leon Falkner", t, [["Kampf ansetzen", func(): events()], ["Turnier spielen", func(): cup()], bye("Alles klar, Chef")])
static func _lend() -> void:
	if G.S.q.has("lend"): say("Bomsch", "Du schuldest mir noch 20 €. Aber ich bin kein Inkassobüro. Iss was.", [["20 € zurückgeben", func(): _buy(20, "Schulden bei Bomsch", func(): G.S.q.erase("lend"); G.S.fame += 2)], bye()])
	else: G.S.q.lend = 1; G.earn(20, "von Bomsch geliehen"); say("Bomsch", "Hier, zwanzig. Wenn du reich bist, kaufst du mir einen Grill.", [bye("Du bist der Beste")])
static func _job(who: String, t: String, m: float, h: float) -> void:
	say(who, t, [["Mach ich (%d Std.)" % int(h), func(): _work(who, m, h)], bye("Heute nicht")])
static func _eat(p: float, n: String, it: Dictionary) -> void:
	if G.pay(p, n): G.consume(it); Sfx.play("coin")
	G.ui.close()
static func snack() -> void: G.ui.list("Bomschs Imbiss", "Heiß und fettig seit 1998", [["Currywurst mit Pommes", "4,50 €", func(): _eat(4.5, "Currywurst", {"f": 42, "e": 5, "c": -.5})], ["Hähnchen-Spieß mit Salat", "6,50 €", func(): _eat(6.5, "Hähnchen-Spieß", {"f": 45, "c": .7})], ["Apfelschorle", "2,00 €", func(): _eat(2, "Apfelschorle", {"d": 32})]])
static func menu() -> void: G.ui.list("Zum Schwarzwälder", "Badische Küche", [["Schwarzwälder Schinkenplatte", "14,90 €", func(): _eat(14.9, "Schinkenplatte", {"f": 55, "c": .2})], ["Rinderfilet mit Spargel", "32,00 €", func(): _eat(32, "Rinderfilet", {"f": 80, "e": 15, "c": 1.4})], ["Forelle Müllerin", "19,50 €", func(): _eat(19.5, "Forelle", {"f": 60, "e": 8, "c": 1.2})], ["Käsespätzle", "12,50 €", func(): _eat(12.5, "Käsespätzle", {"f": 65, "e": 10, "c": -.5})], ["Schwarzwälder Kirschtorte", "5,90 €", func(): _eat(5.9, "Kirschtorte", {"f": 25, "e": 10, "c": -.8})], ["Mineralwasser", "3,20 €", func(): _eat(3.2, "Mineralwasser", {"d": 45})]])
static func shelf(cat: String) -> void:
	var l := []
	for n in CATS[cat]:
		var it: Dictionary = G.ITEMS[n]; var e := []
		for q in [["f", "Essen"], ["d", "Trinken"], ["e", "Energie"]]: if it.get(q[0], 0) > 0: e.append("%s +%d" % [q[1], it[q[0]]])
		l.append(["%s   (%s)%s" % [n, ", ".join(e), "   im Korb: %d" % basket[n] if basket.has(n) else ""], G.eur(it.p), func(): _greif(n, cat)])
	l.push_front(["Heimlich einstecken: %s" % ("AN" if heimlich else "AUS"), "%d Leute schauen gerade her" % zeugen().size() if heimlich else "", func(): heimlich = not heimlich; shelf(cat)])
	G.ui.list(cat, "Was du nimmst, geht direkt in die Jacke. Warte, bis keiner herschaut." if heimlich else "Im Korb: %s. Bezahlt wird an der Kasse." % G.eur(total()), l)
# ---- heimlich klauen und ausrauben
static var heimlich := false
static var raub := 0.0          # > 0: Ueberfall laeuft, Sekunden bis die Polizei kommt
static var leer := {}
## wer den Spieler gerade wirklich sehen kann: Blickrichtung, Abstand und keine Regale dazwischen
static func zeugen() -> Array:
	var o := []; if not G.main.street: return o
	var p: Vector3 = G.player.global_position + Vector3(0, 1.1, 0)
	for h in G.main.street.people():
		if not is_instance_valid(h) or G.main.street.busy(h): continue
		var e: Vector3 = h.global_position + Vector3(0, 1.55, 0); var d := p - e; var L := d.length(); if L > 11.0 or L < .1: continue
		var v: Vector3 = h.global_basis.z; if Vector2(v.x, v.z).normalized().dot(Vector2(d.x, d.z).normalized()) < .35: continue
		var q := PhysicsRayQueryParameters3D.create(e, p, 1); if G.player.get_world_3d().direct_space_state.intersect_ray(q).is_empty(): o.append(h)
	return o
static func _greif(n: String, cat: String) -> void:
	if not heimlich: basket[n] = basket.get(n, 0) + 1; Sfx.play("pop"); shelf(cat); return
	var z := zeugen(); G.S.inv[n] = G.S.inv.get(n, 0) + 1; G.changed.emit(); Sfx.play("pop", -12)
	if z.is_empty(): G.toast.emit("Eingesteckt. Keiner hat was gesehen."); shelf(cat); return
	var preis: float = G.ITEMS[n].p; G.main.street.laut(z[0], "au"); heimlich = false
	say("Netto-Kassierer", "HEY! Das hab ich gesehen! Jacke auf, sofort!", [["Sorry, ich bezahl's (doppelt: %s)" % G.eur(preis * 2), func(): _buy(preis * 2, "Netto, erwischt", func(): pass)], ["Zurücklegen", _zurueck.bind(n)], ["Abhauen!", func(): G.ui.close(); G.main.wanted(1)]])
static func _zurueck(n: String) -> void:
	G.S.inv[n] -= 1
	if G.S.inv[n] <= 0: G.S.inv.erase(n)
	G.changed.emit(); G.ui.close()
static func ueberfall() -> void:
	G.ui.close(); var w: String = G.main.street.cur
	if int(G.S.q.get("raub", -9)) == int(G.S.day): say("Netto-Kassierer", "Schon wieder du? Die Kasse ist leer, du hast sie heute doch schon ausgeräumt!", [bye("Stimmt")]); return
	if w == "faust" and G.S.str < 35: say("Netto-Kassierer", "Mit den Ärmchen? Junge, geh trainieren. Ich hab den Alarm schon gedrückt.", [["Mist.", func(): G.ui.close(); G.main.wanted(1)]]); return
	G.S.q.raub = int(G.S.day); raub = 25.0 if w != "faust" else 14.0; leer.clear(); G.main.street.alarm(G.player.global_position, 22.0); Sfx.play("horn", -8)
	say("Netto-Kassierer", "Okay, okay! Nicht schießen! Nimm alles, die Kassen sind offen!" if w in ["pistole", "flinte", "gewehr"] else "Ist ja gut! Tu mir nichts! Die Kassen sind offen!", [["Hände hoch und keiner bewegt sich!", func(): G.ui.close(); G.toast.emit("Räum die drei Kassen aus, bevor die Polizei kommt!")]])
static func kasse(i: int) -> void:
	if raub <= 0 and leer.is_empty():
		if i == 1: pay_basket()
		else: say("Kasse %d" % (i + 1), "Diese Kasse ist zu.", [["Kasse aufbrechen (Überfall)", func(): ueberfall()], bye("Dann halt nicht")])
		return
	if leer.has(i): G.toast.emit("Die Kasse ist leer."); return
	leer[i] = 1; var m := roundf(randf_range(90, 310)); G.earn(m, "aus Kasse %d" % (i + 1)); Sfx.play("coin"); if leer.size() == 3: G.toast.emit("Alle Kassen leer. Raus hier!")
static func total() -> float:
	var s := 0.0; for n in basket: s += G.ITEMS[n].p * basket[n]
	return s
static func pay_basket() -> void:
	if basket.is_empty(): talk("Kassierer"); return
	say("Netto-Kassierer", "Das macht %s. Karte oder bar?" % G.eur(total()), [["Bezahlen", func(): _buy(total(), "Einkauf Netto", _take)], ["Alles zurücklegen", func(): basket.clear(); G.ui.close()]])
static func _take() -> void:
	for n in basket: G.S.inv[n] = G.S.inv.get(n, 0) + basket[n]
	basket.clear(); G.changed.emit()
## wirklich draussen: der Laden ist 39 m breit, deshalb zaehlt der Grundriss und nicht der Abstand zur Tuer
static func _outside() -> bool:
	for s in G.main.sites.cfg.sites:
		if s.n == "netto":
			var p := Sites.frame(s).affine_inverse() * G.player.global_position
			return absf(p.x) > 24.0 or p.z > 8.0 or p.z < -20.0
	return false
static func tick() -> void:
	if raub > 0:
		raub -= G.main.get_process_delta_time()
		if raub <= 0: raub = 0; G.main.wanted(3); G.toast.emit("Die Polizei steht gleich vor dem Netto!")
	# Ladendiebstahl
	if basket.size() and G.world.region == "bb" and G.main.sites.pos.has("netto") and _outside(): _take(); G.toast.emit("Ladendiebstahl! Die Polizei ist unterwegs."); G.main.wanted(1)
static func buy_home(k: String) -> void:
	var h: Array = HOMES[k]; say("Maklerin", "%s, Schlüssel sofort, Garage inklusive. %s." % [h[0], G.eur(h[1])], [["Kaufen", func(): _buy(h[1], h[0], func(): _own(k))], bye("Zu teuer")])
# ---- Training, Kaempfe
static func train(k: String, p: Vector3) -> void:
	if G.S.member <= 0 and st() > 0: G.toast.emit("Deine Mitgliedschaft ist abgelaufen. Sprich mit Simon."); return
	if st() == 0: G.toast.emit("Sprich zuerst mit Simon."); return
	if G.S.energy < 12: G.toast.emit("Zu müde zum Trainieren. Schlaf oder iss etwas."); return
	G.main.train(k, p)
static func trained() -> void: G.S.q.tr = int(G.S.q.get("tr", 0)) + 1; if st() == 2 and G.S.q.tr >= 3: adv(3); G.toast.emit("Oleg will dich im Ring sehen")
static func sparring() -> void:
	if st() < 3: G.toast.emit("Oleg: \"Erst Training, dann Ring.\""); return
	var l := []
	for q in [["Denis (locker)", clampf(G.ovr() - 8.0, 5, 60), 24], ["Denis (ernst)", clampf(G.ovr() + 0.0, 8, 80), 24], ["Oleg (hart)", clampf(G.ovr() + 14.0, 30, 95), 11]]: l.append([q[0], "Stärke %d" % int(q[1]), func(): _spar(q)])
	l.append(["Eigenen Gegner bauen", "Editor", func(): G.main.custom_foe()]); if Net.on: l.append(["Gegen einen Mitspieler", "Online", func(): G.ui.net_fight()])
	G.ui.list("Sparring", "Beide tragen dicke Handschuhe, der Schaden ist geringer", l)
static func _spar(q: Array) -> void:
	G.ui.close(); var a: Dictionary = Looks.cast("Oleg") if q[2] == 11 else Looks.mk(24, {"name": "Denis"}, "any"); G.main.fight({"name": a.name, "nick": "Sparring", "look": a, "style": "mma" if q[2] == 11 else "box", "lvl": q[1], "place": "gym", "kind": "spar", "rounds": 2, "len": 90, "purse": 0})
static func events() -> void:
	if st() < 5: say("Kampf-Anmeldung", "Ohne Empfehlung vom Stahlwerk läuft hier nichts. Sprich mit Simon und Oleg.", [bye("Okay")]); return
	if G.S.rank >= ROSTER.size(): var x := opp(randi_range(8, 12)); x.lvl = minf(99, x.lvl + 8 + G.S.q.get("def", 0) * 2); x.place = "fsh"; _offer(x, "Titelverteidigung", true); return
	var o := opp(G.S.rank); _offer(o, "Titelkampf" if G.S.rank == ROSTER.size() - 1 else "Rang %d" % (ROSTER.size() - G.S.rank), G.S.rank == ROSTER.size() - 1)
## Paris unter freiem Himmel: jederzeit, Gegner passend zu deiner Staerke
static func openair() -> void:
	var a := []; var g := float(G.ovr())
	for q in [["Straßenkämpfer", -8.0, 600.0], ["Pariser Meister", 2.0, 1800.0], ["Legende von Montmartre", 12.0, 5000.0]]:
		var lv := clampf(g + q[1], 6, 98); a.append(["%s (Stärke %d, Prämie %s)" % [q[0], int(lv), G.eur(q[2])], func(): G.ui.close(); G.main.fight({"name": ["Jean Moreau", "Luc Bernard", "Karim Diallo", "Théo Laurent", "Hugo Petit"].pick_random(), "nick": q[0], "look": Looks.rnd(randi_range(100, 900), "any"), "style": ["box", "kick", "grap", "mma"].pick_random(), "lvl": lv, "place": "eiffel", "kind": "fight", "rounds": 3, "len": 90.0, "purse": q[2]})])
	a.append(bye("Au revoir")); say("Claire Dubois", "Bonjour! Hier kämpft man direkt vorm Eiffelturm, das ganze Publikum steht schon. Gegen wen willst du ran?", a)
static func here(p: String) -> bool: return G.main.sites.pos.has(p) and G.player.global_position.distance_to(G.main.sites.pos[p]) < 75 and (G.world.region == "paris") == (p == "paris")
static func _offer(o: Dictionary, t: String, title: bool) -> void:
	var pu: float = o.purse * (1.215 if G.S.q.has("mgr") else 1.0); var a := []; var pl: String = {"gym": "Stahlwerk", "fsh": "Festspielhaus", "paris": "Louvre, Paris"}[o.place]
	if here(o.place): a.append(["Kampf annehmen", func(): _accept(o, title, pu)])
	else: a.append(["Route zum Kampfort setzen", func(): G.ui.mark = "term" if o.place == "paris" and G.world.region == "bb" else o.place; G.ui.close()])
	a.append(["Turnier (8 Kämpfer, 3 Kämpfe)", func(): cup()]); a.append(bye("Später")); say(t, "%s \"%s\"\nStärke %d gegen deine %d. Ort: %s. Siegprämie %s." % [o.name, o.nick, int(o.lvl), G.ovr(), pl, G.eur(pu)], a)
static func cup() -> void:
	if G.S.rank < 3: say("Turnier", "Für das Turnier im Festspielhaus brauchst du mindestens drei gewonnene Ranglistenkämpfe.", [bye("Verstanden")]); return
	if not here("fsh"): say("Turnier", "Turniere laufen im Festspielhaus.", [["Route setzen", func(): G.ui.mark = "fsh"; G.ui.close()], bye()]); return
	var c: Dictionary = G.S.cup
	if c.is_empty(): var ids := range(ROSTER.size()); ids.shuffle(); c = {"foes": ids.slice(0, 7), "r": 0, "base": G.ovr()}; G.S.cup = c
	var i: int = int(c.foes[c.r]); var o := opp(i); o.lvl = clampf(c.base - 6 + c.r * 7, 8, 97); o.purse = 0; o.place = "fsh"; o.kind = "cup"; o.rounds = 3; o.len = 90; var pr: float = 4000 + G.S.rank * 3500
	G.ui.bracket(c, pr, func(): G.ui.close(); G.main.fight(o))
static func result(o: Dictionary, win: bool, how: String, rnd: int) -> void:
	var s: Dictionary = G.S; var k: String = o.get("kind", "fight"); G.skip_to(fposmod(s.hour + 2, 24)); s.energy = maxf(5, s.energy - 25)
	if k == "spar":
		G.gain("def", 1.6); G.gain("tec", 1.4); G.gain("sta", .8)
		if st() == 3: adv(4)
		return
	if k == "custom" or k == "net": return
	s.log.push_front("%s gegen %s (%s, Runde %d)" % ["Sieg" if win else "Niederlage", o.name, how, rnd]); if s.log.size() > 30: s.log.pop_back()
	if win: s.w += 1; s.fame += 5; if how.contains("K.o."): s.ko += 1
	else: s.l += 1; s.hp = maxf(25, s.hp - 25)
	for q in ["tec", "def", "sta"]: G.gain(q, 1.6 if win else 1.0)
	if k == "cup":
		if not win: s.cup = {}; G.earn(500, "Trostpreis"); return
		s.cup.r += 1
		if s.cup.r >= 3: G.earn(4000 + s.rank * 3500, "Turniersieg"); s.belts.append("Schwarzwald-Cup Tag %d" % s.day); s.cup = {}; s.pts += 3
		else: G.toast.emit("Nächste Turnierrunde erreicht")
		return
	if win:
		G.earn(o.purse, "Siegprämie"); s.pts += 2
		if s.rank < ROSTER.size() and o.name == ROSTER[s.rank][0]:
			s.rank += 1
			if s.rank == ROSTER.size(): s.belts.append("UFB-Weltmeister"); G.toast.emit("DU BIST UFB-WELTMEISTER!")
		elif k == "title": s.q.def = s.q.get("def", 0) + 1
	else: G.earn(o.purse * .2, "Antrittsgeld")
	G.save(true)
static func _accept(o: Dictionary, title: bool, pu: float) -> void: G.ui.close(); o.kind = "title" if title else "fight"; o.rounds = 5 if title else 3; o.len = 120; o.purse = pu; G.main.fight(o)
static func _buy(p: float, w: String, f: Callable) -> void:
	if G.pay(p, w): Sfx.play("coin"); f.call()
	G.ui.close()
static func _own(k: String) -> void: G.S.own.append(k); G.S.home = k; G.main.sites.redo(); G.toast.emit("Neues Zuhause: " + HOMES[k][0]); G.save(true); G.main.park()
static func _book(own: bool) -> void:
	G.ui.close(); if own or G.pay(149, "Flug Paris"): G.main.fly("paris")
static func _work(who: String, m: float, h: float) -> void:
	if G.S.energy < 25: say(who, "Du kippst ja gleich um. Schlaf erst mal.", [bye()]); return
	G.ui.close(); G.ui.fade(func(): _paid(m, h))
static func _paid(m: float, h: float) -> void: G.skip_to(fposmod(G.S.hour + h, 24)); G.S.energy -= 22; G.earn(m, "Lohn"); G.gain("sta", .3)
static func fly() -> void:
	if not FileAccess.file_exists("res://data/paris/far.bin"): say("Air Baden", "Der Flughafen Paris wird gerade noch gebaut. Flüge gibt es in der nächsten Version.", [bye()]); return
	if G.world.region == "paris": say("Air Baden", "Zurück nach Baden-Baden?", [["Einsteigen", func(): G.ui.close(); G.main.fly("bb")], bye("Noch nicht")]); return
	var own: bool = G.S.q.has("mgr") and G.S.rank >= 7; say("Air Baden", "Paris Charles de Gaulle, Hin- und Rückflug %s." % ("zahlt dein Manager" if own else "149 €"), [["Nach Paris fliegen", func(): _book(own)], bye("Lieber nicht")])
static func crepe() -> void: G.ui.list("Crêperie du Louvre", "Bonjour!", [["Crêpe mit Nutella", "6,00 €", func(): _eat(6.0, "Crêpe", {"f": 30, "e": 8, "c": -.4})], ["Galette mit Schinken und Ei", "9,50 €", func(): _eat(9.5, "Galette", {"f": 48, "e": 6, "c": .1})], ["Wasser", "3,00 €", func(): _eat(3.0, "Wasser", {"d": 45})], ["Schließen", "", G.ui.close]])
static func para(t: Transform3D) -> void: G.main.para(t)

# ---- Rekorde
static func _rec(k: String, x: float, t: String, unit: String, f := "%d") -> void:
	var o: float = G.S.q.get(k, 0.0); if x <= o: return
	G.S.q[k] = x; G.toast.emit(("Neuer Rekord: %s " + f + " %s") % [t, x, unit]); if x > o * 1.1 + 1: G.S.fame += 1; G.changed.emit()
static func wheelie(d: float) -> void: _rec("rw", d, "Wheelie", "m")
static func jump(a: float) -> void: _rec("rj", a, "Sprung", "s", "%.1f")
static func flown(d: float, ok: bool) -> void: if ok: _rec("rf", d / 1000.0, "Gleitflug", "km", "%.1f"); G.S.cond = minf(100, G.S.cond + 1)
static func busted() -> void: G.S.q.bust = int(G.S.q.get("bust", 0)) + 1
static func raced(won: bool) -> void: G.S.q.pedro = 1 if won else 0; if not won: G.S.q.erase("pedro")
