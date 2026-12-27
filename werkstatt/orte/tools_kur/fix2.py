P="/PROJEKT/werkstatt/sandkasten/scripts/ort_kur.gd"
s=open(P).read()
def r(a,b,n=1):
    global s
    assert s.count(a)>=1,a
    s=s.replace(a,b)
r('bx(b, -15.85, 15.85, -4, 10, -34, bz - .5, WH','bx(b, -15.85, 15.85, -4, 10, -25, bz - .28, WH')
r('10, 10.95, -34, -.05','10, 10.95, -25, -.05'); r('q + .06, -34.05, 0, CO','q + .06, -25.05, 0, CO')
r('corn(b, -15.9, 15.9, -34, -.05','corn(b, -15.9, 15.9, -25, -.05'); r('hip(b, -17.7, 17.7, -35.8, 1.75, y, 6.3','hip(b, -17.7, 17.7, -26.8, 1.75, y, 5.8')
r('-4, 8.6, -52.2, -34, WH','-4, 8.6, -52.2, -25, WH'); r('hip(b, -16.4, 16.4, -53, -30, 8.6, 3.2','hip(b, -16.4, 16.4, -53, -20, 8.6, 3.6')
r('zz - .6, -4.7, yy, 3.9','zz - .6, -4.95, yy, 3.9')
r('	for i in 28:\n','	for i in 20:\n'); r('	for i in 45:\n','	for i in 33:\n')
r('b.torus(Vector3(0, 0, .02), .2, .035, CO, 12, "std", Basis(Vector3.RIGHT, PI * .5))','b.lathe(Vector3(0, 0, .01), [Vector2(.25, 0), Vector2(.21, .04), Vector2(.15, .02)], CO, 10, "std", Basis(Vector3.RIGHT, PI * .5))')
r('		b.torus(Vector3(0, 4.42, 0) + d * .42, .13, .014, IR, 10, "metal", Basis(Vector3(d.x, 0, d.z), Vector3(-d.z, 0, d.x), Vector3.UP))\n','')
r('	kwing(b, t, -69.15','	var tw := t * Transform3D(Basis(), Vector3(0, -.65, 0))\n	kwing(b, tw, -69.15'); r('	kwing(b, t, 27.7','	kwing(b, tw, 27.7')
r('bx(b, -15.9, 15.9, -3, -.55, 1.3, 3.9,','bx(b, -15.9, 15.9, -3, -.95, 1.3, 3.9,')
r('-.6, .28, 1.5, 2.3, Color(.12','-1.0, .05, 1.5, 2.2, Color(.12')
r('	for i in 150:','	for i in 104:'); r('-.42 if front else .2, r','-.88 if front else .0, r')
r('	for i in 5:\n		var a := TAU * i / 5.0\n		b.ball','	for i in 3:\n		var a := TAU * i / 3.0\n		b.ball')
r('	for i in 170:','	for i in 130:')
open(P,"w").write(s)
