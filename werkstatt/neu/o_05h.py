from o_hilf import *
def pf(P,t="#4a3a30"): return [X(x,y,.13,.17,.22,t,"holz") for x,y in P]
def nr(x,y,t,c="#8a7a6c",h=.4): return [["T",x,y,.7,h,t,None,c]]
def sok(L,h,c,m="putz"): return [X(L/2,0,L,h,.05,c,m),X(L/2,h,L,.04,.07,D(c,.85),"putz")]
