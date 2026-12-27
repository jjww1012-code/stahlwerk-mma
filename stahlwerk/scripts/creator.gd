class_name Creator extends Control
## Charakter-Editor: Regler links, Live-Vorschau rechts
var A: Dictionary
var hum: Human
var holder := Node3D.new()
var vp := SubViewport.new()
var cam := Camera3D.new()
var body: VBoxContainer
var yaw := .25
var zoom := 0.0
var pitch := 0.0
var need := 0.0
var done: Callable
var cancel: Callable
var tab := "Körper"
var tabs := {}
var tsel := 0
var clip := "idle"
var hist: Array = []
var settled := {}
var quiet := 0.0
var only: Array = []
var preview_y := .92
const TABS := ["Vorlage", "Körper", "Kopf", "Augen", "Nase", "Mund & Kinn", "Haut", "Haare", "Bart", "Tattoos", "Kampf-Outfit", "Straße"]
const G_BODY := ["Schulterbreite", "V-Form", "Brustmuskeln", "Latissimus", "Oberkörpertiefe", "Oberkörperlänge", "Bauch straff", "Bauch dick", "Hüftbreite", "Gesäß", "Halsbreite", "Halslänge", "Halstiefe", "Bizeps / Trizeps", "Schultermuskeln", "Oberarmfett", "Oberarmlänge", "Unterarmmuskeln", "Unterarmlänge", "Handgröße", "Oberschenkelmuskeln", "Oberschenkelfett", "Oberschenkellänge", "Wadenmuskeln", "Unterschenkellänge", "Beinstellung", "Fußgröße"]
const G_HEAD := ["Kopfbreite", "Kopfhöhe", "Kopftiefe", "Gesichtsfett", "Rund / Eckig", "Oval / Kantig", "Dreieck / V-Form", "Hinterkopf", "Gesichtsalter", "Stirnhöhe", "Stirnwölbung", "Schläfen", "Stirn vor", "Wangenknochen", "Wangenvolumen", "Wangen innen", "Wangenhöhe", "Ohrgröße", "Abstehend", "Ohrläppchen", "Blumenkohlohr", "Ohrhöhe", "Doppelkinn"]
const G_EYE := ["Augengröße", "Augenabstand", "Augenhöhe", "Augentiefe", "Lidöffnung", "Lidöffnung innen", "Lidöffnung außen", "Innenwinkel", "Außenwinkel", "Schlupflid", "Lidfalte", "Mandelform", "Tränensäcke", "Brauenwinkel", "Brauenhöhe", "Brauenwulst"]
const G_NOSE := ["Nasenlänge", "Nasenbreite", "Nasentiefe", "Nasenvolumen", "Nasenhöcker", "Nasenkrümmung", "Nasenrücken oben", "Nasenrücken Mitte", "Nasenrücken unten", "Nasenspitze", "Nasenspitze breit", "Nasenflügel", "Nasenlöcher", "Nasenwurzel", "Nasenbasis", "Nasenhöhe", "Boxernase"]
const G_MOUTH := ["Mundbreite", "Mundhöhe", "Lippen gesamt", "Oberlippe", "Unterlippe", "Oberlippe Höhe", "Unterlippe Höhe", "Mundwinkel", "Amorbogen", "Grübchen", "Lachfalten", "Mund vor", "Kinnbreite", "Kinnhöhe", "Kinn vor", "Unterbiss", "Kieferknochen", "Kinngrübchen", "Kieferlinie"]
const SKINS := {"Hell jung": "young_caucasian_male", "Hell jung 2": "young_caucasian_male2", "Hell reif": "middleage_caucasian_male", "Hell alt": "old_caucasian_male", "Asiatisch jung": "young_asian_male", "Asiatisch reif": "middleage_asian_male", "Asiatisch alt": "old_asian_male", "Dunkel jung": "young_african_male", "Dunkel reif": "middleage_african_male", "Dunkel alt": "old_african_male", "Frau hell": "young_caucasian_female", "Frau hell 2": "young_caucasian_female2", "Frau asiatisch": "young_asian_female", "Frau dunkel": "young_african_female"}
const EYES := {"Braun": "brown_eye", "Hellbraun": "brownlight_eye", "Blau": "blue_eye", "Hellblau": "lightblue_eye", "Tiefblau": "deepblue_eye", "Eisblau": "ice_eye", "Blaugrün": "bluegreen_eye", "Grün": "green_eye", "Grau": "grey_eye"}
const HAIRS := {"Rasur / Kurz (Regler)": "", "Kurz 1": "short01", "Kurz 2": "short02", "Kurz 3": "short03", "Kurz 4": "short04", "Afro": "afro01", "Bob 1": "bob01", "Bob 2": "bob02", "Zopf geflochten": "braid01", "Lang": "long01", "Pferdeschwanz": "ponytail01"}
const HC := {"Schwarz": [.012, .010, .010], "Dunkelbraun": [.05, .028, .016], "Braun": [.12, .065, .03], "Hellbraun": [.22, .13, .06], "Dunkelblond": [.34, .22, .10], "Blond": [.58, .42, .20], "Platin": [.8, .72, .55], "Rot": [.38, .10, .03], "Grau": [.35, .35, .35], "Weiß": [.8, .8, .8], "Blau": [.03, .10, .5], "Grün": [.04, .35, .08], "Pink": [.7, .08, .35]}
const TATS := ["Tribal", "Mandala", "Flügel", "Totenkopf", "Kreuz", "Rose", "Drache", "Stacheldraht", "Sterne", "Löwe", "Stahlwerk", "Baden-Baden", "76530", "Never Back Down", "Band", "Fläche (Blackwork)", "Eigener Text"]
const CLO := {"Hemd & Jeans": "male_casualsuit03", "Freizeit 1": "male_casualsuit01", "Freizeit 2": "male_casualsuit02", "Freizeit 4": "male_casualsuit04", "Freizeit 5": "male_casualsuit05", "Freizeit 6": "male_casualsuit06", "Anzug": "male_elegantsuit01", "Arbeitskleidung": "male_worksuit01", "Frau Freizeit 1": "female_casualsuit01", "Frau Freizeit 2": "female_casualsuit02", "Frau elegant": "female_elegantsuit01", "Frau Sport": "female_sportsuit01", "Oberkörperfrei (Shorts)": "gym"}
static func beards() -> Dictionary: return {"Glatt": [0, 0, 0, 0, 0], "Drei-Tage-Bart": [.75, 0, 0, 0, 0], "Kurzer Vollbart": [1, .12, .10, .10, .10], "Vollbart": [1, .38, .30, .32, .2], "Langer Vollbart": [1, .95, .5, .6, .3], "Kinnbart": [.35, .5, 0, 0, 0], "Henriquatre": [.35, .3, 0, .3, 0], "Schnauzer": [.25, 0, 0, .55, 0], "Backenbart": [.3, 0, .35, 0, .5], "Kinnriemen": [.2, .15, .16, 0, .15]}
static func presets() -> Dictionary:
	return {
	"Mittelgewicht": {"muscle": .72, "weight": .5, "cm": 182.0}, "Drahtig": {"muscle": .55, "weight": .33, "cm": 178.0}, "Schwergewicht": {"muscle": .85, "weight": .82, "cm": 192.0, "t": {"Halsbreite": .5}}, "Kraftpaket": {"muscle": 1.0, "weight": .62, "cm": 176.0, "t": {"Brustmuskeln": .7, "Bizeps / Trizeps": .7, "Schulterbreite": .5}}, "Türsteher": {"muscle": .8, "weight": 1.0, "cm": 194.0, "beard": {"stub": 1.0, "chin": .4, "jaw": .3, "mus": .3, "side": .2, "dens": .95}}, "Normalo": {"muscle": .4, "weight": .52, "cm": 179.0}, "Schlaksig": {"muscle": .35, "weight": .2, "cm": 190.0}}
