import sys
from sicht import *; import persp
def blatt(n):
    o=Image.new("RGB",(1900,1200)); 
    for j,i in enumerate(ids[n:n+2]):
        L=WA[str(i)]; m=G.M[i]; y=j*600
        if not L: L=[list(G.Z[i][k]) for k in range(len(G.Z[i]))]; pre="z"
        else: pre=""
        q=L[0]; d=math.hypot(q[2]-H[i]["c"][0],q[3]-H[i]["c"][1]); fov=max(70,min(115,2*math.degrees(math.atan((m["LF"]+8)/2/max(3,d-4))))); pit=min(24,max(6,math.degrees(math.atan(m["H"]/2/max(4,d-4)))-6))
        for c,f in enumerate((lambda:zelle(f"{i}:{pre}0",626,596),lambda:persp.ans(q[1],i,fov,pit,0,626,596),lambda:zelle(f"{i}:{pre}1",626,596))):
            try: 
                r=f(); 
                if r: o.paste(r,(c*633,y))
            except Exception as e: print(i,c,repr(e))
    o.save(f"{G.SP}ring_b/d{n//2:02d}.jpg",quality=88)
if __name__=="__main__":
    from multiprocessing import Pool
    with Pool(5) as p: p.map(blatt,range(0,len(ids),2))
