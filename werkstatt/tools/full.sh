cd $SP; export GAME="$G" NP=3
./venv/bin/python tools/bake.py areas && ./venv/bin/python tools/bake.py chunks -3 3 -4 3 && ./venv/bin/python tools/finish.py && echo CENTER && ./venv/bin/python tools/bake.py chunks -30 30 -30 30 && ./venv/bin/python tools/finish.py && echo ALLES