func start(a: Dictionary, on_done: Callable, on_cancel: Callable, title := "Erstelle deinen Kämpfer", oktext := "Fertig") -> void:
	A = Human.full(a); done = on_done; cancel = on_cancel; theme = Kit.theme(); set_anchors_and_offsets_preset(PRESET_FULL_RECT); var bg := ColorRect.new(); bg.color = Color(.09, .098, .11); bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(bg)
	var sc := SubViewportContainer.new(); sc.stretch = true; sc.set_anchors_and_offsets_preset(PRESET_FULL_RECT); sc.offset_left = 560; add_child(sc); sc.gui_input.connect(_view); vp.size = Vector2i(800, 800); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; sc.add_child(vp); _stage()
	var p := Kit.panel(); p.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE); p.offset_right = 580; add_child(p); var v := VBoxContainer.new(); p.add_child(v); v.add_child(Kit.lab(title, 34, Kit.PAPER, true))
	var nm := HBoxContainer.new(); nm.add_child(Kit.lab("Name", 16, Kit.DIM)); var le := LineEdit.new(); le.text = A.name; le.max_length = 28; le.size_flags_horizontal = SIZE_EXPAND_FILL; le.text_changed.connect(func(s): A.name = s); nm.add_child(le); v.add_child(nm)
	var h := HBoxContainer.new(); h.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(h); var tv := VBoxContainer.new(); tv.custom_minimum_size.x = 128; tv.add_theme_constant_override("separation", 3); h.add_child(tv)
	for t in (TABS if only.is_empty() else only): var b := Kit.btn(t, _open.bind(t), 16); tv.add_child(b); tabs[t] = b
	var s := Kit.scroll(300); h.add_child(s[0]); body = s[1]
	var f := HBoxContainer.new(); v.add_child(f); var b1 := Kit.btn(oktext, _ok, 20, HORIZONTAL_ALIGNMENT_CENTER); b1.size_flags_horizontal = SIZE_EXPAND_FILL; b1.add_theme_stylebox_override("normal", Kit.box(Kit.RED, 3, 11)); f.add_child(Kit.btn("Zurück", func(): cancel.call(), 20)); f.add_child(Kit.btn("Rückgängig", _undo, 20)); f.add_child(Kit.btn("Zufall", _random, 20)); f.add_child(b1)
	var vb := HBoxContainer.new(); for vw in [["Gesicht", .0, 1.15], ["Profil", 1.45, 1.05], ["Körper", .25, 0.0], ["Rücken", PI, 0.0]]: vb.add_child(Kit.btn(vw[0], _see.bind(vw[1], vw[2]), 17))
	vb.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24); vb.grow_horizontal = Control.GROW_DIRECTION_BEGIN; add_child(vb)
	var hl := Kit.lab("Ziehen dreht die Figur, Mausrad zoomt", 15, Kit.DIM); hl.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24); hl.position -= Vector2(20, 14); add_child(hl); _open("Vorlage" if only.is_empty() else only[0])
