class_name Treff
extends RefCounted
## Treffpunkt im Internet: oeffentliche MQTT-Vermittler (ohne Konto). Dort tauschen Host und Mitspieler nur verschluesselt ihre Adressen aus,
## gespielt wird danach direkt von Rechner zu Rechner. Niemand muss am Router etwas freigeben.
const WO := [["broker.emqx.io", 8883], ["broker.hivemq.com", 8883]]
const BASIS := "stahlwerk-mma/3/"
const STUN := [["stun.cloudflare.com", 3478], ["stun.l.google.com", 19302]]
var L := []            # Verbindungen
var abos := []         # Themen
var bleibt := {}       # Thema -> Nutzlast (retained), wird nach jedem Verbinden neu gesetzt
var wille := ""        # Thema, das beim Abbruch geleert wird
var post := Callable() # f(thema, bytes)
func _init(w := "") -> void:
	wille = w
	for q in WO: L.append({"h": q[0], "p": q[1], "s": 0, "t": 0.0, "tcp": null, "tls": null, "b": PackedByteArray(), "r": -1, "ping": 0.0, "wart": 0.0})
func da() -> bool: return L.any(func(q): return q.s == 4)
func abo(t: String) -> void:
	if t in abos: return
	abos.append(t); for q in L: if q.s == 4: _abo(q, t)
func sende(t: String, d: PackedByteArray, halten := false) -> void:
	if halten: bleibt[t] = d
	for q in L: if q.s == 4: _pub(q, t, d, halten)
func zu() -> void:
	for q in L:
		if q.s == 4:
			for t in bleibt: _pub(q, t, PackedByteArray(), true)
			_raus(q, 0xE0, PackedByteArray()); q.tls.poll()
		_weg(q)
	L = []
func _weg(q: Dictionary) -> void:
	if q.r >= 0: IP.erase_resolve_item(q.r); q.r = -1
	if q.tcp: q.tcp.disconnect_from_host()
	q.tcp = null; q.tls = null; q.s = 0; q.b = PackedByteArray(); q.wart = 6.0
func tick(dt: float) -> void:
	for q in L: _ein(q, dt)
func _ein(q: Dictionary, dt: float) -> void:
	q.t += dt
	if q.s > 0 and q.s < 4 and q.t > 12.0: _weg(q); return
	match int(q.s):
		0:
			q.wart -= dt; if q.wart > 0: return
			q.r = IP.resolve_hostname_queue_item(q.h, IP.TYPE_IPV4); q.s = 1; q.t = 0.0
		1:
			var st := IP.get_resolve_item_status(q.r)
			if st == IP.RESOLVER_STATUS_WAITING: return
			var a := IP.get_resolve_item_address(q.r) if st == IP.RESOLVER_STATUS_DONE else ""
			IP.erase_resolve_item(q.r); q.r = -1
			if a == "": _weg(q); return
			q.tcp = StreamPeerTCP.new(); q.s = 2
			if q.tcp.connect_to_host(a, q.p) != OK: _weg(q)
		2:
			q.tcp.poll(); var st: int = q.tcp.get_status()
			if st == StreamPeerTCP.STATUS_CONNECTED:
				q.tcp.set_no_delay(true); q.tls = StreamPeerTLS.new(); q.s = 3; q.auth = false
				if q.tls.connect_to_stream(q.tcp, q.h) != OK: _weg(q)
			elif st == StreamPeerTCP.STATUS_ERROR: _weg(q)
		3, 4:
			q.tls.poll(); var st: int = q.tls.get_status()
			if st == StreamPeerTLS.STATUS_HANDSHAKING: return
			if st != StreamPeerTLS.STATUS_CONNECTED: _weg(q); return
			if q.s == 3 and not q.auth:
				q.auth = true; var b := _str("MQTT"); b.append_array([4, 0x26 if wille != "" else 0x02, 0, 40]); b.append_array(_str("sw" + Crypto.new().generate_random_bytes(8).hex_encode()))
				if wille != "": b.append_array(_str(wille)); b.append_array([0, 0])
				_raus(q, 0x10, b)
			var n: int = q.tls.get_available_bytes()
			if n > 0: q.b.append_array(q.tls.get_data(n)[1])
			while _paket(q): pass
			if q.s == 4:
				q.ping += dt; if q.ping > 18.0: q.ping = 0.0; _raus(q, 0xC0, PackedByteArray())
static func _str(t: String) -> PackedByteArray:
	var d := t.to_utf8_buffer(); var b := PackedByteArray([d.size() >> 8, d.size() & 255]); b.append_array(d); return b
func _raus(q: Dictionary, k: int, d: PackedByteArray) -> void:
	var b := PackedByteArray([k]); var n := d.size()
	while true:
		var x := n & 127; n >>= 7; b.append(x | (128 if n > 0 else 0))
		if n == 0: break
	b.append_array(d); q.tls.put_data(b)
func _abo(q: Dictionary, t: String) -> void:
	var b := PackedByteArray([0, 1]); b.append_array(_str(t)); b.append(0); _raus(q, 0x82, b)
func _pub(q: Dictionary, t: String, d: PackedByteArray, halten: bool) -> void:
	var b := _str(t); b.append_array(d); _raus(q, 0x31 if halten else 0x30, b)
