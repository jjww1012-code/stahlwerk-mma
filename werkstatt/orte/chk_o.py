import json,subprocess,sys
S="/PROJEKT/werkstatt"
ids=[x["id"] for x in json.load(open(S+"/orte/fass_aus_o.json"))]
bad=[]; n=0
for i in range(0,len(ids),20):
    r=subprocess.run([sys.executable,S+"/haus.py","--bild",",".join(map(str,ids[i:i+20])),S+"/strasse/pruef_o/alle"],capture_output=True,text=True)
    if r.returncode: bad.append((ids[i:i+20],r.stderr[-400:]))
    else: n+=len(ids[i:i+20])
print("ok",n,"fehler",bad)
