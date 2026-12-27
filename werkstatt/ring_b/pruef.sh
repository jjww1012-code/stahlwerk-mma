#!/bin/zsh
SP=/PROJEKT/werkstatt
$SP/venv/bin/python $SP/ring_b/mach.py || exit 1
cd "/PROJEKT/werkstatt/sandkasten"
$SP/venv/bin/python $SP/haus.py --bild $1 $SP/ring_b/pruef
