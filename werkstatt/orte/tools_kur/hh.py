import json,math
H=json.load(open("/PROJEKT/werkstatt/orte/tools_kur/h.json"))
def h(x,z):
    i=math.floor(x/512); j=math.floor(z/512); a=H[f"{i},{j}"]; fx=min((x-i*512)/4,127.999); fz=min((z-j*512)/4,127.999); p=int(fx); q=int(fz); fx-=p; fz-=q; k=q*129+p
    l=lambda a,b,t:a+(b-a)*t
    return l(l(a[k],a[k+1],fx),l(a[k+129],a[k+130],fx),fz)
