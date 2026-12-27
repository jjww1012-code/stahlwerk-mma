import sys; sys.path[:0]=["/PROJEKT/werkstatt/orte"]
from prof_bahn import *
from scipy.ndimage import gaussian_filter1d as gf
ds=1.0; s=np.arange(-40,1150,ds)
def ext(q):
    if q<0: return P[0]+d[0]/L[0]*q
    return pt(q)[0]
xy=np.array([ext(q) for q in s]); xy=np.c_[gf(xy[:,0],10,mode="nearest"),gf(xy[:,1],10,mode="nearest")]
# enden gerade lassen
g=np.gradient(xy,axis=0); g/=np.hypot(*g.T)[:,None]; nn=np.c_[-g[:,1],g[:,0]]
t=np.array([h(*p) for p in xy]); w=np.ones(len(s))
off=lambda q: -4.2*np.clip(np.minimum((q-517)/30,(596-q)/22),0,1)
for i,q in enumerate(s):
    if 517<q<596: o=off(q)/2; t[i]=min(h(*(xy[i]+nn[i]*o)),t[i])
    if 603<q<645 or q<-2 or q>1100: w[i]=0
def sm(sig): return gf(t*w,sig,mode="nearest")/np.maximum(gf(w,sig,mode="nearest"),1e-6)
y=sm(9); 
# Tunnel gerade verbinden, Enden linear fortsetzen
i0,i1=np.searchsorted(s,[600,648]); y[i0:i1]=np.interp(s[i0:i1],[600,648],[y[i0],y[i1]])
a=np.searchsorted(s,4); y[:a]=y[a]+(s[:a]-s[a])*.25
b=np.searchsorted(s,1097); k=(y[b]-y[b-20])/20; print("Neigung oben",k); y[b:]=y[b]+(s[b:]-s[b])*k
low=np.zeros(len(s))
for c,m in((557,.95),(955,.85),(1012,1.0)): low=np.maximum(low,m*np.exp(-((s-c)/26)**2))
y=y-.12-low; y=gf(y,5,mode="nearest")
f=np.clip(1-(s-4)/44,0,1); y-=.75*f*f*(3-2*f); a=np.searchsorted(s,6); y[:a]=y[a]+(s[:a]-s[a])*.25
b=np.searchsorted(s,1078); k=.475; y[b:]=y[b]+(s[b:]-s[b])*k; m=(s>0)&(s<1104); yy=gf(y,3,mode="nearest"); y[m]=yy[m]
if __name__=="__main__":
    print("Steigung min/max",np.diff(y)[40:-40].min(),np.diff(y)[40:-40].max(),"Kruemmung",np.abs(np.diff(y,2))[40:-40].max())
    for q in list(range(-20,1130,20))+[557,955,1012]: 
        i=q+40; print(q,xy[i].round(1),"gel",t[i].round(2),"gleis",y[i].round(2),"diff",(y[i]-t[i]).round(2),"steig",round(y[i+1]-y[i],3))
    for c in(557,955,1012):
        i=c+40; print(c,g[i].round(3),[(o,round(h(*(xy[i]+nn[i]*o)),1)) for o in(-20,-16,-12,-9,-7,-5,-3,0,3,5,7,9,12,16,20)])
    # Ausgabe: alle 8 m
    q=np.arange(-24,1137,8); out=[(xy[int(v)+40][0],y[int(v)+40],xy[int(v)+40][1]) for v in q]
    open("/PROJEKT/werkstatt/orte/prof_bahn.txt","w").write(", ".join(f"{a:.2f}, {b:.2f}, {c:.2f}" for a,b,c in out)); print(len(out))
