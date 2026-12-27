exec(open('sim_bahn.py').read().split("if __name__=='__main__'")[0])
for k in ((3,-1),(4,-1),(4,-2),(5,-2)):
    r=env['_fern'](Vector2i(*k)); print(k,sum(map(len,r.s.values())),sorted(r.s))
