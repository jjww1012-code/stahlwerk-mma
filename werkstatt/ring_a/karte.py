import sys; from sicht import *
def karte(x0,z0,x1,z1,fn,S=1500):
    z=S/(x1-x0); im=Image.new("RGB",(S,int((z1-z0)*z)),(30,30,34)); D=ImageDraw.Draw(im); X=lambda p:((p[0]-x0)*z,(p[1]-z0)*z); G=set(json.load(open(R+"ids.json")))
    for h in NH:
        c=h["c"]
        if not(x0-30<c[0]<x1+30 and z0-30<c[1]<z1+30): continue
        D.polygon([X(p) for p in h["p"]],fill=(70,90,120) if h["id"] in G else (55,55,55),outline=(200,200,200))
    for h in NH:
        c=X(h["c"]); a=(h["a"] or "").replace("Straße","S").replace("straße","s").split(" "); t=(a[0][:4]+" "+a[-1]) if h["a"] else str(h["id"])[-5:]
        if h["id"] in M and h["id"] in G:
            for g in M[h["id"]]["seg"]: D.line([X(g[:2]),X(g[2:])],fill=(255,60,60),width=4)
            g=M[h["id"]]["seg"][0]; q=X(g[:2]); D.ellipse([q[0]-5,q[1]-5,q[0]+5,q[1]+5],fill=(0,255,0))
        D.text(c,t,fill=(255,255,120) if h["id"] in G else (190,190,190),font=F,anchor="mm")
    for p,(cx,cz,az,f) in CAM.items():
        q=X((cx,cz))
        if 0<q[0]<S and 0<q[1]<im.size[1]: D.ellipse([q[0]-3,q[1]-3,q[0]+3,q[1]+3],fill=(90,200,255) if f>300 else (255,140,255)); D.text((q[0]+4,q[1]-6),p[:4],fill=(120,190,230),font=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",10))
    im.save(R+fn)
karte(*[float(v) for v in sys.argv[1:5]],sys.argv[5])
