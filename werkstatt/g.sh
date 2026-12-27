# Sperre: kein Testlauf, solange das gepackte Spiel laeuft
if pgrep -f "Stahlwerk[^/]*\.app/Contents/MacOS/Stahlwerk" >/dev/null; then echo "GESPERRT: Spiel laeuft gerade, kein Test gestartet"; exit 3; fi
# g.sh <sekunden> args... : Godot mit Zeitlimit, bricht bei Skript-Ladefehlern sofort ab
t=$1; shift; L=$(mktemp); godot "$@" > $L 2>&1 & p=$!; n=0
while kill -0 $p 2>/dev/null; do sleep .5; n=$((n+1)); if [ $n -gt $((t*2)) ]; then echo "ZEITLIMIT"; kill $p; break; fi; if grep -qE "Parse Error|Compile Error|SHADER ERROR" $L; then sleep 1.5; kill $p 2>/dev/null; break; fi; done
wait $p 2>/dev/null; grep -vE "^\s*$|^Godot Engine|^Metal|GDScript backtrace" $L | awk '!s[$0]++' | head -${N:-40}; rm -f $L
