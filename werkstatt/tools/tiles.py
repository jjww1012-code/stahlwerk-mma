# usage: tiles.py {lod2|dgm} outdir  -- streams tiles, writes compact files, resumable
import sys,os,io,zipfile,pickle,math,time,urllib.request
import numpy as np
from concurrent.futures import ProcessPoolExecutor,as_completed
E0,N0=444000,5401000; CX,CY,R=444131,5401122,15000
def tiles():
    L=[]
    for e in range(427,463,2):
        for n in range(5384,5420,2):
            x0,y0=e*1000,n*1000
            dx=max(x0-CX,0,CX-x0-2000); dy=max(y0-CY,0,CY-y0-2000)
            if math.hypot(dx,dy)<R: L.append((math.hypot(x0+1000-CX,y0+1000-CY),e,n))
    return [(e,n) for _,e,n in sorted(L)]
def get(u):
    for a in range(4):
        try: return urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":"map-builder/1.0"}),timeout=120).read()
        except urllib.error.HTTPError as x:
            if x.code==404: return None
            time.sleep(3*(a+1))
        except Exception: time.sleep(3*(a+1))
    raise RuntimeError(u)
def dgm(e,n,out):
    f=f"{out}/{e}_{n}.npy"
    if os.path.exists(f) or os.path.exists(f+".none"): return "skip"
    d=get(f"https://opengeodata.lgl-bw.de/data/dgm/dgm1_32_{e}_{n}_2_bw.zip")
    if d is None: open(f+".none","w").close(); return "none"
    g=np.full((2000,2000),np.nan,np.float32)
    z=zipfile.ZipFile(io.BytesIO(d))
    for nm in z.namelist():
        if not nm.endswith(".xyz"): continue
        a=np.fromstring(z.read(nm).decode("ascii"),sep=" ",dtype=np.float64).reshape(-1,3)
        i=np.floor(a[:,0]-e*1000).astype(int); j=np.floor(a[:,1]-n*1000).astype(int)
        ok=(i>=0)&(i<2000)&(j>=0)&(j<2000); g[j[ok],i[ok]]=a[ok,2]
    with np.errstate(all="ignore"):
        h=np.nanmean(g.reshape(1000,2,1000,2).transpose(0,2,1,3).reshape(1000,1000,4),axis=2)
    np.save(f,np.where(np.isnan(h),0,np.clip((h+50)*40,1,65535)).astype(np.uint16)); return "ok"
def lod2(e,n,out):
    import xml.etree.ElementTree as ET
    f=f"{out}/{e}_{n}.pkl"
    if os.path.exists(f): return "skip"
    d=get(f"https://opengeodata.lgl-bw.de/data/lod2/LoD2_32_{e}_{n}_2_bw.zip")
    B=[]
    if d:
        z=zipfile.ZipFile(io.BytesIO(d)); g="{http://www.opengis.net/gml}"; b="{http://www.opengis.net/citygml/building/1.0}"; xa="{urn:oasis:names:tc:ciq:xsdschema:xAL:2.0}"
        for nm in z.namelist():
            if not nm.endswith(".gml"): continue
            cur=None; root=None
            for ev,el in ET.iterparse(z.open(nm),("start","end")):
                if root is None: root=el
                t=el.tag
                if ev=="start":
                    if t in(b+"Building",b+"BuildingPart"):
                        p=cur; cur={"id":el.get(g+"id"),"w":[],"r":[],"f":None,"rt":None,"h":None,"st":None,"nr":None,"name":None,"p":p}
                    continue
                if cur is None: continue
                if t in(b+"WallSurface",b+"RoofSurface"):
                    k="w" if t[-11:-7]=="Wall" else "r"
                    for pg in el.iter(g+"Polygon"):
                        rings=[]
                        for pl in pg.iter(g+"posList"):
                            v=np.array(pl.text.split(),np.float64).reshape(-1,3); v[:,0]-=E0; v[:,1]-=N0; rings.append(v.astype(np.float32))
                        if rings: cur[k].append(rings)
                    el.clear()
                elif t==b+"function": cur["f"]=el.text
                elif t==b+"roofType": cur["rt"]=el.text
                elif t==b+"measuredHeight": cur["h"]=float(el.text)
                elif t==xa+"ThoroughfareName": cur["st"]=el.text
                elif t==xa+"ThoroughfareNumber": cur["nr"]=el.text
                elif t==g+"name": cur["name"]=el.text
                elif t in(b+"Building",b+"BuildingPart"):
                    c=cur; cur=c.pop("p")
                    if cur is not None:
                        for k in("f","st","nr","name"): c[k]=c[k] or cur[k]
                    if c["w"] or c["r"]: B.append(c)
                    if cur is None: root.clear()
    pickle.dump(B,open(f,"wb"),4); return f"ok {len(B)}"
if __name__=="__main__":
    k,out=sys.argv[1:3]; fn={"dgm":dgm,"lod2":lod2}[k]; T=tiles(); print(k,len(T),"tiles",flush=True); t0=time.time()
    with ProcessPoolExecutor(3) as ex:
        F={ex.submit(fn,e,n,out):(e,n) for e,n in T}
        for i,x in enumerate(as_completed(F)):
            try: r=x.result()
            except Exception as err: r="FAIL "+repr(err)[:120]
            if i%10==0 or "FAIL" in r: print(i,F[x],r,int(time.time()-t0),"s",flush=True)
    print("done",int(time.time()-t0),flush=True)
