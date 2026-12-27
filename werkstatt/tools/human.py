# MakeHuman (CC0) -> compact runtime data for Godot
from common import *
import re,glob,shutil
from PIL import Image
D=SP+"/raw/mh/repo/makehuman/data/"; A=SP+"/raw/mh/assets/"
def obj(path):
    v=[];vt=[];f=[];g=None;G=[]
    for l in open(path,encoding="utf8",errors="ignore"):
        p=l.split()
        if not p: continue
        if p[0]=="v": v.append([float(x) for x in p[1:4]])
        elif p[0]=="vt": vt.append([float(x) for x in p[1:3]])
        elif p[0]=="g": g=p[1]
        elif p[0]=="f":
            c=[q.split("/") for q in p[1:]]; f.append(([int(q[0])-1 for q in c],[int(q[1])-1 if len(q)>1 and q[1] else 0 for q in c])); G.append(g)
    return np.array(v),np.array(vt if vt else [[0,0]]),f,G
BM={ # game bone: (head joint, parent, [source bones])
"hips":("spine05____head",None,["root","spine05","pelvis.L","pelvis.R"]),
"spine":("spine04____head","hips",["spine04","spine03"]),
"chest":("spine02____head","spine",["spine02","spine01","breast.L","breast.R"]),
"neck":("neck01____head","chest",["neck01","neck02","neck03"]),
"head":("head____head","neck",["head"])}
for s in "LR":
    BM.update({f"clav{s}":(f"clavicle.{s}____head","chest",[f"clavicle.{s}",f"shoulder01.{s}"]),f"uarm{s}":(f"upperarm01.{s}____head",f"clav{s}",[f"upperarm01.{s}",f"upperarm02.{s}"]),
     f"larm{s}":(f"lowerarm01.{s}____head",f"uarm{s}",[f"lowerarm01.{s}",f"lowerarm02.{s}"]),f"hand{s}":(f"wrist.{s}____head",f"larm{s}",[f"wrist.{s}"]+[f"metacarpal{i}.{s}" for i in range(1,5)])})
    for i in range(1,6):
        for j in range(1,4): BM[f"f{i}{j}{s}"]=(f"finger{i}-{j}.{s}____head",f"f{i}{j-1}{s}" if j>1 else f"hand{s}",[f"finger{i}-{j}.{s}"])
    BM.update({f"uleg{s}":(f"upperleg01.{s}____head","hips",[f"upperleg01.{s}",f"upperleg02.{s}"]),f"lleg{s}":(f"lowerleg01.{s}____head",f"uleg{s}",[f"lowerleg01.{s}",f"lowerleg02.{s}"]),
     f"foot{s}":(f"foot.{s}____head",f"lleg{s}",[f"foot.{s}"]),f"toe{s}":(f"toe3-1.{s}____head",f"foot{s}",[f"toe{i}-{j}.{s}" for i in range(1,6) for j in range(1,4)])})
NAMES=list(BM)
def base():
    V,VT,F,G=obj(D+"3dobjs/base.obj"); V=V*0.1
    rig=json.load(open(D+"rigs/default.mhskel")); W=json.load(open(D+"rigs/default_weights.mhw"))["weights"]
    src={b:i for i,n in enumerate(NAMES) for b in BM[n][2]}
    par={b:x["parent"] for b,x in rig["bones"].items()}
    w=np.zeros((len(V),len(NAMES)))
    for b,l in W.items():
        c=b
        while c not in src: c=par[c]
        for i,x in l: w[int(i),src[c]]+=x
    return V,VT,F,G,rig,w
def top4(w):
    ix=np.argsort(-w,1)[:,:4]; ww=np.take_along_axis(w,ix,1); s=ww.sum(1,keepdims=True); s[s==0]=1; return ix.astype(np.int32),(ww/s).astype(np.float32)
def tris(F,sel):
    """render verts (vi,ti) unique, tri idx (godot cw)"""
    m={};rv=[];I=[]
    for k in sel:
        vi,ti=F[k]; q=[]
        for a,b in zip(vi,ti):
            if (a,b) not in m: m[(a,b)]=len(rv); rv.append((a,b))
            q.append(m[(a,b)])
        for j in range(1,len(q)-1): I+= [q[0],q[j+1],q[j]]
    return np.array(rv,np.int32),np.array(I,np.int32)
def rdtarget(f):
    a=[l.split() for l in open(f,encoding="utf8",errors="ignore") if l.strip() and l[0] not in '#"']; a=np.array([[float(x) for x in l[:4]] for l in a if len(l)>=4]).reshape(-1,4)
    return a[:,0].astype(np.int32),(a[:,1:]*0.1).astype(np.float32)
