import sys
from PIL import Image
a=[Image.open(f'o{k}.jpg') for k in sys.argv[1]]; o=Image.new('RGB',(sum(i.width for i in a),max(i.height for i in a))); x=0
for i in a: o.paste(i,(x,0)); x+=i.width
o.save('o.jpg',quality=88); print(o.size)
