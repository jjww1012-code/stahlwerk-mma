import json,sys,os
from PIL import Image,ImageDraw,ImageFont
SP="/PROJEKT/werkstatt/"; K=json.load(open(SP+"orte/d_arbeit/kand.json"));F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",22)
sd=os.listdir(SP+"strasse/sd")
def sheet(ps,fn,cols=3):
    w=640;h=480;o=Image.new("RGB",(cols*w,((len(ps)+cols-1)//cols)*h))
    for n,p in enumerate(ps):
        f=[x for x in sd if x.startswith(p)][0]; im=Image.open(SP+"strasse/sd/"+f).convert("RGB"); s=im.size; im.thumbnail((w,h)); o.paste(im,((n%cols)*w,n//cols*h)); ImageDraw.Draw(o).text(((n%cols)*w+5,n//cols*h+5),f"{p} {s}",fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    o.save(SP+"orte/d_arbeit/"+fn,quality=85)
A=sys.argv[2:]; sheet(A,sys.argv[1])
