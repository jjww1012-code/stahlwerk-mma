import json,struct,sys,array
from compression import zstd
from lok import *
W=sys.argv[1]; T=[];P=[]
for i in (-1,0):
    b=open(f"{W}/data/bb/n_{i}_-1.bin","rb").read(); r=zstd.decompress(b[4:]); L=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+L])["_s"]
    def g(k):
        a=array.array("f"); o,n=m[k][:2]; a.frombytes(r[4+L+o:4+L+o+n]); return a
    t=g("tr"); T+=[(t[k],t[k+1],t[k+2],t[k+3]) for k in range(0,len(t),4)]
    t=g("pr"); P+=[tuple(t[k:k+5]) for k in range(0,len(t),5)]
print(len(T),len(P))
X,Z=frame((-37.19,-44.17),(23.37,-67.15)); o=(-37.19,-44.17)
for t in T:
    q=loc((t[0],t[2]),o,X,Z)
    if -15<q[0]<85 and -45<q[1]<8: print("Baum",q,t[3])
for t in P:
    q=loc((t[1],t[3]),o,X,Z)
    if -15<q[0]<85 and -45<q[1]<8: print("Prop",int(t[0]),q)
X,Z=frame((-95.19,-85.92),(-105.37,-115.95)); o=(-100.28,-100.935)
print("Kurhaus")
for t in P:
    q=loc((t[1],t[3]),o,X,Z)
    if -72<q[0]<72 and -8<q[1]<30: print("Prop",int(t[0]),q)
for t in T:
    q=loc((t[0],t[2]),o,X,Z)
    if -72<q[0]<72 and -20<q[1]<30: print("Baum",q)
X,Z=frame((-87.99,-254.96),(-94.8,-295.31)); o=(-88.0,-255.0)
print("Trink")
for t in P:
    q=loc((t[1],t[3]),o,X,Z)
    if -45<q[0]<45 and -30<q[1]<35: print("Prop",int(t[0]),q)
for t in T:
    q=loc((t[0],t[2]),o,X,Z)
    if -45<q[0]<45 and -30<q[1]<25: print("Baum",q)
print("Hoehen Kolonnade", [ [round(h(-37.19+X0*.93495+Z0*.354775, -44.17-X0*.354775+Z0*.93495),2) for X0 in (-6,0,20,40,65,71)] for Z0 in (0,-6,-10,-18,-26,-31,-36)])
print("Hoehen Trink",[ [round(h(-88-X0*.16642+Z0*.98605,-255-X0*.98605-Z0*.16642),2) for X0 in (-39,-20,0,20,41)] for Z0 in (14,8,4,0,-5,-10,-24)])
print("Hoehen Stift",[ [round(h(230.77+X0*.824+Z0*.56657,-357.3-X0*.56657+Z0*.824),2) for X0 in (-6,0,20,40,56)] for Z0 in (4,0,-10,-20,-30,-34)])
