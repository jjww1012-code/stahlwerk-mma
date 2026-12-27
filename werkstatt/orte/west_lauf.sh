cd /PROJEKT/werkstatt/orte
F="/PROJEKT/werkstatt/sandkasten/scripts/ort_west.gd"
python3 west_spl.py "$F"
for k in "$@"; do ../venv/bin/python west_test.py $k 2>&1 | tail -6; done
