class_name Raum
## Raum-Code: Adresse des Hosts und Kennwort in 10 Zeichen (IPv6: 30)
const ABC := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
static func bits(v: int, n: int) -> Array:
	var a := []
	for i in range(n - 1, -1, -1): a.append((v >> i) & 1)
	return a
static func num(a: Array) -> int:
	var v := 0
	for x in a: v = v * 2 + int(x)
	return v
static func pack_code(ip: String, k: int) -> String:
	var a := []
	if "." in ip:
		for q in ip.split("."): a.append_array(bits(int(q), 8))
		a.append_array(bits(k, 18))
	else:
		for g in groups6(ip): a.append_array(bits(g, 16))
		a.append_array(bits(0, 4)); a.append_array(bits(k, 18))
	var s := ""
	for i in range(0, a.size(), 5):
		if i > 0 and i % 25 == 0: s += "-"
		s += ABC[num(a.slice(i, i + 5))]
	return s
static func groups6(ip: String) -> Array:
	var h := ip.split("::"); var l := []; var r := []
	for q in h[0].split(":", false): l.append(q.hex_to_int())
	if h.size() > 1: for q in h[1].split(":", false): r.append(q.hex_to_int())
	while l.size() + r.size() < 8: l.append(0)
	return l + r
## leer, wenn es kein Raum-Code ist
static func read_code(t: String) -> Dictionary:
	var s := t.to_upper().replace("-", "").replace(" ", ""); if s.length() != 10 and s.length() != 30: return {}
	var a := []
	for c in s:
		var i := ABC.find(c); if i < 0: return {}
		a.append_array(bits(i, 5))
	if s.length() == 10: return {"ip": "%d.%d.%d.%d" % [num(a.slice(0, 8)), num(a.slice(8, 16)), num(a.slice(16, 24)), num(a.slice(24, 32))], "key": num(a.slice(32, 50))}
	var g := []
	for i in 8: g.append("%x" % num(a.slice(i * 16, i * 16 + 16)))
	return {"ip": ":".join(g), "key": num(a.slice(132, 150))}
## Adressen aus dem eigenen Netz (auch VPN wie Tailscale) brauchen kein Kennwort
static func near_ip(ip: String) -> bool:
	if ip.begins_with("::ffff:"): ip = ip.substr(7)
	if ip == "::1" or ip.begins_with("fe80") or ip.begins_with("fd"): return true
	var q := ip.split("."); if q.size() != 4: return false
	var a := int(q[0]); var b := int(q[1])
	return a == 127 or a == 10 or (a == 192 and b == 168) or (a == 172 and b >= 16 and b < 32) or (a == 100 and b >= 64 and b < 128) or (a == 169 and b == 254)
