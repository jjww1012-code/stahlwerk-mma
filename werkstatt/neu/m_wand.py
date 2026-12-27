# wie k_wand, aber Hoehen ueber Y0 (= y der Elemente)
import subprocess,sys,os,re
o=subprocess.run(["../venv/bin/python","i_wand.py"]+sys.argv[1:],capture_output=True,text=True,env={**os.environ}).stdout
for l in o.split("\n"):
    m=re.match(r"(.*?) fuss=([\d.]+).*Q=\[(.*)\] Gel=(\S+) Y0=(\S+)(.*)",l)
    if not m:
        if "==" in l: print(l)
        continue
    d=float(m[2])-float(m[5]); s=[]
    for q in re.findall(r"\(([-\d.]+), ([-\d.]+)\)",m[3]):
        a,b=float(q[0]),float(q[1])
        if b<=0: continue
        t=f"{a:.1f}/{b+d:.1f}"
        if t not in s: s.append(t)
    g=[f"{float(v)-float(m[5]):.1f}" for v in m[4].split("/")] if "/" in m[4] else [m[4]]
    print(m[1].strip()," ".join(s),"| Gel","/".join(g),m[6].strip())
