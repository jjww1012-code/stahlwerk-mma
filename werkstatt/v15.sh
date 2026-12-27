W="$PWD"; cd "$W/werkstatt/sandkasten"; rsync -a ../../stahlwerk/scripts/ scripts/; P=../venv/bin/python
$P ../fass.py --alle --schreiben >/dev/null 2>&1; $P ../haus.py --schreiben 2>&1 | grep -v "^h_" | tail -3 | cut -c1-200; $P ../zellen.py 2>&1 | tail -1
python3 -I - <<'P' || exit 1
import json,sys
a=json.load(open("data/bb/haus.json")); b=json.load(open("../../stahlwerk/data/bb/haus.json")); k=lambda x:json.dumps(x["p"]); A={k(x) for x in a}; B={k(x) for x in b}
print("neu",len(a),"im Spiel",len(b),"verloren",len(B-A)); sys.exit(len(B-A)>0)
P
mkdir -p ../alt2/bb_v14c; rsync -a --checksum --backup --backup-dir="$W/werkstatt/alt2/bb_v14c" data/bb/ ../../stahlwerk/data/bb/
cd "$W/stahlwerk"; sed -i '' 's/^const VER := "14"/const VER := "15"/' scripts/net.gd; grep -n "const VER" scripts/net.gd
export SP="$W/werkstatt"; python3 "$SP/split.py" scripts/net.gd; python3 "$SP/fix.py" scripts/net.gd; grep -rn '"14"' scripts/*.gd | cut -c1-120 | head -3
NAME=Stahlwerk_V15 zsh "$SP/paket.sh" 2>&1 | tail -3
NAME=Stahlwerk_V15_Windows zsh "$SP/win.sh" "$SP/godotwin" 2>&1 | grep -v "^total\|^d" | tail -5
cd "$W"; codesign -v Stahlwerk_V15.app && echo signiert; ditto -c -k --zlibCompressionLevel 1 --keepParent Stahlwerk_V15.app Stahlwerk_Version15.zip; unzip -tq Stahlwerk_Version15.zip; ls -la Stahlwerk_Version15.zip Stahlwerk_V15_Windows.zip | awk '{print $5,$9}'; df -h . | tail -1 | awk '{print $4}'; date
