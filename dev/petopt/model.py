import json, math, itertools
D = json.load(open('/home/claude/game/petinfo_json.txt'))
PETS = D['Pets']
CAPS = {'income':0.5,'price':0.25,'waxSpeed':0.25,'offline':1,'luck':3,'waxStirPerMinute':30,'cratePulls':4,'glaze':0.25,'glazeUp':0.5,'headStart':0.4,'cashGiftPerMinute':9,'newFind':2,'longWax':0.3,'rollSpeed':0.4}
HUGE = {'income':0.6,'price':0.3,'waxSpeed':0.3,'offline':1.25,'luck':4,'waxStirPerMinute':36,'cratePulls':3,'glaze':0.3,'glazeUp':0.6,'headStart':0.5,'cashGiftPerMinute':11,'newFind':2.5,'longWax':0.4,'rollSpeed':0.5}
COSMIC = {'StarWhale':0.1}
CAPKEY = {'luckyPull':'luck','waxStir':'waxStirPerMinute','cashGift':'cashGiftPerMinute','crate':'cratePulls'}
ROUND = {'luck','luckyPull','crate','waxStir','socialLuck','cashGift'}
VAR = {'':(1,0),'Big':(1.5,1),'Huge':(1.75,2)}
def bv(n, var):
    b = PETS[n]['boost']; v = b['value']
    if var == '': return v
    m, add = VAR[var]
    x = v*m
    if b['kind'] not in ROUND: return x
    y = max(v+add, round(x))
    if var != 'Huge': return y
    return max(y, bv(n,'Big')+1)
GUILD_GLAZE = 0.03
STATIONS = 24
def glazeGain(bonus, up):
    base=[0.003,0.0005,0.0002]; mult=[1.5,2,2.5]; tot=sum(base)
    b=[base[i]+bonus*base[i]/tot+(GUILD_GLAZE if i==0 else 0) for i in range(3)]
    f=[b[0]*(1-up), b[1]*(1-up)+b[0]*up, b[2]+b[1]*up]
    return f[0]*(mult[0]-1)+f[1]*(mult[1]-1)+f[2]*(mult[2]-1)
def stats(team):
    s, soc, cos, hk = {}, {}, {}, set()
    for n, var in team:
        b = PETS[n]['boost']; k = b['kind']; v = bv(n, var)
        if var == 'Huge':
            ck = CAPKEY.get(k, k)
            if ck in HUGE: hk.add(ck)
        if k.startswith('social'): soc[k] = max(soc.get(k,0), v)
        elif k in ('waxStir','cashGift'): s[k] = s.get(k,0) + v*60/(b.get('every') or 60)
        elif k == 'luckyPull': s[k] = s.get(k,0) + v/(b.get('every') or 10)
        else:
            s[k] = s.get(k,0) + v
            if n in COSMIC: cos.setdefault(k,{})[n] = cos.setdefault(k,{}).get(n,0) + v
    return s, soc, cos, hk
def score(role, team):
    s, soc, cos, hk = stats(team)
    def cap(k):
        ck = CAPKEY.get(k,k)
        c = HUGE[ck] if ck in hk else CAPS.get(ck, math.inf)
        tot = s.get(k,0)
        capped = min(tot, c)
        extra = 0
        if k in cos:
            room = sum(min(v, COSMIC[n]) for n, v in cos[k].items())
            extra = min(max(0, tot-c), room)
        return capped + extra
    cg = min(s.get('cashGift',0), HUGE['cashGiftPerMinute'] if 'cashGiftPerMinute' in hk else 9)
    ws = min(s.get('waxStir',0), HUGE['waxStirPerMinute'] if 'waxStirPerMinute' in hk else 30)
    money = (1+cap('income'))*(1+soc.get('socialIncome',0))*(1+cg/60)
    rolls = 1 + cap('luck') + s.get('luckyPull',0) + soc.get('socialLuck',0)
    pie = rolls*(1+cap('newFind'))*(1+cap('rollSpeed'))
    lm = math.log(money)
    speed = (1+cap('waxSpeed')+cap('longWax'))*(1+soc.get('socialWax',0)) + ws/60/STATIONS
    hs = 1-(1-cap('headStart'))*(1-soc.get('socialHeadStart',0))
    if role=='farm': return lm + 0.7*math.log(pie) + 0.1*math.log(speed)
    if role=='full': return lm + 0.4*math.log(speed) + 0.02*math.log(pie)
    if role=='glaze': return glazeGain(cap('glaze'), cap('glazeUp')) + 0.001*lm
    if role=='wax': return -math.log(1-0.5*hs) + 0.001*lm + 0.001*math.log(speed)
def best(role, pool, slots=6):
    # pool: list of (name,variant); exact search over distinct kinds with counts (branch & bound light)
    from collections import Counter
    cnt = Counter(pool)
    kinds = sorted(cnt)
    bestv, bestt = -1e9, None
    # greedy + swaps, then multiple restarts
    def greedy(start):
        team = list(start)
        while len(team) < slots:
            bi, bs = None, -1e9
            for k in kinds:
                if team.count(k) < cnt[k]:
                    v = score(role, team+[k])
                    if v > bs + 1e-12: bi, bs = k, v
            if not bi: break
            team.append(bi)
        improved = True
        while improved:
            improved = False
            cur = score(role, team)
            for a in range(len(team)):
                for k in kinds:
                    if k == team[a]: continue
                    t2 = team[:a]+[k]+team[a+1:]
                    if t2.count(k) > cnt[k]: continue
                    v = score(role, t2)
                    if v > cur + 1e-12: team, cur, improved = t2, v, True
        return team, score(role, team)
    for k in kinds:
        t, v = greedy([k])
        if v > bestv: bestv, bestt = v, t
    return bestt, bestv
ROLES = ['farm','full','glaze','wax']
