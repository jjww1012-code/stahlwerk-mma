# listet alle Waende der e-Haeuser mit Endpunkten (nur lesen, aendert keine Daten)
import os,sys,json
SP=os.environ["SP"]; t=open(SP+"/haus.py").read()
t=t.replace('    H,S=lade();','    H,S=lade(); S.update({i:dict(id=i,a=H[i]["a"],col="#ffffff",f={"n":0}) for i in LST});',1)
t=t.replace('''print(f'  Wand b=''','''print(f'  [{o[0]:.2f},{o[2]:.2f}]->[{(o+d*L)[0]:.2f},{(o+d*L)[2]:.2f}] fuss{o[1]-Y0:.1f} Wand b=''')
LST=json.load(open(SP+"/strasse/liste_e.json")); os.environ["WAENDE"]="1"
for i in LST:
    sys.argv=["haus.py","--bild",str(i),sys.argv[-1]] if i==LST[0] else ["haus.py","--bild",str(i),sys.argv[3]]
    print("##",i,flush=True)
    try: exec(compile(t,"haus.py","exec"),{"__name__":"__main__","LST":LST})
    except SystemExit: pass
    except Exception as e: print("FEHLER",repr(e))
