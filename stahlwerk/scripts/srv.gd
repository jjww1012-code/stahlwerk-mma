class_name Srv
## Server auf diesem PC: eigener Prozess ohne Fenster, laeuft weiter, wenn das Spiel zu ist.
## Verstaendigung ueber Dateien: stand.json (schreibt der Server), stopp.txt (schreibt das Spiel; gilt nur fuer die genannte Kennung)
static var dir := "user://server"
static var weg := "--upnp"      # im Test eine feste Adresse, damit der echte Router nicht angefasst wird
static var _l := {}
static var _los := -99999
static func _lies() -> Dictionary:
	var t := FileAccess.get_file_as_string(dir + "/stand.json") if FileAccess.file_exists(dir + "/stand.json") else ""
	var j := JSON.new()
	if t != "" and j.parse(t) == OK and j.data is Dictionary: _l = j.data
	return _l
static func schreib(q: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	q["t"] = Time.get_unix_time_from_system()
	var f := FileAccess.open(dir + "/stand.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(q)); f.close()
## "aus", "startet", "an" oder "fehler"
static func lage() -> String:
	var q := _lies()
	var alt := absf(Time.get_unix_time_from_system() - float(q.get("t", 0)))
	if Time.get_ticks_msec() - _los < 15000 and str(q.get("id", "")) != _id: return "startet"
	if str(q.get("err", "")) != "" and str(q.get("id", "")) == _id and _id != "": return "fehler"
	return "an" if alt < 8.0 and not q.get("aus", false) and str(q.get("err", "")) == "" else "aus"
static var _id := ""
static func start() -> void:
	if lage() in ["an", "startet"]: return
	# gleiches Kennwort wie beim letzten Mal: der Code bleibt gleich, solange die Internet-Adresse gleich bleibt
	var k := int(_l.get("key", -1))
	if k < 0: k = randi() % 262144
	_id = "%x%x" % [randi(), Time.get_ticks_usec()]
	var a := ["--headless"]
	if OS.has_feature("editor"): a.append_array(["--path", ProjectSettings.globalize_path("res://")])
	a.append_array(["--", "--server", weg, "--id=" + _id, "--key=%d" % k, "--dir=" + dir])
	_los = Time.get_ticks_msec()
	if OS.create_process(OS.get_executable_path(), a) < 0: _los = -99999; G.toast.emit("Der Server ließ sich nicht starten")
static func beenden() -> void:
	var q := _lies()
	var f := FileAccess.open(dir + "/stopp.txt", FileAccess.WRITE)
	if f: f.store_string(str(q.get("id", ""))); f.close()
static func soll_aus(id: String) -> bool:
	return id != "" and FileAccess.file_exists(dir + "/stopp.txt") and FileAccess.get_file_as_string(dir + "/stopp.txt").strip_edges() == id
