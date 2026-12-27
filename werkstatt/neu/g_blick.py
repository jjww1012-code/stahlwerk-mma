# g_blick.py name  foto:mitte:half:pit[:id] ...   freie Ausschnitte (mit Umriss von id)
import sys; from g_schau import *
def mach(name,L,cols=2,w=900,h=720):
    im=Image.new("RGB",(cols*w,((len(L)+cols-1)//cols)*(h+25))); D=ImageDraw.Draw(im)
    for k,a in enumerate(L):
        q=a.split(":"); f=[i for i in F if i.startswith(q[0])][0]; mi,ha,pi=map(float,q[1:4]); a_,pr=blick(f,mi,ha,pi,w,h); p=F[f][0]
        for i in q[4:]:
            P=H[int(i)]["p"]; P=P[0] if isinstance(P[0][0],list) else P; HH=M[i]["H"]; DD=ImageDraw.Draw(a_); c=[(pr(x-p[0],z-p[1],-KH),pr(x-p[0],z-p[1],HH-KH)) for x,z in P]
            for n in range(len(c)):
                u,v=c[n]; r=c[(n+1)%len(c)][1]
                if u and v: DD.line([u,v],fill=(255,0,220))
                if v and r: DD.line([v,r],fill=(255,0,220))
        im.paste(a_,(k%cols*w,k//cols*(h+25)+25)); D.text((k%cols*w+4,k//cols*(h+25)+3),a+f"  ({p[0]:.0f},{p[1]:.0f})",fill=(255,220,90),font=FT)
    im.save(Q+f"pruef/g_schau/{name}.jpg",quality=88)
if __name__=="__main__": mach(sys.argv[1],sys.argv[2:])
