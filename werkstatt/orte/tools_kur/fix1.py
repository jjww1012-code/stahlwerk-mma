import re
P="/PROJEKT/werkstatt/sandkasten/scripts/ort_kur.gd"
s=open(P).read()
s=re.sub(r"\bOK\b","OT",s)
s=s.replace("var e := Node3D.new()","var lab := Node3D.new()").replace("e.transform = t\n","lab.transform = t\n").replace("n.add_child(e)","n.add_child(lab)").replace("Sites.sign_(e,","Sites.sign_(lab,")
a=s.index("	var sp := y + h - w * .95\n"); b=s.index("	for s: float in [-1.0, 1.0]: b.box(Vector3(x + s * (hw + .15), (y + sp) * .5, z + .06)")
new='''	var sp := y + h - w * .866
	var K := 5
	b.quad(Vector3(x - hw, y, z + .03), Vector3(x + hw, y, z + .03), Vector3(x + hw, sp, z + .03), Vector3(x - hw, sp, z + .03), glass, gm)
	for k in K:
		var a0 := PI - PI / 3.0 * k / K
		var a1 := PI - PI / 3.0 * (k + 1) / K
		var p := Vector2(hw + w * cos(a0), sp + w * sin(a0))
		var q := Vector2(minf(0.0, hw + w * cos(a1)), sp + w * sin(a1))
		var po := Vector2(minf(0.0, hw + (w + .3) * cos(a0)), sp + (w + .3) * sin(a0))
		var qo := Vector2(minf(0.0, hw + (w + .3) * cos(a1)), sp + (w + .3) * sin(a1))
		if k == K - 1: qo = Vector2(0, sp + sqrt((w + .3) * (w + .3) - hw * hw))
		b.quad(Vector3(x + p.x, p.y, z + .03), Vector3(x - p.x, p.y, z + .03), Vector3(x - q.x, q.y, z + .03), Vector3(x + q.x, q.y, z + .03), glass, gm)
		var zz := z + .12
		var d := Vector3(0, 0, .1)
		# rechts und links je ein Rahmenstueck
		b.quad(Vector3(x - p.x, p.y, zz), Vector3(x - po.x, po.y, zz), Vector3(x - qo.x, qo.y, zz), Vector3(x - q.x, q.y, zz), RO, "std")
		b.quad(Vector3(x + po.x, po.y, zz), Vector3(x + p.x, p.y, zz), Vector3(x + q.x, q.y, zz), Vector3(x + qo.x, qo.y, zz), RO, "std")
		b.quad(Vector3(x - p.x, p.y, zz) - d, Vector3(x - p.x, p.y, zz), Vector3(x - q.x, q.y, zz), Vector3(x - q.x, q.y, zz) - d, RO.darkened(.2), "std")
		b.quad(Vector3(x + p.x, p.y, zz), Vector3(x + p.x, p.y, zz) - d, Vector3(x + q.x, q.y, zz) - d, Vector3(x + q.x, q.y, zz), RO.darkened(.2), "std")
'''
s=s[:a]+new+s[b:]
open(P,"w").write(s)
