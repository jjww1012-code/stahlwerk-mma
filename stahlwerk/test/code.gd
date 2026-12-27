extends SceneTree
func _init() -> void:
	var N = load("res://scripts/raum.gd")
	for ip in ["203.0.113.77", "8.8.4.250", "2001:db8::1", "2a02:8071:abc:1200:1c2d:ff:fe00:9"]:
		var c: String = N.pack_code(ip, 200123); print(ip, " -> ", c, " -> ", N.read_code(c.to_lower()))
	print("Adresse bleibt Adresse: ", N.read_code("192.168.1.20"), N.read_code("abc")); print("nah ", N.near_ip("192.168.1.5"), N.near_ip("100.70.1.1"), N.near_ip("127.0.0.1"), " fern ", N.near_ip("203.0.113.77"), N.near_ip("2001:db8::1")); quit()
