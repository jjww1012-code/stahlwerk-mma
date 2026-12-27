import re
p="scripts/ort_leo.gd"; s=open(p).read()
def r(a,b,c=1):
    global s
    assert s.count(a)>=1,(a[:80],s.count(a)); s=s.replace(a,b)
r('const GL_SH := "shader_type','const GL_SH := """shader_type'); r('const PV_SH := "shader_type','const PV_SH := """shader_type')
s=re.sub(r'^\}"$','}"""',s,flags=re.M)
r('void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nfloat h2','void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; TANGENT = vec3(1.0, 0.0, 0.0); BINORMAL = vec3(0.0, 0.0, 1.0); }\nfloat h2')
r('					if Geometry2D.is_polygon_clockwise(q) and q.size() < 3: continue\n','					if q.size() < 3: continue\n')
# Uhr an Luisenstr. 1
i=s.index('	# grosse Wanduhr'); j=s.index('	var k := MB.new(); k.xf = U # Kollision')
s=s[:i]+s[j:]
s=s.replace('# ---- Belag\n','''# ---- Belag
''')
r('	# Fahnenmasten an der Luisenstrasse','''	# grosse zweiseitige Wanduhr an der Ecke Luisenstrasse 1
	var uh := MB.new(); var uy := hy(126.0, -178.0) + 4.7; uh.rod(Vector3(125.2, uy, -177.9), Vector3(126.35, uy, -178.35), .04, IRON, 6, "metal")
	for s2 in 2:
		uh.xf = Transform3D(Basis(Vector3.UP, PI * s2), Vector3(126.75, uy, -178.4))
		if s2 == 0: uh.lathe(Vector3.ZERO, [Vector2(0, -.12), Vector2(.52, -.12), Vector2(.56, 0), Vector2(.52, .12), Vector2(0, .12)], IRON, 20, "metal", Basis(Vector3.RIGHT, PI / 2))
		uh.lathe(Vector3(0, 0, .125), [Vector2(.48, 0), Vector2(0, .004)], Color(.95, .94, .88), 20, "std", Basis(Vector3.RIGHT, PI / 2)); uh.box(Vector3(-.10, .06, .14), Vector3(.26, .05, .01), BLK); uh.box(Vector3(0, .19, .14), Vector3(.04, .38, .01), BLK)
		for i in 12: var a := TAU * i / 12; uh.box(Vector3(cos(a) * .41, sin(a) * .41, .14), Vector3(.045, .045, .01), BLK, "std", "b")
	_add(n, uh, 160.0, false)
	# Fahnenmasten an der Luisenstrasse''')
# Liegen mehrzeilig
i=s.index('		for i in 4: var p: Vector2 = Q[i]; var e: Vector2 = Q[i + 1]; for sl in 3'); j=s.index('\n',i)
s=s[:i]+'''		for i in 4:
			var p: Vector2 = Q[i]; var e: Vector2 = Q[i + 1]; var an := (e - p).angle(); var hx := h.xf
			for sl in 3: var m := p.lerp(e, (sl + .5) / 3.0); h.xf = hx * Transform3D(Basis(Vector3.BACK, an), Vector3(m.x, m.y, 0)); h.box(Vector3.ZERO, Vector3(p.distance_to(e) / 3.0 - .02, .04, 1.05), hz, "wood")
			h.xf = hx'''+s[j:]
# Treppe ohne Kollision
r('	b.xf = Transform3D(); var a0 := Vector2(151.9','	b.xf = Transform3D(); var tr := MB.new(); var a0 := Vector2(151.9')
r('b.xf = Transform3D(Basis(Vector3(s.x, 0, s.y), Vector3.UP, Vector3(-d.x, 0, -d.y)), Vector3(p.x, y, p.y)); b.box(Vector3(0, -.3, 0)','tr.xf = Transform3D(Basis(Vector3(s.x, 0, s.y), Vector3.UP, Vector3(-d.x, 0, -d.y)), Vector3(p.x, y, p.y)); tr.box(Vector3(0, -.3, 0)')
r('	b.xf = Transform3D(); var wl :=','	_add(n, tr, 300.0); var wl :=')
open(p,"w").write(s)