def mhclo(path,nbase):
    r=dict(v=[],off=[],obj=None,sc={},dele=[],z=0); mode=None
    for l in open(path,encoding="utf8",errors="ignore"):
        p=l.split()
        if not p or p[0]=="#": continue
        k=p[0]
        if k=="obj_file": r["obj"]=p[1]
        elif k in("x_scale","y_scale","z_scale"): r["sc"][k[0]]=(int(p[1]),int(p[2]),float(p[3])*.1)
        elif k=="z_depth": r["z"]=int(p[1])
        elif k in("verts","weights","delete_verts","material","name","uuid","max_pole","tag","basemesh") : mode=k if k in("verts","delete_verts") else None; 
        elif mode=="verts" and re.match(r"^-?\d",k):
            if len(p)==1: r["v"].append((int(p[0]),0,0,1,0,0)); r["off"].append((0,0,0))
            else: r["v"].append((int(p[0]),int(p[1]),int(p[2]),float(p[3]),float(p[4]),float(p[5]))); r["off"].append(tuple(float(x) for x in p[6:9]) if len(p)>=9 else (0,0,0))
        elif mode=="delete_verts" and k[0].isdigit():
            q=l.replace("-"," - ").split(); i=0
            while i<len(q):
                if i+2<len(q) and q[i+1]=="-": r["dele"]+=range(int(q[i]),int(q[i+2])+1); i+=3
                else: r["dele"].append(int(q[i])); i+=1
    return r
