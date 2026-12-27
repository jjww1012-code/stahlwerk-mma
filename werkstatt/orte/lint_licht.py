import re,sys
f=sys.argv[1];T=open(f).read()
def sig(t):
    d={}
    for m in re.finditer(r'^(static )?func (\w+)\((.*?)\) *(->.*?)?:',t,re.M):
        a=sp(m[3]);d[m[2]]=(sum('=' not in x for x in a),len(a),a)
    return d
def sp(x):
    o=[];d=0;c='';q=False
    for ch in x:
        if ch=='"':q=not q
        if not q:
            if ch in'([{':d+=1
            if ch in')]}':d-=1
            if ch==','and d==0:o.append(c);c='';continue
        c+=ch
    if c.strip():o.append(c)
    return o
own=sig(T);mb=sig(open('scripts/mb.gd').read());st=sig(open('scripts/sites.gd').read())
for ln,l in enumerate(T.split('\n'),1):
    if l.lstrip().startswith('#') or 'func ' in l: continue
    for m in re.finditer(r'(\w+\.)?\b(\w+)\(',l):
        pre,n=m[1],m[2]; S=own if pre is None else st if pre=='Sites.' else mb if pre in('b.','t.','k.','w.','MB.') else None
        if S is None: continue
        if n not in S:
            if pre is None and n.startswith('_') or pre=='Sites.' or (pre in('b.','t.','k.') and n not in('append','x')): print(ln,'unbekannt',m[0])
            continue
        i=m.end();d=1;j=i
        while d and j<len(l): d+=(l[j] in'([{')-(l[j] in')]}'); j+=1
        k=len(sp(l[i:j-1]));lo,hi,_=S[n]
        if not lo<=k<=hi: print(ln,'Argumente',m[0],k,(lo,hi))
# Geltungsbereiche
stack=[];kl=set(re.findall(r'^(?:const|static var) (\w+)',T,re.M))
for ln,l in enumerate(T.split('\n'),1):
    if not l.strip() or l.lstrip().startswith('#'): continue
    ind=len(l)-len(l.lstrip('\t'));s=l.strip()
    m=re.match(r'(static )?func (\w+)\((.*?)\) *(->[^:]*)?:',l)
    if m: stack=[(0,{a.split(':')[0].split('=')[0].strip() for a in sp(m[3])})];s=l[m.end():]; ind=0.5
    if not stack: continue
    while len(stack)>1 and stack[-1][0]>=ind: stack.pop()
    # Zeile in Bloecke zerlegen: for/if ... : Rest
    lvl=ind;stack.append((lvl-.01 if False else ind,set())) if False else None
    cur=[]
    for m in re.finditer(r'\bfor (\w+)(?:: ?\w+)? in |\bvar (\w+)\b',s):
        v=m[1] or m[2]
        if any(v in x for _,x in stack) or v in cur: print(ln,'doppelt',v,l.strip()[:60])
        if v in kl: print(ln,'verdeckt Konstante',v)
        if m[1]: stack.append((ind,{v}));
        else:
            # in Einzeiler-Schleife/-if: nur dieser Block
            pre=s[:m.start()];ein=re.search(r'^(for|if|elif|else|while)\b.*:',pre)
            if ein: stack.append((ind,{v}))
            else:
                # Block dieser Einrueckung
                for b in stack:
                    if b[0]==ind-1+.5 : pass
                stack.append((ind-.5,{v}))
for ln,l in enumerate(T.split('\n'),1):
    for m in re.finditer(r'var (\w+) := ([^;]*)',l):
        r=m[2].strip()
        if re.match(r'^-?[a-zA-Z_]\w*\[[^\]]*\](\[[^\]]*\])*(\.\w+)?$',r) or re.search(r'\bB\[|\.get\(|\.call\(',r) or re.match(r'^(max|min|lerp|clamp|abs)\(',r): print(ln,'Typ',m[0][:80])
