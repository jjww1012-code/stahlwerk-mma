import sys,glob,json,struct,csv,zipfile,io,collections,heapq,time,datetime
sys.path.insert(0,"/PROJEKT/werkstatt/tools")
from common import *
from compression import zstd
t0=time.time(); G="data/bb/"; DAY="20270119"
def rd(f):
    b=open(f,"rb").read(); n=struct.unpack("<I",b[:4])[0]; r=zstd.decompress(b[4:]); L_=struct.unpack("<I",r[:4])[0]; return json.loads(r[4:4+L_])
ways={}
for f in glob.glob(G+"n_*.bin"):
    for w in rd(f)["g"]: ways.setdefault((w["i"],w["a"],w["b"],len(w["n"])),w)
print("wege",len(ways),time.time()-t0)
CL={"motorway":0,"motorway_link":0,"trunk":0,"trunk_link":0,"primary":1,"primary_link":1,"secondary":1,"secondary_link":1,"tertiary":2,"tertiary_link":2}
P=[];I_=[0];C=[]; 
idx={}; XY=[]; adj=collections.defaultdict(list); par=[]
DRV={"motorway","motorway_link","trunk","trunk_link","primary","primary_link","secondary","secondary_link","tertiary","tertiary_link","unclassified","residential","living_street","service","busway","bus_guideway","road","pedestrian"}
def nid(k,x,z,y):
    if k not in idx: idx[k]=len(XY); XY.append((x,z,y))
    return idx[k]