func _paket(q: Dictionary) -> bool:
	var b: PackedByteArray = q.b; var n := 0; var i := 1; var m := 0
	if q.s < 3 or b.size() < 2: return false
	while true:
		if i >= b.size(): return false
		if i > 4: _weg(q); return false
		n |= (b[i] & 127) << m; m += 7; i += 1
		if b[i - 1] < 128: break
	if n > 65536: _weg(q); return false
	if b.size() < i + n: return false
	var k := b[0] >> 4; var d := b.slice(i, i + n); q.b = b.slice(i + n)
	if k == 2:
		if d.size() < 2 or d[1] != 0: _weg(q); return false
		q.s = 4; for t in abos: _abo(q, t)
		for t in bleibt: _pub(q, t, bleibt[t], true)
	elif k == 3 and d.size() > 2:
		var l := (d[0] << 8) | d[1]
		if d.size() >= 2 + l and post.is_valid(): post.call(d.slice(2, 2 + l).get_string_from_utf8(), d.slice(2 + l))
	return true
# ---- Verschluesselung mit dem Raum-Code
static func neu_code() -> String:
	var r := Crypto.new().generate_random_bytes(10); var s := ""
	for x in r: s += Raum.ABC[x & 31]
	return s
static func sauber(t: String) -> String:
	var s := t.to_upper().replace("-", "").replace(" ", ""); if s.length() != 10: return ""
	for c in s: if not c in Raum.ABC: return ""
	return s
static func schoen(c: String) -> String: return c.left(5) + "-" + c.substr(5)
static func kenn(c: String) -> String: return ("raum " + c).sha256_text().left(24)
static func wort(c: String) -> int: return ("wort " + c).sha256_text().left(7).hex_to_int()
static func packe(c: String, q: Dictionary) -> PackedByteArray:
	var d := JSON.stringify(q).to_utf8_buffer(); while d.size() % 16: d.append(32)
	var iv := Crypto.new().generate_random_bytes(16); var a := AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT, ("key " + c).sha256_buffer(), iv)
	var o := iv; o.append_array(a.update(d)); a.finish(); return o
static func lies(c: String, d: PackedByteArray) -> Dictionary:
	if d.size() < 32 or d.size() > 4096 or d.size() % 16: return {}
	var a := AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT, ("key " + c).sha256_buffer(), d.slice(0, 16)); var o := a.update(d.slice(16)); a.finish()
	if o.size() == 0 or o[0] != 123: return {}
	for x in o: if x < 32: return {}
	return klar(o)
static func klar(d: PackedByteArray) -> Dictionary:
	if d.size() == 0 or d.size() > 4096: return {}
	var j := JSON.new(); return j.data if j.parse(d.get_string_from_utf8()) == OK and j.data is Dictionary else {}
# ---- eigene Adresse von aussen (STUN). Gleicher Port wie danach das Spiel, der Router behaelt den Weg
static func _stun_frage() -> PackedByteArray:
	var b := PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]); b.append_array(Crypto.new().generate_random_bytes(12)); return b
## {} wenn der Port belegt ist, sonst {port, ip, aus, stun}; ip leer ohne Internet
static func aussen(port: int) -> Dictionary:
	var u := PacketPeerUDP.new(); if u.bind(port) != OK: return {}
	var o := {"port": u.get_local_port(), "ip": "", "aus": 0, "stun": []}; var ziel := []
	for q in STUN:
		var a := IP.resolve_hostname(q[0], IP.TYPE_IPV4); if a != "": ziel.append([a, q[1]])
	for v in 3:
		for z in ziel: u.set_dest_address(z[0], z[1]); u.put_packet(_stun_frage())
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 450 and o.ip == "":
			OS.delay_msec(8)
			while u.get_available_packet_count() > 0:
				var d := u.get_packet(); var von := u.get_packet_ip(); var i := 20
				if d.size() < 32 or d[0] != 1 or d[1] != 1: continue
				while i + 12 <= d.size():
					var k := (d[i] << 8) | d[i + 1]; var l := (d[i + 2] << 8) | d[i + 3]
					if k == 0x20 and d[i + 5] == 1:
						o.aus = ((d[i + 6] << 8) | d[i + 7]) ^ 0x2112; o.ip = "%d.%d.%d.%d" % [d[i + 8] ^ 0x21, d[i + 9] ^ 0x12, d[i + 10] ^ 0xA4, d[i + 11] ^ 0x42]
						for z in ziel: if von.ends_with(z[0]): o.stun = z
						break
					i += 4 + (l + 3) / 4 * 4
		if o.ip != "": break
	u.close(); return o
static func eigene(sechs: bool) -> Array:
	var a := []
	for x in IP.get_local_addresses():
		if sechs: if ":" in x and (x.begins_with("2") or x.begins_with("3")): a.append(x.get_slice("%", 0))
		if not sechs and "." in x and Raum.near_ip(x) and not x.begins_with("127.") and not x.begins_with("169."): a.append(x)
	return a.slice(0, 3)
static func gueltig(a) -> bool: return a is Array and a.size() == 2 and str(a[0]).is_valid_ip_address() and int(a[1]) > 1023 and int(a[1]) < 65536
