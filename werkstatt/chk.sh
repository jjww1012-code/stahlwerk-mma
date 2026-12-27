# prueft alle Skripte (parallel) auf Fehler
for f in ${@:-scripts/*.gd}; do echo $f; done | xargs -P 3 -I{} sh -c 'o=$(godot --headless --path . --check-only --script {} 2>&1 | grep -A1 -E "SCRIPT ERROR" | grep -vE "^--|Failed to compile depended|Identifier not found: (G|Net|Sfx)$" | sort -u | head -12); [ -n "$o" ] && echo "{}: $o"; true'
