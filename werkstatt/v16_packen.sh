W="$PWD"
cd "$W/stahlwerk"; sed -i '' 's/^const VER := "15"/const VER := "16"/' scripts/net.gd; grep -n "const VER" scripts/net.gd
export SP="$W/werkstatt"; python3 "$SP/split.py" scripts/net.gd; python3 "$SP/fix.py" scripts/net.gd; grep -rn '"15"' scripts/*.gd | cut -c1-120 | head -3
NAME=Stahlwerk_V16 zsh "$SP/paket.sh" 2>&1 | tail -3
NAME=Stahlwerk_V16_Windows zsh "$SP/win.sh" "$SP/godotwin" 2>&1 | grep -v "^total\|^d" | tail -5
cd "$W"; codesign -v Stahlwerk_V16.app && echo signiert; ditto -c -k --zlibCompressionLevel 1 --keepParent Stahlwerk_V16.app Stahlwerk_Version16.zip; unzip -tq Stahlwerk_Version16.zip; ls -la Stahlwerk_Version16.zip Stahlwerk_V16_Windows.zip | awk '{print $5,$9}'; df -h . | tail -1 | awk '{print $4}'; date
