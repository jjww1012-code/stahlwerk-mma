import re,sys
P=sys.argv[1]
s=open(P).read()
s=re.sub(r"(?<![\w.])tr\(","ort(",s)
a='var z := -7.0 - j * 2.3'; assert s.count(a)==1; s=s.replace(a,'var z := -7.5 - j * 1.75')
s=s.replace('offer(b, n, Vector3(8.4, 1.75, -6.2)','offer(b, n, Vector3(8.4, 1.75, -6.7)').replace('Vector3(8.4, .7, -6.22), Vector3(8.4, 2.0, -6.22)','Vector3(8.4, .7, -6.72), Vector3(8.4, 2.0, -6.72)')
open(P,"w").write(s)
