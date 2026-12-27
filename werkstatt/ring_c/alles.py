from sicht import *
import re,sys
H={h["id"]:h for h in json.load(open(S+"orte/haeuser_weit.json"))}
di=lambda i:math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+122)
ids=[i for i in g.Z if i in g.M and i in H and 300<=di(i)<480 and os.path.exists(f"sd/{g.Z[i][0][1]}.jpg")]; ids.sort(key=lambda i:((H[i]["a"] or "~").rsplit(" ",1)[0],di(i)))
print(len(ids),ids[:4]); json.dump(ids,open(S+"ring_c/ids.json","w"))
for n in range(0,len(ids),3):
    o=Image.new("RGB",(1900,1420),(20,20,20)); D=ImageDraw.Draw(o)
    for j,i in enumerate(ids[n:n+3]):
        x=j*634; ks=sorted([k for k in range(len(g.Z[i])) if os.path.exists(f"sd/{g.Z[i][k][1]}.jpg")],key=lambda k:-g.KAL.get(f"{i}_{k}",[0]*4)[3]); m=g.M[i]
        for r,k in enumerate(ks[:2]): 
            try:o.paste(sicht(i,k),(x,22+r*472))
            except Exception as e: print(i,e)
        L0=m["LF"];HH=m["H"]
        im,q=g.ortho(i,ks[0],int(max(10,min(60,630/(L0+3),450/(HH+4))))); o.paste(g.raster(im,q),(x,966))
        se="|".join(f"{math.hypot(s[2]-s[0],s[3]-s[1]):.1f}" for s in m["seg"])
        D.text((x+4,2),f"{i} {H[i]['a']} LF{L0} H{HH} k{ks} [{se}] {','.join(H[i].get('s',[]))}"[:88],fill=(255,220,90),font=g.F)
    o.save(f"{S}ring_c/p_{n//3:02d}.jpg",quality=85)
