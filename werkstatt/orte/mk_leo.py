import json,glob,statistics
from PIL import Image
D={h['id']:h for h in json.load(open('haeuser.json'))}
def f(k): 
    g=[x for x in glob.glob('foto_leo/Bad*')+glob.glob('../raw/ref/leo_*.jpg') if k in x]; assert len(g)==1,(k,g); return g[0]
L=[]
# id, Foto, Messfeld (x0,y0,x1,y1) oder Farbe, Dach, rt, st, sv, bal, awn, shop
def e(i,foto,col,roof,rt,st,sv,bal=[],awn=None,shop=None):
    p=f(foto)
    if isinstance(col,tuple):
        im=Image.open(p).convert('RGB').crop(col); q=list(im.getdata()); m=[int(statistics.median(c[k] for c in q)) for k in range(3)]; s='#%02x%02x%02x'%tuple(m); print(i,D[i].get('a'),'gemessen',s)
        col=s
    L.append(dict(id=i,a=D[i].get('a') or '',col=col,roof=roof,rt=rt,st=st,sv=sv,bal=bal,awn=awn,shop=shop,why=p.split('/')[-1]))
S='#4a4a4c'; Z='#7a4a38'
e(264217324,'L6024','#e8cf8a',S,'schiefer',6,2,[2],None,'GERO MURE')
e(264217333,'L6024','#c3c08a',Z,'ziegel',6,0,[1],None,'N°8')
e(264217328,'L6024','#c4b8ae',Z,'ziegel',6,1,[3])
e(264219404,'L6024','#f0efea',S,'schiefer',1,0,[1],None,'Sparkasse')
e(264217315,'S5006','#b49c80',None,None,6,2,[1,2,3],'#efeae0')
e(141926181,'Sophienstraße_-_View_NE','#e4d79f',None,None,6,1,[],'#a01f2a')
e(264013074,'Leopoldsplatz-14','#c9c4bb',None,None,2,0,[],None,'BW-Bank')
e(264013075,'Leopoldsplatz-14','#a39784',None,None,6,5,[],None,'Amadeus')
e(264013077,'Leopoldsplatz-14','#a89a85',None,None,6,2)
e(264013059,'nördliche','#c6b5a2',None,None,6,5,[1])
e(264013056,'nördliche','#eee9dc',None,None,6,2,[1,3],None,'Albert')
e(264005752,'L6032','#d3dae2',S,'schiefer',6,0,[2])
e(264005754,'nördliche','#b9ad98',S,'schiefer',6,2,[1,2,3])
e(264219415,'Leopoldsplatz-50','#e8e0ce',S,'schiefer',6,1,[1,2,3],'#f0ece2')
e(264219408,'L9002','#dcd8ce','#5a4c46','schiefer',6,1,[],None,'KIND')
e(264219411,'L9004','#dccfb2',S,'schiefer',6,1,[],None,'JUWELIER GRACE')
e(264219414,'L9004','#d6d2ca',S,'schiefer',6,2,[],'#1f4a3c')
e(264678091,'L9006','#e4d8b4',S,'schiefer',6,2,[1,2,3],'#cfc6b2')
e(264685332,'L9008','#d3ab88',S,'schiefer',6,0,[2],None,'IMFOSA')
e(264685329,'L9008','#cfc0b0',S,'schiefer',1,5,[1,2,3])
e(264685327,'L9008','#d8cfbd',None,None,1,1,[1,2])
e(264685325,'L9008','#dcd7ca',None,None,6,1,[2])
e(264956751,'L9014','#a9cf8c',Z,'ziegel',6,0,[1,2],'#3f8a78')
e(264956749,'L9014','#c9ae82',None,None,1,5,[1,2])
e(264956747,'L9014','#d2cbc3','#5a4440','ziegel',1,1,[2],'#a03038')
e(264956752,'L1002','#e3bfa4',S,'schiefer',6,0,[],None,'Läderach')
e(264956754,'L1002','#dfc27c',None,None,6,2,[2,3])
e(264686175,'G2002','#d8d3c8',S,'schiefer',6,0,[2],None,'tredy')
e(264686165,'G2002','#e2dccb',Z,'ziegel',6,0,[],None,'Döner Kebabi')
e(264219412,'NorthEast','#c4b59c',None,None,6,5)
e(264219416,'NorthEast','#a9837a',Z,'ziegel',6,5,[1,2,3],'#2a56a0','Villeroy & Boch')
e(264686174,'View_WNW','#dd8a45',None,None,6,0)
e(301266883,'L1012','#e3c49c',Z,'ziegel',1,1,[1,2])
e(301266885,'L1012','#cfc8b4',S,'schiefer',1,1,[1])
e(301266887,'L1012','#d9ddd4',S,'schiefer',6,1,[1])
e(301266864,'L1010','#cdb48c',S,'schiefer',6,5,[1])
e(301266879,'L1010','#e8e6e4',S,'schiefer',6,1,[2],None,'RABOLT')
e(301266881,'L1010','#d9cb92',S,'schiefer',1,2)
e(301266914,'L1020','#9a8a72',S,'schiefer',1,5,[1])
e(301266916,'L1020','#e3b3c4',S,'schiefer',6,5,[1,2],'#b3202a')
e(301266745,'L1020','#ead58c',Z,'ziegel',1,5,[1])
e(297186036,'70_68','#e6e8ec',Z,'ziegel',6,0,[1,2],None,None)
e(297186045,'70_68','#e9eaec',Z,'ziegel',0,0,[1,2,3])
assert len({x['id'] for x in L})==len(L); assert not {x['id'] for x in L}&{264219401,264678084}
json.dump(L,open('fass_leo.json','w'),ensure_ascii=False,indent=0); print(len(L)); print([ (i,D[i]['a']) for i in (264219404,264219414,141926181,297186045)])
