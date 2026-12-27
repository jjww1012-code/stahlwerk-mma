# wandbild.py id -> je el2-Wand eine Vorschau (Wand als Front gesetzt), speichert nichts im Datensatz
import sys,json,os,re
S="/PROJEKT/werkstatt/"; W="/PROJEKT/werkstatt/sandkasten"
i=int(sys.argv[1]); K=json.loads(sys.argv[2]); os.chdir(W); sys.path.insert(0,S)
src=open(S+"ring_c/haus_probe.py").read(); z='S[i]; best=None'; assert z in src
for n,(L,a,b,H) in enumerate(K):
    q=src.replace(z,'dict(S[i]); f_=dict(s["f"]); e_=[e for e in f_["el2"] if abs(e["L"]-%s)<.05][0]; f_.update(el=e_["el"],el2=[],kante=[%s,%s],eck=[0,0,%s,%s,0,%s,0,%s],nurfront=True); s["f"]=f_; s.pop("_m",None); print(%s,len(e_["el"])); best=None'%(L,a,b,H,L,H,L,L))
    sys.argv=["h","--bild",str(i),S+f"ring_c/pruef/w{n}"]
    try: exec(compile(q,"h","exec"),{"__name__":"__main__"})
    except SystemExit: pass
from PIL import Image
B=[Image.open(S+f"ring_c/pruef/w{n}/{i}.jpg") for n in range(len(K))]; w=max(b.width for b in B); o=Image.new("RGB",(w*2,(len(B)+1)//2*B[0].height))
for n,b in enumerate(B): o.paste(b,(n%2*w,n//2*b.height))
o.save(S+"ring_c/wb.jpg"); print(o.size)