for w in ways.values():
    p=np.array(w["p"]).reshape(-1,3); h=w["h"]
    if h in DRV and h not in("service","pedestrian"): P+=p[:,[0,2]].tolist(); I_.append(len(P)); C.append(CL.get(h,3))
    if h not in DRV or (h=="pedestrian" and not w.get("pv")): continue
    nn=w["n"]; ids=[nid(n,*p[i][[0,2,1]]) for i,n in enumerate(nn)]
    cost=1.0 if w.get("pv") else {"service":2.2,"residential":1.25,"living_street":1.6,"unclassified":1.1,"motorway":1.5}.get(h,1.0)
    for i in range(len(ids)-1):
        a,b=ids[i],ids[i+1]; L0=np.hypot(p[i+1][0]-p[i][0],p[i+1][2]-p[i][2]); k=max(1,int(L0//12)); ch=[a]
        for j in range(1,k):
            q=p[i]+(p[i+1]-p[i])*j/k; XY.append((q[0],q[2],q[1])); ch.append(len(XY)-1)
        ch.append(b)
        for u,v in zip(ch,ch[1:]):
            d=max(.1,L0/k)*cost
            if w["o"]!=-1: adj[u].append((v,d))
            if w["o"] in(0,-1): adj[v].append((u,d))
            elif w.get("pv") is None or not w.get("pv"): adj[v].append((u,d*9+30))
            else: adj[v].append((u,d*1.6))
XY=np.array(XY); print("knoten",len(XY),time.time()-t0)
from scipy.spatial import cKDTree
use=np.array(sorted(adj)); tree=cKDTree(XY[use][:,:2])
z=zipfile.ZipFile(SP+"/raw/gtfs/kvv.zip"); R=lambda n:csv.DictReader(io.TextIOWrapper(z.open(n),"utf-8-sig"))
svc={r["service_id"] for r in R("calendar.txt") if r["tuesday"]=="1" and r["start_date"]<=DAY<=r["end_date"]}
for r in R("calendar_dates.txt"):
    if r["date"]==DAY: (svc.add if r["exception_type"]=="1" else svc.discard)(r["service_id"])
rt={r["route_id"]:r["route_short_name"] for r in R("routes.txt") if r["route_type"] in("3","700","715") and not r["route_short_name"].startswith(("SEV","ALT"))}
st={}
for r in R("stops.txt"):
    q=ll(float(r["stop_lon"]),float(r["stop_lat"])); st[r["stop_id"]]=(r["stop_name"],float(q[0]),float(q[1]))
inn={k for k,v in st.items() if np.hypot(v[1],v[2])<14700}
tr={r["trip_id"]:(rt[r["route_id"]],r["trip_headsign"]) for r in R("trips.txt") if r["route_id"] in rt and r["service_id"] in svc}
print("fahrten am Tag",len(tr),"halte",len(inn),time.time()-t0)
S=collections.defaultdict(list)
f=io.TextIOWrapper(z.open("stop_times.txt"),"utf-8-sig"); f.readline()
for l in f:
    a=l.split('","',5); t=a[0][1:]
    if t in tr and a[3] in inn: S[t].append((int(a[4]),a[1],a[2],a[3]))
sec=lambda s:sum(int(x)*m for x,m in zip(s.split(":"),(3600,60,1)))
pat={}; trips=[]
for t,v in S.items():
    if len(v)<3: continue
    v.sort(); key=tuple(q[3] for q in v); pid=pat.setdefault((key,tr[t][0]),len(pat)); b=sec(v[0][2]); trips.append((pid,b,[sec(q[1])-b for q in v],[sec(q[2])-b for q in v],tr[t][1],tr[t][0]))
print("muster",len(pat),"fahrten",len(trips),time.time()-t0)
def dij(src,dst):
    # A*
    ds=XY[list(dst)][:,:2]; H=lambda n:np.hypot(ds[:,0]-XY[n][0],ds[:,1]-XY[n][1]).min()
    D_={s:c for s,c in src.items()}; pr={}; Q=[(c+H(s),s) for s,c in src.items()]; heapq.heapify(Q); done=set(); n0=0
    best=None
    while Q:
        f_,u=heapq.heappop(Q)
        if u in done: continue
        done.add(u); n0+=1
        if u in dst: best=u; break
        if n0>60000: break
        for v,c in adj[u]:
            c+=D_[u]
            if c<D_.get(v,1e18): D_[v]=c; pr[v]=u; heapq.heappush(Q,(c+H(v),v))
    if best is None: return None
    o=[best]
    while o[-1] in pr: o.append(pr[o[-1]])
    return o[::-1]
cache={}; bad=0; snap={}
def sn(s):
    if s not in snap: d,i=tree.query(st[s][1:3],k=10); snap[s]={int(use[j]):float(e)*4 for e,j in zip(d,i) if e<max(28,d[0]+6)}
    return snap[s]
pts=[];pi=[0];sd=[];si=[0];meta=[]
for (key,line),pid in sorted(pat.items(),key=lambda q:q[1]):
    path=[];dist=[]
    cur=None
    for a,b in zip(key,key[1:]):
        k=(a,b,cur)
        if k not in cache:
            src=sn(a) if cur is None else {cur:0.}; cache[k]=dij(src,sn(b))
        r=cache[k]
        if r is None:
            bad+=1; A=[min(sn(a),key=sn(a).get) if cur is None else cur, min(sn(b),key=sn(b).get)]; r=A
        if not path: path=[r[0]]; dist=[0]
        path+=r[1:]; dist.append(len(path)-1); cur=r[-1]
    q=XY[path]; cum=np.r_[0,np.cumsum(np.hypot(*np.diff(q[:,:2],axis=0).T))]; pts+=[(x,y,z_) for x,z_,y in q]; pi.append(len(pts)); sd+=[float(cum[i]) for i in dist]; si.append(len(sd)); meta.append(dict(l=line,s=[st[s][0] for s in key]))
print("wege fehlend",bad,"punkte",len(pts),time.time()-t0)
trips.sort(key=lambda t:t[1]); toff=[];tt=[];to=[0]
for t in trips: tt+=t[2]; tt+=t[3]; to.append(len(tt))
heads=sorted({t[4] for t in trips}); hi={h:i for i,h in enumerate(heads)}
pack(G+"bus.bin",dict(pat=meta,heads=heads,day=DAY),dict(p=np.array(pts,np.float32),pi=np.array(pi,np.int32),sd=np.array(sd,np.float32),si=np.array(si,np.int32),tp=np.array([t[0] for t in trips],np.int32),tb=np.array([t[1] for t in trips],np.int32),th=np.array([hi[t[4]] for t in trips],np.int32),tt=np.array(tt,np.int32),to=np.array(to,np.int32)))
pack(G+"roads.bin",{},dict(p=np.array(P,np.float32),i=np.array(I_,np.int32),c=np.array(C,np.uint8)))
A=[t for t in trips if any("Augustaplatz" in s for s in meta[t[0]]["s"])]; print("ueber Augustaplatz",len(A),collections.Counter(t[5] for t in A).most_common(12)); print("aktiv 12:00",sum(t[1]<=43200<=t[1]+t[2][-1] for t in trips),"linien",len({t[5] for t in trips}),time.time()-t0)
