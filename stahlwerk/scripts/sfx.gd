extends Node
## Alle Klaenge werden beim Start berechnet (keine Audiodateien noetig)
const R := 22050
var s := {}
var pool: Array[AudioStreamPlayer3D] = []
var flat: Array[AudioStreamPlayer] = []
var loops := {}
var _n := 0
var rn := RandomNumberGenerator.new()
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14: var p := AudioStreamPlayer3D.new(); p.unit_size = 7; p.max_distance = 160; add_child(p); pool.append(p)
	for i in 6: var p := AudioStreamPlayer.new(); add_child(p); flat.append(p)
	_tid = WorkerThreadPool.add_task(_gen)
var _tid := -1
## Beim Beenden warten, bis die Klangberechnung fertig ist, sonst stuerzt das Spiel beim Schliessen ab
func _exit_tree() -> void: if _tid >= 0: WorkerThreadPool.wait_for_task_completion(_tid); _tid = -1
func _wav(len: float, f: Callable, loop := false, vol := 1.0) -> AudioStreamWAV:
	var n := int(len * R); var b := PackedByteArray(); b.resize(n * 2)
	for i in n: b.encode_s16(i * 2, int(clampf(f.call(float(i) / R) * vol, -1, 1) * 32000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = R; w.data = b
	if loop: w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = n
	return w
func _h(t: float, f0: float, l: Array, md := 0.0, mf := 0.0) -> float:
	var x := 0.0
	for h in l: x += sin(TAU * f0 * h[0] * t + sin(TAU * mf * t) * md) * h[1]
	return x
func _ring(t: float) -> float:
	var x := 0.0
	for f in [[1, 1.0], [2.41, .6], [3.9, .4], [5.3, .25]]: x += sin(TAU * 620 * f[0] * t) * f[1] * exp(-t * (2.2 + f[0]))
	return x
func _chirp(t: float, c: Array) -> float:
	var x := 0.0
	for q in c:
		for k in 3:
			var u: float = t - q[0] - k * q[2] * 1.4
			if u > 0 and u < q[2]: x += sin(TAU * (q[1] + q[3] * sin(PI * u / q[2])) * u) * sin(PI * u / q[2])
	return x
## Stimme: Stimmband-Saegezahn durch Formantfilter (Schreie, Schmerzlaute)
func _stimme(f0: float, len: float, form: Array, hoch: float, rau: float, seed_: int) -> AudioStreamWAV:
	var r := RandomNumberGenerator.new(); r.seed = seed_; var n := int(len * R); var b := PackedByteArray(); b.resize(n * 2); var ph := 0.0; var y := []; for q in form: y.append([0.0, 0.0])
	var o := PackedFloat32Array(); o.resize(n); var mx := .001; var ji := 0.0
	for i in n:
		var t := float(i) / R; var u := t / len; ji = lerpf(ji, r.randf() * 2 - 1, .01); var f := f0 * (1.0 + hoch * sin(PI * minf(1, u * 1.25)) - .22 * u * u) * (1.0 + .018 * sin(TAU * 7.5 * t) + ji * rau * .5); ph = fmod(ph + f / R, 1.0)
		var x := (1.0 - 2.0 * ph) * .6 + (r.randf() * 2 - 1) * (.10 + rau * .5); var a := 0.0
		for k in form.size():
			var q: Array = form[k]; var rr := exp(-PI * q[1] / R); var v: float = x * (1 - rr) + 2 * rr * cos(TAU * q[0] / R) * y[k][0] - rr * rr * y[k][1]; y[k][1] = y[k][0]; y[k][0] = v; a += v * q[2]
		o[i] = a * minf(1, t * 28) * pow(maxf(0, 1 - u), .55); mx = maxf(mx, absf(o[i]))
	for i in n: b.encode_s16(i * 2, int(clampf(o[i] / mx * 1.25, -.95, .95) * 32000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = R; w.data = b; return w
func _gen() -> void:
	var r := RandomNumberGenerator.new(); var lp := [0.0, 0.0, 0.0]; var ns := func() -> float: return r.randf() * 2 - 1
	var low := func(k: int, a: float) -> float: lp[k] += (r.randf() * 2 - 1 - lp[k]) * a; return lp[k]
	var o := {}
	o["ui"] = _wav(.05, func(t): return sin(t * 5200) * exp(-t * 90) * .3); var erst := o.duplicate(); (func(): s = erst).call_deferred()
	o["hit"] = _wav(.28, func(t): return sin(TAU * (95 - 130 * t) * t) * exp(-t * 22) * .9 + low.call(0, .35) * exp(-t * 38) * 1.4)
	o["hit2"] = _wav(.35, func(t): return sin(TAU * (70 - 70 * t) * t) * exp(-t * 14) + low.call(0, .5) * exp(-t * 30) * 1.6)
	o["slap"] = _wav(.2, func(t): return ns.call() * exp(-t * 60) * .9 + sin(TAU * 160 * t) * exp(-t * 30) * .6)
	o["block"] = _wav(.18, func(t): return low.call(1, .22) * exp(-t * 26) * 1.7 + sin(TAU * 120 * t) * exp(-t * 34) * .4)
	o["swish"] = _wav(.24, func(t): return low.call(2, .15 + .4 * sin(PI * t / .24)) * sin(PI * t / .24) * .7)
	o["bag"] = _wav(.4, func(t): return sin(TAU * (80 - 60 * t) * t) * exp(-t * 13) * .9 + low.call(0, .3) * exp(-t * 28) + sin(TAU * 1900 * t) * exp(-t * 18) * .05)
	o["fall"] = _wav(.5, func(t): return sin(TAU * (55 - 30 * t) * t) * exp(-t * 9) + low.call(0, .2) * exp(-t * 14) * 1.5)
	o["bell"] = _wav(1.8, func(t): return _ring(t) * .45)
	o["step"] = _wav(.09, func(t): return low.call(0, .3) * exp(-t * 55) * 1.1)
	o["coin"] = _wav(.35, func(t): return (sin(TAU * 1320 * t) * exp(-t * 12) + sin(TAU * 1980 * maxf(0, t - .07)) * exp(-maxf(0, t - .07) * 11)) * .25)
	o["door"] = _wav(.4, func(t): return low.call(0, .12) * exp(-t * 9) * 1.3 + sin(TAU * 210 * t) * exp(-t * 30) * .3)
	o["pop"] = _wav(.08, func(t): return sin(TAU * (600 + 2000 * t) * t) * exp(-t * 40) * .4)
	o["crash"] = _wav(.7, func(t): return ns.call() * exp(-t * 9) * .7 + sin(TAU * 90 * t) * exp(-t * 11) + sin(TAU * 740 * t) * exp(-t * 16) * .2)
	o["horn"] = _wav(.55, func(t): return (sin(TAU * 420 * t) + sin(TAU * 525 * t) + .5 * sin(TAU * 840 * t)) * .22 * minf(1, t * 60) * minf(1, (.55 - t) * 30))
	var kl := [0.0]; o["knall"] = _wav(2.2, func(t): kl[0] += ((ns.call()) - kl[0]) * (.30 * exp(-t * 2.2) + .03); return clampf(kl[0] * 5.0 * exp(-t * 2.4) + sin(TAU * (34 + 40 * exp(-t * 9)) * t) * exp(-t * 3.2) * .9, -1, 1))
	o["gun"] = _wav(.25, func(t): return ns.call() * exp(-t * 22))
	for i in 3: # Schreie und Schmerzlaute, Maenner und Frauen
		o["schreiM%d" % i] = _stimme([300.0, 255.0, 345.0][i], [.95, 1.25, .75][i], [[780, 110, 1.0], [1180, 120, .8], [2600, 200, .5], [3500, 300, .25]], .34, .16, 31 + i); o["schreiW%d" % i] = _stimme([560.0, 640.0, 500.0][i], [1.05, .8, 1.35][i], [[950, 130, 1.0], [1500, 150, .8], [3000, 240, .6], [4100, 350, .3]], .42, .10, 41 + i)
		o["auM%d" % i] = _stimme([170.0, 145.0, 195.0][i], [.30, .38, .24][i], [[620, 110, 1.0], [1050, 130, .7], [2450, 220, .25]], .12, .30, 51 + i); o["auW%d" % i] = _stimme([290.0, 330.0, 265.0][i], [.28, .24, .36][i], [[760, 120, 1.0], [1300, 150, .7], [2800, 240, .3]], .18, .22, 61 + i)
	# Schleifen
	o["car"] = _wav(1.0, func(t): return _h(t, 40, [[1, .8], [2, 1.0], [3, .45], [4, .6], [6, .35], [8, .2]], .5, 20) * .22 * (1 + .25 * sin(TAU * 20 * t)), true)
	o["bike"] = _wav(1.0, func(t): return _h(t, 60, [[1, .5], [2, 1.0], [4, .8], [5, .3], [6, .5], [8, .4], [12, .2]], .7, 60) * .2, true)
	o["bus"] = _wav(1.0, func(t): return _h(t, 28, [[1, 1.0], [2, .7], [3, .7], [5, .3], [7, .2]], 1.0, 14) * .22, true)
	o["siren"] = _wav(2.0, func(t): var f := 440.0 if t < 1.0 else 585.0; return (sin(TAU * f * t) + .4 * sin(TAU * f * 2 * t) + .25 * sin(TAU * f * 3 * t)) * .35, true)
	o["wind"] = _loopn(3.0, .06, r, 2.2); o["skid"] = _loopn(.8, .75, r, .5); o["crowd"] = _crowd(r); o["birds"] = _birds(r); o["beat"] = _beat(r)
	(func(): s = o).call_deferred()
func _loopn(l: float, a: float, r: RandomNumberGenerator, v: float) -> AudioStreamWAV:
	var n := int(l * R); var x := PackedFloat32Array(); x.resize(n); var y := 0.0; for i in n: y += (r.randf() * 2 - 1 - y) * a; x[i] = y
	var f := n / 6; return _wav(l - float(f) / R, func(t): var i := int(t * R); return (x[i] if i >= f else x[i] * i / f + x[mini(n - 1, n - f + i)] * (1.0 - float(i) / f)) * v, true)
func _crowd(r: RandomNumberGenerator) -> AudioStreamWAV:
	var n := 3 * R; var x := PackedFloat32Array(); x.resize(n); var a := 0.0; var b := 0.0; for i in n: var w := r.randf() * 2 - 1; a += (w - a) * .22; b += (a - b) * .03; x[i] = (a - b) * (1.0 + .3 * sin(TAU * i / float(n) * 5) + .2 * sin(TAU * i / float(n) * 11))
	var f := R / 2; return _wav(2.5, func(t): var i := int(t * R); return (x[i] if i >= f else x[i] * i / f + x[n - f + i] * (1.0 - float(i) / f)) * 1.1, true)
func _birds(r: RandomNumberGenerator) -> AudioStreamWAV:
	var c := []; for i in 9: c.append([r.randf() * 7.3, r.randf_range(2600, 4600), r.randf_range(.06, .16), r.randf_range(300, 1400)])
	return _wav(8.0, func(t): return _chirp(t, c) * .10, true)
func _beat(r: RandomNumberGenerator) -> AudioStreamWAV:
	var bt := 60.0 / 92.0; var nt := [55.0, 55.0, 65.4, 49.0]
	return _wav(bt * 16, func(t):
		var b: float = fposmod(t, bt * 4) / bt; var x := 0.0
		for k in [0.0, .75, 2.5]: var u: float = (b - k) * bt; if u > 0 and u < .35: x += sin(TAU * (48 + 90 * exp(-u * 30)) * u) * exp(-u * 9) * .8
		for k in [1.0, 3.0]: var u: float = (b - k) * bt; if u > 0 and u < .25: x += (r.randf() * 2 - 1) * exp(-u * 20) * .4
		var hh: float = fposmod(b, .5) * bt; x += (r.randf() * 2 - 1) * exp(-hh * 90) * .10; var f: float = nt[int(t / (bt * 4)) % 4]; x += (sin(TAU * f * t) + .5 * sin(TAU * f * 2 * t) * .6) * .22; var m: float = [440.0, 523.3, 392.0, 329.6][int(b)] * (1.0 if int(t / bt) % 3 else .75); x += sin(TAU * m * .5 * t) * exp(-fposmod(b, 1.0) * 3) * .07; return x * .75, true)
func at(n: String, p: Vector3, db := 0.0, pitch := 1.0) -> void:
	if not s.has(n): return
	var a := pool[_n % pool.size()]; _n += 1; a.stream = s[n]; a.volume_db = db; a.pitch_scale = pitch * rn.randf_range(.93, 1.07); a.global_position = p; a.play()
func play(n: String, db := 0.0, pitch := 1.0) -> void:
	if not s.has(n): return
	var a := flat[_n % flat.size()]; _n += 1; a.stream = s[n]; a.volume_db = db; a.pitch_scale = pitch; a.play()
func ui() -> void: play("ui", -6)
## dauerhafte Schleife an einem Knoten
func loop3(n: String, parent: Node3D, unit := 6.0) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new(); a.unit_size = unit; a.max_distance = 220; a.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_PHYSICS_STEP; parent.add_child(a); _late(a, n); return a
func _late(a: Node, n: String) -> void:
	while not s.has(n): await get_tree().create_timer(.3).timeout; if not is_instance_valid(a): return
	a.stream = s[n]; a.play()
func ambient(n: String, db: float) -> void:
	if not loops.has(n): var a := AudioStreamPlayer.new(); a.volume_db = -60; add_child(a); loops[n] = [a, db]; _late(a, n)
	loops[n][1] = db
func _process(dt: float) -> void:
	for n in loops: var a: AudioStreamPlayer = loops[n][0]; a.volume_db = lerpf(a.volume_db, loops[n][1], minf(1, dt * 2.5))
