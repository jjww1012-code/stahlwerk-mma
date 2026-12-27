# alle Netzwaende rund um ein Haus, mit zugeordnetem Haus
import sys; sys.argv=[sys.argv[0]]+sys.argv[1:]
from front import *
def umg(i,r=3):
    P=PO[IX[i]]; print(i,H[i]["a"],"Zentrum",[round(v,1) for v in P.centroid.coords[0]],"Kacheln",orte(dict(id=i)))
    for o in orte(dict(id=i)):
        k=kachel(*o)
        if not (k and k.ok): continue
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; D={}
        for t in np.where((abs(m[:,0]-P.centroid.x)<30)&(abs(m[:,2]-P.centroid.y)<30)&(abs(N[:,1])<.2))[0]:
            if P.distance(Point(m[t,0],m[t,2]))>r: continue
            a=k.i[t][0]; nn=N[t]; d=np.array([nn[2],0,-nn[0]]); og=k.v[a]-d*k.u[a,0]; w=float(k.w[a,0]); e=og+d*w; q=m[t]-nn*.45; ow=[HL[j]["id"] for j in TR.query(Point(q[0],q[2])) if PO[j].contains(Point(q[0],q[2]))]
            D[(round(og[0],1),round(og[2],1),round(e[0],1),round(e[2],1),round(float(nn[0]),2),round(float(nn[2]),2))]=(round(w,1),round(float(k.w[a,1]),1),ow,int(k.c[a,3]))
        print(" Kachel",o); [print("  ",a,b) for a,b in sorted(D.items(),key=lambda v:-v[1][0]) if b[0]>2.5]
if __name__=="__main__":
    for a in sys.argv[1:]: umg(int(a))
