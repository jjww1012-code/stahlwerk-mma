# p.sh stunde ort:.. ...  -> m.jpg
h=$1; shift; mkdir -p "$SP/altbilder"; mv -f "$SP"/s_*.jpg(N) "$SP/altbilder/" 2>/dev/null; zsh "$SP"/g.sh ${T:-90} --path . -- --test=play --out="$SP"/s --h=$h "$@" 2>&1 | grep -vE "^ *\[|leaked|finalize|handle_crash|====|Dumping|Load addr|Engine version|Killed"; "$SP"/venv/bin/python "$SP"/tools/mont.py "$SP"/m.jpg ${C:-2}
