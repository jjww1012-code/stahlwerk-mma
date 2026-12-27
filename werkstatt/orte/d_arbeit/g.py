import sys
from PIL import Image
D="/PROJEKT/werkstatt/orte/d_arbeit/"
im=Image.open(D+"pruef/"+sys.argv[1]+".jpg").crop((460,100,925,470)); im.resize((1395,1110),3).save(D+"g.jpg",quality=88)
