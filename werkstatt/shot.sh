cd "/PROJEKT/werkstatt/sandkasten"; rm -f $SP/s_*.jpg; zsh $SP/g.sh ${T:-60} --path . test/shot.tscn -- $SP/s "$@" | grep -vE "^\[|leaked|finalize|handle_crash|====|Dumping|Load addr|Engine version"
