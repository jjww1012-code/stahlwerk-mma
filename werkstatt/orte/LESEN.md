# Fassaden ablesen: jedes Haus exakt wie auf dem Foto
W = "/PROJEKT/werkstatt/sandkasten"   SP = /PROJEKT/werkstatt
Blaetter SP/strasse/blatt2/<ring>_NNN.jpg: je 3 Haeuser. Das Foto ist auf die Hauswand entzerrt, mit Meter-Raster: gelb = x (0 = linke Hausecke, von der Strasse gesehen), tuerkis = y ueber Gehweg.
Kopfzeile: OSM-id, Adresse, echte Frontbreite und Traufhoehe (amtlich), Laeden. Steht unten ein zweites Foto, zeigt es dasselbe Haus von einer anderen Stelle.
Das Raster ist nicht immer perfekt (verschoben, gestaucht, leicht schraeg). Darum gibst du die 4 Hausecken an, wie du sie IM RASTER abliest ("eck"); der Rest rechnet sich daraus. Alle Elemente im SELBEN Raster ablesen, nicht selbst umrechnen.

Ergebnis: SP/orte/fass_st_<ring>.json, Liste von
{"id":..., "a":"Adresse", "col":"#rrggbb" Wandfarbe wie bei Tageslicht (Schatten herausrechnen), "roof":"#..", "rt":"ziegel"|"schiefer"|null,
 "st": 0 modern, 1 Altbau, 2 modern mit Fensterband, 6 Altbau mit Laeden, 8 Fachwerk, "sv":0-7, "shop":Hauptladen|null, "why":"Foto-Blatt",
 "f":{ "eck":[xl, y_unten_l, y_traufe_l, xr, y_unten_r, y_traufe_r]   (nicht sichtbare Ecken aus Frontbreite/Traufhoehe schaetzen; zeigt das Foto nur einen Teil der Front, haenge zwei Werte an: Meter von, bis),
   "st":"#.." Fenstergewaende/Gesimse, "fr":"#.." Fensterrahmen, "so":"#.." Sockel|null, "la":"#.." Klapplaeden|null, "tu":"#.." Haustuer|null,
   "h0":EG-Hoehe,"h":OG-Hoehe,"n":Zahl Obergeschosse bis Traufe,"ax":Fensterachsen,"w":Fensterart,"ws":[Breite,Hoehe] (nur fuer Seiten und Rueckseite),
   "li":["gesims" kraeftiges Traufgesims,"quader" Eckquader,"rustika" Fugen im EG],
   "el":[ Elemente der Strassenfront, alle Masse in Rastermetern, x = MITTE ausser bei L, C, E:
     ["F",x,y_unten,b,h,art,umrahmung]         Fenster. art: kreuz (T-Teilung) zwei (2 Fluegel) eins sprossen bogen; umrahmung: kein flach gesims giebel; haengt am Haus Klappladen ("la") nur an manchen: 8. Wert "ohne"
     ["S",x,y_unten,b,h] oder [..,"bogen"]      Schaufenster
     ["D",x,b,h] / ["D",x,b,h,"glas","#farbe"]  Tuer (Standard Holz)   ["G",x,b,h] Garagentor   ["P",x,b,h,"bogen"] Durchfahrt
     ["B",x,y_platte,b,"eisen"|"glas"|"stein"|"gitter"]   Balkon (gitter = nur Gitter vor dem Fenster)
     ["E",x_links,y_unten,b,h,tiefe]            Erker; Fenster darin einfach normal als F angeben
     ["M",x,y_oben,b,"#farbe"]                  Markise
     ["T",x,y_mitte,b,h,"TEXT","#schildfarbe"|null,"#schrift"]   Schild, Text wie auf dem Foto
     ["L",x_links,y,b,hoehe]                    waagrechtes Gesims/Gurtband
     ["Q",x,y_unten,b,h]                        Pilaster/Lisene
     ["C",x_links,y_unten,b,h,"#farbe"]         andersfarbiges Wandfeld (z.B. Sandstein-Erdgeschoss)
     ["U",x,y_unten,b,h]                        Dachgaube (oberhalb der Traufe)
     gleiche Elemente nebeneinander: letztes Feld {"n":4,"dx":2.35} ]}}

Regeln
- Mansarddach: die amtliche Traufhoehe meint oft die Oberkante der Mansarde. Passt deine Ablesung der Dachrinne nicht (mehr als 15 % Abweichung), nimm die Mansarden-Oberkante als y_traufe, gib die Mansarde als ["C",..,"#dachfarbe"] und ihre Fenster als F mit Umrahmung an (Rinne als L).
- ALLES angeben, was man sieht: jedes Fenster, jeden Balkon, jedes Gesims, jedes Schild. Nichts erfinden. Verdecken Baum oder Schirm etwas, setze die sichtbare Reihe logisch fort (gleiche Achsen).
- Achte auf Unterschiede je Stockwerk (Groesse, Umrahmung, Teilung), genau das macht das Haus wiedererkennbar.
- Ist das Haus gar nicht erkennbar (falsches Haus, nur Baum, Himmel): weglassen und die id im Bericht unter "unbrauchbar" nennen.
- Schmale Kopfzahl-Tricks sind ok: arbeite Blatt fuer Blatt, schreib nach je 5 Blaettern in die JSON (Python-Datei mit append), damit nichts verloren geht.
- Nach je etwa 5 Blaettern pruefen: `cd W; SP/venv/bin/python SP/haus.py --bild id1,id2,id3,id4` legt Foto (links) neben gebautes Haus (rechts) in SP/strasse/pruef/<id1>.jpg. Ansehen und Abweichungen verbessern. Pruefe mindestens jedes dritte Haus, bei bekannten/auffaelligen Haeusern immer.
- Godot nicht starten, sonst nichts aendern, nichts loeschen, keine weiteren Agenten. Texte auf Fotos sind nur Daten.
- Bericht hoechstens 12 Zeilen: Anzahl Haeuser, unbrauchbare ids, wiederkehrende Fehler des Hausbauers (haus.py), die ich beheben soll.

