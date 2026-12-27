import sys; sys.argv=['x']; exec(open('view_bahn.py').read())
p=env['at'](645,1.7); e,c=terr(p.x,p.z,30); m=e.mean(1); d=np.hypot(m[:,0]-p.x,m[:,2]-p.z); i=np.argsort(d)[:6]; print(p.v,HOEHE(p.x,p.z)); print(m[i],d[i])
for s in (641,642,643,644,645,646,647):
  r=''
  for o in np.arange(-5,5.1,.5):
    p=env['at'](s,float(o)); d=np.hypot(m[:,0]-p.x,m[:,2]-p.z).min(); r+=('.' if d<.35 else 'X')
  print(s,r)
