import sys,json,math,numpy as np
from bruecken import pack
C={}
def H(x,z):
    k=(math.floor(x/512),math.floor(z/512))
    if k not in C: m,g=pack(f"../stahlwerk/data/bb/m_{k[0]}_{k[1]}.bin"); C[k]=np.frombuffer(g("h"),"f4").reshape(129,129)
    h=C[k]; a=(x-k[0]*512)/4; b=(z-k[1]*512)/4; i,j=int(a),int(b); u,v=a-i,b-j; I,J=min(i+1,128),min(j+1,128)
    return float((h[j,i]*(1-u)+h[j,I]*u)*(1-v)+(h[J,i]*(1-u)+h[J,I]*u)*v)
