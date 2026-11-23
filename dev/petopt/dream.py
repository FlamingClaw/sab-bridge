from model import *
from collections import Counter
pool = []
for n in PETS:
    for v in ('', 'Big', 'Huge'):
        pool += [(n, v)] * 6
need = Counter()
for r in ROLES:
    t, v = best(r, pool)
    c = Counter(t)
    print(f"dream {r:6s} {v:.4f}", [f"{vv+' ' if vv else ''}{n}" for n, vv in t])
    for k, x in c.items(): need[k] = max(need[k], x)
print("copies the dream teams use (max over roles):")
for (n, v), x in sorted(need.items()): print(f"  {x} x {v or 'plain'} {n}")
