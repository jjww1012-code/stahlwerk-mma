# g_wand.py id [id..]: alle Waende je Kachel mit Weltkoordinaten, Fusshoehe, Oberkante, Gelaende (aus haus.py uebernommen, nichts geaendert)
import sys,os,re,io,contextlib
S=os.path.dirname(os.path.abspath(__file__))+"/../"; src=open(S+"haus.py").read()
src=src.replace("        used+=ts; v=id(w) in vorne; zu=0; m_=0","        used+=ts; v=id(w) in vorne; zu=0; m_=0\n        if L>.8: print(f\"   ({o[0]:.1f},{o[2]:.1f})->({o[0]+d[0]*L:.1f},{o[2]+d[2]*L:.1f}) b=[{nn[0]:.2f},{nn[2]:.2f}] L={L:.1f} fuss={o[1]:.1f} oben={o[1]+ev:.1f} Q={[(round(float(p[0]),1),round(float(p[1]),1)) for p in (Q if hasattr(Q,'exterior') else max(Q.geoms,key=lambda g:g.area)).exterior.coords]} Gel={boden(o[0]+nn[0]*.8,o[2]+nn[2]*.8):.1f}/{boden(o[0]+d[0]*L+nn[0]*.8,o[2]+d[2]*L+nn[2]*.8):.1f} Y0={Y0:.1f} {'FRONT' if v else ''}\")")
src=src.replace("H,S=lade();","H,S=lade(); S.update({q:dict(id=q,a='',col='#ffffff',f={}) for q in [int(sys.argv[2])] if q not in S});",1)
import os as _o; _o.chdir(S+"sandkasten")
for i in sys.argv[1:]:
    print("==",i); sys.argv=["haus.py","--bild",i,S+"strasse/pruef/g_schau/tmp"]
    try: exec(compile(src,S+"haus.py","exec"),{"__name__":"__main__","__file__":S+"haus.py"})
    except SystemExit: pass
