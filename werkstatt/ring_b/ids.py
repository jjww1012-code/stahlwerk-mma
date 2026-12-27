import json,math,os,sys
os.chdir("/PROJEKT/werkstatt/strasse"); sys.path.insert(0,".")
import gerade as G
H={h["id"]:h for h in json.load(open(G.SP+"orte/haeuser_weit.json"))}
di=lambda i:math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+122)
ids=[i for i in G.Z if i in G.M and i in H and os.path.exists(f"sd/{G.Z[i][0][1]}.jpg") and 200<=di(i)<300]; ids.sort(key=lambda i:((H[i]["a"] or "~").rsplit(" ",1)[0],di(i)))
if __name__=="__main__":
    print(len(ids))
    for n,i in enumerate(ids): print(n//3,i,H[i]["a"],"LF",G.M[i]["LF"],"H",G.M[i]["H"],"seg",len(G.M[i]["seg"]),"|",[(q[1][:6],round(q[5]),round(q[6]),os.path.exists(f"sd/{q[1]}.jpg"),G.KAL.get(f"{i}_{k}",[0]*4)[3]) for k,q in enumerate(G.Z[i])])
