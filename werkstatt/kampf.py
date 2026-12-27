def sub(s,a,b,n=1):
    assert s.count(a)==n,(s.count(a),a[:90]); return s.replace(a,b)
p="scripts/fighter.gd"; s=open(p).read()
s=sub(s,"var focus_b := {","""# Taktik: Rhythmus, Deckung, Bloessen
var gd := 100.0        # Kraft der Deckung
var bt := 9.0          # Sekunden seit Beginn der Deckung (frueh = Parade)
var rec := 0.0         # zusaetzliche Erholung nach Fehlschlag oder Hektik
var expo := 0.0        # so lange offen fuer Konter
var hist: Array = []   # letzte Techniken: Wiederholung wird durchschaut
var stale := 0
var combo := 0
var mash := 0
var mul := 1.0
var since := 9.0       # Sekunden seit dem letzten Kontaktmoment
var focus_b := {""")
s=sub(s,"and t > ct + (.16 - st.tec * .0008)","and t > ct + (.16 - st.tec * .0008) + rec")
s=sub(s,"""func strike(id: String, pw := false) -> bool:
	if not avail() or not Moves.M.has(id): return false
""","""func strike(id: String, pw := false) -> bool:
	if not avail() or not Moves.M.has(id): return false
	if state == "free" and rec > 0.0 and since < rec + .2: return false
""")
s=sub(s,"	k = id; state = \"strike\"; t = 0;","""	stale = hist.count(id); var flow := since < .42 and stale == 0 and rec <= 0.0
	combo = mini(combo + 1, 4) if flow else 0; mul = (1.0 - .15 * mini(stale, 4)) * (1.0 + .07 * combo); rec = 0.0; mash = 0; hist.append(id)
	if hist.size() > 4: hist.pop_front()
	k = id; state = "strike"; t = 0;""")
s=sub(s,"* (.85 if pw else 1.0) * (.8 if hp.leg","* (.85 if pw else 1.0) * (1.0 + .04 * combo) * (.8 if stam < 18 else 1.0) * (.8 if hp.leg")
s=sub(s,"stam = maxf(0, stam - m.s * (1.5 if pw else 1.0) *","stam = maxf(0, stam - m.s * (1.0 + .22 * stale) * (1.5 if pw else 1.0) *")
s=sub(s,"func hitpoint(z: String","""## angetaeuschter Schlag: vor der Haelfte abbrechen
func feint() -> bool:
	if state != "strike" or done or t > ct * .62: return false
	state = "free"; h.act = ""; h.snap(.14); h.ik.clear(); h.rotation.y = 0; q.clear(); hist.clear(); stam = maxf(0, stam - 1.5); return true
## Schlag ging daneben: kurz offen
func missed(m: Dictionary) -> void:
	var big: bool = power or not str(m.l).begins_with("hand"); rec = .30 if big else .12; expo = .55 if big else .28; combo = 0; stam = maxf(0, stam - m.s * .5)
func hitpoint(z: String""")
s=sub(s,"	t += dt; slip_t = maxf(0, slip_t - dt);","""	since += dt; expo = maxf(0, expo - dt); bt = bt + dt if block else 0.0; gd = minf(100, gd + dt * (4.0 if block else 15.0))
	if state == "free" and since > .5: rec = 0.0
	if since > 2.2 and hist.size(): hist.pop_front(); since = 1.2
	t += dt; slip_t = maxf(0, slip_t - dt);""")
