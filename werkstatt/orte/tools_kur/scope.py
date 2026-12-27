import re,sys
for fn in sys.argv[1:]:
    src=open(fn).read(); src=re.sub(r'"""(?:.|\n)*?"""',lambda m:'""'+"\n"*m[0].count("\n"),src)
    st=[]; arr=set()
    for i,l in enumerate(src.split("\n"),1):
        if not l.strip() or l.strip().startswith("#"): continue
        ind=len(l)-len(l.lstrip("\t")); t=re.sub(r'"(?:\\.|[^"\\])*"','""',l.strip()); t=re.sub(r"\s#.*$","",t)
        while st and st[-1][0]>=ind+ (0 if re.match(r"(static )?func",t) else 1): st.pop()
        m=re.match(r"(?:static )?func \w+\((.*?)\)(?: ->|:)",t)
        def decl(lv,n):
            for L,N in st:
                if N==n: print(fn.split("/")[-1],i,"doppelt:",n)
            st.append((lv,n))
        if m:
            st=[x for x in st if False]; arr=set()
            for p in re.split(r",(?![^(\[]*[)\]])",m[1]):
                q=re.match(r"\s*(\w+)\s*(:=?\s*(\w*))?",p)
                if q and q[1]:
                    st.append((ind+1,q[1])); 
                    if (q[3] or "").startswith(("Array","Dict")): arr.add(q[1])
            continue
        f=re.match(r"for (\w+)(\s*:\s*\w+)? in (.*)",t)
        if f:
            decl(ind+1,f[1])
            if not f[2] and not re.match(r"(range|\d|\w+\.size\(\)|mini|maxi|\w+:|\w+ - |\w+ \+|5 - )",f[3]): print(fn.split("/")[-1],i,"untypisiert:",t[:80])
        for v in re.finditer(r"\bvar (\w+)\s*(:=|:|=)\s*([^;]*)",t):
            if ind==0: continue
            decl(ind if not f else ind+1,v[1])
            if v[2]==":=":
                e=v[3]
                if e.startswith("["): 
                    if re.search(r"\]\[",e) or re.search(r"\]\s*\[.*\]$",e):
                        if " as " not in e: print(fn.split("/")[-1],i,"Variant:",t[:110])
                    else: arr.add(v[1])
                if re.match(r"(\w+)\[",e) and " as " not in e: print(fn.split("/")[-1],i,"Variant?:",t[:110])