if __name__=="__main__":
    out=OUT+"/data/human"; os.makedirs(out,exist_ok=True); os.makedirs(out+"/tex",exist_ok=True)
    V,VT,F,G,rig,w=base(); bi,bw=top4(w)
    body=[k for k,g in enumerate(G) if g=="body"]; rv,I=tris(F,body)
    tights=[k for k,g in enumerate(G) if g=="helper-tights"]; print("body faces",len(body),"rv",len(rv),"groups",sorted(set(g for g in G if not g.startswith("joint"))))
    uv=VT[rv[:,1]].copy(); uv[:,1]=1-uv[:,1]
    J=np.full((len(NAMES),8),-1,np.int32)
    for i,n in enumerate(NAMES): q=rig["joints"][BM[n][0]]; J[i,:len(q[:8])]=q[:8]
    tips={"head":"head____tail","handL":"wrist.L____tail","handR":"wrist.R____tail","toeL":"toe3-1.L____tail","toeR":"toe3-1.R____tail"}
    jp=np.array([V[[k for k in j if k>=0]].mean(0) for j in J]); 
    for n,p in zip(NAMES,jp): 
        if n[0]!="f" or n.startswith("foot"): print(n,p.round(3))
    print("height",V[[i for k in body for i in F[k][0]]][:,1].min(),V[[i for k in body for i in F[k][0]]][:,1].max())
    secs=dict(v=V.astype(np.float32),rv=rv[:,0],uv=uv.astype(np.float32),i=I,j=J,bi=bi,bw=bw)
    pack(out+"/base.bin",dict(bones=NAMES,par=[NAMES.index(BM[n][1]) if BM[n][1] else -1 for n in NAMES]),secs)
    np.savez(SP+"/raw/mhbase.npz",V=V,rv=rv,I=I,jp=jp,bi=bi,bw=bw,uv=uv)
    pickle.dump((F,G,VT),open(SP+"/raw/mhf.pkl","wb"))
    # targets
    T={}
    def add(n,f): 
        T[n]=rdtarget(D+"targets/"+f+".target")
    M="macrodetails/"
    for e in("african","asian","caucasian"):
        for s in("male","female"):
            for a in("young","old"): add(f"eth/{e}-{s}-{a}",f"{M}{e}-{s}-{a}")
    for s in("male","female"):
        for a in("young","old"):
            for m in("min","average","max"):
                for x in("min","average","max"):
                    if s=="female" and (a=="old" or "max"==m): continue
                    add(f"mac/{s}-{a}-{m}-{x}",f"{M}universal-{s}-{a}-{m}muscle-{x}weight")
                    if a=="young":
                        for h in("min","max"): add(f"hgt/{s}-{m}-{x}-{h}",f"{M}height/{s}-{a}-{m}muscle-{x}weight-{h}height")
    for d in("head","forehead","eyebrows","eyes","nose","mouth","chin","cheek","ears","neck","torso","stomach","hip","pelvis","buttocks","armslegs"):
        for f in sorted(glob.glob(D+f"targets/{d}/*.target")): n=os.path.basename(f)[:-7]; T[f"{d}/{n}"]=rdtarget(f)
    for f in sorted(glob.glob(D+"targets/bodyshapes/*man*.target")): T["shape/"+os.path.basename(f)[21:-7]]=rdtarget(f)
    print("expr",os.listdir(D+"targets/expression/units")[:4]); 
    ex=D+"targets/expression/units/caucasian/"
    for f in sorted(glob.glob(ex+"*.target")): T["ex/"+os.path.basename(f)[:-7]]=rdtarget(f)
    # merge L/R pairs into symmetric targets
    for n in [k for k in T if "/l-" in k]:
        r=n.replace("/l-","/r-")
        if r in T: a,b=T.pop(n),T.pop(r); T[n.replace("/l-","/")]=(np.r_[a[0],b[0]],np.r_[a[1],b[1]])
    o=0;idx={};ii=[];dd=[]
    for n,(a,b) in T.items(): idx[n]=[o,len(a)]; o+=len(a); ii.append(a); dd.append(b)
    pack(out+"/targets.bin",dict(t=idx),dict(i=np.concatenate(ii),d=np.concatenate(dd))); print("targets",len(T),o,os.path.getsize(out+"/targets.bin")>>10,"KB")
    print([k for k in T if k.split("/")[0] in("nose","mouth","neck","torso","stomach","pelvis","cheek","ex")])
    # clothes/hair/eyes...
    R={}
    L_=[("hair/"+h,h) for h in sorted(os.listdir(A+"hair"))]+[("clothes/"+c,c) for c in sorted(os.listdir(A+"clothes"))]+[("eyes/high-poly","eyes"),("eyebrows/eyebrow001","brow1"),("eyebrows/eyebrow006","brow6"),("eyebrows/eyebrow010","brow10"),("eyelashes/eyelashes01","lash"),("teeth/teeth_base","teeth"),("proxymeshes/male1591","low_m"),("proxymeshes/female1605","low_f")]
    for p,n in L_:
        fs=glob.glob(A+p+"/*.mhclo")+glob.glob(A+p+"/*.proxy")
        if not fs: print("no mhclo",p); continue
        c=mhclo(fs[0],len(V)); o=[x for x in glob.glob(A+p+"/*.obj")]
        op=A+p+"/"+(c["obj"] or os.path.basename(o[0])); 
        if not os.path.exists(op): op=o[0]
        v,vt,f,g=obj(op); rv2,I2=tris(f,range(len(f))); u=vt[rv2[:,1]].copy(); u[:,1]=1-u[:,1]
        cv=c["v"]
        if len(cv)!=len(v): print("MISMATCH",n,len(cv),len(v)); continue
        ref=np.array([x[:3] for x in cv],np.int32); wt=np.array([x[3:] for x in cv],np.float32); off=np.array(c["off"],np.float32)
        if len(c["sc"])==3: s=[(V[a,q]-V[b,q]) and abs(V[a,q]-V[b,q])/d for q,(a,b,d) in zip(range(3),[c["sc"][k] for k in "xyz"])]; 
        else: s=[.1,.1,.1]
        # weights
        ww=np.zeros((len(v),len(NAMES)))
        for k in range(3): ww+=w[ref[:,k]]*np.clip(wt[:,k:k+1],0,None)
        b2,w2=top4(ww); 
        im=[x for x in glob.glob(A+p+"/*.png")+glob.glob(A+p+"/*.jpg") if "normal" not in x.lower() and "_ao" not in x.lower() and "spec" not in x.lower()]
        mh=glob.glob(A+p+"/*.mhmat"); tx=None
        if mh:
            for l in open(mh[0],errors="ignore"):
                q=l.split()
                if q and q[0]=="diffuseTexture": tx=os.path.join(os.path.dirname(mh[0]),q[1])
        tx=tx if tx and os.path.exists(tx) else (im[0] if im else None)
        tn=None
        if tx and not n.startswith("low"):
            q=Image.open(tx); al=q.mode in("RGBA","LA","P"); q=q.convert("RGBA" if al else "RGB"); q.thumbnail((1024,1024)); tn=n+".webp"; q.save(out+"/tex/"+tn,quality=88)
        pack(f"{out}/a_{n}.bin",dict(sc=[float(x) for x in s],tex=tn,scr=[c["sc"].get(k) for k in "xyz"]),dict(rf=ref,wt=wt,of=off,rv=rv2[:,0],uv=u.astype(np.float32),i=I2,bi=b2,bw=w2,dl=np.array(sorted(set(c["dele"])),np.int32)))
        R[n]=(len(v),len(I2)//3,len(c["dele"]),tn)
    print(R)
    for s in glob.glob(A+"skins/*"):
        for x in glob.glob(s+"/*.png"):
            n=os.path.basename(s)
            if "female" in n and "young" not in n: continue
            if "special" in n or "toon" in n: continue
            q=Image.open(x).convert("RGB"); print(n,q.size); q.thumbnail((2048,2048)); q.save(f"{out}/tex/skin_{n}.webp",quality=88)
    for x in glob.glob(A+"eyes/materials/*.png"): q=Image.open(x).convert("RGB"); q.thumbnail((512,512)); q.save(out+"/tex/eye_"+os.path.basename(x)[:-4]+".webp",quality=90)
    print(os.listdir(out+"/tex"))
