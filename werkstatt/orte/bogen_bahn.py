import glob
from PIL import Image,ImageDraw
F=sorted(glob.glob("foto_bahn/*.jpg")); G={"tal":[],"berg":[],"gleis":[]}
for f in F:
    if "bogen" in f: continue
    k="tal" if "Talst" in f and "Fahrst" not in f or "Bahnhof" in f else "berg" if ("Bergst" in f and "Gleis" not in f) or "RESTAU" in f or "Restau" in f else "gleis"
    G[k].append(f)
for k,L in G.items():
    for s in range(0,len(L),6):
        S=Image.new("RGB",(1920,1000)); d=ImageDraw.Draw(S)
        for i,f in enumerate(L[s:s+6]):
            im=Image.open(f).convert("RGB"); im.thumbnail((636,480)); x,y=(i%3)*640,(i//3)*500; S.paste(im,(x,y)); d.text((x+4,y+484),f[-48:],fill="white")
        S.save(f"foto_bahn/bogen_{k}{s//6}.jpg",quality=88); print(k,s//6,len(L))
