B="$SP/neu/e_bild"; p(){ "$SP/venv/bin/python" "$SP/neu/e_p.py" "$B/$1.jpg" "${@:2}"; }; e(){ "$SP/venv/bin/python" "$SP/neu/e_ent.py" "$B/$1.jpg" "${@:2}"; }; o(){ "$SP/venv/bin/python" "$SP/neu/e_sicht.py" orte "$@"; }; pr(){ bash "$SP/neu/e_pruef.sh" "$1"; }; b(){ RING=e "$SP/venv/bin/python" "$SP/neu/$1.py"; }
se(){ "$SP/venv/bin/python" "$SP/neu/e_seite.py" "$@"; }
