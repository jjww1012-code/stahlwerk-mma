from sicht import *
# karte.py id radius
H=json.load(open(S+"orte/haeuser_weit.json")); ids=set(json.load(open(S+"ring_c/ids.json")))
def karte(i,r,k0=None,W=620):
    h0=next(h for h in H if h["id"]==i); cx,cz=h0["c"]; z=W/2/r; o=Image.new("RGB",(W,W),(30,30,30)); D=ImageDraw.Draw(o); T=lambda x,y:((x-cx)*z+W/2,(y-cz)*z+W/2)
    for h in H:
        if abs(h["c"][0]-cx)>r+30 or abs(h["c"][1]-cz)>r+30: continue
        D.polygon([T(*p) for p in h["p"]],fill=(150,60,60) if h["id"]==i else (70,90,120) if h["id"] in ids else (60,60,60),outline=(200,200,200))
    for h in H:
        if abs(h["c"][0]-cx)>r or abs(h["c"][1]-cz)>r: continue
        a=(h["a"] or "?"); D.text(T(*h["c"]),a.split(" ")[0][:5]+a.split(" ")[-1]+"\n"+str(h["id"])[-4:],fill=(255,255,120),font=g.F,anchor="mm")
    for h in [i]:
        for k,q in enumerate(g.Z.get(h,[])[:3]):
            x,y=T(q[2],q[3]); D.ellipse([x-4,y-4,x+4,y+4],fill=(0,255,0)); D.text((x+5,y),f"k{k}",fill=(0,255,0),font=g.F)
        for s in g.M[h]["seg"]: D.line([T(s[0],s[1]),T(s[2],s[3])],fill=(255,0,0),width=4)
    return o
if __name__=="__main__":
    A=[a.split(":") for a in sys.argv[1:]]; o=Image.new("RGB",(len(A)*625,620)); [o.paste(karte(int(a[0]),float(a[1])),(j*625,0)) for j,a in enumerate(A)]; o.save(S+"ring_c/m.jpg",quality=88)
