import pickle,sys,numpy as np
from shapely.geometry import Polygon
def tile(x,z):
    E=x+444000;N=5401000-z; e=int(E//1000); n=int(N//1000); e-= (e-429)%2; n-=(n-5392)%2
    return f"raw/b/{e}_{n}.pkl"
if __name__=='__main__':
    x,z,r=map(float,sys.argv[1:4]); d=pickle.load(open(tile(x,z),'rb')); print(type(d),len(d)); k=d[0] if isinstance(d,list) else list(d.items())[0]; print(str(k)[:900])
