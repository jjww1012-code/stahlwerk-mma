# f.sh test=fight-args
mkdir -p "$SP/altbilder"; mv -f "$SP"/s_*.jpg(N) "$SP/altbilder/" 2>/dev/null; zsh "$SP"/g.sh ${T:-80} --path . -- --out="$SP"/s "$@" 2>&1 | grep -vE "^ *\[|leaked|finalize|handle_crash|====|Dumping|Load addr|Engine version|Killed" | cut -c1-260; "$SP"/venv/bin/python "$SP"/tools/mont.py "$SP"/m.jpg ${C:-3}
