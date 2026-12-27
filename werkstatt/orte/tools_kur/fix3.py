P="/PROJEKT/werkstatt/sandkasten/scripts/ort_kur.gd"
s=open(P).read()
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a)
    s=s.replace(a,b)
r('	bx(b, 0, l, 3.02, 3.1, -.2, .1, WH, "plaster", "b")\n','	bx(b, 0, l, 3.02, 3.1, -.2, .1, WH, "plaster", "b")\n	bx(b, 0, l, 3.6, 4.12, -.3, 0, CO, "plaster", "b")\n	for x: float in [.0, l - .1]: bx(b, x, x + .1, -1.6, 3.6, -1.1, 0, CO, "plaster", "td")\n')
r('bx(b, dx - .72, dx - .52, .2, 3.08, -.3, .02,','bx(b, dx - .73, dx - .53, .2, 3.08, -.3, .045,')
r('bc.lerp(Color(.9, .8, .6), .45), "emit"','bc.lerp(Color(.9, .8, .6), .5).darkened(.38), "emit"')
open(P,"w").write(s)
