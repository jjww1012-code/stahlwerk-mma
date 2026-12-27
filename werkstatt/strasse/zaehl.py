import json,glob,os,collections
os.chdir(os.path.dirname(os.path.abspath(__file__)))
Z=json.load(open("zuord_weit.json"));Z0=json.load(open("zuord.json"));A=json.load(open("weit.json"));M=json.load(open("mass2.json"))
AUS={x["id"] for f in glob.glob("../orte/fass_aus_*.json") for x in json.load(open(f))}
FER={x.get("id") for f in glob.glob("../orte/fass_*.json") if "_aus_" not in f for x in json.load(open(f))}
L={i for f in glob.glob("liste_*.json") for i in json.load(open(f))}
R=AUS-FER-L; print("grob uebrig",len(R),"AUS",len(AUS))
n=collections.Counter(); m=collections.Counter()
for i in R:
    q=Z.get(str(i)) or Z0.get(str(i)) or []; n[len(q)]+=1; m[sum(1 for x in q if x[5]>300)]+=1
print("Fotos je Haus",sorted(n.items())); print("davon 360",sorted(m.items()))
al={i for i in R}; pid={x[1] for i in R for x in (Z.get(str(i)) or []) if x[5]>300}
print("360-Fotos",len(pid),"schon da",sum(os.path.exists(f"sd/{p}.jpg") for p in pid),"in A",sum(p in A for p in pid)); Y=json.load(open("yaw.json")); print("yaw da",sum(p in Y for p in pid),"sicher",sum(bool(Y.get(p)) and Y[p][3]>.42 for p in pid))
