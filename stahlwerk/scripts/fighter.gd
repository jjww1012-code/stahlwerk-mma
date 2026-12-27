class_name Fighter extends Node3D
## Ein Kaempfer im Ring: Werte, Schlaege, Deckung, Reaktionen. ctrl = me | ai | net
var F: Fight
var foe: Fighter
var h := Human.new()
var ctrl := "ai"
var nm := ""
var st := {"str": 30.0, "spd": 30.0, "sta": 30.0, "tec": 30.0, "def": 30.0, "grd": 20.0}
var style := "box"
var lvl := .3
var moves: Array = []
var hp := {"head": 100.0, "body": 100.0, "leg": 100.0}
var stam := 100.0
var smax := 100.0
var state := "free"     # free strike stun shoot down top bot rise ko win
var k := ""
var t := 0.0
var ct := 0.0
var dur := 0.0
var power := false
var done := false
var inrange := false
var tgt := Vector3.ZERO
var q: Array = []
var block := false
var bw := 0.0
var duck := 0.0
var duck_on := false
var slip := 0.0
var slip_t := 0.0
var mv := Vector2.ZERO      # x seitlich (links +), y vor
var vel := Vector3.ZERO
var stun := 0.0
var fl := Vector3.ZERO
var aimp := 0.0
var rag: Ragdoll
var kds := 0
var S := {"thrown": 0, "land": 0, "dmg": 0.0, "kd": 0, "td": 0, "ctl": 0.0, "sub": 0}
var R := {"dmg": 0.0, "kd": 0, "td": 0, "ctl": 0.0}
var feet: Array = []
var feet0: Array = []
var yaw_off := 0.0
var cut := 0.0
var df := 0.0
var db := 0.0
var spin := 0.0
# Taktik: Rhythmus, Deckung, Bloessen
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
var focus_b := {"atk": 1.0, "def": 1.0}
# KI
var think := 1.0
var seen := -1
var sid := 0
var strafe := 1.0
var want := 1.2
var rt := 0.0
func setup(f: Fight, look: Dictionary, c: String) -> void:
	F = f; ctrl = c; f.add_child(self); var a := look.duplicate(true); a.outfit = "fight"; nm = a.get("name", ""); add_child(h); h.setup(a, {"both": true, "expr": true} if c == "me" else {"expr": true}); h.mirror = a.get("lefty", false); h.play("stance", .9, 0.0); h.built.connect(func(): h._fist(1.0))
	h.headon = c != "me"
func limb(n: String) -> String: return n if not h.mirror else n.substr(0, n.length() - 1) + ("R" if n.ends_with("L") else "L")
func fwd() -> Vector3: return global_basis.z
func avail() -> bool: return state == "free" or state == "strike" and done and t > ct + maxf(.05, .11 - st.tec * .0006) + rec
func can(id: String) -> bool: return Moves.M.has(id) and (ctrl != "me" or id in moves)
func strike(id: String, pw := false) -> bool:
	if not avail() or not Moves.M.has(id): return false
	if state == "free" and rec > 0.0 and since < rec + .2: return false
	var m: Dictionary = Moves.M[id]; if stam < 4: return false
	if h.act != "": h.snap(.10)
	stale = hist.count(id); var flow := since < .42 and stale == 0 and rec <= 0.0
	combo = mini(combo + 1, 4) if flow else 0; mul = (1.0 - .15 * mini(stale, 4)) * (1.0 + .07 * combo); rec = 0.0; mash = 0; hist.append(id)
	if hist.size() > 4: hist.pop_front()
	k = id; state = "strike"; t = 0; done = false; power = pw; sid += 1; var sp: float = m.v * (.80 + st.spd * .0045) * (.72 + .28 * stam / 100.0) * (.85 if pw else 1.0) * (1.0 + .06 * combo) * (1.24 if m.r < 1.45 and not str(m.l).begins_with("foot") else 1.1) * (.8 if stam < 18 else 1.0) * (.8 if hp.leg < 35 and str(m.l).begins_with("foot") else 1.0)
	dur = h.do(m.c, sp); ct = Human.contact(m.c) / sp; stam = maxf(0, stam - m.s * (1.0 + .22 * stale) * (1.5 if pw else 1.0) * (1.25 - st.sta * .006)); S.thrown += 1; block = false; Sfx.at("swish", h.bpos("chest"), -10 if not pw else -5, 1.1 if m.d < 10 else .85); F.send("strike", [id, pw]); return true
