import sys; from PIL import Image
a=[Image.open(f) for f in sys.argv[2:]]; W,H=a[0].size; c=Image.new('RGB',(W*2,H*((len(a)+1)//2)))
for i,x in enumerate(a): c.paste(x,((i%2)*W,(i//2)*H))
c.save(sys.argv[1])
