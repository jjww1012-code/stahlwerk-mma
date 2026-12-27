import sys; from g_schau import *
def k(ids,name,cols=4):
    w,h=480,270; im=Image.new("RGB",(cols*w,((len(ids)+cols-1)//cols)*(h+22))); D=ImageDraw.Draw(im)
    for n,a in enumerate(ids):
        i=[f for f in F if f.startswith(a)][0]; x=n%cols*w; y=n//cols*(h+22); im.paste(Image.open(Q+f"sd/{i}.jpg").convert("RGB").resize((w,h)),(x,y+22)); p=F[i][0]; D.text((x+4,y+2),f"{a} ({p[0]:.0f},{p[1]:.0f}) az{F[i][1]}",fill=(255,220,90),font=FT)
    im.save(Q+f"pruef/g_schau/{name}.jpg",quality=85)
k("27a3 3498 190e 74dd 4243 8937 e598 e966 e43e 3e9d 4828 3b90 5c8a 1345 70c3 b5ab 0d8a 3f89 0a80 7175 8923".split(),"kA")
k("5542 1a2c 0b9c b5bd 38ac 9a75 eb69 8902 ffb4 bb47 5af1 d43e d32b c6e3 a289 c86d f09a 19e6 6e30 f5a9 1282 be89 3248 9119 12b0 1dfd 7146 85d0".split(),"kB")
