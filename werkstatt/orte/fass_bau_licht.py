import json
D={h['id']:h for h in json.load(open('licht_sub.json'))}
K='Baden-Baden-Kloster_Lichtental-'
R=[(89133291,'#d9d0cb','#5a4238','ziegel',1,0,[],None,None,K+'17-Portal-2022-gje.jpg'),
(89133275,'#d9d0cb','#5a4238','ziegel',1,0,[],None,None,K+'17-Portal-2022-gje.jpg'),
(89133282,'#e0d6bd','#6b4a3c','ziegel',1,0,[],None,None,K+'Wirtschaftsgebaeude-02-2022-gje.jpg'),
(89133285,'#c7b080','#6b4a40','ziegel',1,3,[],None,None,K+'70-Schulgebaeude-2021-gje.jpg'),
(89133276,'#c2a878','#7a5040','ziegel',5,0,[],None,None,K+'Fuerstenkapelle-08-2022-gje.jpg'),
(89133290,'#ece8e2','#6b4a3c','ziegel',5,0,[],None,None,K+'Klosterkirche-02-2022-gje.jpg'),
(89133287,'#e8cf96','#7a4a3c','ziegel',1,0,[],None,None,K+'Abteigebaeude-04-2022-gje.jpg'),
(89133283,'#e3ded4','#80443f','ziegel',1,0,[],None,None,K+'80-Alte_Muehle-2021-gje.jpg'),
(304111995,'#f0f0ee','#6b4a40','ziegel',1,0,[],None,None,'Brahmshaus__1__Maximilianstraße_85_Baden-Baden_6G2A9541_2026-09-19_yj.jpg'),
(89133292,'#bf8570',None,None,5,0,[],None,None,'Baden-Baden-Lichtental_Bonifatiuskirche_01_Turmfassade-2022-gje.jpg'),
(89133281,'#e6dfcf','#b5583a','ziegel',5,0,[],None,None,'Baden-Baden_Lutherkirche_05-2020-gje.jpg'),
(318288375,'#ecdcb4','#a8482f','ziegel',6,5,[2],None,'Goldschmiede Werkstatt','Baden-Baden-Lichtental-Hauptstr-Nr70-06-Nr68-2022-gje.jpg'),
(386901296,'#eee0b8','#5c4238','ziegel',6,5,[],'#8a1c1c','Dolce Vita','Baden-Baden-Lichtental-Hauptstr-Nr70-06-Nr68-2022-gje.jpg'),
(958685119,'#c4a9b0',None,None,1,0,[],None,None,'Baden-Baden-Lichtental-Hauptstr-Nr70-06-Nr68-2022-gje.jpg'),
(283922256,'#ebe3cc','#4a3a36','ziegel',8,0,[],None,None,'Goldener_Löwe_Hauptstraße_89_91_Baden-Baden_6G2A9526_2026-09-19_yj.jpg'),
(958685117,'#ebeae4','#453b38','schiefer',1,0,[2],None,'Goldener Löwe','Goldener_Löwe_Hauptstraße_89_91_Baden-Baden_6G2A9526_2026-09-19_yj.jpg'),
(199095636,'#c9ccb3','#5a5048','ziegel',1,3,[],None,None,'Lichtental-Rat-_und_Schulhaus-02-2021-gje.jpg'),
(283922254,'#8c574d','#75543f','ziegel',6,0,[2],None,'Cäcilien-Apotheke','Baden-Baden-Lichtental-Hauptstr-Nr64-02-2022-gje.jpg'),
(681077611,'#efeeea',None,None,1,0,[],None,None,'Baden-Baden-Lichtental-Hauptstr-Nr64-02-2022-gje.jpg'),
(668068540,'#e8d9a0',None,None,1,0,[],None,None,'Lichtental-Rat-_und_Schulhaus-02-2021-gje.jpg')]
O=[dict(zip(('id','a','col','roof','rt','st','sv','bal','awn','shop','why'),(r[0],D[r[0]]['a'] or D[r[0]]['n'])+r[1:])) for r in R]
import os
json.dump(O,open('fass_licht.json','w'),ensure_ascii=False,indent=1); print(len(O))
