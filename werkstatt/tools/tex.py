import numpy as np,math,random,os,sys
from PIL import Image,ImageDraw,ImageFilter,ImageFont,ImageChops
O=os.environ["GAME"]+"/assets/"; os.makedirs(O,exist_ok=True)
rng=np.random.default_rng(4); random.seed(5)
def fbm(n,f0,oc,p=.5):
    r=np.zeros((n,n)); a=1; F=np.fft.fftfreq(n)*n; k=np.hypot(*np.meshgrid(F,F))
    for o in range(oc):
        f=f0*2**o; w=np.exp(-((k-f)/(f*.45+.5))**2); x=np.real(np.fft.ifft2(np.fft.fft2(rng.normal(size=(n,n)))*w)); r+=a*x/x.std(); a*=p
    r/=r.std(); return np.clip(.5+r*.19,0,1)
n=512; R=fbm(n,3,6); G=fbm(n,18,4,.8); H=fbm(n,8,6,.75); dx=np.roll(H,-1,1)-np.roll(H,1,1); dy=np.roll(H,-1,0)-np.roll(H,1,0)
Image.fromarray((np.stack([R,G,np.clip(.5+dx*5,0,1),np.clip(.5+dy*5,0,1)],-1)*255).astype(np.uint8)).save(O+"noise.png")
# grass
S=1024; im=Image.new("RGB",(S,S),(46,62,24)); d=ImageDraw.Draw(im)
for i in range(26000):
    x,y=random.random()*S,random.random()*S; a=random.gauss(-math.pi/2,.9); l=random.uniform(14,46); g=random.uniform(.55,1.5); c=(int(70*g),int(98*g),int(36*g))
    for ox in(-S,0,S):
        for oy in(-S,0,S):
            if -60<x+ox<S+60 and -60<y+oy<S+60: d.line([(x+ox,y+oy),(x+ox+math.cos(a)*l,y+oy+math.sin(a)*l)],fill=c,width=random.choice((2,3)))