## angetaeuschter Schlag: vor der Haelfte abbrechen
func feint() -> bool:
	if state != "strike" or done or t > ct * .62: return false
	state = "free"; h.act = ""; h.snap(.14); h.ik.clear(); h.rotation.y = 0; q.clear(); hist.clear(); stam = maxf(0, stam - 1.5); return true
## Schlag ging daneben: kurz offen
func missed(m: Dictionary) -> void:
	var big: bool = power or not str(m.l).begins_with("hand"); rec = .26 if big else .05; expo = .55 if big else .28; combo = 0; stam = maxf(0, stam - m.s * .5)
func hitpoint(z: String, from: Vector3) -> Vector3:
	var p: Vector3; match z:
		"head": p = h.bpos("head") + Vector3(0, .07, 0)
		"body": p = h.bpos("spine").lerp(h.bpos("chest"), .45)
		_: var a := h.bpos("ulegL").lerp(h.bpos("llegL"), .75); var b := h.bpos("ulegR").lerp(h.bpos("llegR"), .75); p = a if a.distance_to(from) < b.distance_to(from) else b
	return p + (from - p).normalized() * (.10 if z != "body" else .15)
func dist() -> float: var d := foe.global_position - global_position; d.y = 0; return d.length()
func step(dt: float) -> void:
	since += dt; expo = maxf(0, expo - dt); bt = bt + dt if block else 0.0; gd = minf(100, gd + dt * (4.0 if block else 15.0))
	if state == "free" and since > .5: rec = 0.0
	if since > 2.2 and hist.size(): hist.pop_front(); since = 1.2
	t += dt; slip_t = maxf(0, slip_t - dt); slip = lerpf(slip, 0.0 if slip_t <= 0 else signf(slip) * 1.0, minf(1, dt * 12)); fl = fl.lerp(Vector3.ZERO, minf(1, dt * 7)); h.flinch = h.flinch.lerp(fl, minf(1, dt * 26)); smax = clampf(100 - F.clock_total * .045 * (1.3 - st.sta * .009) - (100 - hp.body) * .28, 35, 100)
	stam = minf(smax, stam + dt * (3.2 + st.sta * .075) * (1.0 if state == "free" else .35) * (.6 if block else 1.0))
	if state == "ko" or state == "down": _down(dt); return
	if state in ["top", "bot"]: return
	var d := dist(); var to := foe.global_position - global_position; to.y = 0; var m: Dictionary = Moves.M.get(k, {})
	if foe.state != "ko" and foe.state != "down" and to.length() > .05: rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z) - F.global_rotation.y + yaw_off, minf(1, dt * (9.0 if state != "strike" else 5.0)))
	var sp = (1.35 + st.spd * .012) * (.55 + .45 * hp.leg / 100.0) * (.6 + .4 * stam / 100.0); if block: sp *= .6
	if duck > .4: sp *= .55
	if state == "stun": sp *= .3
	var v = (fwd() * mv.y + global_basis.x * mv.x) * sp; if state == "strike": v *= .35; if m.has("leap") and t < ct: v = fwd() * m.leap * (1.2 if d > .95 else 0.0)
	elif state == "strike" and _punch(m) and t < ct + .04: # Schritt in den Schlag: der Koerper geht mit, nicht nur der Kopf
		var sch: float = m.get("step", .16 if m.r > 1.3 else .10); if sch > 0: sch *= clampf((d - .95) / .25, 0, 1)
		v = v * .5 + fwd() * (sch / maxf(ct, .12) + (clampf(d - m.r * .72, 0, .6) * 2.0 if sch > 0 and d > .9 else 0.0)) * (1.25 if power else 1.0)
	elif state == "strike" and t < ct and d > .85: v += fwd() * clampf(d - m.r * .72, 0, .6) * 2.6
	if state == "shoot": v = fwd() * (3.4 if t > .1 and t < .5 and d > .55 else 0.0)
	if state == "win": v = Vector3.ZERO
	vel = vel.lerp(v, minf(1, dt * 10)); global_position += vel * dt; _bounds()
	match state:
		"strike":
			if m.has("spin"): spin = smoothstep(0.0, ct, t) * TAU; h.rotation.y = spin if spin < TAU else 0.0
			var w := smoothstep(ct - .13, ct, t) * (1.0 - smoothstep(ct + .04, ct + .20, t)); if t < ct + .02: inrange = d < m.r + .22; tgt = foe.hitpoint(m.z, h.bpos("chest"))
			h.ik.clear(); if inrange and w > 0 and not str(m.l).begins_with("knee") and not str(m.l).begins_with("elbow"): h.ik.append([limb(m.l), tgt + Vector3(0, float(m.get("arc", 0.0)) * (1.0 - w), 0), w * .92])
			if not done and t >= ct: done = true; since = 0.0; F.resolve(self, foe, k, power)
			if t >= dur: state = "free"; h.rotation.y = 0.0; h.ik.clear()
		"stun":
			stun -= dt; h.lean.z = sin(t * 7.0) * .16; h.lean.x = .15; if stun <= 0: state = "free"; h.lean = Vector3.ZERO
		"shoot":
			if not done and t > .33: done = true; F.takedown(self, foe)
			if t > .95 and state == "shoot": state = "free"
		"rise": if t >= dur: state = "free"
		"free":
			h.ik.clear(); h.play("guard" if block else "stance", 1.0, .10); if q.size() and not block: var n = q.pop_front(); strike(n[0], n[1])
	if state == "strike" and done and q.size() and avail(): var n = q.pop_front(); strike(n[0], n[1])
	if ctrl == "me" and F.fpv(): _fphands(m)
	bw = lerpf(bw, 1.0 if block else 0.0, minf(1, dt * 14)); duck = lerpf(duck, 1.0 if duck_on and state != "stun" else 0.0, minf(1, dt * 11)); var tw := _twist(m); if state != "stun": h.lean = Vector3(duck * .42 + aimp * .2 + tw.y, tw.x, -slip * .42 + tw.z)
	var bo := _bounce(); h.hip_off = Vector3(-slip * .13 + bo.x, bo.y - duck * .34 + (sin(clampf(t / maxf(ct, .01), 0, 1.4) / 1.4 * PI) * .38 if m.has("leap") and state == "strike" else 0.0), -duck * .06 + tw.y * .22) + _shift(m); _feet(dt, m)
	h.look = Vector2(0, clampf((foe.h.bpos("head").y - h.bpos("head").y) * .6, -.5, .3)) if ctrl != "me" else Vector2.ZERO; _wear(dt)