s=sub(s,"if not done and t >= ct: done = true; F.resolve(self, foe, k, power)","if not done and t >= ct: done = true; since = 0.0; F.resolve(self, foe, k, power)")
# Koerper dreht mit, Gewicht wandert
s=sub(s,"if state != \"stun\": h.lean = Vector3(duck * .42 + aimp * .2, 0, -slip * .42)","var tw := _twist(m); if state != \"stun\": h.lean = Vector3(duck * .42 + aimp * .2 + tw.y, tw.x, -slip * .42 + tw.z)")
s=sub(s,"	h.hip_off = Vector3(-slip * .13, -duck * .34 +","	var bo := _bounce(); h.hip_off = Vector3(-slip * .13 + bo.x, bo.y - duck * .34 +")
s=sub(s,", -duck * .06); _feet(dt, m)",", -duck * .06 + tw.y * .22); _feet(dt, m)")
s=sub(s,"## Ego-Sicht: Faeuste","""## Oberkoerper: erst ausholen, dann in den Schlag drehen, dann zurueck (x drehen, y vor, z seitlich)
func _twist(m: Dictionary) -> Vector3:
	if state != "strike" or m.is_empty() or m.has("spin"): return Vector3.ZERO
	var l := limb(str(m.l)); var sd := -1.0 if l.ends_with("L") else 1.0; var u := t / maxf(ct, .01); var load_ := sin(clampf(u / .55, 0, 1) * PI); var hit := smoothstep(.45, 1.0, u) * (1.0 - smoothstep(1.0, 1.9, u)); var p := 1.35 if power else 1.0
	if str(m.l).begins_with("hand"): return Vector3((hit * .46 - load_ * .20) * sd, hit * (.20 if m.z == "head" else .34), (hit * -.10 + load_ * .07) * sd) * p
	return Vector3(hit * .22 * sd, -hit * (.24 if m.z == "head" else .14), hit * .16 * sd)
## leichtes Federn auf den Fussballen, ruhiger wenn muede oder in Deckung
func _bounce() -> Vector3:
	if state != "free": return Vector3.ZERO
	var e := clampf(stam / 80.0, .25, 1.0) * (.45 if block else 1.0); var w := F.pt * (5.4 + st.spd * .012) + (0.0 if ctrl == "me" else 1.7)
	return Vector3(sin(w * .5) * .022 * e, -absf(sin(w)) * .020 * e, 0)
## Ego-Sicht: Faeuste""")
s=sub(s,"if state in [\"free\", \"strike\", \"stun\"]: state = \"stun\";","if state in [\"free\", \"strike\", \"stun\"]: combo = 0; state = \"stun\";")
# KI liest Muster und deckt passend
s=sub(s,"if d < m.r + .5 and randf() < .16 + lvl * .52 + st.def * .0022 -","if d < m.r + .5 and randf() < .16 + lvl * .52 + st.def * .0022 + foe.stale * (.10 + lvl * .12) -")
s=sub(s,"elif c < .55 or m.z == \"body\": block = true; rt = .42","elif c < .55 or m.z == \"body\": block = true; rt = .42; duck_on = m.z == \"body\" and randf() < .35 + lvl * .5")
s=sub(s,"if randf() < lvl * .55: q = [","if randf() < lvl * .55 + (.25 if foe.stale > 1 else 0.0): q = [")
s=sub(s,"	if foe.state == \"stun\": rg = .95;","""	if foe.expo > 0 and d < 1.5 and state == "free" and think > .12 and randf() < dt * (2.0 + lvl * 9.0): think = 0.0; block = false
	if gd < 25: rg += .35; block = false
	if foe.state == "stun": rg = .95;""")
open(p,"w").write(s)

