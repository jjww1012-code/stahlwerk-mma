# Zusatz zu AUFTRAG.md (dort alles lesen, das hier geht bei Widerspruch vor)
- Haeuser im ganzen Umkreis: SP/orte/haeuser_weit.json (62.000 Stueck, 30 MB: nur mit Python filtern, nie ausgeben).
- Der Nutzer will ECHTE 3D-Geometrie nach Fotos (Fenster in der Laibung, Gesimse, Dachformen), keine Fotos auf Waenden.
- Freie Quellen: Wikimedia Commons und Panoramax. Panoramax-Suche ohne Schluessel, hoechstens 1 Anfrage/s:
  https://api.panoramax.xyz/api/search?limit=50&bbox=lon0,lat0,lon1,lat1  (curl -A curl; assets.sd.href = Bild, properties["view:azimuth"], CC-BY-SA 4.0)
  Umrechnung: lon/lat -> EPSG:25832 mit SP/venv/bin/python (pyproj), x = E-444000, z = -(N-5401000).
- Kein Vorschlaghammer: hoechstens 25 Fotos laden, zu Bogen zusammenlegen, wenige Bogen ansehen.
- Baut ein Ort in mehreren Kartenkacheln (512 m, k = floor(x/512), floor(z/512)), dann statt build():
  `const KACHELN := [Vector2i(..), ...]` und `static func build_k(S: Sites, n: Node3D, k: Vector2i) -> void` (je Kachel nur deren Teile bauen).
  Sonst `const KACHELN := [Vector2i(..)]` und build(S, n). Der Hauptagent traegt die Orte ein.
- Grosse Bauten ueber mehrere Bilder verteilen: zwischen Teilen `await n.get_tree().process_frame; if not is_instance_valid(n): return` (Vorbild scripts/ort_leo.gd).
- Bestehende Dateien nicht aendern, nichts loeschen, Godot nicht starten. Pruefen nur mit split.py/deep.py.
- Fotoquellen in SP/orte/quellen_<kuerzel>.txt. Bericht hoechstens 20 Zeilen: Dateien, KACHELN, HIDE, Dreiecke, was unsicher ist.
