# i_auf.py name  "foto:mitte:half:pit|x1,y1,X1,Y1;x2,y2,X2,Y2;x3..;x4..|x0,x1,y0,y1" ... : Wand aus 4 Punkten (Bildpunkt im 900x730-Ausschnitt -> Meter) entzerren, mit Raster
from k_schau import *
def auf(a,px=0):
    A,Pk,R=a.split("|"); q=A.split(":"); f=[i for i in F if i.startswith(q[0])][0]; im,_=blick(f,*map(float,q[1:4]),1800,1460); P=[list(map(float,p.split(","))) for p in Pk.split(";")]; x0,x1,y0,y1=map(float,R.split(",")); px=px or min(62,880/(x1-x0),720/(y1-y0))
    M_=[];b=[]
    for u,v,X,Y in P: u*=2;v*=2; M_+=[[X,Y,1,0,0,0,-u*X,-u*Y],[0,0,0,X,Y,1,-v*X,-v*Y]]; b+=[u,v]
    h=np.append(np.linalg.solve(np.array(M_),np.array(b)),1).reshape(3,3); W,H_=int((x1-x0)*px),int((y1-y0)*px); X,Y=np.meshgrid(np.linspace(x0,x1,W),np.linspace(y1,y0,H_)); o=h@np.stack([X.ravel(),Y.ravel(),np.ones(X.size)]); s=o[2]; u,v=o[0]/s,o[1]/s; g=np.asarray(im); ok=(u>=0)&(u<1799)&(v>=0)&(v<1459); z=np.zeros((X.size,3),np.uint8); z[ok]=g[v[ok].astype(int),u[ok].astype(int)]; B=Image.fromarray(z.reshape(H_,W,3)); D=ImageDraw.Draw(B,"RGBA")
    for k in range(math.ceil(x0),int(x1)+1): D.line([((k-x0)*px,0),((k-x0)*px,H_)],fill=(255,255,0,90)); D.text(((k-x0)*px+2,H_-17),str(k),fill=(255,255,0),font=FT,stroke_width=2,stroke_fill=(0,0,0))
    for k in range(math.ceil(y0),int(y1)+1): D.line([(0,(y1-k)*px),(W,(y1-k)*px)],fill=(0,255,255,90)); D.text((2,(y1-k)*px-17),str(k),fill=(0,255,255),font=FT,stroke_width=2,stroke_fill=(0,0,0))
    return B
if __name__=="__main__":
    B=[auf(a) for a in sys.argv[2:]]; w,h=max(b.size[0] for b in B)+8,max(b.size[1] for b in B)+8; o=Image.new("RGB",(2*w if len(B)>1 else w,((len(B)+1)//2)*h)); [o.paste(b,(k%2*w,k//2*h)) for k,b in enumerate(B)]; o.save(Q+f"pruef/g_schau/{sys.argv[1]}.jpg",quality=86)
