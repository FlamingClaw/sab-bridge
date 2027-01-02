#!/bin/bash
# daily_check.sh: one READ-ONLY look at the farm for the scheduled morning / night check.
# Prints OFFLINE when nobody answers. Otherwise the probe's lines, points per minute since the last check, and a projection.
# The leaderboard of every check is kept in dev/daily/derby.tsv (time, guild, points).
cd "$(dirname "$0")/.." || exit 1
mkdir -p dev/daily; A=o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
[ -f dev/daily/derby.tsv ] || printf 'epoch\tweek\tguild\tpoints\n' > dev/daily/derby.tsv
o=$(mktemp); for a in 1 2; do bash dev/bridge/br.sh dev/probes/daily_check.lua 75 $A 2>/dev/null | grep -P '^(ACC|WARN|LOG|RACE|HEAT|PTS|TOP|CLOSER|GAME)\t' > $o; grep -q '^ACC' $o && break; done
if ! grep -q '^ACC' $o; then echo "OFFLINE: no account answered"; bash dev/bridge/who.sh | head -6; exit 0; fi
cat $o; python3 - $o dev/daily/derby.tsv <<'P'
import sys,time
rows=[l.rstrip("\n").split("\t") for l in open(sys.argv[1])]
have=[r[1] for r in rows if r[0]=="ACC"]; allA="o_oFlame3 FlamedYou2 Lightning_God121 trashgame6o9 PINKYSAYSG Trashgame6o9o".split()
print("MISSING:", ", ".join(a for a in allA if a not in have) or "none")
race=next((dict(x.split("=",1) for x in r[1:]) for r in rows if r[0]=="RACE"),None); top=[(r[2],int(float(r[3]))) for r in rows if r[0]=="TOP"]
if race and top:
    now,wk,end=int(race["now"]),race["week"],int(race["endsAt"]); hist=[l.rstrip("\n").split("\t") for l in open(sys.argv[2])][1:]
    hist=[(int(a),w,g,int(p)) for a,w,g,p in hist if w==wk]; start=end-590400; left=max(0,end-now)/60; est={}
    print("LEFT: %.1f h, race end %s UTC-6"%(left/60,time.strftime("%a %d %b %H:%M",time.gmtime(end-21600))))
    for g,p in top:
        old=[h for h in hist if h[2]==g and now-h[0]>1800]; avg=p/max(1,(now-start)/60); s="avg since start %.0f/min"%avg; r=avg
        if old: a=old[-1]; rec=(p-a[3])/((now-a[0])/60); s+=", since last check (%.1f h ago) %.0f/min"%((now-a[0])/3600,rec); r=max(avg,rec)
        est[g]=(p,p+r*left); print("RATE: %s %d, %s, could finish at %.2fM"%(g,p,s,(p+r*left)/1e6))
    if "Dawg" in est and race.get("over")!="true":
        riv=max((v[1],g) for g,v in est.items() if g!="Dawg"); need=(riv[0]-est["Dawg"][0])/1250/60
        print("NEED: to beat %s's %.2fM Dawg needs %.0f more farm hours at 1250/min; %.1f h are left"%(riv[1],riv[0]/1e6,max(0,need),left/60))
    with open(sys.argv[2],"a") as f:
        for g,p in top: f.write("%d\t%s\t%s\t%d\n"%(now,wk,g,p))
P
rm -f $o
git add dev/daily && git commit -qm "daily check: leaderboard" && git pull -q --rebase && git push -q || echo "(leaderboard history not pushed)"
