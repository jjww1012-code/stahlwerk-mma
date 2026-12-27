# laedt ein Panorama und schneidet gerade Ansichten: pdl_west.py gebiet id8 kuerzel az,az,.. fov pitch
import json,sys,subprocess,os,numpy as np
from PIL import Image
g,i8,k,azs,fov,pit=sys.argv[1:7]; o=next(o for o in json.load(open(f'orte/pano_{g}_west.json')) if o['id'].startswith(i8)); f=f'orte/foto_west/{k}.jpg'
if not os.path.exists(f):
    subprocess.run(['curl','-sSL','-A','curl','-o',f,o['hd'] if len(sys.argv)>7 else o['sd']])
    Q=json.load(open('orte/foto_west/q.json')); Q['Panoramax '+o['id']]=dict(k=k,au=', '.join(o['au']),li=o['l'],d=o['t']); json.dump(Q,open('orte/foto_west/q.json','w'),ensure_ascii=False)
im=np.asarray(Image.open(f).convert('RGB')); H,W=im.shape[:2]; print(W,H,o['az'])
if o['fov']!=360: sys.exit()
def view(az,fov,pit,w=1000,h=750):
    t=np.tan(np.radians(fov/2)); x=np.linspace(-t,t,w); y=np.linspace(t*h/w,-t*h/w,h); X,Y=np.meshgrid(x,y); Z=np.ones_like(X); p=np.radians(pit); Y2=Y*np.cos(p)+Z*np.sin(p); Z2=Z*np.cos(p)-Y*np.sin(p)
    lo=np.arctan2(X,Z2)+np.radians(az-o['az']); la=np.arctan2(Y2,np.hypot(X,Z2)); u=((lo/(2*np.pi)+.5)%1*W).astype(int)%W; v=((.5-la/np.pi)*H).astype(int).clip(0,H-1); return Image.fromarray(im[v,u])
A=[float(a) for a in azs.split(',')]; c=min(2,len(A)); T=Image.new('RGB',(1000*c,750*((len(A)+c-1)//c)))
for j,a in enumerate(A): T.paste(view(a,float(fov),float(pit)),((j%c)*1000,j//c*750))
T.save(f'orte/v_{k}.jpg',quality=85)
