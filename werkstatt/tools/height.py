# builds H4: 4 m vertex grid (7681^2) from DGM tiles, terrarium fill elsewhere
from common import *
import urllib.request,io,time
from PIL import Image
from scipy.ndimage import map_coordinates,gaussian_filter,distance_transform_edt
W=NC*CS//4+1
def main():
    x=(np.arange(W)*4-HALF*CS).astype(float)   # game x ; z same
    H=np.zeros((W,W),np.float32); ok=np.zeros((W,W),bool)
    import glob
    for f in glob.glob(SP+"/raw/h/*.npy"):
        e,n=map(int,os.path.basename(f)[:-4].split("_")); a=np.load(f)
        X0=e*1000-E0; Y0=n*1000-N0           # cell centres X0+1+2i
        i=np.where((x>=X0)&(x<X0+2000))[0]; j=np.where((-x>=Y0)&(-x<Y0+2000))[0]
        if len(i)==0 or len(j)==0: continue
        ci=np.clip(((x[i]-X0)/2).astype(int),0,999); cj=np.clip(((-x[j]-Y0)/2).astype(int),0,999)
        ci0=np.maximum(ci-1,0); cj0=np.maximum(cj-1,0)
        q=[a[np.ix_(p,o)].astype(np.float32) for p in(cj0,cj) for o in(ci0,ci)]
        good=np.all([v>0 for v in q],0); v=sum(q)/4/40-50
        H[np.ix_(j,i)]=np.where(good,v,H[np.ix_(j,i)]); ok[np.ix_(j,i)]|=good
    print("dgm coverage",ok.mean(),flush=True)
    # terrarium z12 fill
    Z=12; n2=2**Z; inv=Transformer.from_crs(25832,4326,always_xy=True)
    c=np.arange(0,W,8); gx,gz=np.meshgrid(x[c],x[c]); lo,la=inv.transform(gx+E0,-gz+N0)
    px=(lo+180)/360*n2*256; py=(1-np.arcsinh(np.tan(np.radians(la)))/np.pi)/2*n2*256
    tx0,tx1,ty0,ty1=[int(v//256) for v in(px.min(),px.max(),py.min(),py.max())]
    M=np.zeros(((ty1-ty0+1)*256,(tx1-tx0+1)*256),np.float32)
    for ty in range(ty0,ty1+1):
        for tx in range(tx0,tx1+1):
            d=urllib.request.urlopen(f"https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{Z}/{tx}/{ty}.png",timeout=60).read()
            a=np.asarray(Image.open(io.BytesIO(d)).convert("RGB")).astype(np.float32)
            M[(ty-ty0)*256:(ty-ty0+1)*256,(tx-tx0)*256:(tx-tx0+1)*256]=a[...,0]*256+a[...,1]+a[...,2]/256-32768
    M=gaussian_filter(M,1.2)
    t=map_coordinates(M,[py-ty0*256-.5,px-tx0*256-.5],order=1,mode="nearest")
    r=np.arange(W)/8.; 
    F=np.empty((W,W),np.float32)
    for s in range(0,W,512):
        rr,cc=np.meshgrid(r[s:s+512],r,indexing="ij"); F[s:s+512]=map_coordinates(t,[rr,cc],order=1,mode="nearest")
    # blend across border: offset correction fades over 400 m
    ds=16; o=ok[::ds,::ds]; diff=np.where(o,H[::ds,::ds]-F[::ds,::ds],0); dist,(ii,jj)=distance_transform_edt(~o,return_indices=True)
    corr=gaussian_filter(diff[ii,jj]*np.exp(-dist*ds*4/400),2)
    for s in range(0,W,512):
        rr,cc=np.meshgrid(np.arange(s,min(s+512,W))/ds,np.arange(W)/ds,indexing="ij")
        k=map_coordinates(corr,[rr,cc],order=1,mode="nearest"); m=~ok[s:s+512]; H[s:s+512][m]=(F[s:s+512]+k)[m]
    np.save(SP+"/raw/H4.npy",H); print("H4",H.min(),H.max())
    im=Image.fromarray((np.clip((H[::8,::8]-100)/900,0,1)*255).astype(np.uint8)); im.save(SP+"/raw/h4.png")
if __name__=="__main__": main()
