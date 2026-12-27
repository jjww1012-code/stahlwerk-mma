SP=/PROJEKT/werkstatt; cd /PROJEKT/stahlwerk || exit 1
python3 - <<'P'
O='/PROJEKT/werkstatt/orte/'
r=lambda f:open(O+f).read()
open('scripts/ort_bahn.gd','w').write(r('bahn_a.gd').replace('@@PROFIL@@',r('prof_bahn.txt').strip())+r('bahn_b.gd')+r('bahn_c.gd'))
P
python3 $SP/split.py scripts/ort_bahn.gd; python3 $SP/deep.py scripts/ort_bahn.gd | grep -v "# "
cd $SP/orte; ../venv/bin/python sim_bahn.py && ../venv/bin/python scope_leo.py "$(ls -d /PROJEKT/stahlwerk/scripts/ort_bahn.gd)" | tail -1