## Oberkoerper: erst ausholen, dann in den Schlag drehen, dann zurueck (x drehen, y vor, z seitlich)
func _twist(m: Dictionary) -> Vector3:
	if state != "strike" or m.is_empty() or m.has("spin"): return Vector3.ZERO
	var l := limb(str(m.l)); var sd := -1.0 if l.ends_with("L") else 1.0; var u := t / maxf(ct, .01); var load_ := sin(clampf(u / .55, 0, 1) * PI); var hit := smoothstep(.45, 1.0, u) * (1.0 - smoothstep(1.0, 1.9, u)); var p := 1.35 if power else 1.0
	if str(m.l).begins_with("hand"): return Vector3((hit * .62 - load_ * .28) * sd, hit * (.07 if m.z == "head" else .24), (hit * -.09 + load_ * .08) * sd) * p
	return Vector3(hit * .22 * sd, -hit * (.24 if m.z == "head" else .14), hit * .16 * sd)
func _punch(m: Dictionary) -> bool: return not m.is_empty() and str(m.l).substr(0, 4) in ["hand", "elbo"] and not m.has("leap") and not m.has("spin")
## Gewicht wandert: beim Ausholen aufs hintere Bein, im Treffer nach vorn und in die Knie
func _shift(m: Dictionary) -> Vector3:
	if state != "strike" or not _punch(m): return Vector3.ZERO
	var u := t / maxf(ct, .01); var hin := smoothstep(.35, 1.0, u) * (1.0 - smoothstep(1.05, 2.0, u)); var aus := sin(clampf(u / .5, 0, 1) * PI); var sd := -1.0 if limb(str(m.l)).ends_with("L") else 1.0
	return Vector3((aus * .03 - hin * .04) * -sd, -hin * (.05 if m.z == "head" else .15) - aus * .025, hin * .10 - aus * .045)
