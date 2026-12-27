# e_pruef.sh id1,id2,.. : ein haus.py-Lauf, nur gebaute Seite nebeneinander -> neu/o_bild/pr_<id1>.jpg
cd "$SP/sandkasten"; "$SP/venv/bin/python" "$SP/haus.py" --bild $1 2>&1 | grep -v "pruef/"
"$SP/venv/bin/python" - "$1" <<'P'
import sys,os; from PIL import Image
S=os.environ["SP"]; I=sys.argv[1].split(","); q=Image.open(f"{S}/strasse/pruef/{I[0]}.jpg"); B=[q.crop((n%2*930+470,n//2*490,n%2*930+920,n//2*490+480)).resize((675,720)) for n in range(len(I))]
w=min(3,len(B)); o=Image.new("RGB",(w*680,(len(B)+w-1)//w*725)); [o.paste(b,(n%w*680,n//w*725)) for n,b in enumerate(B)]; o.save(f"{S}/neu/o_bild/pr_{I[0]}.jpg",quality=88)
P
