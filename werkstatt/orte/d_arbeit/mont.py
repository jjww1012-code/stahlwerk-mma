import sys
from PIL import Image
d="/PROJEKT/werkstatt/orte/d_arbeit/"
A=sys.argv[2:];w=960;o=Image.new("RGB",(2*w,((len(A)+1)//2)*545))
for n,a in enumerate(A):
    im=Image.open(d+"u_"+a+".jpg");im.thumbnail((w,540));o.paste(im,(n%2*w,n//2*545))
o.save(d+sys.argv[1],quality=85)
