exec(open('sim_bahn.py').read().split("if __name__=='__main__'")[0])
e=env; T=e['HALT']+e['FAHRT']; print('Fahrzeit',e['FAHRT'],'Takt',T)
pr=None;mx=0
for i in range(int(2*T/.1)):
    t=i*.1; s,v,h,r=e['lage'](t); assert 1-1e-6<=s<=1109+1e-6 and r>=-1e-6
    if pr is not None: mx=max(mx,abs(s-pr)); assert abs(s-pr)<=.61
    pr=s
print('max Schritt',mx)
# Abstand der Wagen in der Ausweiche und Lichtraum
m=9
for i in range(int(2*T/.05)):
    s=e['lage'](i*.05)[0]; q=1110-s
    if abs(s-q)<14:
        for k in (-4.6,0,4.6):
            a=e['at'](s+k,0.0)
            for l in np.arange(-4.6,4.7,.4):
                b=e['at'](q+l,e['ab'](q+l)); m=min(m,math.hypot(a.x-b.x,a.z-b.z))
print('kleinster Achsabstand Begegnung',round(m,2),'(Wagenbreite 2.4-2.6)')
# Bruecken-/Tunnellichtraum: Dach bei 3.15 ueber Schiene (+.15)
for s0,w in ((557,3.4),(955,4.0),(1012,4.4)):
    y=e['gl'](s0+w/2+.3).y+3.75-.22; c=min(y-(e['lager'](float(s),0)*Vector3(x,0,0)).y for s in range(int(s0-8),int(s0+8)) for x in (0,)) 
    mn=9
    for s in np.arange(s0-7,s0+7,.25):
        X=e['lager'](float(s),0)*e['_schief']()
        for z in np.arange(-4.8,4.9,.2):
            p=X*Vector3(0,3.17,float(z)); u=e['nah'](p.x,p.z)
            if abs(u-s0)<=w/2+.15: mn=min(mn,y-p.y)
    print('Bruecke',s0,'Luft ueber Dach',round(mn,2))
mn=9
for s in np.arange(600,645,.5):
    X=e['lager'](float(s),0)*e['_schief']()
    for z in np.arange(-4.8,4.9,.4):
        for x in (-1.3,0,1.3):
            p=X*Vector3(x,3.0+(.17 if x==0 else .0),float(z)); u=e['nah'](p.x,p.z)
            if 607<=u<=637:
                g=e['gl'](u);r=e['rt'](u);o=(p.x-g.x)*r.x+(p.z-g.z)*r.z; h=2.4+math.sqrt(max(0,2.05**2-o*o))-(p.y-g.y); mn=min(mn,h)
print('Tunnel Luft',round(mn,2))
# Wagen gegen Treppe/Bahnsteig: Boden, Halt
for s in (1.0,1109.0):
    X=e['lager'](s,0); print('Halt',s,'Neigung %.3f'%((e['gl'](s+3).y-e['gl'](s-3).y)/6),'Wagenmitte',[round(v,1) for v in X.origin.v],'Ausstieg',[round(v,1) for v in e['at'](s,2.35).v],'y',round(e['st'](s)+.25,2))
for n,t,p in (('Tal',e['_tt'](),[(-40,12),(-30,0),(-10.5,0),(-18,-22)]),('Berg',e['_bt'](),[(18,8),(16,20),(45,30),(-10,14)])):
    for x,z in p: q=t*Vector3(float(x),0,float(z)); print(n,x,z,'->',round(q.x,1),round(HOEHE(q.x,q.z),1),round(q.z,1))
for s,o in ((500,1.8),(655,1.8),(935,1.8),(585,1.8)): q=e['at'](float(s),o); print(s,[round(v,1) for v in q.v],round(HOEHE(q.x,q.z),1))
