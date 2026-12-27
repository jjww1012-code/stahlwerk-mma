# bod.py x z [x z ...] : Gelaendehoehe
import sys; a=[float(v) for v in sys.argv[1:]]; sys.argv=["x"]
s=open("/PROJEKT/werkstatt/haus.py").read().split("MAT={")[0]; exec(s)
for i in range(0,len(a),2): print(a[i:i+2],round(float(boden(a[i],a[i+1])),2))
