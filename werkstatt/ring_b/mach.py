import glob,json,os,sys; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b"); import hilf
for fn in sorted(glob.glob("/PROJEKT/werkstatt/ring_b/b_*.py")): exec(compile(open(fn).read(),fn,"exec"),{**vars(hilf)})
_z="/PROJEKT/werkstatt/"; _f=open(_z+"ring_b/_neu.tmp","w"); json.dump(list(hilf.ALLE.values()),_f,ensure_ascii=False); _f.close(); os.replace(_z+"ring_b/_neu.tmp",_z+"orte/fass_st_b.json"); print(len(hilf.ALLE),"Haeuser")
