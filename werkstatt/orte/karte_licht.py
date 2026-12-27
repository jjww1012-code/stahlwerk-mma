import sys,json,numpy as np; sys.path.insert(0,'/PROJEKT/werkstatt/tools')
from common import load,geom,rings
from PIL import Image,ImageDraw
SP='/PROJEKT/werkstatt'
X0,Z0,X1,Z1=map(float,sys.argv[1:5]); s=float(sys.argv[5]); out=sys.argv[6]
H=np.load(SP+'/raw/H4.npy',mmap_mode='r')
def hh(x,z):
    fx,fz=(x+15360)/4,(z+15360)/4; i,j=int(fx),int(fz); a,b=fx-i,fz-j; h=H; return float((h[j,i]*(1-a)+h[j,i+1]*a)*(1-b)+(h[j+1,i]*(1-a)+h[j+1,i+1]*a)*b)
if __name__=='__main__':
    I=Image.new('RGB',(int((X1-X0)*s),int((Z1-Z0)*s)),(225,235,215)); D=ImageDraw.Draw(I); T=lambda p:((p[0]-X0)*s,(p[1]-Z0)*s)
    for k,c in(('land',(150,190,130)),('water',(60,120,220)),('roads',(120,120,120))):
        for e in load(k):
            b=e.get('bounds')
            for r in ([geom(e)] if e['type']=='way' else rings(e)):
                if r is None or r[:,0].max()<X0 or r[:,0].min()>X1 or r[:,1].max()<Z0 or r[:,1].min()>Z1: continue
                D.line([T(q) for q in r],fill=c,width=3)
                if k!='roads' or 1:
                    t=e.get('tags',{}); m=r[len(r)//2]; 
                    if X0<m[0]<X1 and Z0<m[1]<Z1: print(k,e['id'],{a:b for a,b in t.items() if a in('highway','name','bridge','width','natural','landuse','leisure','barrier','waterway','surface','amenity')},'mid',[round(float(v)) for v in m])
    for h in json.load(open(SP+'/orte/licht_sub.json')):
        if X0-20<h['c'][0]<X1+20 and Z0-20<h['c'][1]<Z1+20:
            D.polygon([T(p) for p in h['p']],fill=(215,170,150),outline=(120,30,0)); 
            for i,p in enumerate(h['p'][:-1]):
                if s>=6: D.text(T(p),str(i),fill=(0,0,0))
            D.text((T(h['c'])[0]-15,T(h['c'])[1]),(h['a'].split(' ')[-1]+'/'+str(h['id'])),fill=(0,0,160))
    for x in range(int(X0)//20*20,int(X1),20): D.text((T((x,0))[0],0),str(x),fill='red'); 
    for z in range(int(Z0)//20*20,int(Z1),20): D.text((0,T((0,z))[1]),str(z),fill='red')
    for x in range(int(X0)//20*20,int(X1),20):
        for z in range(int(Z0)//20*20,int(Z1),20): D.text(T((x,z)),'%.1f'%hh(x,z),fill=(160,0,160))
    I.save(out)
