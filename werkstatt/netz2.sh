# aus stahlwerk/: wartet hoechstens 40 min, bis das Spiel zu ist, und laesst dann zwei Spiele gegeneinander laufen
export SP="$(cd ../werkstatt && pwd)"; n=0
while pgrep -f "Stahlwerk[^/]*\.app/Contents/MacOS/Stahlwerk" >/dev/null; do sleep 5; n=$((n+1)); [ $n -gt 480 ] && { echo "SPIELT NOCH"; exit 3; }; done
sleep 2; N=90 zsh $SP/g.sh 230 --headless --path . -- --test=live $K --role=join > $SP/join.txt 2>&1 &
N=90 zsh $SP/g.sh 230 --path . --resolution 900x640 -- --test=live $K --role=host --out=$SP/s > $SP/host.txt 2>&1; wait
echo "== HOST"; cut -c1-260 $SP/host.txt | grep -v "^BAU"; echo "== JOIN"; cut -c1-260 $SP/join.txt | grep -v "^BAU"
