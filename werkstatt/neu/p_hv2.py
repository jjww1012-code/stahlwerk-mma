import sys; sys.path.insert(0,"w/neu"); from p_sicht import *
def waende(id):
    T=open("wp.txt").read().split("\n"); r=[]; an=False
    for l in T:
        if re.match(r"\d",l): an=l.startswith(str(id))
        elif an:
            m=re.search(r"\[(.*?)\] -> \[(.*?)\] Fuss (\S+) oben (\S+).*L=(\S+) Hoehe=(\S+) (.*)",l)
            if m and "verdeckt" not in m[7]: a=list(map(float,m[1].split(",")));b=list(map(float,m[2].split(","))); t=(*a,*b,max(-.5,float(m[3])),float(m[6]),len(r)); r.append(t+(m[7],))
    s=set(); u=[]
    for t in r:
        if t[:4] not in s: s.add(t[:4]); u.append(t)
    return u
def sicht(id,n=3,maxd=45):   # Panoramen mit freiem Blick auf irgendeine Wand
    k=IX[id]; r={}
    for t in waende(id):
        mx,mz=(t[0]+t[2])/2,(t[1]+t[3])/2; L=math.hypot(t[2]-t[0],t[3]-t[1]); nx,nz=-(t[3]-t[1])/L,(t[2]-t[0])/L
        if L<2: continue
        for i,(x,z,az,f0,_) in cams().items():
            if f0<300: continue
            d=math.hypot(x-mx,z-mz)
            if d>maxd or d<3: continue
            fr=((x-mx)*nx+(z-mz)*nz)/d
            if fr<.15: continue
            l=LineString([(x,z),(mx+nx*.6,mz+nz*.6)])
            if any(P[q].intersects(l) for q in T.query(l) if q!=k and not P[q].contains(Point(x,z))): continue
            r[i]=r.get(i,0)+fr*L/max(8,d)
    return sorted(r,key=lambda q:-r[q])[:n]
if __name__=="__main__":
    n=int(sys.argv[1]); 
    for i in map(int,sys.argv[2:]):
        W=[t[:6]+(t[6],) for t in waende(i)]; S=[voll(q) for q in PV[i]] if i in PV else sicht(i,n); print(i,H[i]["a"],[(s[:4],kipp(s)) for s in S]); 
        for t in waende(i): print("   ",t[6],t[:4],"L%.1f"%math.hypot(t[2]-t[0],t[3]-t[1]),"y",t[4],t[5],t[7])
        o=[haus_ansicht(s,W,0) for s in S]
        if o: b=Image.new("RGB",(sum(q.size[0] for q in o),max(q.size[1] for q in o))); x=0; [b.paste(q,(950*k,0)) for k,q in enumerate(o)]; b.save(f"vp_{i}.jpg",quality=85)
