from sicht import *
def free(i,px,pz,nx,nz,d=5):
    l=LineString([(px+nx*.25,pz+nz*.25),(px+nx*d,pz+nz*d)]); return sum(PO[q].intersection(l).length for q in TR.query(l))<.2
def seiten(i):
    p=[tuple(q) for q in H[i]["p"]]; p=p[:-1] if p[0]==p[-1] else p
    if Polygon(p).exterior.is_ccw: p=p[::-1]   # x rechts, z unten(sued)
    E=[]; n=len(p); P=Polygon(p)
    for k in range(n):
        a,b=p[k],p[(k+1)%n]; L=math.hypot(b[0]-a[0],b[1]-a[1])
        if L<.25: continue
        d=((b[0]-a[0])/L,(b[1]-a[1])/L); nn=(-d[1],d[0]); m=((a[0]+b[0])/2,(a[1]+b[1])/2)
        if P.contains(Point(m[0]+nn[0]*.1,m[1]+nn[1]*.1)): nn=(-nn[0],-nn[1])
        fr=sum(free(i,a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,*nn) for t in(.15,.5,.85))
        # links->rechts von der Strasse: d = (nn.z,-nn.x)
        if d[0]*nn[1]-d[1]*nn[0]<0: a,b=b,a
        dc=round(min(math.hypot(c[0]-m[0],c[1]-m[1]) for c in CAM.values()))
        E.append((a,b,round(L,1),round(math.degrees(math.atan2(nn[0],-nn[1]))%360),fr,round(dc)))
    return E
if __name__=="__main__":
    for i in json.load(open(R+"ids.json")):
        m=M[i]; print(f"\n{i} {H[i]['a']} auto LF{m['LF']} H{m['H']} blick{round(math.degrees(math.atan2(m['nn'][0],-m['nn'][2]))%360)}:",end=" ")
        for a,b,L,az,fr,dc in seiten(i):
            if fr>=1 and L>=.8 and dc<60: print(f"[{a[0]:.1f},{a[1]:.1f}>{b[0]:.1f},{b[1]:.1f} L{L} {az}° f{fr} c{dc}]",end=" ")
