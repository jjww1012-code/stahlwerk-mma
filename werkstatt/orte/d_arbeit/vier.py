import sys,os
from PIL import Image,ImageDraw
sd="/PROJEKT/werkstatt/strasse/sd/"; D="/PROJEKT/werkstatt/orte/d_arbeit/"
a=sys.argv[1:]; b=1000; o=Image.new("RGB",(2*b,(len(a)+1)//2*565)); g=ImageDraw.Draw(o)
for n,p in enumerate(a):
    f=[x for x in os.listdir(sd) if x.startswith(p)][0]; im=Image.open(sd+f).convert("RGB"); im=im.resize((b,int(im.height*b/im.width)))
    o.paste(im,(n%2*b,n//2*565)); g=ImageDraw.Draw(o); g.rectangle([n%2*b,n//2*565,n%2*b+90,n//2*565+14],fill="black"); g.text((n%2*b+3,n//2*565+2),p,fill="yellow")
    for k in range(0,2048,200): g.text((n%2*b+k*b/2048,n//2*565+16),str(k),fill="red")
o.save(D+"vier.jpg",quality=88)