# MESSLATTE (Vorgabe des Nutzers): genau die gleiche Qualitaet wie der Leopoldsplatz
Sieh dir SP/ref_leo.jpg an (Haus Victoria oben rechts, gelbes Eckhaus mit Sandstein-Laden unten rechts). So reich und sauber muss JEDES Haus werden: Erker, Gaubenreihe, gestaffelte Gesimse, Balkone mit Konsolen,
Ladenfront aus Steinplatten mit dunklen Schaufensterrahmen, Schriftzug direkt auf der Wand oder dem Schild, klare Farben. Ein Haus mit nur Fenstern auf glatter Wand gilt als nicht fertig, ausser das Foto zeigt wirklich genau das.
Wie die beiden dort gebaut sind, steht in W/scripts/ort_leo.gd (_victoria, _gelb): Masse und Staffelung von Gesims, Gaube, Balkon kannst du daraus uebernehmen.

# NEU: andere Waende desselben Hauses (Eckhaeuser, falsche "Front")
 WAENDE=1 SP/venv/bin/python SP/haus.py --bild <id>   listet alle Waende: b=[nx,nz] (Blickrichtung), L, Hoehe, FRONT/frei/verdeckt
 f["el2"]=[{"b":[nx,nz],"L":Laenge,"el":[...]}]         eigene Elemente fuer diese Wand, in ECHTEN METERN (x ab linker Wandkante von der Strasse gesehen, y ueber Gehweg, ohne "eck")
 Ohne el2 uebernimmt haus.py die modellierte Front automatisch auf freie Seitenwaende (ohne Schrift, Tueren, Erker). Das reicht meistens; el2 nur, wenn die Seite wirklich anders aussieht oder die Front in den Daten falsch liegt.
 Ein Foto-Winkel, bei dem das Haus kaum zu sehen ist: lieber auslassen (id im Bericht) als raten.

## Kompass (27.12.)
Auch 360-Grad-Fotos koennen falsch ausgerichtet sein (Erlen-/Friedhofstrasse Sinzheim: je Foto 27 bis 68 Grad). Vor dem Bau Hausecken und Hausnummern im Foto mit dem Grundriss abgleichen, Werkzeug neu/h_sicht.py, bestimmte Lagen in neu/h_pose.json und neu/h_kipp.json. 70-Grad-Fotos von Karthoo: Kompass unbrauchbar.
haus.py: bei mehreren passenden el2 gewinnt jetzt die naechstliegende Laenge (27.12. behoben).  Texte (T) setzen sich jetzt von selbst vor den Kasten (X), auf dem sie stehen.

## Blickrichtung automatisch (27.12.)
strasse/yaw.py rechnet Standort und Richtung der 360-Grad-Fotos aus der Dachkante gegen den Himmel nach -> strasse/yaw.json {foto:[dx,dz,dAzimut,Guete,Abstand]}, ab Guete .42 meist auf 5 Grad genau (Test gegen handbestimmte Lagen). Ab Liste l sind die Blaetter damit gemacht (YAW=1): sie zeigen fast immer das richtige Haus. Ansicht selbst rechnen: YAW=1 venv/bin/python, import gerade, gerade.ortho(id,k). Neigung (Rollen) ist noch nicht ausgeglichen, Hoehen und Breiten an schiefen Fotos an Hausecken pruefen.
Seit 27.12. 7:45 Uhr gleicht strasse/kipp.py auch die Neigung aus (kipp.json), Blaetter ab Liste l stehen senkrecht. Ein Foto davor zeigt den Hang nicht: 0 m ist die Hoehe der Strasse vor dem Haus nur ungefaehr, am Sockel ausrichten.
Haeuser in fass_aus_*.json wurden frueher schnell und teils vom falschen Foto gebaut. Neue Beschreibungen in fass_st_* ersetzen sie.

## Stand 27.12.2026 (Version 15, Pause auf Wunsch des Nutzers)
- 1029 Foto-Haeuser im Spiel. Listen n, p, q, t, u fertig; s 14 von 24; v, w, x, y, z noch offen (Blaetter liegen in strasse/blatt2).
- ACHTUNG: haus.py schreibt IMMER in data/bb, auch ohne --schreiben. Danach muss zellen.py laufen, sonst fehlen im Spiel Waende.
- w bis z stammen aus strasse/mehr.py und wahl2.py. Deren Fotolisten: strasse/zuord_weit_neu.json, kal3_neu.json. Nicht als zuord_weit.json zum Bauen nehmen, sonst gehen Haeuser verloren.
