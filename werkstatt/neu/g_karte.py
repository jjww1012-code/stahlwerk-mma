# g_karte.py x0 x1 z0 z1 name : Karte mit Haus-ids, Fotostandorten und Blickrichtung
import sys,json; sys.path.insert(0,__file__.rsplit("/",1)[0]); from g_schau import *
import glob
x0,x1,z0,z1=[float(v) for v in sys.argv[1:5]]; s=1700/max(x1-x0,z1-z0); im=Image.new("RGB",(int((x1-x0)*s),int((z1-z0)*s)),(245,245,240)); D=ImageDraw.Draw(im); L=set(json.load(open(Q+"liste_g.json"))); f=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",15)
fe=set()
for g in glob.glob(S+"orte/fass_*.json"):
    try: fe|={x["id"] for x in json.load(open(g))}
    except Exception: pass
for h in HL:
    P=h["p"][0] if isinstance(h["p"][0][0],list) else h["p"]
    if not(x0-30<h["c"][0]<x1+30 and z0-30<h["c"][1]<z1+30): continue
    D.polygon([((x-x0)*s,(z-z0)*s) for x,z in P],fill=(255,190,120) if h["id"] in L else (190,215,190) if h["id"] in fe else (215,215,215),outline=(60,60,60)); D.text(((h["c"][0]-x0)*s-35,(h["c"][1]-z0)*s-14),f"{h['id']}\n{(h['a'] or '')[-18:]}",fill=(0,0,0),font=f)
for i,(p,az,fov,t) in F.items():
    if not(x0<p[0]<x1 and z0<p[1]<z1): continue
    X,Y=(p[0]-x0)*s,(p[1]-z0)*s; a=math.radians(az); D.ellipse([X-4,Y-4,X+4,Y+4],fill=(200,0,0) if fov>300 else (0,0,220)); D.line([X,Y,X+22*math.sin(a),Y-22*math.cos(a)],fill=(200,0,0),width=2); D.text((X+5,Y-7),i[:4],fill=(180,0,0),font=f)
im.save(Q+f"pruef/g_schau/karte_{sys.argv[5]}.jpg",quality=85)
