from ids import *
import subprocess
for n in range(0,len(ids),2):
    a=[f"{i}:{r}" for i in ids[n:n+2] for r in (0,1)]
    print(f"w{n//2:02d}",*a)