p="scripts/fight.gd"; s=open(p).read()
s=sub(s,"	var pw := sh and k.begins_with(\"hit\"); if not me.strike(id, pw): me.q = [[id, pw]]","""	var pw := sh and k.begins_with("hit")
	if me.strike(id, pw):
		if me.combo > 1: tip("Kombo x%d" % (me.combo + 1), Kit.GOLD)
		elif me.stale > 1: tip("Zu oft dasselbe – er liest dich!", Kit.RED)
		return
	# zu frueh gedrueckt: einmal vormerken ist ok, haemmern kostet Rhythmus
	if me.state == "strike" and not me.done and me.t < me.ct - .16 or me.q.size(): me.mash += 1
	if me.mash > 1: me.q.clear(); me.rec = .34; me.combo = 0; tip("Zu hektisch! Warte auf den Treffer", Kit.RED)
	else: me.q = [[id, pw]]
var tip_s := ""
var tip_t := 0.0
var tip_c := Color.WHITE
func tip(t: String, c := Color.WHITE, d := .8) -> void: tip_s = t; tip_t = d; tip_c = c""")
s=sub(s,"or b.state in [\"ko\", \"down\", \"rise\"]: return\n	if m.z == \"head\" and b.duck > .55 and not id.begins_with(\"upper\"): _whiff(b); return\n	if b.slip_t > 0 and m.z == \"head\" and not id.begins_with(\"hook\"): _whiff(b); return\n	if a.ctrl == \"ai\" and randf() > .74 + a.lvl * .24: _whiff(b); return\n",
"""or b.state in ["ko", "down", "rise"]: a.missed(m); return
	if m.z == "head" and b.duck > .55 and not id.begins_with("upper"): _dodged(a, b, m); return
	if b.slip_t > 0 and m.z == "head" and not id.begins_with("hook"): _dodged(a, b, m); return
	if a.ctrl == "ai" and randf() > .74 + a.lvl * .24: a.missed(m); _whiff(b); return
	# Parade: Deckung genau im richtigen Moment
	if not net and b.block and m.z != "leg" and (b.bt < .17 if b.ctrl == "me" else randf() < b.lvl * .10):
		a.stagger(.42); a.expo = .95; b.stam = minf(b.smax, b.stam + 5); shake = maxf(shake, .10); Sfx.at("block", b.h.bpos("chest"), 0, 1.35)
		if b == me: tip("PARIERT! Jetzt kontern", Kit.GOLD, 1.0)
		else: tip("Er hat pariert!", Kit.RED)
		return
""")
s=sub(s,"cnt: bool = b.state == \"strike\" and not b.done or b.state == \"stun\"; if cnt:","cnt: bool = b.state == \"strike\" and not b.done or b.state == \"stun\" or b.expo > 0; dm *= a.mul * _range(m, d); if cnt and a == me: tip(\"KONTER!\", Kit.GOLD)\n	if cnt:")
s=sub(s,"	var bl: bool = b.block and m.z != \"leg\"; if bl: dm *= .16\n","""	# hohe Deckung schuetzt den Kopf, tiefe (Ducken + Block) den Koerper
	var bl: bool = b.block and m.z != "leg"; var fit: bool = (m.z == "body") == (b.duck > .4)
	if bl: dm *= .16 if fit else .58
	if bl and not net:
		b.gd -= m.d * (2.1 if pw else 1.35) * a.mul
		if b.gd <= 0: b.gd = 55.0; b.stagger(.85); b.expo = .8; tip("Deckung gebrochen!", Kit.GOLD if a == me else Kit.RED, 1.1)
	if bl and not fit: bl = false
""")
s=sub(s,"func _whiff(b: Fighter)","""## Kicks brauchen Platz, Haken und Aufwaertshaken Naehe
func _range(m: Dictionary, d: float) -> float:
	if str(m.l).begins_with("foot"): return clampf(remap(d, .70, 1.05, .55, 1.0), .55, 1.0)
	return 1.0 if m.r < 1.2 or m.has("leap") else clampf(remap(d, .62, .85, .72, 1.0), .72, 1.0)
func _dodged(a: Fighter, b: Fighter, m: Dictionary) -> void:
	a.missed(m); a.expo = maxf(a.expo, .6); _whiff(b); if b == me: tip("Ausgewichen – kontern!", Kit.GOLD)
func _whiff(b: Fighter)""")
s=sub(s,"var bl := _on(\"jump\") or _on(\"block\"); if bl and me.state == \"free\":","""var bl := _on("jump") or _on("block"); tip_t = maxf(0, tip_t - _dt)
	if (Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("block")) and me.feint(): tip("Finte", Color.WHITE, .5); op.think = maxf(op.think, .3)
	if bl and me.state == "free":""")
s=sub(s,"draw_rect(Rect2(p + Vector2(w - x if rev else 0.0, 0), Vector2(x, h)), c)\n","draw_rect(Rect2(p + Vector2(w - x if rev else 0.0, 0), Vector2(x, h)), c)\n",1)
s=sub(s,"_tx(Vector2(x, y + 70), \"KOPF / KÖRPER / BEINE / AUSDAUER\"","_bar(Vector2(x, y + 55), w, 4, f.gd, Color(.85, .85, .8), rev); _tx(Vector2(x, y + 76), \"KOPF / KÖRPER / BEINE / AUSDAUER / DECKUNG\"")
s=sub(s,"		if F.phase == \"ground\" and F.G_.size():","""		if F.tip_t > 0 and F.phase == "fight": _tx(Vector2(c - 400, size.y * .70), F.tip_s, 30, Color(F.tip_c, clampf(F.tip_t * 4, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 800)
		if F.phase == "fight" and F.rnd == 1 and F.pt < 14: _tx(Vector2(c - 600, size.y - 46), "Nach dem Treffer weiterschlagen = Kombo   Block im letzten Moment = Parade   Block beim Ausholen = Finte   Ducken + Block = tiefe Deckung", 18, Color(1, 1, 1, .75), HORIZONTAL_ALIGNMENT_CENTER, 1200)
		if F.phase == "ground" and F.G_.size():""")
