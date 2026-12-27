# baut Stahlwerk.app: Godot-Laufzeit + Spieldaten
set -e
W="$(dirname "$PWD")"; A="$W/${NAME:-Stahlwerk}.app"; T=$(mktemp -d "$SP"/pk.XXXXXX)
godot --headless --path . --export-pack Pack $T/Stahlwerk.pck > $T/log 2>&1 || true
grep -E "ERROR" $T/log | head -5; ls -la $T/Stahlwerk.pck
cp -cR /Applications/Godot.app $T/Stahlwerk.app; C=$T/Stahlwerk.app/Contents; lipo -thin arm64 $C/MacOS/Godot -output $C/MacOS/Stahlwerk; mv $C/MacOS/Godot $T/Godot_alt; mv $T/Stahlwerk.pck $C/Resources/Stahlwerk.pck
P=$C/Info.plist; for kv in "CFBundleExecutable Stahlwerk" "CFBundleName Stahlwerk" "CFBundleIdentifier de.stahlwerk.mma"; do /usr/libexec/PlistBuddy -c "Set :${kv% *} ${kv#* }" $P; done
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName Stahlwerk" $P 2>/dev/null || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string Stahlwerk" $P
/usr/libexec/PlistBuddy -c "Delete :CFBundleDocumentTypes" $P 2>/dev/null || true; /usr/libexec/PlistBuddy -c "Delete :UTExportedTypeDeclarations" $P 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Print :CFBundleIconFile" $P
[ -f "$SP"/Stahlwerk.icns ] && cp "$SP"/Stahlwerk.icns "$C/Resources/$(basename $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconFile' $P) .icns).icns"
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" $P 2>/dev/null || true
codesign --force --deep -s - $T/Stahlwerk.app 2>&1 | tail -1
[ -d "$A" ] && mv "$A" $T/alt.app
mv $T/Stahlwerk.app "$A"; du -sh "$A"