## leichtes Federn auf den Fussballen, ruhiger wenn muede oder in Deckung
func _bounce() -> Vector3:
	if state != "free": return Vector3.ZERO
	var e := clampf(stam / 80.0, .25, 1.0) * (.45 if block else 1.0); var w = F.pt * (5.4 + st.spd * .012) + (0.0 if ctrl == "me" else 1.7)
	return Vector3(sin(w * .5) * .022 * e, -absf(sin(w)) * .020 * e, 0)
## Ego-Sicht: Faeuste stehen sichtbar vor der Kamera, der schlagende Arm loest sich davon
func _fphands(m: Dictionary) -> void:
	var c := F.cam.global_transform; var bob := Vector3(sin(F.pt * 2.6) * .008, cos(F.pt * 3.3) * .010, 0)
	for s in ["handL", "handR"]:
		var g := 1.0 if s == "handL" else -1.0; var lead = (s == "handL") != h.mirror; var hit: bool = state == "strike" and limb(str(m.get("l", ""))) == s
		var w := (1.0 - smoothstep(0.0, ct * .45, t) + smoothstep(ct + .10, ct + .30, t)) if hit else .95
		var o := Vector3((-.155 if lead else -.135) * g, -.185 if lead else -.165, -.36 if lead else -.25).lerp(Vector3(-.075 * g, -.055, -.235), bw) + bob * (1 if lead else -1)
		if state in ["stun", "shoot", "rise"]: w *= .3
		if w > .02: h.ik.push_front([s, c * o, clampf(w, 0, .97)])
## Fuesse bleiben stehen und machen Schritte
func _feet(dt: float, m: Dictionary) -> void:
	if not h.ready_: return
	if feet0.is_empty(): # Fussstellung der Grundhaltung einmal merken
		if t < .3 or h.base != "stance" or h.act != "" or h.fade < 1.0: return
		for s in ["L", "R"]: feet0.append(h.global_transform.affine_inverse() * h.bpos("foot" + s))
	if feet.is_empty(): for i in 2: var s: String = ["L", "R"][i]; feet.append({"n": "foot" + s, "l": feet0[i], "p": h.global_transform * (feet0[i] as Vector3), "a": Vector3.ZERO, "u": 1.0})
	var pu := state == "strike" and _punch(m); var kick: bool = state in ["shoot", "rise"] or state == "strike" and not pu; var u := t / maxf(ct, .01)
	var hin := smoothstep(.30, 1.0, u) * (1.0 - smoothstep(1.15, 2.1, u)) if pu else 0.0; var hinten := 1 if not h.mirror else 0; var rechts := pu and limb(str(m.l)).ends_with(["R", "L"][1 - hinten]); var grenze := .07 if pu else .15 if vel.length() > .3 else .11; var dauer := .115 if pu else .15
	if pu and u < .12 and feet[1 - hinten].u >= 1.0 and vel.length() > .15: var v0: Dictionary = feet[1 - hinten]; v0.u = 0.0; v0.a = v0.p
	for i in 2:
		var f: Dictionary = feet[i]; var g := h.global_transform * (f.l as Vector3); if kick or state in ["rise", "win"]: f.p = g; f.u = 1.0; continue
		if f.u >= 1.0 and feet[1 - i].u > .75 and Vector2(g.x - f.p.x, g.z - f.p.z).length() > grenze: f.u = 0.0; f.a = f.p
		if f.u < 1.0: f.u = minf(1, f.u + dt / dauer); var e: Vector3 = g + vel * .09; f.p = (f.a as Vector3).lerp(e, smoothstep(0, 1, f.u)); f.p.y = g.y + sin(f.u * PI) * (.045 if pu else .065)
		# hinterer Fuss dreht auf dem Ballen ein, Ferse hoch; im Stand wippen die Fersen im Wechsel
		var z := Vector3.ZERO
		if pu and i == hinten: z = Vector3(0, .055, 0) * hin * (1.0 if rechts else .45) + fwd() * hin * (.07 if rechts else .02)
		elif pu: z = Vector3(0, .030 * hin * (0.0 if rechts else 1.0), 0)
		elif state == "free" and f.u >= 1.0: z = Vector3(0, maxf(0.0, sin(F.pt * (5.4 + st.spd * .012) * .5 + PI * i)) * .018 * clampf(stam / 80.0, .2, 1.0), 0)
		h.ik.append([f.n, f.p + z, 1.0])
