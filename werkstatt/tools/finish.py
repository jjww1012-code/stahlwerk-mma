# far.bin, over.webp, portals.json
from common import *
from PIL import Image
from scipy.ndimage import gaussian_filter
d=OUT+"/data/bb"
H=np.load(SP+"/raw/H4b.npy",mmap_mode="r"); h=np.array(H[::4,::4]); pack(d+"/far.bin",{},{"h":gaussian_filter(h,1.2)[::4,::4].astype(np.float32)-2.5})
if os.path.exists(SP+"/raw/ov.npy"): Image.fromarray(np.load(SP+"/raw/ov.npy")).resize((3072,3072),Image.LANCZOS).save(d+"/over.webp",quality=86)
W=pickle.load(open(SP+"/raw/ways0.pkl","rb")); 
cnt={}
for w in W:
    if w["lay"]==-1 and w["k"]=="r":
        for n in(w["n"][0],w["n"][-1]): cnt[n]=cnt.get(n,0)+1
P=[]
from bake import samp
for w in W:
    if w["lay"]==-1 and w["k"]=="r":
        g=w["g"]; L_=np.hypot(*np.diff(g,axis=0).T).sum()
        if L_<60: continue
        for e in(0,-1):
            if cnt[w["n"][e]]>1: continue
            q=g if e==0 else g[::-1]; v=q[1]-q[0]; 
            if np.hypot(*v)<4 and len(q)>2: v=q[2]-q[0]
            v/=np.hypot(*v); y=float(samp(H,q[0])); P.append([round(float(q[0][0]),2),round(y,2),round(float(q[0][1]),2),round(float(v[0]),4),round(float(v[1]),4),round(float(w["hw"]),2)]); print(w["name"],P[-1],int(L_))
json.dump(P,open(d+"/portals.json","w"))
