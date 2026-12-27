# haus.py + "kante" (Strassenfront als Linienzug); immer frisch aus haus.py abgeleitet
import sys,os
SP="/PROJEKT/werkstatt"
src=open(SP+"/haus.py").read()
if '"kante"' not in src:
    def ers(a,b):
        global src
        assert src.count(a)==1,a; src=src.replace(a,b)
    a="    if not front: front=[max(W,key=lambda w:w[3]*w[4])]; F=front[0][1]\n"
    ers(a,'''    if f.get("kante"):   # Strassenfront von Hand: Linienzug links->rechts, darf um Ecken gehen
        KL=shapely.LineString(f["kante"]); fk=[]
        for tol in (.6,1.6,3.6):
            for w in sorted(W,key=lambda w:-w[3]*w[4]):
                p0=w[0][[0,2]]; p1=p0+w[2][[0,2]]*w[3]; m_=(p0+p1)/2; a_,b_=KL.project(Point(p0)),KL.project(Point(p1))
                if w[3]>.6 and KL.distance(Point(m_))<tol and b_-a_>w[3]*.8 and not any(w is q[2] for q in fk) and all(b_<u+.6 or a_>v-.6 for u,v,_ in fk): fk.append((a_,b_,w))
        for w in list(W):   # doppelte Wand in derselben Ebene (zwei Gebaeudeteile uebereinander gelegt)
            if any(w is q[2] for q in fk): continue
            p0=w[0][[0,2]]; p1=p0+w[2][[0,2]]*w[3]; m_=(p0+p1)/2; a_,b_=KL.project(Point(p0)),KL.project(Point(p1)); l_,h_=w[0][1]+w[6].bounds[1],w[0][1]+w[6].bounds[3]
            for u,v,q in fk:
                if KL.distance(Point(m_))<.6 and w[1]@q[1]>.95 and min(b_,v)-max(a_,u)>(b_-a_)*.6 and min(h_,q[0][1]+q[6].bounds[3])-max(l_,q[0][1]+q[6].bounds[1])>(h_-l_)*.5: used+=w[5]; W=[z for z in W if z is not w]; break
        if fk: front=[q[2] for q in sorted(fk,key=lambda q:q[0])]; F=max(front,key=lambda w:w[3])[1]
        if fk and f.get("glatt",True):   # kleine Vor- und Ruecksprünge (<0,8 m) zu einer Wandebene zusammenfassen
            gr=[]
            for w in front:
                g=gr[-1] if gr else None; v=(w[0]-g[0][0]) if g else None
                if g and w[1]@g[0][1]>.985 and abs(v@g[0][1])<.8 and abs((w[0]+w[2]*w[3]-g[0][0])@g[0][1])<.8 and v@g[0][2]-max((q[0]-g[0][0])@g[0][2]+q[3] for q in g)<1.3: g.append(w)
                else: gr.append([w])
            front=[]
            for g in gr:
                if len(g)==1: front.append(g[0]); continue
                lg=max(g,key=lambda w:w[3]); nn=lg[1]; d=lg[2]; of=max((w[0]-lg[0])@nn for w in g); s0=min((w[0]-lg[0])@d for w in g); s1=max((w[0]-lg[0])@d+w[3] for w in g); o=lg[0]+nn*of+d*s0
                q=unary_union([shapely.affinity.translate(w[6],(w[0]-o)@d,w[0][1]-o[1]).buffer(.7,join_style=2) for w in g]).buffer(-.7,join_style=2); L_=s1-s0
                if q.geom_type!="Polygon": front+=g; continue
                q=q.intersection(box(0,-50,L_,200)); nw=[o,nn,d,float(L_),lg[4],[t for w in g for t in w[5]],q]; W=[w for w in W if not any(w is z for z in g)]+[nw]; front.append(nw)
'''+a)
    ers('''    def dreiecke(k,pj):
''','''    def dreiecke(k,pj,ka=None,j0=None):
        R=dreiecke0(k,pj)
        if not ka: return R
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; D=set(R)   # Wand der amtlichen Karte steht weiter vorn als der Grundriss
        for (x0,z0),(x1,z1) in zip(ka,ka[1:]):
            L=math.hypot(x1-x0,z1-z0)
            if L<4: continue
            dx,dz=(x1-x0)/L,(z1-z0)/L; nx,nz=-dz,dx; of=(m[:,0]-x0)*nx+(m[:,2]-z0)*nz; sl=(m[:,0]-x0)*dx+(m[:,2]-z0)*dz
            for t in np.where((N[:,0]*nx+N[:,2]*nz>.97)&(of>.4)&(of<3.6)&(sl>.3)&(sl<L-.3)&(k.c[k.i[:,0],3]<200))[0]:
                w=k.w[k.i[t][0],0]; pt=Point(m[t,0]-nx*.45,m[t,2]-nz*.45)
                if t not in D and w>L*.6 and w<L*1.3 and not any(j!=j0 and PO[j].contains(pt) for j in TR.query(pt)): R.append(t); D.add(t)
        return R
    def dreiecke0(k,pj):
''')
    ers('dreiecke(k,PO[i].buffer(.05))','dreiecke(k,PO[i].buffer(.05),s["f"].get("kante"),i)')
    ers('ub=seite(L) if not v and f.get("el")','ub=seite(L) if not v and not f.get("nurfront") and f.get("el")')   # Strassenseiten stehen schon in kante, Hofwaende bekommen nur schlichte Fenster
    ers("        else: del ANS[na:]\n","        else: ANS[:]=AN0\n"); ers("        na=len(ANS)\n","        na=len(ANS); AN0=list(ANS)\n")   # Vorschau: Seitenwaende wieder ganz entfernen (insert(0) verschob die Liste)
if __name__=="__main__": exec(compile(src,SP+"/haus.py","exec"))
