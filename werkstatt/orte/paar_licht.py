import sys
from PIL import Image
L=[Image.open('foto_licht/'+f).convert('RGB') for f in sys.argv[2:]];h=520;L=[i.resize((int(i.width*h/i.height),h)) for i in L]
n=len(L);rows=[L[i:i+2] for i in range(0,n,2)];W=max(sum(i.width for i in r) for r in rows);O=Image.new('RGB',(W,h*len(rows)))
for y,r in enumerate(rows):
    x=0
    for i in r:O.paste(i,(x,y*h));x+=i.width
O.save('foto_licht/'+sys.argv[1])
