# Windows-Paket: $1 = Ordner mit der entpackten Godot-exe, NAME = Paketname
set -e
W="$(dirname "$PWD")"; A="$W/${NAME:-Stahlwerk_Windows}"; T=$(mktemp -d "$SP"/win.XXXXXX)
[ -e "$A" ] && { echo "gibt es schon: $A"; exit 1; }
mkdir "$A"; godot --headless --path . --export-pack WinPack "$A/Stahlwerk.pck" > $T/log 2>&1 || true
grep -E "ERROR" $T/log | head -5 || true
cp "$1"/Godot_v4.7.2-stable_win64.exe "$A/Stahlwerk.exe"
printf 'STAHLWERK\r\n\r\n1. Den ganzen Ordner entpacken (Rechtsklick, Alle extrahieren).\r\n2. Stahlwerk.exe starten. Stahlwerk.pck muss im gleichen Ordner liegen.\r\n3. Meldet Windows einen unbekannten Herausgeber: Weitere Informationen, Trotzdem ausfuehren.\r\n\r\nMultiplayer: Menue, Multiplayer, Raum-Code eingeben. Alle brauchen die gleiche Spielversion.\r\nBraucht Windows 10 oder neuer und eine Grafikkarte mit Vulkan.\r\n' > "$A/LIES_MICH.txt"
cd "$W"; ditto -c -k --zlibCompressionLevel 1 --keepParent "$A" "$A.zip"; unzip -tq "$A.zip"; ls -la "$A" "$A.zip"