func _bounds() -> void:
	var p := position; p.y = 0; if F.sq: p.x = clampf(p.x, -F.r, F.r); p.z = clampf(p.z, -F.r, F.r)
	elif p.length() > F.r: p = p.normalized() * F.r
	var d := p - foe.position; d.y = 0; if d.length() < .94 and foe.state not in ["ko", "down"]: p = foe.position + (d.normalized() if d.length() > .01 else Vector3.FORWARD) * .94; p.y = 0
	position = p
func _wear(dt: float) -> void: df = move_toward(df, clampf((100 - hp.head) / 95.0, 0, 1), dt); db = move_toward(db, clampf((100 - hp.body) / 90.0, 0, 1), dt); if Engine.get_process_frames() % 12 == 0: h.fx("dface", df); h.fx("dbody", db); h.fx("cut", cut); h.fx("sweat", clampf(1.2 - stam / 90.0, 0, 1))
func hurt(z: String, d: float, dirv: Vector3, heavy: bool, side: float) -> void:
	hp[z] = maxf(0, hp[z] - d); var a := clampf(d / 14.0, .15, 1.3); vel += dirv * a * (1.5 if z == "body" else 1.0)
	match z:
		"head": fl = Vector3(-.55 * a, side * .8 * a, -side * .25 * a); if ctrl != "me": h.expr(1, 1.0); get_tree().create_timer(.35).timeout.connect(func(): if is_instance_valid(h): h.expr(1, .25))
		"body": fl = Vector3(.75 * a, side * .3 * a, 0); stam = maxf(0, stam - d * .9)
		_: fl = Vector3(.18 * a, 0, side * .3 * a)
	if state == "strike" and not done and d > 7: state = "free"; h.act = ""; h.snap(.15); h.rotation.y = 0; h.ik.clear()
func stagger(s: float) -> void: if state in ["free", "strike", "stun"]: combo = 0; state = "stun"; stun = maxf(stun, s); t = 0; q.clear(); block = false; duck_on = false; h.rotation.y = 0; h.play("stance", .5)
func fall(dirv: Vector3, z: String, pw: float, out: bool) -> void:
	state = "ko" if out else "down"; t = 0; q.clear(); block = false; h.act = ""; h.ik.clear(); h.rotation.y = 0; h.flinch = Vector3.ZERO; if rag: rag.stop()
	rag = Ragdoll.start(h, vel * .6 + dirv * .8, "head" if z == "head" else "chest" if z == "body" else "llegL", dirv * pw * (5.0 if z == "head" else 14.0) + Vector3(0, pw * 1.2, 0)); Sfx.at("fall", global_position, 0); _wear(1)
	if ctrl != "me": h.expr(0, 1.0 if out else .4)
func _down(_dt: float) -> void:
	if state == "down" and t > (2.1 if ctrl == "me" else 1.7) and rag: rise()
func rise() -> void:
	if not rag: return
	var p := rag.pelvis(); var d := rag.dir(); global_position = Vector3(p.x, F.global_position.y, p.z); rotation.y = atan2(d.x, d.z) - F.global_rotation.y; position.y = 0; _bounds(); rag.stop(); rag = null; feet.clear(); state = "rise"; t = 0; dur = h.do("getup", 2.7); h.play("stance"); hp.head = maxf(hp.head, 22.0); hp.body = maxf(hp.body, 15.0); hp.leg = maxf(hp.leg, 25.0)
	if ctrl != "me": h.expr(0, 0.0)
