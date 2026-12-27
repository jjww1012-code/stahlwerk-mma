godot --headless --path . --import > /dev/null 2>&1 & p=$!; for i in {1..80}; do sleep .5; kill -0 $p 2>/dev/null || break; done; kill $p 2>/dev/null; true
