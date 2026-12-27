# i_karte.py name id id ..: Lageplan je Haus (alle Nachbarn mit Hausnummer, Fotostandorte mit Blickrichtung)
from i_schau import *
ids=[int(a) for a in sys.argv[2:]]; w=600; o=Image.new("RGB",(w*3,w*((len(ids)+2)//3)),(235,235,230)); D=ImageDraw.Draw(o); f1=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",13)
for k,i in enumerate(ids):
    cx,cz=H[i]["c"]; r=32; s=w/2/r; ox,oy=k%3*w,k//3*w; t=Image.new("RGB",(w,w),(235,235,230)); d=ImageDraw.Draw(t); X=lambda q:((q[0]-cx)*s+w/2,(q[1]-cz)*s+w/2)
    for h in HL:
        if math.dist(h["c"],(cx,cz))<55: d.polygon([X(q) for q in poly(h["id"]).exterior.coords],fill=(250,170,120) if h["id"]==i else (200,200,195),outline=(80,80,80)); d.text(X(h["c"]),((h["a"] or "-").replace("straße","").replace("Straße",""))+("*" if str(h["id"]) in M else ""),fill=(0,0,0),font=f1,anchor="mm")
    for g in M[str(i)]["seg"]: d.line([X(g[:2]),X(g[2:])],fill=(220,0,0),width=4)
    for f,(p,az) in F.items():
        if abs(p[0]-cx)<r and abs(p[1]-cz)<r: a,b=X(p); d.ellipse([a-4,b-4,a+4,b+4],fill=(0,80,220)); d.text((a+5,b-6),f[:5],fill=(0,60,200),font=f1)
    d.text((5,5),f"{i} {H[i]['a']}  LF{M[str(i)]['LF']} H{M[str(i)]['H']}  Raster 64 m",fill=(200,0,0),font=FT); o.paste(t,(ox,oy))
o.save(Q+f"pruef/g_schau/{sys.argv[1]}.jpg",quality=85)