open(p,"w").write(s)

p="scripts/human.gd"; s=open(p).read()
s=sub(s,"	for k in ik: if k[2] > .01: _ik(k[0], k[1], k[2])\n","""	_stand(dt)
	for k in ik: if k[2] > .01: _ik(k[0], k[1], k[2])
	if gw > .01: for n in ["footL", "footR"]: _sole(n)
## Stand: andere Koerpergroessen und Beinlaengen duerfen weder schweben noch einsinken
const STANDS := ["idle", "walk", "talk", "look", "stance", "guard", "cheer", "curl", "victory"]
var gy := 0.0
var gw := 0.0
var gfirst := true
func _stand(dt: float) -> void:
	var on := base in STANDS; gw = move_toward(gw, 1.0 if on and act == "" else 0.0, dt * 6)
	if act == "" or not on:
		var want := 0.0
		if on: want = clampf(J[B.idx["footL"]].y - minf(sk.get_bone_global_pose(B.idx["footL"]).origin.y, sk.get_bone_global_pose(B.idx["footR"]).origin.y) + gyd + minf(hip_off.y, 0.0), -.16, .16)
		gy = want if gfirst and on else lerpf(gy, want, minf(1, dt * 9)); if on: gfirst = false
	gyd = gy; if absf(gy) > .001: sk.set_bone_pose_position(0, sk.get_bone_pose_position(0) + Vector3(0, gy, 0))
var gyd := 0.0
## Fusssohle flach auf den Boden, solange der Fuss unten ist
func _sole(n: String) -> void:
	var i := B.idx[n] as int; var g := sk.get_bone_global_pose(i); var w := gw * (1.0 - smoothstep(.02, .07, g.origin.y - J[i].y)); if w < .01: return
	var b := g.basis.orthonormalized(); var f := Quaternion().slerp(Quaternion(b.y, Vector3.UP), w); var pb := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (pb.inverse() * (Basis(f) * b)).get_rotation_quaternion())
""")
# hip pose is set fresh every frame -> measured foot height excludes gy
s=s.replace(" + gyd + minf(hip_off.y, 0.0), -.16, .16)"," + minf(hip_off.y, 0.0), -.16, .16)").replace("	gyd = gy; if absf(gy)","	if absf(gy)").replace("var gyd := 0.0\n","")
open(p,"w").write(s)

p="scripts/creator.gd"; s=open(p).read()
s=sub(s,'var clip := "stance"','var clip := "idle"\nvar hist: Array = []\nvar settled := {}\nvar quiet := 0.0')
s=sub(s,'clip = "stance" if not t in ["Körper", "Straße", "Tattoos"] else "idle"','clip = "stance" if t == "Kampf-Outfit" else "idle"; if z.has(t): yaw = .25; pitch = 0.0')
s=sub(s,"func shape() -> void: if need <= 0: need = .10","""func shape() -> void:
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
func _see(y: float, z: float) -> void: yaw = y; zoom = z; pitch = 0.0""")
s=sub(s,"func look() -> void:\n","func look() -> void:\n	quiet = .6\n")
s=sub(s,"func _process(dt: float) -> void:\n","func _process(dt: float) -> void:\n	_remember(dt)\n")
s=sub(s,'f.add_child(Kit.btn("Zufall", _random, 20));','f.add_child(Kit.btn("Rückgängig", _undo, 20)); f.add_child(Kit.btn("Zufall", _random, 20));')
s=sub(s,'	var hl := Kit.lab("Ziehen dreht','''	var vb := HBoxContainer.new(); for a in [["Gesicht", .0, 1.15], ["Profil", 1.45, 1.05], ["Körper", .25, 0.0], ["Rücken", PI, 0.0]]: vb.add_child(Kit.btn(a[0], _see.bind(a[1], a[2]), 17))
	vb.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24); vb.grow_horizontal = Control.GROW_DIRECTION_BEGIN; add_child(vb)
	var hl := Kit.lab("Ziehen dreht''')
open(p,"w").write(s)
