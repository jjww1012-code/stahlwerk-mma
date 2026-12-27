import re,sys
for p in sys.argv[1:]:
    L=open(p).read().split("\n"); o=[]
    for i,l in enumerate(L):
        m=re.match(r'^(\t*)((?:static )?func \w+\(.*?\)(?: -> [\w\.\[\], ]+)?:) (\S.*)$',l); nx=L[i+1] if i+1<len(L) else ""
        if m and re.match(r'^'+m[1]+r'\t+\S',nx): o+= [m[1]+m[2], m[1]+"\t"+m[3]]
        else: o.append(l)
    open(p,"w").write("\n".join(o))
