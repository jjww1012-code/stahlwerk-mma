# pk.py id "[[x,z],..]" : Probe mit kante; danach sicher.json zuruecklegen (macht pk.sh)
import sys,json;sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit")
from bau import _sp
i,k=sys.argv[1],json.loads(sys.argv[2])
_sp({"id":int(i),"a":"probe","col":"#888888","roof":"#555555","rt":None,"st":0,"sv":0,"shop":None,"why":"x","f":{"kante":k,"glatt":False,"eck":[0,0,5,5,0,5],"st":"#888888","fr":"#888888","so":None,"la":None,"tu":"#888888","h0":3,"h":3,"n":0,"ax":1,"w":"eins","ws":[1,1],"li":[],"el":[["X",1,0,1,1,.1,"#ffffff","putz"]]}})
