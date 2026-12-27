import sys; exec(open('sim_bahn.py').read().split("if __name__=='__main__'")[0])
gl=env['gl'];at=env['at']
a0=gl(606.5);b0=gl(640.0);L=math.hypot(b0.x-a0.x,b0.z-a0.z);ux,uz=(b0.x-a0.x)/L,(b0.z-a0.z)/L
for s in range(634,652,2):
    r=[]
    for o in (-6,-4,-2.7,-1.7,0,1.7,2.7,4,6):
        p=at(s,o); h=HOEHE(p.x,p.z); al=(b0.x-p.x)*ux+(b0.z-p.z)*uz; bl=(p.x-b0.x)*uz-(p.z-b0.z)*ux; r.append('%5.1f%s'%(h-gl(s).y,'*' if -2<al<24 and abs(bl)<2.5 and 448.5<h<459.5 else ' '))
    print(s,round(gl(s).y,1),r)
