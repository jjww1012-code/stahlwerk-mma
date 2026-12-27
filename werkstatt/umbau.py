B="/PROJEKT/werkstatt/"
p=B+"tools/mont.py"; s=open(p).read()
s=s.replace('sys.argv[3:] or sorted(glob.glob("/PROJEKT/werkstatt/s_*.jpg")','sorted(glob.glob(sys.argv[3]+"/*_*.jpg")'); open(p,"w").write(s)
flt='grep -vE "^ *\\[|leaked|finalize|handle_crash|====|Dumping|Load addr|Engine version|Killed"'
open(B+"p.sh","w").write('''# p.sh stunde ort:.. ...  -> m.jpg ; jeder Lauf bekommt einen neuen Ordner
h=$1; shift; D=$(mktemp -d $SP/lauf.XXXXXX); zsh $SP/g.sh ${T:-90} --path . -- --test=play --out=$D/s --h=$h "$@" 2>&1 | '''+flt+'''; $SP/venv/bin/python $SP/tools/mont.py ${M:-$SP/m.jpg} ${C:-2} $D
''')
open(B+"f.sh","w").write('''# f.sh --test=...  -> m.jpg ; jeder Lauf bekommt einen neuen Ordner
D=$(mktemp -d $SP/lauf.XXXXXX); zsh $SP/g.sh ${T:-80} --path . -- --out=$D/s "$@" 2>&1 | '''+flt+''' | cut -c1-260; $SP/venv/bin/python $SP/tools/mont.py ${M:-$SP/m.jpg} ${C:-3} $D
''')
s=open(B+"g.sh").read(); s=s.replace("L=$(mktemp)","L=$(mktemp $SP/log.XXXXXX)").replace("; rm -f $L",""); open(B+"g.sh","w").write(s)
open(B+"netz.sh","w").write('''export N=70
zsh $SP/g.sh 95 --headless --path . -- --test=net --role=join > $SP/join.txt 2>&1 &
D=$(mktemp -d $SP/lauf.XXXXXX)
zsh $SP/g.sh 95 --path . -- --test=net --role=host --out=$D/n > $SP/host.txt 2>&1
wait
for f in host join; do echo "== $f"; grep -vE "BAU|start |welt da|proc |leaked|handle_crash|====|Dumping|Load addr|Engine version" $SP/$f.txt | cut -c1-220; done
$SP/venv/bin/python $SP/tools/mont.py $SP/m.jpg 3 $D
''')
