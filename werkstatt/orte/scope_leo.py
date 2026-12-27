import re,sys
src=open('sim_leo.py').read(); src=src[:src.index('UNT=[]')]; exec(src)
def check(path):
    T=re.sub(r'"""(.*?)"""',lambda m:'"SH"'+'\n'*m[1].count('\n'),open(path).read(),flags=re.S); st=[];bad=0
    def decl(n,no):
        nonlocal bad
        for ind,names in st:
            if n in names: print('doppelt',no,n); bad+=1; break
        st[-1][1].add(n)
    def walk(L,ind,no):
        for k,s in enumerate(L):
            w=re.match(r'\w+',s); w=w[0] if w else ''
            if w in KW:
                m=re.match(r'for (\w+)\s*(?::\s*[\w\[\]]+)? in ',s); 
                h=s
                if m: h='for '+m[1]+' in '+s[m.end():]
                i=colon(h); b=h[i+1:].strip(); st.append((ind+1,set()))
                if m: decl(m[1],no)
                rest=([b] if b else [])+L[k+1:]
                if rest: walk(rest,ind+1,no)
                return
            m=re.match(r'(?:var|const) (\w+)',s)
            if m: decl(m[1],no)
    for no,l in enumerate(T.split('\n'),1):
        l=strip_c(l)
        if not l.strip(): continue
        ind=len(l)-len(l.lstrip('\t')); s=l.strip()
        if ind==0:
            m=re.match(r'(?:static )?func (\w+)\((.*?)\)(?: -> ([\w\.\[\], ]+))?:\s*(.*)$',s); st.clear(); st.append((1,set()))
            if m:
                for p in re.findall(r'(?:^|, )(\w+)\s*(?=:)',m[2]): st[0][1].add(p)
                if m[4]: walk(semis(m[4]),1,no)
            continue
        while st and st[-1][0]>ind: st.pop()
        walk(semis(s),ind,no)
    print(path.split('/')[-1],'doppelt:',bad)
for p in sys.argv[1:]: check(p)
