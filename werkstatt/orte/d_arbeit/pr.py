# pr.py id [id..]: links meine Entzerrung, rechts gebautes Haus -> pr.jpg
import sys,subprocess,os,json,math
from PIL import Image
SP="/PROJEKT/werkstatt/"; D=SP+"orte/d_arbeit/"; ids=sys.argv[1:]
subprocess.run([SP+"venv/bin/python",SP+"haus.py","--bild",",".join(ids),D+"pruef"],check=True); im=Image.open(f"{D}pruef/{ids[0]}.jpg"); o=Image.new("RGB",(1800,720*len(ids)))
for n,i in enumerate(ids):
    b=im.crop(((n%2)*930+460,n//2*490,(n%2)*930+920,n//2*490+480)).resize((690*1,720)); 
    if os.path.exists(f"{D}o_{i}.jpg"): a=Image.open(f"{D}o_{i}.jpg"); a.thumbnail((1100,715)); o.paste(a,(0,n*720))
    o.paste(b,(1105,n*720))
o.save(D+"pr.jpg",quality=88)
