src0=open("/PROJEKT/werkstatt/ring_a/pruef.py").read().split("fo=ImageFont")[0]
exec(src0)
import collections
S.update({h['id']:h for h in json.load(open(SP+'/orte/fass_st_a.json'))})
for i in ids:
    s=S[i]
    for o in orte(s):
        k=kachel(*o)
        if not(k and k.ok): continue
        tri=dreiecke(k,PO[IX[i]].buffer(.05),s["f"].get("kante"),IX[i]); C=collections.Counter()
        for t in tri:
            a=k.i[t][0]; C[(int(k.c[a,3]),tuple(int(v) for v in k.c[a,:3]) if k.c[a,3]>=200 else 0, "wand" if abs(k.n[a][1])<.3 else "flach")]+=1
        print(s["a"],o,C.most_common(12))
