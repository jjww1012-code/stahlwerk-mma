# zsh werkstatt/dauer.sh <name> <sekunden> <befehl...> : startet und meldet, ob das Spiel von selbst stirbt
n=$1; s=$2; shift 2; pgrep -f "Stahlwerk[^/]*\.app/Contents/MacOS/Stahlwerk" >/dev/null && { echo "SPIELT"; exit; }
"$@" > werkstatt/altbilder/dauer_$n.txt 2>&1 & p=$!; t0=$SECONDS
while kill -0 $p 2>/dev/null && [ $((SECONDS-t0)) -lt $s ]; do sleep 2; done
if kill -0 $p 2>/dev/null; then echo "$n lebt nach ${s}s, MB $(($(ps -p $p -o rss=)/1024))"; kill -9 $p; else wait $p; echo "$n TOT nach $((SECONDS-t0))s code $?"; fi
grep -v "^BAU\|^$" werkstatt/altbilder/dauer_$n.txt | sort | uniq -c | sort -rn | grep -i "error\|warn\|at:" | head -8 | cut -c1-220
