# behebt automatisch ":=" ohne ableitbaren Typ, meldet sonstige Fehler
import subprocess,re,sys
from concurrent.futures import ThreadPoolExecutor
def one(f):
    out=[];n=0
    for _ in range(60):
        r=subprocess.run(["godot","--headless","--path",".","--check-only","--script",f],capture_output=True,text=True,timeout=60); t=r.stdout+r.stderr
        L=t.split("\n"); fixed=False; errs=[]
        for i,l in enumerate(L):
            if "SCRIPT ERROR" not in l or "depended" in l or re.search(r"Identifier not found: (G|Net|Sfx)\b",l): continue
            at=L[i+1] if i+1<len(L) else ""; m=re.search(r'infer the type of "(\w+)"',l); p=re.search(r"res://([\w/\.]+):(\d+)",at)
            if m and p:
                s=open(p[1]).read().split("\n"); k=int(p[2])-1; a=s[k]; s[k]=re.sub(r"\b(var|const) "+m[1]+r" :=",r"\1 "+m[1]+" =",a)
                if s[k]!=a: open(p[1],"w").write("\n".join(s)); fixed=True; n+=1; break
            errs.append(l.strip()+" "+at.strip())
        if not fixed: return f,n,sorted(set(errs))[:14]
    return f,n,["?"]
import glob
fs=sys.argv[1:] or sorted(glob.glob("scripts/*.gd"))
with ThreadPoolExecutor(3) as e:
    for f,n,er in e.map(one,fs):
        if n or er: print(f,"auto",n,*er,sep="\n  ")
