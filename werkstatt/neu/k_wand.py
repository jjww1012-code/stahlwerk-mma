import subprocess,sys,os,re
o=subprocess.run(["../venv/bin/python","i_wand.py"]+sys.argv[1:],capture_output=True,text=True,env={**os.environ}).stdout
for l in o.split("\n"):
    m=re.match(r"(.*?) fuss=([\d.]+).*Q=\[(.*)\] Gel=(\S+) Y0=(\S+)(.*)",l)
    if not m:
        if "==" in l: print(l)
        continue
    s=[]; [s.append(q) for q in re.findall(r"\([-\d., ]+\)",m[3]) if q not in s]; print(m[1].strip()," ".join(q.replace(", ","/").strip("()") for q in s if not q.endswith(" 0.0)") and not q.endswith("-0.0)")),"G",m[4],"Y0",m[5],m[6])
