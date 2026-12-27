from kam import *
import json
M=json.load(open("/PROJEKT/werkstatt/orte/d_arbeit/sicht.json"))["263292801"]; print(M)
import sys; sys.argv=["x"]; import ueber as u
c=u.cam("dd0c4e79"); print(c)
q=fit("dd0c4e79",(c[1],c[2],c[3]),[(334.9,342.0,1487),(332.2,335.8,1790),(330.0,331.0,2130)],pit=3,h=1.4,sp=3)
ortho("dd0c4e79",q,(334.9,342.0),(332.2,335.8),-3,8,-1,9,"o1.jpg",90)
c=u.cam("7124170d"); print(c)
q=fit("7124170d",(c[1],c[2],c[3]),[(334.9,342.0,1330),(332.2,335.8,1455),(328.0,325.9,1900)],pit=3,h=1.4,sp=3)
ortho("7124170d",q,(334.9,342.0),(332.2,335.8),-3,8,-1,14,"o2.jpg",65)