func _stage() -> void:
	var e := WorldEnvironment.new(); var n := Environment.new(); e.environment = n; n.background_mode = Environment.BG_COLOR; n.background_color = Color(.075, .082, .092); n.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; n.ambient_light_color = Color(.55, .6, .7); n.ambient_light_energy = .45; n.tonemap_mode = Environment.TONE_MAPPER_AGX; n.tonemap_exposure = 1.15; n.ssao_enabled = true; n.adjustment_enabled = true; n.adjustment_saturation = 1.12; n.adjustment_contrast = 1.08; vp.add_child(e)
	for l in [[Vector3(-2.2, 3.2, 3.0), Color(1, .93, .84), 5.0], [Vector3(3.0, 2.2, 1.2), Color(.75, .85, 1), 2.0], [Vector3(.5, 2.8, -3), Color(1, .55, .45), 6.0]]:
		var s := SpotLight3D.new(); s.light_color = l[1]; s.light_energy = l[2]; s.spot_range = 9; s.spot_angle = 38; s.shadow_enabled = l[2] > 4; s.look_at_from_position(l[0], Vector3(0, 1.1, 0)); vp.add_child(s)
	var b := MB.new(); b.cyl(Vector3(0, -.12, 0), 1.15, .12, Color(.13, .135, .15), 48, "mat"); b.cyl(Vector3(0, -.14, 0), 1.22, .05, Color(.75, .14, .11), 48, "emit"); b.box(Vector3(0, -.2, 0), Vector3(30, .1, 30), Color(.09, .095, .105), "floor"); vp.add_child(b.node()); cam.fov = 30; vp.add_child(cam); vp.add_child(holder); hum = Human.new(); holder.add_child(hum); hum.setup(_pa(), {"expr": true}, false); hum.play(clip, 1, 0)
func _pa() -> Dictionary:
	var a := A.duplicate(true); if tab != "Straße": a.outfit = "fight"
	return a
