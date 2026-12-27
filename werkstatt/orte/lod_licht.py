import sys,pickle,numpy as np,json
SP='/PROJEKT/werkstatt'
def rd(p):
    o=[]
    with open(p,'rb') as f:
        while 1:
            try: o+=pickle.load(f)
            except EOFError: break
    return o
B=[]
for i in(2,3):
    for j in(2,3): B+=rd(f'{SP}/raw/bc/{i}_{j}.pkl')
from shapely.geometry import Polygon,Point
from shapely.ops import unary_union
def info(b):
    al=np.concatenate([r[0] for r in b['w']+b['r']]); return al[:,1].min(),al[:,1].max()
def fp(b):
    P=[]
    for R in b['r']:
        p=Polygon(R[0][:,[0,2]])
        if p.is_valid and p.area>.1: P.append(p)
        elif p.area>.1: P.append(p.buffer(0))
    return unary_union(P)
F=[(b,fp(b)) for b in B]
S={h['id']:h for h in json.load(open(SP+'/orte/licht_sub.json'))}
def match(i):
    p=Polygon(S[i]['p']).buffer(0); r=[]
    for b,f in F:
        a=f.intersection(p).area
        if a>.3*min(f.area,p.area) and a>3: r.append((b,f,a))
    return r
if __name__=='__main__':
    for i in map(int,sys.argv[1:]):
        print('=====',i,S[i]['n'],S[i]['a'],S[i]['ar'])
        for b,f,a in match(i):
            lo,hi=info(b); print(' B f=%s'%b.get('f'),'area %.0f ov %.0f base %.1f top %.1f'%(f.area,a,lo,hi),'roofs',len(b['r']))
            if len(b['r'])<26:
                for R in b['r']: print('   ',' '.join('%.1f,%.1f,%.1f'%tuple(q) for q in R[0][:-1] if 1),('+%d loch'%(len(R)-1) if len(R)>1 else ''))
