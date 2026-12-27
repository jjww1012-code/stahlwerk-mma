import sys,glob
from PIL import Image
fs=sys.argv[3:] or sorted(glob.glob("/PROJEKT/werkstatt/s_*.jpg"),key=lambda f:int(f.split("_")[-1][:-4]))
c=int(sys.argv[2]); w=1600//c; ims=[Image.open(f).convert("RGB") for f in fs]; h=int(w*ims[0].height/ims[0].width); r=(len(ims)+c-1)//c; o=Image.new("RGB",(w*c,h*r))
for i,m in enumerate(ims): o.paste(m.resize((w,h),Image.LANCZOS),((i%c)*w,(i//c)*h))
o.save(sys.argv[1],quality=88)
