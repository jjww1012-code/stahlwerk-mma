import sys
# meldet einzeilige Bloecke, denen eine tiefer eingerueckte Zeile folgt
for p in sys.argv[1:]:
    L=open(p).read().split("\n")
    for i in range(len(L)-1):
        a,b=L[i],L[i+1]
        if not a.strip() or not b.strip() or a.strip().startswith("#"): continue
        ia=len(a)-len(a.lstrip("\t")); ib=len(b)-len(b.lstrip("\t"))
        if ib>ia and not a.split("  #")[0].rstrip().endswith((":","[","(","{",",","\\")): print(p,i+1,a.strip()[:230])
