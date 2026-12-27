import json,math,sys,numpy as np
from PIL import Image,ImageDraw,ImageFont
H={h['id']:h for h in json.load(open('orte/haeuser_weit.json'))}
f=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',15)
def fr(ox,oz,a): u=np.array([math.cos(a),math.sin(a)]); return np.array([ox,oz]),u,np.array([-u[1],u[0]])
def plan(ids,F,box,out,extra=()):
    o,u,w=F; x0,x1,y0,y1=box; S=1300/(x1-x0); im=Image.new('RGB',(1300,int((y1-y0)*S)),'white'); d=ImageDraw.Draw(im); T=lambda q:((q[0]-x0)*S,(q[1]-y0)*S)
    for i in ids:
        p=np.array(H[i]['p'])-o; q=np.c_[p@u,p@w]; d.polygon([T(a) for a in q],fill='#f0e6d0',outline='#333')
        print(i,[(round(float(a),1),round(float(b),1)) for a,b in q[:-1]])
    for g in extra:
        p=np.array(g)-o; q=np.c_[p@u,p@w]; d.line([T(a) for a in q],fill='green',width=2); print('extra',q.round(1).tolist())
    st=5 if x1-x0<100 else 20
    for k in range(int(math.ceil(x0/st))*st,int(x1)+1,st): d.line([T((k,y0)),T((k,y1))],fill='#bcd'); d.text((T((k,0))[0],2),str(k),fill='blue',font=f)
    for k in range(int(math.ceil(y0/st))*st,int(y1)+1,st): d.line([T((x0,k)),T((x1,k))],fill='#bcd'); d.text((2,T((0,k))[1]),str(k),fill='blue',font=f)
    im.save(out)
sys.path.insert(0,'tools')
if __name__=='__main__':
    import common
    R=common.load('rail')
    def ex(cx,cz,r): return [common.geom(e) for e in R if e['type']=='way' and common.geom(e) is not None and np.abs(common.geom(e)-[cx,cz]).max()<r]
    plan([203289630],fr(-948.3,-1617.3,math.atan2(-.6039,.7971)-.095),(-30,55,-32,28),'orte/p_bern_west.png',ex(-935,-1625,45))
    B=fr(-3419.5+.4758*1.3+.8796*1.2,-3410-.8796*1.3+.4758*1.2,math.atan2(-.8170,.5767)); print('BHF',B)
    plan([63209118,233518177,233518178,233518180,233518179,346284869,346284871,1417401104,1417037175,321539157,346552307],B,(-85,165,-75,25),'orte/p_bhf_west.png')
    o,u,w=B
    for e in R:
        t=e.get('tags',{}); g=common.geom(e)
        if g is None or t.get('railway') not in('platform','platform_edge','rail'): continue
        a=(g-o)@u; b=(g-o)@w
        if not (a.max()>-90 and a.min()<160 and np.abs(b).min()<90): continue
        k=np.argsort(a); print(t.get('railway'),t.get('ref'),[ (x,round(float(np.interp(x,a[k],b[k])),1)) for x in(-80,-40,0,40,80,120,150)], a.min().round(),a.max().round())
