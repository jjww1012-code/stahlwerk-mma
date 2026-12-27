import sys; sys.argv=['x']; exec(open('view_bahn.py').read())
cam=np.array(G_(646,9,9)); tgt=np.array(G_(630,0,4)); f=tgt-cam; f/=np.linalg.norm(f); r=np.cross(f,[0,1,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
W,Hh=900,600; K=W/2/math.tan(math.radians(65/2))
for px,py in ((1680-900,1080-600),(1665-900,1050-600),(1720-900,1105-600)):
    d=f+r*(px-W/2)/K-u*(py-Hh/2)/K
    for t in np.arange(1,60,.25):
        p=cam+d*t; s=nah(p[0],p[2]); g=gl(s); o=(p[0]-g.x)*rt(s).x+(p[2]-g.z)*rt(s).z; h=HOEHE(p[0],p[2])
        if p[1]<h: print(px,py,'trifft Boden bei s %.1f o %.1f y-gleis %.2f'%(s,o,h-g.y)); break
        if abs(o)<2.7 and p[1]<g.y: print(px,py,'unter Platte s %.1f o %.1f'%(s,o)); break
