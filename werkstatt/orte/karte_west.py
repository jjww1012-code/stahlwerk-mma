import json,sys,pickle,numpy as np
sys.path.insert(0,'tools')
from PIL import Image,ImageDraw,ImageFont
from lod_west import tile
import common
def main(cx,cz,r,out,rail=True):
    H=json.load(open('orte/haeuser_weit.json')); S=1400/(2*r); im=Image.new('RGB',(1400,1400),'white'); d=ImageDraw.Draw(im); f=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',13)
    _t=d.text
    def dt(p,*a,**k):
        if 0<=p[0]<1390 and 0<=p[1]<1390: _t(p,*a,**k)
    d.text=dt
    _t=d.text
    def dt(p,*a,**k):
        if 0<=p[0]<1390 and 0<=p[1]<1390: _t(p,*a,**k)
    d.text=dt
    T=lambda x,z:((x-cx+r)*S,(z-cz+r)*S)
    for h in H:
        if abs(h['c'][0]-cx)>r+60 or abs(h['c'][1]-cz)>r+60: continue
        d.polygon([T(*p) for p in h['p']],fill='#f0e6d0',outline='#999'); d.text(T(h['c'][0],h['c'][1]),f"{h['id']}\n{h['a']}",fill='#a50',font=f)
    ts={tile(cx+a,cz+b) for a in(-r,r) for b in(-r,r)}
    for t in ts:
        for b in pickle.load(open(t,'rb')):
            if not b['r']: continue
            P=np.concatenate([p[0] for p in b['r']]); 
            if abs(P[:,0].mean()-cx)>r or abs(-P[:,1].mean()-cz)>r: continue
            W=np.concatenate([p[0] for p in b['w']]) if b['w'] else P
            for p in b['r']: d.line([T(q[0],-q[1]) for q in p[0]],fill='red',width=1)
            d.text(T(P[:,0].mean(),-P[:,1].mean()+1500/(S*100)),f"{W[:,2].min():.1f} {P[:,2].min():.1f}-{P[:,2].max():.1f}",fill='red',font=f)
    if rail:
        for e in common.load('rail'):
            for g in common.rings(e) if e['type']!='way' else [common.geom(e)]:
                if g is None: continue
                if abs(g[:,0]-cx).min()>r or abs(g[:,1]-cz).min()>r: continue
                t=e.get('tags',{}); w=t.get('railway') or t.get('public_transport'); d.line([T(*q) for q in g],fill='blue' if w=='rail' else 'green',width=1 if w=='rail' else 2)
                if w!='rail': d.text(T(*g[0]),str({k:v for k,v in t.items() if k in('railway','ref','public_transport','covered','name')}),fill='green',font=f)
    for k in range(-5,6):
        X=round((cx+k*r/5)/10)*10; Z=round((cz+k*r/5)/10)*10
        d.line([T(X,cz-r),T(X,cz+r)],fill='#c0d0ff'); d.text((T(X,0)[0],2),str(X),fill='blue',font=f); d.line([T(cx-r,Z),T(cx+r,Z)],fill='#c0d0ff'); d.text((2,T(0,Z)[1]),str(Z),fill='blue',font=f)
    im.save(out)
main(*map(float,sys.argv[1:4]),sys.argv[4])
