import re,glob
o=[]
for f in sorted(glob.glob("scripts/*.gd")):
    s=open(f).read(); m=re.search(r'^class_name (\w+)(?: extends (\w+))?',s,re.M)
    if not m: continue
    b=m[2] or (re.search(r'^extends (\w+)',s,re.M) or [0,"RefCounted"])[1]
    o.append('{\n"base": &"%s",\n"class": &"%s",\n"icon": "",\n"is_abstract": false,\n"is_tool": false,\n"language": &"GDScript",\n"path": "res://%s"\n}'%(b,m[1],f))
open(".godot/global_script_class_cache.cfg","w").write("list=["+", ".join(o)+"]\n"); print(len(o))
