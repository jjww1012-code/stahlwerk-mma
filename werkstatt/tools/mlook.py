from mocap import *
import sys
out=[]
def ext(D,s): 
    p=D["pos"]; v=p["hand"+s]-p["uarm"+s]; return np.linalg.norm(v,axis=1)/(np.linalg.norm(JP["uarmL"]-JP["larmL"])+np.linalg.norm(JP["larmL"]-JP["handL"])),v
for c in sys.argv[2:]:
    s=c.split("_")[0]; f=f"{C}{int(s):03d}/{c}.bvh"; D=retarget(f); p=D["pos"]; n=len(p["hips"]); print(c,n,"frames")
    for sd in "LR":
        e,v=ext(D,sd); sp=np.linalg.norm(np.gradient(p["hand"+sd]-p["chest"],axis=0),axis=1)*30
        for k in range(6,n-6):
            if e[k]>.8 and e[k]==e[k-5:k+6].max() and sp[k-6:k+1].max()>4.2: 
                fw=D["g"]["hips"][k].apply([0,0,1]); d=v[k]/np.linalg.norm(v[k]); print(f"  punch {sd} f{k} ext{e[k]:.2f} v{sp[k-6:k+1].max():.1f} up{d[1]:.2f} fwd{d@fw:.2f}")
        fh=p["foot"+sd][:,1]+.745
        for k in range(8,n-8):
            if fh[k]>.55 and fh[k]==fh[k-7:k+8].max(): print(f"  KICK {sd} f{k} h{fh[k]:.2f}")
    out.append((c,D,0,n))
sheet(out,sys.argv[1],12)
