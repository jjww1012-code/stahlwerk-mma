import sys; sys.argv=['x']; exec(open('view_bahn.py').read())
K=[('Talstation Front',1930,3,-344,(1950,290,-366)),('Tal Halle innen',*L(tt,-18.5,0,0)[::2],1.7,L(tt,-6,2.0,0)),
('Antriebsrad/Brunnen',1945,2.5,-322,(1945,288.5,-345)),('Strecke unter Ausweiche',*G_(505,1.8,0)[::2],2.6,G_(556,-1.5,1.5)),
('Tunnel unten',*G_(585,1.8,0)[::2],2.4,G_(610,0,2.4)),('Bruecke 955',*G_(935,1.8,0)[::2],2.4,G_(958,0,3)),
('Bergstation West',*L(bt,-18,0,13)[::2],3,L(bt,8,0,2)),('Terrasse',*L(bt,21,0,33)[::2],4,L(bt,22,2,5)),('Berg Empfang',*L(bt,18,0,-5)[::2],1.7,L(bt,19,1.2,8))]
S=[]
for k in K:
    if len(k)==5 and isinstance(k[4],tuple) and isinstance(k[3],(int,float)) and k[0] in('Talstation Front','Antriebsrad/Brunnen'): n,x,hh,z,t=k
    else: n,x,z,hh,t=k
    g=HOEHE(x,z); fl={'Tal Halle innen':286.95,'Berg Empfang':657.25}.get(n,g); c=(x,fl+hh,z); dx,dy,dz=t[0]-x,t[1]-c[1],t[2]-z
    yaw=math.degrees(math.atan2(dx,dz)); pit=math.degrees(math.atan2(dy,math.hypot(dx,dz))); print('%-24s x %.1f h %.1f z %.1f Boden %.1f yaw %.0f neig %.0f'%(n,x,fl+hh-g,z,g,yaw,pit)); S.append((c,t,76))
sheet('v_bahn_k.jpg',S,W=700,Hh=440)
