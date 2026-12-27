# bessere Fotowahl: freie Sicht auf die Front, richtige Seite
from ids import *
import shapely
from shapely.geometry import Polygon,LineString,Point
from shapely.strtree import STRtree
HL=list(H.values()); PO=[Polygon(h["p"]).buffer(0).buffer(-.4) for h in HL]; TR=STRtree(PO); IX={h["id"]:n for n,h in enumerate(HL)}
CAM={}
for i,qs in G.Z.items():
    for q in qs:
        if os.path.exists(f"sd/{q[1]}.jpg"): CAM.setdefault(q[1],q)

W={}
def frei(i,cx,cz):
    m=G.M[i]; tot=vis=0; seg=[]
    for g in m["seg"]:
        L=math.hypot(g[2]-g[0],g[3]-g[1]); nx,nz=m["nn"][0],m["nn"][2]; dx,dz=(g[2]-g[0])/L,(g[3]-g[1])/L
        n1=(-dz,dx) if (-dz*nx+dx*nz)>0 else (dz,-dx); n=max(2,int(L/2)); 
        for t in range(n):
            s=(t+.5)/n; x,z=g[0]+(g[2]-g[0])*s+n1[0]*.3,g[1]+(g[3]-g[1])*s+n1[1]*.3; w=L/n; tot+=w; vx,vz=cx-x,cz-z; d=math.hypot(vx,vz); c=(vx*n1[0]+vz*n1[1])/max(d,.1)
            if c<.12: continue
            l=LineString([(x,z),(cx,cz)]); 
            if any(l.intersection(PO[j]).length>1.0 for j in TR.query(l)): continue
            vis+=w*min(1,c/.6)
    return vis/tot
if __name__=="__main__":
    for i in ids:
        m=G.M[i]; mx=sum((g[0]+g[2])/2 for g in m["seg"])/len(m["seg"]); mz=sum((g[1]+g[3])/2 for g in m["seg"])/len(m["seg"]); R=[]
        for pid,q in CAM.items():
            d=math.hypot(q[2]-mx,q[3]-mz)
            if d>55+m["LF"]/2: continue
            if q[5]<300:
                br=math.degrees(math.atan2(mx-q[2],-(mz-q[3]))); 
                if abs((br-q[4]+180)%360-180)>q[5]/2: continue
            f=frei(i,q[2],q[3]); ide=max(9,.8*m["LF"]); s=f*math.exp(-abs(math.log(max(d,2)/ide))*.7)
            if f>.15: R.append((round(s,3),round(f,2),round(d),pid,[pid]+q[1:]))
        R.sort(reverse=True); W[i]=[r[4] for r in R[:6]]
        alt=[frei(i,q[2],q[3]) for q in G.Z[i]]
        print(H[i]["a"],i,"LF",m["LF"],"alt",[round(a,2) for a in alt],"neu",[(r[0],r[1],r[2],r[3][:6]) for r in R[:4]])
    json.dump(W,open(G.SP+"ring_b/wahl.json","w"))
