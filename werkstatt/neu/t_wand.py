# t_wand.py id,id..: Waende auch von Haeusern ohne Beschreibung (haus.py im Speicher mit Platzhalter, schreibt nichts in orte/)
import sys,os,json; S=os.environ["SP"]; Q=open(S+"/neu/o_haus_dbg.py").read()
H={h["id"]:h for n in("haeuser_weit","haeuser") for h in json.load(open(S+f"/orte/{n}.json"))}
ST={int(i):{"id":int(i),"a":H[int(i)].get("a") or "","col":"#dddddd","roof":"#555555","rt":"ziegel","st":2,"f":{"el":[["F",1.5,1.2,1,1.2]]}} for i in sys.argv[1].split(",")}
K=json.loads(sys.argv[2]) if len(sys.argv)>2 else None
if K: [v["f"].__setitem__("kante",K) for v in ST.values()]
a="for i in [int(x) for x in sys.argv[2].split(\",\")]:"; assert a in Q
Q=Q.replace(a,"for _i,_s in __import__('json').loads(os.environ['STUB']).items(): S.__setitem__(int(_i),_s)\n        "+a,1)
os.environ["STUB"]=json.dumps(ST); sys.argv=[S+"/haus.py","--bild",sys.argv[1],"/PROJEKT/werkstatt"]; __file__=S+"/haus.py"; os.chdir(S+"/sandkasten")
exec(compile(Q,S+"/haus.py","exec"))
