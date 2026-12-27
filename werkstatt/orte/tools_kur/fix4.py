P="/PROJEKT/werkstatt/sandkasten/scripts/ort_kur.gd"
s=open(P).read()
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a)
    s=s.replace(a,b)
r('b.tri(Vector3(.9, HN, -29.2), Vector3(.9, HN, .4), Vector3(.9, RY - .5, zm)','b.tri(Vector3(.9, HN, -29.75), Vector3(.9, HN, .95), Vector3(.9, RY - .03, zm)')
r('b.tri(Vector3(31, HN, .4), Vector3(31, HN, -29.2), Vector3(31, RY - .5, zm)','b.tri(Vector3(31, HN, .95), Vector3(31, HN, -29.75), Vector3(31, RY - .03, zm)')
r('bx(b, .85, 31.0, HN - .35','bx(b, .85, 31.06, HN - .35')
r('	# Uhrzeiger und Zifferblatt sind Teil des Turms, der Rest ist fertig\n','')
open(P,"w").write(s)
t=open("test_kur.py").read()
t=t.replace('((75,30,40),(20,18,-14))]','((75,30,40),(20,18,-14)),((-40,45,12),(5.4,44,-14.85)),((-16,3,-15),(5,7,-14.85))]')
open("test_kur.py","w").write(t)
