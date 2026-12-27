from common import *
from PIL import Image
import glob
A=SP+"/raw/mh/assets/"
for x in glob.glob(A+"eyes/materials/*.png"): q=Image.open(x); print(os.path.basename(x),q.mode,q.size, q.convert("RGBA").getextrema()[3]); q=q.convert("RGBA"); q.thumbnail((512,512)); q.save(OUT+"/data/human/tex/eye_"+os.path.basename(x)[:-4]+".wtx","WEBP",quality=92)
t=Image.open(OUT+"/assets/tattoos.png"); print("tat",t.mode,t.size,t.getextrema())
