import sys,json,numpy as np; sys.path.insert(0,'/PROJEKT/werkstatt/orte'); sys.path.insert(0,'/PROJEKT/werkstatt/tools')
from pk_august import *; from common import load,geom
from PIL import Image,ImageDraw; from shapely.geometry import Polygon,Point
W=sys.argv[1]; m,g=P(W+'/data/bb/m_0_0.bin'); h=np.frombuffer(g('h'),np.float32).reshape(129,129); m2,g2=P(W+'/data/bb/n_0_0.bin')
mp=np.frombuffer(g2('map'),np.uint8).reshape(514,514,4).astype(float); X0,Z0,X1,Z1=80,0,260,256; s=6
def H(x,z):
    fx,fz=x/4,z/4; i,j=int(fx),int(fz); a,b=fx-i,fz-j; return (h[j,i]*(1-a)+h[j,i+1]*a)*(1-b)+(h[j+1,i]*(1-a)+h[j+1,i+1]*a)*b
im=np.zeros((Z1-Z0,X1-X0,3),np.uint8)+np.array([90,130,60],np.uint8)
for z in range(Z0,Z1):
    for x in range(X0,X1):
        d=(127.5-mp[z+1,x+1])/20
        if d[2]<0: im[z-Z0,x-X0]=(170,150,110)
        if d[1]<0: im[z-Z0,x-X0]=(190,185,180)
        if d[0]<0: im[z-Z0,x-X0]=(70,70,75)
        if d[3]<0: im[z-Z0,x-X0]=(60,110,150)
I=Image.fromarray(im).resize(((X1-X0)*s,(Z1-Z0)*s),0); D=ImageDraw.Draw(I); T=lambda x,z:((x-X0)*s,(z-Z0)*s)
for w in json.load(open('/PROJEKT/werkstatt/orte/haeuser.json')):
    if 60<w['c'][0]<290 and -30<w['c'][1]<280: D.polygon([T(*p) for p in w['p']],outline=(255,80,0),fill=(150,90,80)); D.text(T(*w['c']),(w['a'][-3:]),fill='white')
pr=np.frombuffer(g2('pr'),np.float32); tr=np.frombuffer(g2('tr'),np.float32); print(len(pr),pr[:20],len(tr),tr[:14]); 
for r in pr.reshape(-1,5) if len(pr)%5==0 else pr.reshape(-1,4):
    x,z=r[0],r[2]
    if X0<x<X1 and Z0<z<Z1: D.text(T(x,z),str(int(r[-1])),fill=(255,255,0)); print('pr',[round(float(v),1) for v in r])
for r in tr.reshape(-1,4) if len(tr)%4==0 else tr.reshape(-1,7):
    D.ellipse([T(r[0],r[2] if len(r)>3 else r[1])[0]-5,T(r[0],r[2])[1]-5,T(r[0],r[2])[0]+5,T(r[0],r[2])[1]+5],outline=(0,255,0)) 
L={e['id']:geom(e) for e in load('land') if e['id'] in (4979624,15460771,15419591)}
for k,p in L.items():
    D.line([T(*q) for q in p],fill=(0,255,255),width=2); po=Polygon(p); a,b,c,d=po.bounds; v=[H(x,z) for x in np.arange(a,c,.5) for z in np.arange(b,d,.5) if z>=0 and po.contains(Point(x,z))]; print(k,po.area,po.length,'H',min(v),max(v),np.percentile(v,[50,90,97])); print('  rand',[round(H(x,max(z,0)),2) for x,z in p])
for x in range(X0,X1,20): D.text(T(x,Z0),str(x),fill='white')
for z in range(Z0,Z1,20): D.text(T(X0,z),str(z),fill='white')
I.crop((0,0,1080,1000)).save('/PROJEKT/werkstatt/orte/foto_august/karte.png'); I.crop((0,700,1080,1536)).save('/PROJEKT/werkstatt/orte/foto_august/karte2.png')
