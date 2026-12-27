from common import *
from human import NAMES,BM
from scipy.spatial.transform import Rotation as R
C=SP+"/raw/cmu/repo/data/"
def bvh(f):
    L_=open(f).read().split("\n"); J=[];st=[];i=0
    while not L_[i].startswith("MOTION"):
        p=L_[i].split()
        if p:
            if p[0] in("ROOT","JOINT"): J.append(dict(n=p[1],p=st[-1] if st else -1,ch=[])); st.append(len(J)-1)
            elif p[0]=="End": J.append(dict(n="End",p=st[-1],ch=[])); st.append(len(J)-1)
            elif p[0]=="OFFSET": J[st[-1]]["o"]=np.array([float(x) for x in p[1:4]])
            elif p[0]=="CHANNELS": J[st[-1]]["ch"]=p[2:]
            elif p[0]=="}": st.pop()
        i+=1
    ft=float(L_[i+2].split()[-1]); M=np.array([l.split() for l in L_[i+3:] if l.strip()],np.float32)
    return J,ft,M
S={"hips":"Hips","spine":"LowerBack","chest":"Spine1","neck":"Neck","head":"Head"}
for s,l in(("L","Left"),("R","Right")): S.update({f"clav{s}":l+"Shoulder",f"uarm{s}":l+"Arm",f"larm{s}":l+"ForeArm",f"hand{s}":l+"Hand",f"uleg{s}":l+"UpLeg",f"lleg{s}":l+"Leg",f"foot{s}":l+"Foot",f"toe{s}":l+"ToeBase"})
CH={"clav":"uarm","uarm":"larm","larm":"hand","uleg":"lleg","lleg":"foot","foot":"toe"}
B22=[n for n in NAMES if n in S]
_z=np.load(SP+"/raw/mhbase.npz"); JP=dict(zip(NAMES,_z["jp"]))
def mat(a,b):
    a=a/np.linalg.norm(a);b=b/np.linalg.norm(b); return R.align_vectors([b,np.cross(a,b)],[a,np.cross(a,b)])[0] if np.linalg.norm(np.cross(a,b))>1e-5 else R.identity()
def retarget(f,fps=30,a=0,b=None):
    """-> local quats [T,22,4] xyzw, hips pos [T,3] (game units, rel. rest), globals rot, joint pos"""
    J,ft,M=bvh(f); st=max(1,round(1/ft/fps)); M=M[1+int(a/ft):None if b is None else int(b/ft)][::st]; T_=len(M); G=[];k=0;P=[]
    for j in J:
        o=np.broadcast_to(j["o"],(T_,3)); rot=R.identity(T_)
        if j["ch"]:
            c=M[:,k:k+len(j["ch"])]; k+=len(j["ch"])
            pi=[i for i,n in enumerate(j["ch"]) if "pos" in n]; ri=[i for i,n in enumerate(j["ch"]) if "rot" in n]
            if pi: o=c[:,pi]+0
            rot=R.from_euler("".join(j["ch"][i][0] for i in ri),c[:,ri],degrees=True)
        if j["p"]<0: G.append(rot);P.append(o)
        else: G.append(G[j["p"]]*rot); P.append(P[j["p"]]+G[j["p"]].apply(o))
    ix={}
    for i,j in enumerate(J): ix.setdefault(j["n"],i)
    rest=[]; 
    for j in J: rest.append((rest[j["p"]] if j["p"]>=0 else 0)+(j["o"] if j["p"]>=0 else np.zeros(3)))
    g={}
    for n in B22:
        s=ix[S[n]]; q=G[s]; base=n[:-1]
        if n[-1] in "LR" and base in CH:
            c=CH[base]+n[-1]; ds=rest[ix[S[c]]]-rest[s]; dt=JP[c]-JP[n]
            if base=="foot": ds=np.array([0,ds[1],ds[2]]) if abs(ds[2])>.01 else ds; al=R.identity()
            elif base=="clav": al=R.identity()
            else: al=mat(dt,ds)
            q=q*al
        elif n.startswith("hand"): 
            c="larm"+n[-1]; al=mat(JP[n]-JP[c],rest[ix[S[n]]]-rest[ix[S[c]]]); q=q*al
        elif n.startswith("toe"): q=G[ix[S["foot"+n[-1]]]]
        g[n]=q
    loc=np.zeros((T_,len(B22),4),np.float32)
    for i,n in enumerate(B22):
        p=BM[n][1]; loc[:,i]=(g[n] if p is None else g[p].inv()*g[n]).as_quat()
    leg=lambda A,B_,C_:np.linalg.norm(A-B_)+np.linalg.norm(B_-C_)
    sc=leg(JP["ulegL"],JP["llegL"],JP["footL"])/leg(rest[ix["LeftUpLeg"]],rest[ix["LeftLeg"]],rest[ix["LeftFoot"]])
    hp=P[0]*sc
    # fk on target
    pos={}
    for n in B22:
        p=BM[n][1]; pos[n]=hp if p is None else pos[p]+g[p].apply(JP[n]-JP[p])
    fl=np.percentile(np.minimum(pos["toeL"][:,1],pos["toeR"][:,1]),5); d=(-0.8-fl)+0.005  # rest toe height
    for n in pos: pos[n]=pos[n]+np.array([0,d,0])
    return dict(loc=loc,hips=(hp+np.array([0,d,0])-JP["hips"]).astype(np.float32),g=g,pos=pos)
LK=[("hips","spine"),("spine","chest"),("chest","neck"),("neck","head")]+[(a+s,b+s) for s in "LR" for a,b in(("clav","uarm"),("uarm","larm"),("larm","hand"),("uleg","lleg"),("lleg","foot"),("foot","toe"))]+[("chest","clavL"),("chest","clavR"),("hips","ulegL"),("hips","ulegR")]
def sheet(items,out,n=10,w=150,h=190):
    from PIL import Image,ImageDraw
    im=Image.new("RGB",(w*n,h*len(items)),"white"); d=ImageDraw.Draw(im)
    for r,(lab,D_,a,b) in enumerate(items):
        fr=np.linspace(a,b-1,n).astype(int)
        o=D_["pos"]["hips"][fr[0]]; f=D_["g"]["hips"][fr[0]].apply([0,0,1]); th=math.atan2(f[0],f[2])+.6
        for c,k in enumerate(fr):
            q={m:D_["pos"][m][k]-o*np.array([1,0,1]) for m in B22}
            X=lambda p:(c*w+w/2+(p[0]*math.cos(th)-p[2]*math.sin(th))*80, r*h+h-22-(p[1]+.82)*88)
            for a_,b_ in LK: d.line([X(q[a_]),X(q[b_])],fill=(200,30,30) if b_[-1]=="L" else (30,60,200) if b_[-1]=="R" else (0,0,0),width=3)
            x=X(q["head"]); d.ellipse([x[0]-7,x[1]-16,x[0]+7,x[1]+2],outline="black"); d.text((c*w+3,r*h+2),str(k),fill="gray")
        d.text((40,r*h+2),lab,fill="black")
    im.save(out)
