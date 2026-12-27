#!/bin/zsh
# i_bild.sh skript id,id,...  : Skript laufen lassen, Haus bauen, Pruefbild
B="${0:A:h}/.."; cd "$B/neu" && RING=m ../venv/bin/python $1 && cd "$B/sandkasten" && ../venv/bin/python ../haus.py --bild $2 2>&1 | tail -4
