def sub(p,L):
    s=open(p).read()
    for a,b in L:
        assert s.count(a)==1,(p,s.count(a),a[:90]); s=s.replace(a,b)
    open(p,"w").write(s)
sub("scripts/freunde.gd",[
('	var a := Roads.nearest(p, 60.0); if a.is_empty(): return []\n','	var a := Roads.nearest(p, 60.0); if a.is_empty(): a = Roads.nearest(p, 60.0, false)\n	if a.is_empty(): return []\n'),
('	for k in 8:\n','	for k in 26:\n'),
('clampf(a.s + ((i * 7) % 11 - 5) * 2.6 + k * 1.9, 2,','clampf(a.s + ((i * 7) % 11 - 5) * 2.0 + (k + 1) / 2 * 1.5 * (1 if k % 2 else -1), 2,'),
('sg := 1.0 if (p - q[0]).dot(n) >= 0 else -1.0\n','sg := 1.0 if (p - q[0]).dot(n) >= 0 else -1.0; if k > 15: sg = -sg\n'),
('for off in [2.0, 1.5, 2.6]:','for off in ([2.0, 1.5, 2.6] if e.drv else [-.2, .5, 1.2]):'),
])
sub("scripts/street.gd",[('var out := false\n','var out := false\nstatic var test := false   # Testlauf: Maus nicht einfangen\n'),
('and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED','and (test or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)')])
import re
for p in ["test/freunde.gd","test/strasse.gd"]:
    s=open(p).read(); s=s.replace("Input.mouse_mode = Input.MOUSE_MODE_CAPTURED;","Input.mouse_mode = Input.MOUSE_MODE_VISIBLE;"); s=s.replace("	_run()\n","	Street.test = true; DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true); _run()\n",1); open(p,"w").write(s)
