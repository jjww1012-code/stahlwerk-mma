import json,math,numpy as np
SP="/PROJEKT/werkstatt/"
K={"2026-04-22":(1.6,156),"2026-04-27":(1.4,162),"2026-04-29":(1.6,168),"2026-05-04":(1.0,132),"2026-04-30":(.8,120),"2026-04-20":(1.3,156),"2026-04-21":(1.6,156)}; C=12
R=json.load(open(SP+"orte/d_arbeit/fahrt.json")); B={**json.load(open(SP+"strasse/alle.json")),**json.load(open(SP+"strasse/weit.json"))}
o={}; g=np.arange(0,360,.5)
for i,b in B.items():
    if b.get("az") is None or not b.get("fov") or b["fov"]>300 or (b.get("pr") or [""])[0]!="Karthoo" or b["t"] not in K: continue
    if i in R: o[i]=[round((R[i][0]+C)%360,1),"fahrt" if R[i][1]>.35 else "unsicher"]
    else:
        k,a=K[b["t"]]; m=np.degrees(np.angle(np.exp(1j*np.radians(g))+k*np.exp(1j*math.radians(a)))); e=np.abs((m-b["az"]+180)%360-180); o[i]=[round(float(g[e.argmin()]+C)%360,1),"modell"]
json.dump(o,open(SP+"orte/d_arbeit/az_neu.json","w")); import collections; print(len(o),collections.Counter(v[1] for v in o.values()))
