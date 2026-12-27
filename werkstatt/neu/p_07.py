import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from p_lib import *
# --- Wagnerstrasse 2: flacher weisser Markt mit dunklem Fensterband, Pfeilern und Eingangsportal (im Foto teils von Baeumen verdeckt)
if J(222154337):
    C="#e9e9ea"; BA="#4b535b"; PF="#f2f1f0"; PO="#e6d3cb"
    def wand(L,H,a=0,b=None,y=3.0,hh=.85):
        b=b or L; m=(a+b)/2; return [["X",m,y,b-a,hh,.07,BA,"glas"],["X",m,y-.06,b-a,.07,.12,"#8d9399","metall"],["X",m,y+hh,b-a,.06,.12,"#8d9399","metall"],["X",a+1.2,y,.06,hh,.1,"#6d747b","metall",0,{"n":max(1,int((b-a)/1.2)-1),"dx":1.2}],["X",a+2.4,.0,.03,y-.06,.05,"#cfd1d3","metall",0,{"n":max(1,int((b-a)/2.4)-1),"dx":2.4}],["X",m,-.1,b-a,.3,.06,"#a9abad","stein"],["X",m,H-.16,b-a,.18,.14,"#9a9fa4","metall"]]
    pf=lambda x,b,H:[["X",x,-.1,b,H+.25,.35,PF,"putz"],["X",x,H+.15,b+.1,.08,.42,"#9a9fa4","metall"]]
    bu=[busch([(x,.4,.7,c,.8,1.2),(x+1.1,.3,.6,D(c,1.1),.7,1.2)]) for x,c in((3.0,"#56703f"),(8.0,"#63804a"),(13.5,"#4f6a3a"))]
    el=[wand(18.2,4.8),pf(.4,.8,4.8),pf(17.8,.8,4.8),pf(9.1,.5,4.8),["X",4.6,.4,5.0,2.4,.06,"#59646d","glas"],[["X",2.1+k*1.25,.4,.07,2.4,.1,"#8d9399","metall"] for k in range(5)],bu]
    la=[wand(45.3,5.7,0,31.0,3.35,.85),wand(45.3,5.7,32.2,43.6,3.35,.85),pf(31.6,1.2,5.7),pf(44.45,1.7,5.5),
        ["X",37.45,-.1,4.5,3.6,.9,PO,"putz"],["X",37.45,.0,2.9,2.75,.95,"#4d565e","glas"],["X",37.45,.0,.08,2.7,1.0,"#c9cbcd","metall"],[["X",37.45+s*1.4,.0,.08,2.7,1.0,"#c9cbcd","metall"] for s in(-1,1)],["X",37.45,2.95,1.5,.45,.98,"#d9643a","metall"],["X",37.45,3.5,4.7,.1,1.0,"#9a9fa4","metall"],
        ["X",42.6,.3,1.8,2.7,.06,"#4d565e","glas"],[["X",42.6+s*.9,.3,.07,2.7,.1,"#c9cbcd","metall"] for s in(-1,0,1)],["X",34.0,.3,2.0,2.7,.06,"#4d565e","glas"],[["X",x,-.1,.45,.45,.45,"#a59f95","stein",1.2] for x in(34.0,40.8)]]
    lb=[wand(45.3,4.8),pf(.4,.8,4.8),pf(44.9,.8,4.8),pf(22.6,.6,4.8),["X",9.0,.0,3.2,3.0,.08,"#8d9399","metall"],[["X",9.0,.3+k*.45,3.2,.03,.1,"#73797f","metall"] for k in range(6)],["X",30.0,.0,1.1,2.2,.08,"#6d747b","metall"]]
    h(222154337,C,"#8d8f92",None,0,el,gw=PF,fr="#c9cbcd",so=None,tu=BA,la=None,h0=4.8,oh=3,n=0,ax=4,w="eins",ws=[2.0,1.2],el2=[w2([.86,-.51],45.3,la),w2([-.86,.51],45.3,lb),w2([.51,.86],18.2,[wand(18.2,4.8),pf(9.1,.5,4.8)])])
