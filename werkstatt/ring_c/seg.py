from basis import *; import math,sys
for i in map(int,sys.argv[1].split(",")):
    m=M[str(i)]; print(i,H[i]["a"],"F",m["nn"]); x=0
    for s in m["seg"]:
        L=math.hypot(s[2]-s[0],s[3]-s[1]); print("   x%.1f L%.1f Blick %d"%(x,L,(math.degrees(math.atan2(-(s[3]-s[1]),-(s[2]-s[0])))+0)%360),s); x+=L
    print("   P",[(round(a,1),round(b,1)) for a,b in H[i]["p"]])
