#!/bin/zsh
SP=/PROJEKT/werkstatt; D=$SP/orte/d_arbeit; P=$SP/venv/bin/python
cp $SP/orte/fass_st_d.json $D/sicher.json; $P $D/pk.py "$1" "$2" >/dev/null; echo "== $1"; WMIN=.5 $D/w.sh $1 2>&1 | grep -v File
cp $D/sicher.json $SP/orte/fass_st_d.json
