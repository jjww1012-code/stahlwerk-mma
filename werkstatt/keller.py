# Altes Stahlwerk: Gym in den Keller, Eingang in der Gasse neben Lange Strasse 27 (liest immer die Sicherung, darum wiederholbar)
import json,sys,numpy as np; sys.path.insert(0,"tools")
from bruecken import pack as rd; from common import pack as wr
from geh import H
D="../stahlwerk/data/bb/"; A="alt2/keller_alt/"
O=np.array([11.04,-353.2]); ex=np.array([-.9298,.3683]); n=np.array([-.3683,-.9298]); Y=159.56; T=5.1; h=3.45
o=O+6.65*ex-7.1*n
F=[round(H(*(o+n*a-ex*b))-(Y-T+h),2) for b in np.arange(0,-16.6,-1.5) for a in np.arange(-11.7,5.5,1.9)]; print("Decke unter Gelaende min",min(F))
S=json.load(open(A+"sites.json"))
for s in S["sites"]:
    if s["n"]=="gym": s.update(o=[float(o[0]),Y-T,float(o[1])],d=[-float(ex[0]),-float(ex[1])],h=h,op=[])
S["sites"].append(dict(n="gymtor",o=[float(O[0]),Y,float(O[1])],d=[float(n[0]),float(n[1])],box=[-2.7,3.3,1.7],h=2.5,op=[[-1.4,1.15,0,2.2],[-.99,2.14,-.1,3.25]],t=T))
json.dump(S,open(D+"sites.json","w"))
# Hauswaende: alte Tuer und altes Fenster vorne zu, neue Tuer in der Seitenwand
m,g=rd(A+"m_0_-1.bin"); 
V={k:np.frombuffer(g(k),dt).reshape(-1,c).copy() for k,dt,c in(("bv","f4",3),("bn","f4",3),("bu","f4",2),("bw","f4",2),("bc","u1",4))}; I=np.frombuffer(g("bi"),"i4").reshape(-1,3).copy()
v=V["bv"]; go=np.array([17.75,-347.7]); gd=np.array([.9592290114147735,-.2826299765775672]); gx=np.array([gd[1],-gd[0]])
def fuell(sel,quads,welt):
    ix=np.unique(I[sel]); P=np.c_[v[ix],np.ones(len(ix))]; fit={k:np.linalg.lstsq(P,V[k][ix],rcond=None)[0] for k in("bu","bw")}; neu=[]
    nn=V["bn"][ix[0]]; col=V["bc"][ix[0]]
    for a0,a1,y0,y1 in quads:
        p=np.array([welt(a0,y0),welt(a1,y0),welt(a1,y1),welt(a0,y1)],"f4"); b=len(V["bv"]); q=np.c_[p,np.ones(4)]
        V["bv"]=np.r_[V["bv"],p]; V["bn"]=np.r_[V["bn"],np.repeat(nn[None],4,0)]; V["bc"]=np.r_[V["bc"],np.repeat(col[None],4,0)]
        for k in("bu","bw"): V[k]=np.r_[V[k],(q@fit[k]).astype("f4")]
        t=np.array([[0,1,2],[0,2,3]]); 
        r0=v0=v[I[sel][0]]; ref=np.cross(r0[1]-r0[0],r0[2]-r0[0]); c=np.cross(p[1]-p[0],p[2]-p[0]); t=t if ref@c>0 else t[:,::-1]
        neu.append(t+b)
    return np.concatenate(neu)
def lokal(o_,e,f): q=v[I]; r=q[:,:,[0,2]]-o_; return r@e,q[:,:,1],r@f
a,y,b=lokal(go,gx,gd); vorn=(np.abs(b)<.12).all(1)&(a.min(1)>-6.1)&(a.max(1)<6.1); vorn&=np.ptp(a,axis=1)>.3
f1=fuell(vorn,[(2.6,4.5,159.62,162.12),(-4.8,1.6,160.12,162.62)],lambda s,yy:[go[0]+gx[0]*s,yy,go[1]+gx[1]*s])
a,y,b=lokal(O,ex,n); seit=(np.abs(b)<.35).all(1)&(a.min(1)>-3.6)&(a.max(1)<6.3)&(np.ptp(a,axis=1)>2)&(np.ptp(y,axis=1)>8); print("vorn",vorn.sum(),"Seite",seit.sum())
i=np.unique(I[seit]); aa=(v[i][:,[0,2]]-O)@ex; bb=(v[i][:,[0,2]]-O)@n; k=np.polyfit(aa,bb,1); a0,a1=aa.min(),aa.max(); y0,y1=v[i][:,1].min(),v[i][:,1].max(); print("Wand",a0,a1,y0,y1,"Versatz",k)
w=lambda s,yy:[O[0]+ex[0]*s+n[0]*np.polyval(k,s),yy,O[1]+ex[1]*s+n[1]*np.polyval(k,s)]
f2=fuell(seit,[(a0,-1.975,y0,y1),(-.825,a1,y0,y1),(-1.975,-.825,Y+2.2,y1),(-1.975,-.825,y0,Y)],w)
I=np.r_[I[~seit],f1,f2].astype("i4"); wr(D+"m_0_-1.bin",{k:q for k,q in m.items() if k!="_s"},{"h":np.frombuffer(g("h"),"u1"),"lc":np.frombuffer(g("lc"),"u1"),**V,"bi":I}); print("Dreiecke",len(I))
# Hauswaende im Nachbarstueck, die bis unter die Kellerdecke reichen, oben abschneiden (nach haus.py erneut laufen lassen)
hs=[q for q in S["sites"] if q["n"]=="gym"][0]; ho=np.array(hs["o"]); hd=np.array(hs["d"]); hu=np.array([hd[1],-hd[0]])
for f,vk in(("m_-1_-1","bv"),("h_-1_-1","hv")):
    m,g=rd(D+f+".bin"); v=np.frombuffer(g(vk),"f4").reshape(-1,3).copy(); r=v[:,[0,2]]-ho[[0,2]]; a=r@hu; b=r@hd
    q=(a>-12)&(a<5.6)&(b<.4)&(b>-16.6)&(v[:,1]<Y-T+h+.02); v[q,1]=Y-T+h+.02; print(f,"angehoben",q.sum())
    if q.any(): wr(D+f+".bin",{k:x for k,x in m.items() if k!="_s"},{k:(v if k==vk else np.frombuffer(g(k),"u1")) for k in m["_s"]})