func _view(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & 3: yaw += e.relative.x * .008; pitch = clampf(pitch + e.relative.y * .003, -.4, .6)
	elif e is InputEventMouseButton and e.pressed: zoom = clampf(zoom + (.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -.12 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.0), 0, 1.3)
func _process(dt: float) -> void:
	_remember(dt)
	holder.rotation.y = lerp_angle(holder.rotation.y, yaw, minf(1, dt * 10)); var hy := hum.hgt - .12; var ty := lerpf(hum.hgt * .5, hy, clampf(zoom, 0, 1)); preview_y = lerpf(preview_y, ty, minf(1, dt * 8)); var d := lerpf(4.3, 1.05, clampf(zoom, 0, 1)) - maxf(0, zoom - 1) * 1.0; var hx := hum.bpos("head"); var fx := Vector3(hx.x, 0, hx.z) * clampf(zoom, 0, 1); cam.position = Vector3(fx.x, preview_y + sin(pitch) * d, fx.z + cos(pitch) * d); cam.look_at(Vector3(fx.x, preview_y, fx.z))
	if need > 0: need -= dt; if need <= 0: hum.setup(_pa(), {"expr": true})
func shape() -> void:
	quiet = .6; if need <= 0: need = .10
## Schritt zurueck: nach kurzer Ruhe wird der vorige Stand gemerkt
func _remember(dt: float) -> void:
	if settled.is_empty(): settled = A.duplicate(true)
	if quiet <= 0: return
	quiet -= dt; if quiet > 0: return
	hist.append(settled); settled = A.duplicate(true); if hist.size() > 40: hist.pop_front()
func _undo() -> void:
	if quiet > 0: quiet = 0.0; hist.append(settled)
	if hist.is_empty(): return
	var n: String = A.name; A = hist.pop_back(); A.name = n; settled = A.duplicate(true); need = .05; tsel = 0; _open(tab)
func _see(y: float, z: float) -> void: yaw = y; zoom = z; pitch = 0.0
func look() -> void:
	quiet = .6
	if hum.ready_: var o = hum.A.outfit; hum.A = A.duplicate(true); hum.A.outfit = o; hum.looks(); for k in ["shorts", "gloves"]: if hum.mats.has(k): var m: ShaderMaterial = hum.mats[k]; m.set_shader_parameter("col", hum._c(A.shorts if k == "shorts" else A.gloves)); m.set_shader_parameter("col2", hum._c(A.shorts2)); m.set_shader_parameter("pat", A.pat); m.set_shader_parameter("hem", A.hem)
func _random() -> void: var n: String = A.name; A = Human.full(Looks.rnd(randi(), "any")); A.name = n; shape(); _open(tab)
func _t(names: Array) -> void: for k in names: body.add_child(Kit.slider(k, -1, 1, A.t.get(k, 0.0), func(v): A.t[k] = v; shape()))
func _hd(s: String) -> void: body.add_child(Kit.lab(s, 20, Kit.PAPER, true))
func _opt(items: Dictionary, cur, f: Callable, cols := 2) -> void:
	var g := GridContainer.new(); g.columns = cols; body.add_child(g)
	for k in items:
		var b := Kit.btn(k, func(): f.call(items[k]); _open(tab), 15); b.size_flags_horizontal = SIZE_EXPAND_FILL; g.add_child(b)
		if str(items[k]) == str(cur): b.add_theme_stylebox_override("normal", Kit.box(Color(Kit.RED, .55), 3, 11))
func _col(s: String, k: String, re := false) -> void:
	var h := HBoxContainer.new(); var l := Kit.lab(s, 15); l.custom_minimum_size.x = 165; h.add_child(l); var p := ColorPickerButton.new(); p.color = Color(A[k][0], A[k][1], A[k][2]); p.custom_minimum_size = Vector2(130, 32); p.color_changed.connect(_setcol.bind(k, re)); h.add_child(p); body.add_child(h)
func _setcol(c: Color, k: String, re: bool) -> void:
	var l := c.srgb_to_linear() if k in ["hairc", "beardc"] else c; A[k] = [l.r, l.g, l.b]
	if re: shape()
	else: look()
func _bright(v: float) -> void:
	var m: float = maxf(.01, (A.tint[0] + A.tint[1] + A.tint[2]) / 3.0); for i in 3: A.tint[i] *= v / m
	look()
func _preset(p: Dictionary) -> void:
	for k in p: A[k] = p[k].duplicate(true) if p[k] is Dictionary else p[k]
	shape()
func _haircol(k: String) -> void:
	var g := HFlowContainer.new(); body.add_child(g)
	for n in HC: var b := Button.new(); b.tooltip_text = n; b.custom_minimum_size = Vector2(34, 30); var c := Color(HC[n][0], HC[n][1], HC[n][2]).linear_to_srgb(); b.add_theme_stylebox_override("normal", Kit.box(c, 3, 2, 1, Color(1, 1, 1, .3))); b.add_theme_stylebox_override("hover", Kit.box(c, 3, 2, 2, Color.WHITE)); b.pressed.connect(func(): A[k] = HC[n].duplicate(); shape()); g.add_child(b)
	_col("Eigene Farbe", k, true)
func _open(t: String) -> void:
	var ot := tab; tab = t; for c in body.get_children(): c.queue_free()
	for k in tabs: tabs[k].add_theme_stylebox_override("normal", Kit.box(Color(Kit.RED, .75) if k == t else Color(1, 1, 1, .06), 3, 9))
	var z := {"Kopf": 1.0, "Augen": 1.2, "Nase": 1.2, "Mund & Kinn": 1.15, "Haare": .95, "Bart": 1.1}
	if ot != t:
		zoom = z.get(t, 0.0); clip = "stance" if t == "Kampf-Outfit" else "idle"; yaw = .25; pitch = 0.0; hum.play(clip)
		if (ot == "Straße") != (t == "Straße"): shape()
	match t:
		"Vorlage":
			_hd("Startpunkt"); _opt(presets(), null, _preset); _hd("Geschlecht"); body.add_child(Kit.slider("Mann ↔ Frau", 0, 1, A.sex, func(v): A.sex = v; shape())); _hd("Herkunft"); for i in 3: body.add_child(Kit.slider(["Europäisch", "Afrikanisch", "Asiatisch"][i], 0, 1, A.eth[i], func(v): A.eth[i] = v; shape()))
			_hd("Auslage"); _opt({"Rechtsausleger (links vorn)": false, "Linksausleger (rechts vorn)": true}, A.lefty, func(v): A.lefty = v; hum.mirror = v, 1)
		"Körper":
			_hd("Grundform"); body.add_child(Kit.slider("Größe", 158, 210, A.cm, func(v): A.cm = v; shape(), "%d cm")); body.add_child(Kit.slider("Muskeln", 0, 1, A.muscle, func(v): A.muscle = v; shape())); body.add_child(Kit.slider("Gewicht", 0, 1.2, A.weight, func(v): A.weight = v; shape())); body.add_child(Kit.slider("Alter", 0, 1, A.age, func(v): A.age = v; shape())); _hd("Details"); _t(G_BODY)
		"Kopf": _t(G_HEAD)
		"Augen": _hd("Augenfarbe"); _opt(EYES, A.eye, func(v): A.eye = v; shape(), 3); _hd("Augenbrauen"); _opt({"Normal": "brow1", "Buschig": "brow6", "Schmal": "brow10"}, A.brow, func(v): A.brow = v; shape(), 3); _t(G_EYE)
		"Nase": _t(G_NOSE)
		"Mund & Kinn": _t(G_MOUTH)
		"Haut":
			_opt(SKINS, A.skin, func(v): A.skin = v; shape()); _hd("Hautton"); for i in 3: body.add_child(Kit.slider(["Rot", "Grün", "Blau"][i], .5, 1.35, A.tint[i], func(v): A.tint[i] = v; look()))
			body.add_child(Kit.slider("Helligkeit", .45, 1.3, (A.tint[0] + A.tint[1] + A.tint[2]) / 3.0, _bright)); _hd("Merkmale"); body.add_child(Kit.slider("Sommersprossen", 0, 1, A.freckles, func(v): A.freckles = v; look())); body.add_child(Kit.slider("Körperbehaarung", 0, 1, A.bodyhair, func(v): A.bodyhair = v; look())); body.add_child(Kit.slider("Narbe Augenbraue", 0, 1, A.scar, func(v): A.scar = v; look()))
		"Haare":
			_opt(HAIRS, A.hair, func(v): A.hair = v; shape()); if A.hair == "": body.add_child(Kit.slider("Haarlänge", 0, 1, A.hlen, func(v): A.hlen = v; shape())); body.add_child(Kit.slider("Seiten rasiert (Fade)", 0, 1, A.fade, func(v): A.fade = v; shape())); body.add_child(Kit.slider("Stoppeln", 0, 1, A.buzz, func(v): A.buzz = v; look())); body.add_child(Kit.slider("Locken", 0, 1, A.curl, func(v): A.curl = v; shape()))
			body.add_child(Kit.slider("Graue Haare", 0, 1, A.grey, func(v): A.grey = v; shape())); _hd("Haarfarbe"); _haircol("hairc")
		"Bart":
			_opt(beards(), null, func(v): A.beard = {"stub": v[0], "chin": v[1], "jaw": v[2], "mus": v[3], "side": v[4], "dens": A.beard.dens}; shape())
			for q in [["Stoppeln", "stub"], ["Kinn-Länge", "chin"], ["Wangen-Länge", "jaw"], ["Schnurrbart-Länge", "mus"], ["Koteletten-Länge", "side"], ["Dichte", "dens"]]: body.add_child(Kit.slider(q[0], 0, 1, A.beard[q[1]], func(v): A.beard[q[1]] = v; shape()))
			_hd("Bartfarbe"); _haircol("beardc")
		"Tattoos":
			body.add_child(Kit.lab("Bis zu 8 Tattoos, jedes frei platzierbar", 15, Kit.DIM)); var h := HFlowContainer.new(); body.add_child(h)
			for i in A.tat.size(): var b := Kit.btn("%d %s" % [i + 1, TATS[int(A.tat[i].i)]], func(): tsel = i; _open(t), 14); h.add_child(b); if i == tsel: b.add_theme_stylebox_override("normal", Kit.box(Color(Kit.RED, .55), 3, 9))
			if A.tat.size() < 8: h.add_child(Kit.btn("+ Neues Tattoo", func(): A.tat.append({"i": 0, "z": "Brust links", "s": 1.0, "x": 0.0, "y": 0.0, "r": 0.0, "o": .9, "c": 0, "n": 1}); tsel = A.tat.size() - 1; look(); _open(t), 14))
			if tsel < A.tat.size():
				var T: Dictionary = A.tat[tsel]; _hd("Motiv"); var mo := {}; for i in TATS.size(): mo[TATS[i]] = i
				_opt(mo, int(T.i), func(v): T.i = v; look(), 3)
				if int(T.i) == 16: var le := LineEdit.new(); le.placeholder_text = "Dein Text"; le.text = A.tattext; le.max_length = 18; le.text_changed.connect(func(s): A.tattext = s; look()); body.add_child(le)
				_hd("Stelle"); var zz := {}; for k in Human.ZONES: zz[k] = k
				_opt(zz, T.z, func(v): T.z = v; look(), 3)
				for q in [["Größe", "s", .3, 2.5], ["Seitlich", "x", -1, 1], ["Hoch / runter", "y", -1, 1], ["Drehung", "r", -180, 180], ["Deckkraft", "o", .1, 1], ["Wiederholungen", "n", 1, 4]]: body.add_child(Kit.slider(q[0], q[2], q[3], T.get(q[1], 1.0), func(v): T[q[1]] = v; look()))
				_opt({"Schwarz": 0, "Rot": 1, "Blau": 2}, int(T.get("c", 0)), func(v): T.c = v; look(), 3); body.add_child(Kit.btn("Tattoo entfernen", func(): A.tat.remove_at(tsel); tsel = 0; look(); _open(t), 16))
		"Kampf-Outfit": _hd("Shorts"); _col("Farbe", "shorts"); _col("Zweitfarbe", "shorts2"); _opt({"Einfarbig": 0, "Seitenstreifen": 1, "Zickzack": 2, "Camouflage": 3, "Verlauf": 4, "Geteilt": 5}, A.pat, func(v): A.pat = v; look(), 3); body.add_child(Kit.slider("Länge", .18, .95, A.hem, func(v): A.hem = v; look())); _hd("Handschuhe"); _col("Farbe", "gloves")
		"Straße": _hd("Kleidung"); _opt(CLO, A.outfit, func(v): A.outfit = v; shape()); _hd("Schuhe"); _opt({"1": "shoes01", "2": "shoes02", "3": "shoes03", "4": "shoes04", "5": "shoes05", "6": "shoes06"}, A.shoes, func(v): A.shoes = v; shape(), 6); _hd("Hut"); _opt({"Keiner": "", "Fedora": "fedora01", "Fedora schräg": "fedora_cocked"}, A.hat, func(v): A.hat = v; shape(), 3); body.add_child(Kit.slider("Oberteil färben", 0, 1, A.toptint, func(v): A.toptint = v; shape())); _col("Oberteil", "top", true); body.add_child(Kit.slider("Hose färben", 0, 1, A.pantstint, func(v): A.pantstint = v; shape())); _col("Hose", "pants", true)
func _ok() -> void:
	if A.name.strip_edges() == "": A.name = "Kämpfer"
	done.call(A)
