#!/bin/zsh
cd "$W"; WAENDE=1 $P $D/haus_w.py --bild \$1 $D/pruef | grep Wand
