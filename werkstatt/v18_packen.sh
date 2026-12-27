# aus dem Hauptordner: zsh werkstatt/v17_packen.sh  (entpackte Kopien dieses Laufs werden nach dem Zippen entfernt)
V=18; W="$PWD"; export SP="$W/werkstatt"; [ -e Stahlwerk_V$V.app -o -e Stahlwerk_V${V}_Windows ] && { echo "gibt es schon"; exit 1; }
cd "$W/stahlwerk"; sed -i '' "s/^const VER := \"[0-9]*\"/const VER := \"$V\"/" scripts/net.gd; python3 "$SP/split.py" scripts/net.gd; python3 "$SP/fix.py" scripts/net.gd
NAME=Stahlwerk_V$V zsh "$SP/paket.sh" 2>&1 | tail -1; cd "$W"; codesign -v Stahlwerk_V$V.app && echo signiert
if ! pgrep -f "Stahlwerk[^/]*\.app/Contents/MacOS/Stahlwerk" >/dev/null; then ./Stahlwerk_V$V.app/Contents/MacOS/Stahlwerk > werkstatt/altbilder/start$V.txt 2>&1 & P=$!; sleep 100; ps -p $P -o rss= | awk '{print "laeuft MB",int($1/1024)}'; kill $P; echo "Fehler: $(grep -ci error werkstatt/altbilder/start$V.txt)"; sleep 1; fi
ditto -c -k --zlibCompressionLevel 1 --keepParent Stahlwerk_V$V.app Stahlwerk_Version$V.zip; unzip -tq Stahlwerk_Version$V.zip && rm -r "$W/Stahlwerk_V$V.app"
cd "$W/stahlwerk"; NAME=Stahlwerk_V${V}_Windows zsh "$SP/win.sh" "$SP/godotwin" 2>&1 | tail -1; cd "$W"; unzip -tq Stahlwerk_V${V}_Windows.zip && rm -r "$W/Stahlwerk_V${V}_Windows"
ls -la Stahlwerk_Version$V.zip Stahlwerk_V${V}_Windows.zip | awk '{print int($5/1048576)" MB",$9}'; df -h . | tail -1 | awk '{print "frei",$4}'
