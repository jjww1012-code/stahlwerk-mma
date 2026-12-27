# t.sh szene [args] -> m.jpg
n=$1; shift; rm -f $SP/s_*.jpg(N); zsh $SP/g.sh ${T:-60} --path . test/$n.tscn -- $SP/s "$@" | grep -vE "^ *\[|leaked|finalize|handle_crash|====|Dumping|Load addr|Engine version"; $SP/venv/bin/python $SP/tools/mont.py $SP/m.jpg ${C:-2}
