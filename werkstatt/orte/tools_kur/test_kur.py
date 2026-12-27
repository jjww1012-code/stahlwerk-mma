import sys; from gd import *
import gd
e=env(); load("ort_kur.gd",e)
views={"kurhaus":[((0,3.2,34),(0,5,0)),((38,22,60),(-5,4,-10)),((-40,2.6,22),(-22,3.5,-3))],
"kolonnaden":[((30,3,-18),(2,2.2,-4)),((35,2.2,-12.5),(31,2,-5.4)),((90,16,-60),(30,2,-15))],
"trinkhalle":[((0,1,34),(0,5,0)),((-30,3.2,-4.7),(20,3.5,-4.9)),((62,8,30),(10,4,-4))],
"stiftskirche":[((-28,3,18),(10,24,-14)),((62,10,-80),(20,16,-14)),((75,30,40),(20,18,-14)),((-40,45,12),(5.4,44,-14.85)),((-16,3,-15),(5,7,-14.85))]}
fr={"kurhaus":lambda:e["frame"](V2(-100.28,-100.935),V2(-.32105,-.94706),164),"kolonnaden":lambda:e["frame"](V2(-37.19,-44.17),V2(.93495,-.35478),161.5),"trinkhalle":lambda:e["frame"](V2(-88,-255),V2(-.16642,-.98606),162),"stiftskirche":lambda:e["frame"](V2(230.77,-357.3),V2(.82401,-.56657),181.2)}
which=sys.argv[1].split(","); 
for k in which:
    n=N3(); e[k](n); tr,st=collect(n); print(k,"Dreiecke",len(tr)); [print("  ",s) for s in st]
    T=fr[k]()
    vs=views[k] if len(sys.argv)<3 else [views[k][int(i)] for i in sys.argv[2].split(",")]
    for i,(c,l) in enumerate(vs): render(tr,T*V3(*c),T*V3(*l),f"r_{k}_{i}.png",1100,640,60)
print("Warnungen",list(gd.WARN)[:20])
