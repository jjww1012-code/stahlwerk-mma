import json,sys
from PIL import Image,ImageDraw,ImageFont
H=json.load(open('orte/haeuser.json'))
cx,cz,r,out=float(sys.argv[1]),float(sys.argv[2]),float(sys.argv[3]),sys.argv[4]
S=1600/(2*r);im=Image.new('RGB',(1600,1600),'white');d=ImageDraw.Draw(im);f=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',13)
for h in H:
    if abs(h['c'][0]-cx)>r+40 or abs(h['c'][1]-cz)>r+40: continue
    q=[((x-cx+r)*S,(z-cz+r)*S) for x,z in h['p']]
    d.polygon(q,fill='#e8d9b8',outline='#555')
    c=((h['c'][0]-cx+r)*S,(h['c'][1]-cz+r)*S)
    [d.text((c[0]-40,c[1]-14+14*i),t,fill="black",font=f) for i,t in enumerate([str(h["id"]),h["a"],h["n"][:22]]) if t]
for k in range(-10,11):
    v=k*r/5
    X=round((cx+v)/10)*10; Z=round((cz+v)/10)*10
    d.line([((X-cx+r)*S,0),((X-cx+r)*S,1600)],fill='#c0d0ff'); d.text(((X-cx+r)*S,2),str(X),fill='blue',font=f)
    d.line([(0,(Z-cz+r)*S),(1600,(Z-cz+r)*S)],fill='#c0d0ff'); d.text((2,(Z-cz+r)*S),str(Z),fill='blue',font=f)
im.save(out)
