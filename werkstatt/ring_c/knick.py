# breite Kaesten, die ueber einen Knick/Versatz der Front laufen, dort teilen (sonst stehen sie schraeg vor der Nachbarwand)
import json,re,math,sys
S='/PROJEKT/werkstatt/'; fn=S+'orte/fass_st_c.json'
D=json.load(open(fn)); SEG={}
for l in open(S+'ring_c/kach.txt'):
    m=re.match(r"(\d+) .*Teile \d+ (\[\[.*)",l)
    if m:
        s=json.loads(m[2]); i=int(m[1])
        if i not in SEG or sum(math.dist(a[:2],a[2:]) for a in s)>sum(math.dist(a[:2],a[2:]) for a in SEG[i]): SEG[i]=s
def teile(x):
    i=x['id']; s=SEG.get(i) if i!=264958354 else None; f=x['f']; E=f.get('eck')
    if not s or len(s)<2 or not E or len(E)<8 or E[0]!=0 or E[6]!=0 or abs(E[3]-E[7])>.01: return 0
    c=[]; p=0
    for a,b in zip(s,s[1:]): p+=math.dist(a[:2],a[2:]); c.append(p)
    o=[]; n=0
    for e in f['el']:
        d=e[-1] if isinstance(e[-1],dict) else None
        if e[0]=='X' and not d and e[3]>1.6:
            a,b=e[1]-e[3]/2,e[1]+e[3]/2; g=[a]+[q for q in c if a+.35<q<b-.35]+[b]
            if len(g)>2:
                for u,v in zip(g,g[1:]): q=list(e); q[1]=round((u+v)/2,2); q[3]=round(v-u,2); o.append(q)
                n+=1; continue
        o.append(e)
    if len(o)>198:
        from basis import knapp; o=knapp(o,198)
    f['el']=o; return n
if __name__=='__main__':
    for x in D:
        n=teile(x)
        if n: print(x['id'],x['a'],'geteilt',n,'Teile',len(x['f']['el']))
    if 'w' in sys.argv: json.dump(D,open(fn,'w'),ensure_ascii=False)
