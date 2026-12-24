--id:1798117720771
--to:all
local G=getgenv() local T,S0=G.SAB_TEAM,G.SAB
local LP=game:GetService("Players").LocalPlayer
local n=0 for _,w in ipairs(S0.S.plot.WaxStations:GetChildren()) do if w:GetAttribute("HasSquishy") then n=n+1 end end
out("v",T.version,"run",S0.S.running,S0.S.reason,"NS",workspace:FindFirstChild("NightSeats"),"seat",S0.CF.seat() and true,"dpAgo",math.floor(os.clock()-(T.dp.lastAt or 0)),"pulls",T.dp.pulls,"stations busy",n,"bought",S0.S.bought,"placed",S0.S.placed,"rolls",S0.S.rolls,"upmin",math.floor((tick()-S0.S.boot)/60),"fill",T.fill.best,"free",T.freeStations and T.freeStations(),"mode",T.mode)
out("guild",T.clan.done,T.clan.n,table.concat(T.clan.texts," | "),"calls",T.calls.sent,T.calls.msg,"home",T.home.n,"rg",T.rg.n)
local k=#T.log out(table.concat(T.log,"\n",math.max(1,k-12)))
