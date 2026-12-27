from foot import *; from sites_cfg import *
for s in SITES:
    b=boxes(s)[0]; cx,cz,ux,uz,hw,hd=b[:6]; vx,vz=-uz,ux
    P=Polygon([(cx+ux*a*hw+vx*c*hd,cz+uz*a*hw+vz*c*hd) for a,c in((-1,-1),(1,-1),(1,1),(-1,1))])
    U=unary_union([p for q,bb,p in at(cx,cz,25)]); m=P.difference(U); print(s["n"],"A",round(P.area),"frei",round(m.area,1), [round(v,1) for v in m.bounds] if m.area>.5 else "", "tops",sorted({(str(bb.get('st'))+str(bb.get('nr')),round(float(max(r[0][:,1].min() for r in bb['r'])-s['o'][1]),1)) for q,bb,p in at(cx,cz,25) if p.intersects(P)}))
