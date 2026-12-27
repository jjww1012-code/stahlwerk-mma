export SSL_CERT_FILE=$SSL_CERT_FILE GAME="/PROJEKT/stahlwerk"
while pgrep -f "tools/tiles.py dgm" >/dev/null; do sleep 2; done
tail -1 raw/dgm.log; grep FAIL raw/dgm.log
./venv/bin/python tools/height.py && ./venv/bin/python tools/bake.py prep && ./venv/bin/python tools/bake.py chunks -3 3 -4 3
