"""Zerlegt verschachtelte Einzeiler (for a: if b: c; x: for ...) in eigene Zeilen; Aufruf: west_spl.py datei.gd"""
import re,sys
def scan(t):
    d=0;q=None;sem=[];col=[]
    for i,c in enumerate(t):
        if q:
            if c==q:q=None
        elif c in '"\'':q=c
        elif c in '([{':d+=1
        elif c in ')]}':d-=1
        elif c=='#':break
        elif c==';' and d==0:sem.append(i)
        elif c==':' and d==0:col.append(i)
    return sem,col
def parts(t):
    sem,_=scan(t);o=[];a=0
    for i in sem:o.append(t[a:i].strip());a=i+1
    o.append(t[a:].strip());return [x for x in o if x]
KW=r'(for|if|elif|else|while)\b'
def spl(l):
    ind=re.match(r'\t*',l)[0];t=l[len(ind):]
    if not t or t[0]=='#':return [l]
    if re.match(KW,t):
        _,col=scan(t)
        if t[:3]=='for':col=[i for i in col if ' in ' in t[:i]]
        if not col:return [l]
        k=col[0];body=t[k+1:].strip()
        if not body or body[0]=='#':return [l]
        st=parts(body);w=[i for i,x in enumerate(st) if re.match(KW,x)]
        if not w:return [l]
        o=[ind+t[:k+1]]
        if w[0]:o.append(ind+'\t'+'; '.join(st[:w[0]]))
        return o+spl(ind+'\t'+'; '.join(st[w[0]:]))
    st=parts(t);w=[i for i,x in enumerate(st) if re.match(KW,x)]
    if w and w[0]:return [ind+'; '.join(st[:w[0]])]+spl(ind+'; '.join(st[w[0]:]))
    return [l]
p=sys.argv[1];s=open(p).read();a,b=s.split('const GL_SH := """');c,d=b.split('}"""',1)
f=lambda x:'\n'.join(y for l in x.split('\n') for y in spl(l))
r=f(a)+'const GL_SH := """'+c+'}"""'+f(d);open(p,'w').write(r);print('Zeilen neu:',r.count('\n')-s.count('\n'))
