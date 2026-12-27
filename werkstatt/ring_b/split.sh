#!/bin/zsh
SP=/PROJEKT/werkstatt
cd "/PROJEKT/werkstatt/sandkasten"
$SP/venv/bin/python $SP/ring_b/_splitter.py --bild $1 $SP/ring_b/pruef/_w | sort -u | grep SPLI | cut -c1-260