im.resize((512,512),Image.LANCZOS).save(O+"grass.png")
# flora atlas 1024x1024: [0]=laub [1]=fichte zweig [2]=rinde [3]=busch/gras
A=Image.new("RGBA",(2048,2048),(0,0,0,0))
def tile(fn,ix):
    t=Image.new("RGBA",(1024,1024),(0,0,0,0)); fn(t,ImageDraw.Draw(t)); A.paste(t,((ix%2)*1024,(ix//2)*1024))
def leaf(d,x,y,a,l,w,c):
    p=[]; 
    for t in np.linspace(0,1,8): p.append((x+math.cos(a)*l*t-math.sin(a)*w*math.sin(math.pi*t**.8),y+math.sin(a)*l*t+math.cos(a)*w*math.sin(math.pi*t**.8)))
    for t in np.linspace(1,0,8): p.append((x+math.cos(a)*l*t+math.sin(a)*w*math.sin(math.pi*t**.8),y+math.sin(a)*l*t-math.cos(a)*w*math.sin(math.pi*t**.8)))
    d.polygon(p,fill=c)
def laub(t,d):
    for i in range(16): a=random.random()*6.28; d.line([(512,512),(512+math.cos(a)*400,512+math.sin(a)*400)],fill=(70,55,38,255),width=9)
    for i in range(620):
        r=430*math.sqrt(random.random()); a=random.random()*6.28; g=random.uniform(.5,1.35); leaf(d,512+math.cos(a)*r,512+math.sin(a)*r,random.random()*6.28,random.uniform(50,84),random.uniform(15,25),(int(84*g),int(118*g),int(44*g),255))
def fichte(t,d):
    d.line([(512,1010),(512,40)],fill=(80,58,40,255),width=14)
    for i in range(34):
        y=980-i*27; L=(1-(i/36))**.7*430+40
        for s in(-1,1):
            ex,ey=512+s*L*.9,y-L*.45; d.line([(512,y),(ex,ey)],fill=(74,56,38,255),width=6)
            for k in range(int(L/5)):
                f=k/(L/5); px,py=512+(ex-512)*f,y+(ey-y)*f
                for q in(-1,1):
                    g=random.uniform(.5,1.25); a=math.atan2(ey-y,ex-512)+q*random.uniform(.6,1.1); l=random.uniform(20,36); d.line([(px,py),(px+math.cos(a)*l,py+math.sin(a)*l)],fill=(int(44*g),int(76*g),int(42*g),255),width=5)
def rinde(t,d):
    a=np.array(t); x=np.tile(np.arange(1024),(1024,1)); N=np.kron(fbm(512,14,4,.8),np.ones((2,2))); v=.5+.5*np.sin(x*.085+N*14); v=v*.6+N*.5
    a[...,0]=np.clip(96*v+22,0,255);a[...,1]=np.clip(80*v+18,0,255);a[...,2]=np.clip(62*v+14,0,255);a[...,3]=255; t.paste(Image.fromarray(a))
def halme(t,d):
    for i in range(330):
        x=random.gauss(512,220); h=random.uniform(300,900); b=random.gauss(0,150); g=random.uniform(.55,1.4); c=(int(86*g),int(116*g),int(44*g),255); p=[(x+b*(q**2),1020-h*q) for q in np.linspace(0,1,9)]
        for k in range(8): d.line([p[k],p[k+1]],fill=c,width=max(2,int(11*(1-k/8))))
tile(laub,0);tile(fichte,1);tile(rinde,2);tile(halme,3)
# farbe in transparente bereiche ziehen (keine dunklen raender)
q=np.array(A).astype(float); b=np.array(A.filter(ImageFilter.GaussianBlur(24))).astype(float); w=b[...,3:4]/255+1e-3; m=q[...,3]<10; q[m,:3]=np.clip((b[...,:3]/1)[m]/w[m] if False else b[...,:3][m]*1.0+20,0,255)
Image.fromarray(q.astype(np.uint8)).resize((1024,1024),Image.LANCZOS).save(O+"flora.png")
# ------- Tattoos 4x4 a 512, weiss auf alpha (L)
T=Image.new("L",(2048,2048),0); Z=1024
F=lambda s,b=True:ImageFont.truetype("/System/Library/Fonts/Supplemental/"+("Arial Black.ttf" if b else "Georgia Bold Italic.ttf"),s)
def tt(ix,fn):
    t=Image.new("L",(Z,Z),0); fn(t,ImageDraw.Draw(t)); T.paste(t.resize((512,512),Image.LANCZOS),((ix%4)*512,(ix//4)*512))
def spike(d,x,y,a,l,w,cv,f=255):
    L=[];Rr=[]
    for t in np.linspace(0,1,24):
        an=a+cv*t; x+=math.cos(an)*l/24; y+=math.sin(an)*l/24; ww=w*math.sin(math.pi*min(1,t*.85+.12))**1.2; L.append((x-math.sin(an)*ww,y+math.cos(an)*ww)); Rr.append((x+math.sin(an)*ww,y-math.cos(an)*ww))
    d.polygon(L+Rr[::-1],fill=f)
def tribal(t,d):
    r=random.Random(3)
    for i in range(9):
        y=90+i*105
        for s in(-1,1): spike(d,512+s*20,y,math.pi/2-s*(1.2),r.uniform(330,460),r.uniform(26,40),s*r.uniform(1.6,2.6)); spike(d,512+s*30,y+40,-math.pi/2+s*1.0,r.uniform(180,280),18,s*2.4)
def mandala(t,d):
    for k,(r,n,l,w) in enumerate([(430,24,80,20),(330,16,110,34),(210,12,120,34),(100,8,95,28)]):
        d.ellipse([512-r,512-r,512+r,512+r],outline=255,width=7)
        for i in range(n): a=i*2*math.pi/n+k*.1; leaf(d,512+math.cos(a)*(r-l),512+math.sin(a)*(r-l),a,l,w,255); leaf(d,512+math.cos(a)*(r-l*.8),512+math.sin(a)*(r-l*.8),a,l*.6,w*.45,0); q=512+math.cos(a)*(r+24),512+math.sin(a)*(r+24); d.ellipse([q[0]-8,q[1]-8,q[0]+8,q[1]+8],fill=255)
def wings(t,d):
    for s in(-1,1):
        for row,(n,l,w) in enumerate([(13,420,24),(11,300,22),(9,190,20)]):
            for i in range(n):
                f=i/n; x=512+s*(40+f*330); y=330-math.sin(f*2.2)*150+row*30; a=math.pi/2-s*(.15+f*1.05); L=l*(.55+.6*f); leaf(d,x,y,a,L,w,255); d.line([(x,y),(x+math.cos(a)*L*.9,y+math.sin(a)*L*.9)],fill=0,width=5)
    leaf(d,512,250,math.pi/2,520,60,255)
def skull(t,d):
    d.ellipse([232,110,792,690],fill=255); d.rounded_rectangle([352,560,672,860],60,fill=255)
    for s in(-1,1): d.ellipse([512+s*135-88,370,512+s*135+88,560],fill=0); d.polygon([(512+s*8,640),(512+s*50,690),(512+s*8,570)],fill=0); spike(d,512+s*220,250,math.pi/2,150,4,s*.5,0)
    for i in range(7): x=372+i*43; d.line([(x,730),(x,850)],fill=0,width=8)
    d.line([(362,745),(662,745)],fill=0,width=10); d.line([(500,115),(530,190),(495,240),(540,300)],fill=0,width=7)
def cross(t,d):
    for w,f in((74,255),(50,0),(34,255)): d.rectangle([512-w,90+74-w,512+w,934-74+w],fill=f); d.rectangle([230+74-w,350-w,794-74+w,350+w],fill=f)
    for i in range(48): a=i*2*math.pi/48; d.line([(512+math.cos(a)*230,350+math.sin(a)*230),(512+math.cos(a)*(300+40*(i%2)),350+math.sin(a)*(300+40*(i%2)))],fill=200,width=6)
def rose(t,d):
    for k in range(9,0,-1):
        r=k*36
        for i in range(5+k%3): a=i*2*math.pi/(5+k%3)+k*.7; x,y=512+math.cos(a)*r*.55,430+math.sin(a)*r*.55; R_=r*.62+20; d.ellipse([x-R_,y-R_,x+R_,y+R_],fill=60+(k%2)*150,outline=255,width=8)
    for a,l in((.5,330),(2.6,330),(1.2,300)): leaf(d,512+math.cos(a)*240,430+math.sin(a)*240,a,l,75,255); d.line([(512+math.cos(a)*250,430+math.sin(a)*250),(512+math.cos(a)*(220+l),430+math.sin(a)*(220+l))],fill=0,width=9)
def dragon(t,d):
    P=[];
    for q in np.linspace(0,1,150): P.append((512+math.sin(q*9)*(300-150*q),930-q*800,(1-q)*18+44*math.sin(math.pi*min(1,q*1.05))))
    for x,y,w in P: d.ellipse([x-w,y-w,x+w,y+w],fill=255)
    for i in range(4,146,4): x,y,w=P[i]; x2,y2,_=P[i+3]; a=math.atan2(y2-y,x2-x); spike(d,x+math.sin(a)*w*.8,y-math.cos(a)*w*.8,a-1.1,46,9,.6); d.arc([x-w*.7,y-w*.7,x+w*.7,y+w*.7],0,200,fill=0,width=5)
    x,y,w=P[-1]; d.ellipse([x-70,y-50,x+80,y+50],fill=255); [spike(d,x-20,y-20,-math.pi/2+s*.8,170,16,s*1.2) for s in(-1,1)]; d.ellipse([x+15,y-22,x+35,y-2],fill=0); spike(d,x+60,y+25,.4,120,14,-1.5)
def wire(t,d):
    for s in(0,math.pi): d.line([(x,512+math.sin(x*.0245+s)*46) for x in range(0,1025,8)],fill=255,width=20)
    for i in range(9): x=i*128+32; [d.line([(x-46*math.cos(a),512-90*math.sin(a)),(x+46*math.cos(a),512+90*math.sin(a))],fill=255,width=14) for a in(1.0,2.1)]
def stars(t,d):
    for x,y,r in((512,300,220),(260,640,130),(760,660,150),(500,820,100),(230,250,80),(820,300,75)):
        p=[(x+math.cos(-math.pi/2+i*math.pi/5)*r*(1 if i%2==0 else .42),y+math.sin(-math.pi/2+i*math.pi/5)*r*(1 if i%2==0 else .42)) for i in range(10)]; d.polygon(p,fill=255)
        for i in range(0,10,2): d.polygon([(x,y),p[i],p[i+1]],fill=90)
def lion(t,d):
    for k in range(3):
        for i in range(34-k*6): a=i*2*math.pi/(34-k*6)+k*.13; leaf(d,512+math.cos(a)*(190-k*20),500+math.sin(a)*(210-k*20),a+.25*math.sin(i*3),260-k*60,34,255-(k%2)*110)
    d.ellipse([330,300,694,730],fill=255)
    for s in(-1,1): d.polygon([(512+s*60,455),(512+s*150,425),(512+s*135,480)],fill=0); d.line([(512+s*40,430),(512+s*165,385)],fill=0,width=14); d.line([(512,640),(512+s*85,690)],fill=0,width=12); d.line([(512+s*45,440),(512+s*52,590)],fill=60,width=9); d.ellipse([512+s*175-45,275,512+s*175+45,365],fill=230)
    d.polygon([(452,580),(572,580),(512,645)],fill=0)
def text(s,sz,st=False): 
    def f(t,d): ft=F(sz,not st); b=d.multiline_textbbox((0,0),s,font=ft,align="center"); d.multiline_text((512-(b[2]+b[0])/2,512-(b[3]+b[1])/2),s,font=ft,fill=255,align="center")
    return f
def band(t,d):
    d.rectangle([0,380,1024,410],fill=255); d.rectangle([0,614,1024,644],fill=255)
    for i in range(9): x=i*128; d.polygon([(x,420),(x+64,604),(x+128,420),(x+100,420),(x+64,545),(x+28,420)],fill=255); d.polygon([(x+64,430),(x+88,470),(x+64,510),(x+40,470)],fill=255)
def solid(t,d): d.rectangle([0,0,1024,1024],fill=235)
for i,f in enumerate([tribal,mandala,wings,skull,cross,rose,dragon,wire,stars,lion,text("STAHL\nWERK",250),text("BADEN\nBADEN",250),text("76530",300),text("Never\nBack Down",190,True),band,solid]): tt(i,f)
T.save(O+"tattoos.png")
