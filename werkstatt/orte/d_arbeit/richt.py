import sys,math; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit"); sys.argv=["x"]
import ueber as u, json
ids=[x for x in open(u.SP+"orte/d_arbeit/ids.txt").read().split()]
Z={**json.load(open(u.Q+"zuord.json")),**json.load(open(u.Q+"zuord_weit.json"))}
A=[]
for i,b in u.BW.items():
    if b.get("az") is None or not b.get("fov") or b["fov"]>300: continue
    e,n=u.T.transform(*b["c"]); A.append((i,e-444000,-(n-5401000),float(b["az"]),b["t"],tuple(b.get("pr") or [])))
print(len(A)); seen=set()
for h in ids:
    for q in Z[h]:
        if q[1] in seen: continue
        seen.add(q[1]); x,z,az=q[2],q[3],q[4]; me=[a for a in A if a[0]==q[1]]
        if not me: print(h,q[1][:6],"360/kein",q[5]); continue
        me=me[0]; N=[(math.hypot(a[1]-x,a[2]-z),a) for a in A if a[4]==me[4] and a[5]==me[5] and 4<math.hypot(a[1]-x,a[2]-z)<25 and abs((a[3]-az+180)%360-180)<25]
        print(h,q[1][:6],az,me[4],[round((az-math.degrees(math.atan2(a[1]-x,-(a[2]-z)))+90)%180-90) for d,a in sorted(N)[:4]])
