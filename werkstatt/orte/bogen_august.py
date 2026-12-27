import sys; from PIL import Image,ImageDraw
D='/PROJEKT/werkstatt/orte/foto_august/'
o=sys.argv[1]; F=sys.argv[2:]; W=760;H=570
S=Image.new('RGB',(W*2,H*((len(F)+1)//2)),'white'); d=ImageDraw.Draw(S)
for i,f in enumerate(F):
    im=Image.open(D+f+'.jpg').convert('RGB'); im.thumbnail((W,H)); S.paste(im,(i%2*W,i//2*H)); d.rectangle((i%2*W,i//2*H,i%2*W+28,i//2*H+14),fill='black'); d.text((i%2*W+3,i//2*H+1),f,fill='white')
S.save(o,quality=88)
