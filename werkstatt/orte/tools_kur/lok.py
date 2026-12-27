import json,math
from hh import h
Hs={x['id']:x for x in json.load(open('../haeuser.json'))}
def frame(a,b):  # a->b = lokale X-Richtung (links->rechts von vorn gesehen); Z = X x Y
    L=math.hypot(b[0]-a[0],b[1]-a[1]); X=((b[0]-a[0])/L,(b[1]-a[1])/L); Z=(-X[1],X[0]); return X,Z  # Z=X×Y: (xx,0,xz)x(0,1,0) = (-xz,0,xx)
def loc(p,o,X,Z): d=(p[0]-o[0],p[1]-o[1]); return (round(d[0]*X[0]+d[1]*X[1],2),round(d[0]*Z[0]+d[1]*Z[1],2))
