#!/bin/zsh
# Vorschau mit eigener Fotowahl und groesster Kachel (gleicher Bau-Code wie haus.py)
SP=/PROJEKT/werkstatt
$SP/venv/bin/python $SP/ring_b/mach.py || exit 1
python3 $SP/ring_b/flick.py || exit 1
cd "/PROJEKT/werkstatt/sandkasten"
$SP/venv/bin/python $SP/ring_b/haus_b.py --bild $1 $SP/ring_b/pruef
