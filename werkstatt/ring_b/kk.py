import sys
src=open("karte.py").read().split("\nfor n,(x,z)")[0]; exec(src)
i=int(sys.argv[1]); w=float(sys.argv[2]) if len(sys.argv)>2 else 70; x,z=H[i]["c"]; karte(sys.argv[3] if len(sys.argv)>3 else "kk",x-w/2,z-w*.35,w,w*.7,1500/w)
