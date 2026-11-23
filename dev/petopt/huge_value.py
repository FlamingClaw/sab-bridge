import json
from model import *
d = json.load(open('/home/claude/game/petsdata.txt'))
pool = [(p['name'], p.get('variant','')) for p in d['pets']]
base = {r: best(r, pool)[1] for r in ROLES}
print("base", {r: round(v,4) for r,v in base.items()})
rows=[]
for n in PETS:
    p2 = list(pool)
    # turn 3 Bigs of it into a Huge if owned, otherwise just add a Huge (the copies would be extra)
    bigs = [i for i,x in enumerate(p2) if x==(n,'Big')]
    if len(bigs) >= 3:
        for i in sorted(bigs[:3], reverse=True): p2.pop(i)
        how = "from 3 owned Bigs"
    else:
        how = "extra"
    p2.append((n,'Huge'))
    g = {r: best(r, p2)[1]-base[r] for r in ROLES}
    if any(abs(v)>1e-6 for v in g.values()):
        rows.append((n, how, g))
for n, how, g in sorted(rows, key=lambda x: -(x[2]['farm']+x[2]['full']+x[2]['glaze']/base['glaze']*0.3+x[2]['wax']*0.5)):
    print(f"{n:15s} {how:18s} " + "  ".join(f"{r}={g[r]:+.4f}" for r in ROLES) + f"   glaze {100*g['glaze']/base['glaze']:+.1f}%")
