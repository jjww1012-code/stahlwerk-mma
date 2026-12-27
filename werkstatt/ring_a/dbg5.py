exec(open("/PROJEKT/werkstatt/ring_a/pruef.py").read().split("import sicht")[0])
x0,z0,x1,z1=[float(v) for v in os.environ["B"].split(",")]; Zs=14; from PIL import ImageDraw
im=Image.new("RGB",(int((x1-x0)*Zs),int((z1-z0)*Zs)),(20,20,24)); D_=ImageDraw.Draw(im); X=lambda x,z:((x-x0)*Zs,(z-z0)*Zs)
for h in HL:
    p=h["p"]; c=PO[IX[h["id"]]].centroid
    if x0-20<c.x<x1+20 and z0-20<c.y<z1+20: D_.polygon([X(*q) for q in p],fill=(50,60,80)); D_.text(X(c.x,c.y),(h.get("a") or "")[-14:]+" "+str(h["id"])[-5:],fill=(255,255,120))
for a in range(int(x0//CS),int(x1//CS)+1):
    for b in range(int(z0//CS),int(z1//CS)+1):
        k=kachel(a,b)
        if not(k and k.ok): continue
        for t in k.i:
            n=k.n[t[0]]
            if abs(n[1])>.3 or k.c[t[0],3]>=200: continue
            q=k.v[t]; j=np.argsort(q[:,0]*n[2]-q[:,2]*n[0]); p,r=q[j[0]],q[j[-1]]
            if x0<p[0]<x1 and z0<p[2]<z1: h_=q[:,1].max()-q[:,1].min(); D_.line([X(p[0],p[2]),X(r[0],r[2])],fill=(255,90,90) if h_>6 else (230,170,60),width=2)
im.save(SP+"/ring_a/mesh.png"); print(im.size)