# ---------------------------------------------------------------- KI
const COMBOS := {"box": [["jab"], ["jab", "cross"], ["jab", "jab", "cross"], ["jab", "cross", "hookL"], ["cross", "hookL", "cross"], ["bodyL", "hookL"], ["jab", "bodyR"], ["hookL", "upperR"], ["jab", "upperR", "hookL"], ["jab", "jab", "overhand"], ["bodyL", "hookL", "cross"], ["jab", "cross", "bodyL", "hookL"], ["check"]], "kick": [["jab", "lowR"], ["lowR"], ["frontL"], ["jab", "cross", "lowR"], ["bodyK"], ["hookL", "lowR"], ["jab", "headR"], ["headL"], ["side"], ["lowL"], ["jab", "cross"], ["calf"], ["cross", "hookL", "calf"], ["kneeB"], ["elbow", "kneeB"]], "grap": [["jab"], ["jab", "cross"], ["cross"], ["lowR"], ["hookR"]], "mma": [["jab", "cross"], ["jab", "lowR"], ["bodyK"], ["cross", "hookL", "lowR"], ["frontL"], ["jab", "upperR"], ["headR"], ["bodyL", "hookL"], ["jab", "overhand"], ["check", "cross"], ["calf"], ["jab", "cross", "hookL", "cross"], ["bodyR", "hookL", "calf"], ["elbow"], ["kneeB"]]}
const WILD := ["superman", "knee", "spinK", "spinF"]
func ai(dt: float) -> void:
	think -= dt; rt -= dt; var d := dist(); mv = Vector2.ZERO; if state not in ["free", "strike"]: block = false; duck_on = false; return
	if foe.state == "down": # Abstand halten oder nachsetzen
		mv.y = clampf(d - 1.6, -1, 1); return
	# Reaktion auf Schlaege
	if foe.state == "strike" and foe.sid != seen and foe.ct - foe.t < .34 - (1 - lvl) * .12 and not foe.done:
		seen = foe.sid; var m: Dictionary = Moves.M[foe.k]; if d < m.r + .5 and randf() < .16 + lvl * .52 + st.def * .0022 + foe.stale * (.10 + lvl * .12) - (.18 if stam < 25 else 0.0):
			var c := randf(); if m.z == "leg": mv.y = -1; rt = .25
			elif c < .55 or m.z == "body": block = true; rt = .42; duck_on = m.z == "body" and randf() < .35 + lvl * .5
			elif c < .75: slip = [-1.0, 1.0].pick_random(); slip_t = .3
			elif c < .9: duck_on = true; rt = .35
			else: rt = .3; mv.y = -1
			if randf() < lvl * .55 + (.25 if foe.stale > 1 else 0.0): q = [["cross" if randf() < .5 else "hookL", false]]; think = .2
	if rt <= 0: block = false; duck_on = false
	if foe.state == "shoot" and foe.t < .3: block = false
	var tired := stam < 24; var rg: float = {"box": 1.02, "kick": 1.36, "grap": 1.12, "mma": 1.18}[style]; if think > .5: rg += .42
	if tired: rg = 1.9
	if foe.expo > 0 and d < 1.5 and state == "free" and think > .12 and randf() < dt * (2.0 + lvl * 9.0): think = 0.0; block = false
	if gd < 25: rg += .35; block = false
	if foe.state == "stun": rg = .95; think = minf(think, .15)
	if hp.head < 30 and lvl > .3: rg += .15
	want = lerpf(want, rg, minf(1, dt * 3)); mv.y = clampf((d - want) * 2.6, -.95, 1.0); mv.x = strafe * (.55 if d < 2.2 else .2); if randf() < dt * .5: strafe = [-1.0, 1.0, .4, -.4].pick_random()
	if think <= 0 and state == "free" and q.is_empty() and not block:
		if style in ["grap", "mma"] and d < 1.75 and stam > 30 and randf() < (.30 if style == "grap" else .10): F.shoot(self); think = 1.4; return
		var c: Array = COMBOS[style].pick_random(); if randf() < lvl * .10 and stam > 50: c = [WILD.pick_random()]
		var m: Dictionary = Moves.M[c[0]]; 
		if d < m.r + .28:
			var n := c.size() if randf() < .3 + lvl else 1
			for i in n: q.append([c[i], randf() < .12 + lvl * .15])
			think = randf_range(.45, 1.7) * (1.55 - lvl) * (1.0 if not tired else 2.0) * (.6 if foe.state == "stun" else 1.0)
