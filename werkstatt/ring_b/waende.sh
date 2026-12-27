#!/bin/zsh
SP=/PROJEKT/werkstatt
cd "/PROJEKT/werkstatt/sandkasten"
for i in $*; do echo $i; WAENDE=1 $SP/venv/bin/python $SP/haus.py --bild $i $SP/ring_b/pruef/_w | grep Wand; done
