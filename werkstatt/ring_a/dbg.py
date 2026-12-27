import sys
exec(open("/PROJEKT/werkstatt/ring_a/haus_a.py").read().split('if __name__')[0])
src=src.split('if __name__=="__main__":')[0]; exec(compile(src,"h","exec"))
H={h["id"]:h for h in json.load(open(SP+"/orte/haeuser_weit.json"))}
for i in map(int,sys.argv[1:]):
    pj=Polygon(H[i]["p"]).buffer(0).buffer(.05); a,b,c,d=pj.bounds
    for o in {(x,y) for x in range(int(a//CS)-(a%CS<30),int(c//CS)+1+(c%CS>CS-30)) for y in range(int(b//CS)-(b%CS<30),int(d//CS)+1+(d%CS>CS-30))}:
        k=kachel(*o)
        if not k or not k.ok: continue
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; I=np.where((m[:,0]>a-1)&(m[:,0]<c+1)&(m[:,2]>b-1)&(m[:,2]<d+1))[0]
        q=m-N*np.array([.45,0,.45]); S={}
        for t in I:
            v=k.i[t][0]; ins=pj.contains(Point(q[t,0],q[t,2])); L,hh=k.w[v]; S.setdefault((tuple(np.round(N[t],2)),round(float(L),1),round(float(hh),1),int(k.c[v,3]),ins),[]).append(np.round(m[t],1).tolist())
        print(i,o,len(I)); 
        for key,v in S.items():
            if abs(key[0][1])<.1 and key[1]>1: print("  ",key,v[:1],len(v))
