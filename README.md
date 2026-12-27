# Stahlwerk Baden-Baden

Open-World- und MMA-Spiel in der Ego-Perspektive, gebaut in Godot 4.7.2 auf der echten Karte von Baden-Baden. Rund 1.000 Häuser sind als 3D-Modelle nach freien Fotos gebaut, die Innenstadt Haus für Haus.

## Spielen
Unter **Releases** die neueste Version laden:
- **Mac (Apple Silicon):** `Stahlwerk_Version18.zip` entpacken, `Stahlwerk_V18.app` mit Rechtsklick und „Öffnen“ starten. Blockt macOS das Spiel, in den Systemeinstellungen unter „Datenschutz & Sicherheit“ auf „Dennoch öffnen“ klicken.
- **Windows:** `Stahlwerk_V18_Windows.zip` komplett entpacken, `Stahlwerk.exe` starten. Auf einem echten Windows-PC ist diese Version noch nicht getestet.

Online spielen geht ohne Router-Einstellung: im Menü „Mitspielen“ einen offenen Raum anklicken oder selbst einen öffnen. Alle brauchen dieselbe Version. Mehr dazu steht in `SERVER_ANLEITUNG.txt`.

## Was wo liegt
- `stahlwerk/`: das Godot-Projekt (Code, Shader, Szene). Die Kartendaten `stahlwerk/data` sind zu groß für Git und liegen im Release als `spieldaten_v18.tar.gz`.
- `werkstatt/`: Bauwerkzeuge und Baupläne der Häuser (`orte/fass_*.json`). In den Skripten steht `/PROJEKT` für den Ordner, in dem das Repository liegt.

## Selbst öffnen
1. Repository klonen.
2. `spieldaten_v18.tar.gz` aus dem Release im Hauptordner entpacken (ergibt `stahlwerk/data`).
3. `stahlwerk` mit Godot 4.7.2 öffnen.
4. Für die Bauwerkzeuge: `python3 -m venv werkstatt/venv` und `werkstatt/venv/bin/pip install -r werkstatt/requirements.txt`.

Die Straßenfotos sind nicht enthalten. Sie kommen von Panoramax und Wikimedia Commons.

## Quellen und Lizenzen
Gebäude und Höhen: LGL Baden-Württemberg (dl-de/by-2-0). Straßen und Paris: © OpenStreetMap-Mitwirkende (ODbL). Alle Quellen stehen in `stahlwerk/CREDITS.md`.
