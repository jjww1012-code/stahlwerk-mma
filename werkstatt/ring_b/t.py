from front import *
i=264674728; P=PO[IX[i]]; print(P.wkt)
for i2 in (264674731,): print(PO[IX[i2]].wkt)
for e in (.45,.9,1.4,2,2.8,3.5):
    x=(246.1+235.8)/2+.26*e; z=(-327.5-324.7)/2+.97*e
    print(e,P.contains(Point(x,z)),P.distance(Point(x,z)),[(HL[j]["id"],HL[j]["a"]) for j in TR.query(Point(x,z).buffer(.1))])
from ids import ids
print(len(ids),type(ids[0]))
