--id:1798117145869
--to:all
local G=getgenv() local T,S0=G.SAB_TEAM,G.SAB
local LP=game:GetService("Players").LocalPlayer
out(B.me,"v",T.version,"CHURN run",S0.S.running,"fps",S0.PF.fps,"mem",S0.PF.mem,"loadedAgo",math.floor(os.clock()-T.loadedAt),"ref",G.SAB_ALT_REF,"boot",G.SAB_ALT_BOOT, "utc", os.date("!%H:%M:%S"))
out("GuildXpBuy",S0.CFG.GuildXpBuy,"mark",select(2,pcall(readfile,"SAB/team/gxp_on_"..T.me..".txt")))
out("InWorkshop",LP:GetAttribute("InWorkshop"),"Dice",LP:GetAttribute("DiceTickets"),"SavedBoosts",LP:GetAttribute("SavedBoosts"),"Flakes",LP:GetAttribute("Snowflakes"),"FlTot",LP:GetAttribute("SnowflakesTotal"),"WrapReady",LP:GetAttribute("WrapReady"),"PresX",LP:GetAttribute("PresentsExtras"),"DailyBoost",LP:GetAttribute("DailyBoostEndsAt"))
out("fill",T.fill.best,T.fill.cap,T.fill.entries,"full",T.full,"starter",T.starter,"stations",LP:GetAttribute("WaxStations"),"waxing",LP:GetAttribute("WaxingCount"),"held",LP:GetAttribute("SquishyEquipped"))
out("clan",T.clan.name,"pts",T.clan.points,"open",T.clan.open,"done",T.clan.done,"/",T.clan.n,"cap",type(T.clan.bank)=="table" and T.clan.bank.captain,"texts",table.concat(T.clan.texts," | "))
out("left",B.ser(T.clan.left),"elf",T.elf.msg,B.ser(T.elf.cur),"qs",B.ser(T.qs))
out("mode",T.mode) out("bank",T.bankT.msg,"wrap",T.wrap.msg,"snow",T.snow.msg,"adv",T.adv.msg,"g",T.g.msg,"ask",T.ask.msg,T.ask.made,T.ask.answered,"goal",T.goal.n,"isl",T.isl.msg)
out("dp",T.dp.pulls,"asked",T.dp.asked,"unstick",T.unstick.pulls,"home",T.home.n,"rg",T.rg.n,"calls",B.ser(T.calls),"pops",B.ser(T.pops),"stripN",#T.strip.conns,"fpsAgain",T.fpsAgain,"ghRel",T.gh.released)
local A=T.clan.asks out("asks",type(A)=="table" and B.ser({nextAt=A.nextAt and A.nextAt-workspace:GetServerTimeNow(),points=A.points,mine=A.mine,n=#(A.rows or {})}))
B.post("log",table.concat(T.log,"\n"))
-- timing
local dur,cnt,mx={}, {}, {} local last,at=T.stepName,os.clock() local tick0=T.tickAt local per={} local pauseT,pauseMax,pa=0,0,nil
local t0=os.clock() local frames,longf,lf=0,0,0
local prev=os.clock()
while os.clock()-t0<100 do task.wait()
 local n=os.clock() frames=frames+1 local d=n-prev prev=n if d>0.25 then longf=longf+1 end if d>lf then lf=d end
 if T.stepName~=last then local x=n-at dur[last]=(dur[last] or 0)+x cnt[last]=(cnt[last] or 0)+1 mx[last]=math.max(mx[last] or 0,x) last=T.stepName at=n end
 if T.tickAt~=tick0 then per[#per+1]=T.tickAt-tick0 tick0=T.tickAt end
 if not S0.S.running then pauseT=pauseT+d pa=pa or n else if pa then pauseMax=math.max(pauseMax,n-pa) pa=nil end end
end
table.sort(per) local s=0 for _,p in ipairs(per) do s=s+p end
out(("LOOP n=%d mean=%.2f med=%.2f max=%.2f | CHURN paused %.1f s of 100, longest %.1f | frames %d long>0.25s %d worst %.2f"):format(#per,s/math.max(1,#per),per[math.ceil(#per/2)] or 0,per[#per] or 0,pauseT,pauseMax,frames,longf,lf))
local L={} for k,v in pairs(dur) do if k~="wait" then L[#L+1]=k end end table.sort(L,function(a,b) return dur[a]>dur[b] end)
for i=1,math.min(12,#L) do local k=L[i] out(("  %-20s tot %.2f n %d max %.2f"):format(k,dur[k],cnt[k],mx[k])) end
out("dp after",T.dp.pulls,"dice",LP:GetAttribute("DiceTickets"))
