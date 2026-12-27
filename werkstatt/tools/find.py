from common import *
import glob
W=[("Merkurstraße","6"),("Lange Straße","27"),("Lange Straße","25"),("Lichtentaler Straße","33"),("Lange Straße","77"),("Sophienstraße","2"),("Leopoldsplatz","2"),("Kaiserallee","1"),("Sophienstraße","4"),("Augustaplatz","8"),("Augustaplatz","10"),("Lichtentaler Allee","1"),("Schillerstraße","4"),("Schillerstraße","6")]
seen=set()
for e,n in((443,5400),(443,5402),(431,5402),(433,5402),(431,5404),(433,5404)):
    p=f"raw/b/{e}_{n}.pkl"
    if not os.path.exists(p): continue
    for b in pickle.load(open(p,"rb")):
        k=(b["st"],b["nr"])
        nm=b["name"] or ""
        if k in W or nm in("Festspielhaus","Alter Bahnhof","Kurhaus","Trinkhalle","Flughafengebäude") or "lughafen" in nm or "Terminal" in nm:
            q=np.concatenate([r[0] for r in b["w"]]); lo=q.min(0);hi=q.max(0)
            print(nm,k,b["f"],"x",round(lo[0],1),round(hi[0],1),"z",round(-hi[1],1),round(-lo[1],1),"y",round(lo[2],1),round(hi[2],1),"walls",len(b["w"]),"roofs",len(b["r"]))
