--id:1798407463653
--to:all
local G=getgenv() local T,LP,S=G.SAB_TEAM,game.Players.LocalPlayer,G.SAB local RS=game.ReplicatedStorage
local C,s=S.CFG,S.S
local up=(os.time()-(T.bornAt or os.time()))/60
print("=== "..B.me,os.date("%H:%M:%S"),"upmin",("%.1f"):format(up),"run",tostring(s.running),"status",tostring(s.reason),"| rolls",s.rolls,("%.1f/min"):format((s.rolls or 0)/math.max(1,(os.clock()-0)/60)),"bootAgo",math.floor((tick and os.clock() or 0)),"boot",tostring(s.boot))
local o={} for _,k in ipairs({"bought","placed","collected","sold","gifts","crates","crateFails","placeFails","cashFails","sellFails","uiErrs","capMsg","noSellSpot","config","rejoining"}) do o[#o+1]=k.."="..tostring(s[k]) end print("S",table.concat(o," "),"lastCollectAgo",("%.0f"):format(os.clock()-(s.lastCollect or 0)))
o={} for _,k in ipairs({"Collect","Every","SellJunk","NoWax","Crates","Rejoin","AutoStart","AutoRoll","AutoFuse","AutoBuild","Teams","TeamNormal","TeamFull","TeamGlaze","TeamWax","Lite","HideHud","NoRender","FpsCap","Calm","HideBases","HideMine","MemLimit","Help","HelpGuild","GuildXpBuy","Campfire","Ghost","GhostHelps","Quests","AutoIndex","Best","BestCrate","Shower","SnapGlaze","PetBuy","PetWish"}) do o[#o+1]=k.."="..tostring(C[k]) end print("CFG",table.concat(o," "))
local function d(x) local r={} for k,v in pairs(x or {}) do if type(v)~="table" and type(v)~="function" and type(v)~="userdata" and #r<40 then r[#r+1]=tostring(k).."="..tostring(v):sub(1,70) end end table.sort(r) return table.concat(r," ") end
for _,k in ipairs({"HX","TM","PF","QX","CF","IX","SH","CRATE","PX","CR"}) do print("C."..k,d(S[k]):sub(1,700)) end
print("ERRS",#(T.errs or {}),tostring(T.errLast),"own",table.concat(T.hl.own or {}," ; "),"beatErr",tostring(T.beat.err),"hlErr",tostring(T.hlErr))
local NR=G.SAB_NOROBUX or {} print("ROBUX n",tostring(NR.n),"last",tostring(NR.last),"err",tostring(NR.err))
print("BRIDGE",d(G.SAB_BRIDGE):sub(1,300)) print("RATES",d(T.rates),"tickAgo",("%.1f"):format(os.clock()-(T.tickAt or 0)),tostring(T.stepName))
local pg=LP.PlayerGui print("GUI MainGui",tostring(pg:FindFirstChild("MainGui") and pg.MainGui.Enabled),"memMB",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"players",#game.Players:GetPlayers(),"privId",tostring(game.PrivateServerId~=""),"rs3d",tostring(C.NoRender))
local fr={} local n0=0 local c=game:GetService("RunService").Heartbeat:Connect(function() n0=n0+1 end) local r0=s.rolls local t0=os.clock() task.wait(20) c:Disconnect() print("FPS",("%.1f"):format(n0/(os.clock()-t0)),"rolls in 20s",(s.rolls or 0)-(r0 or 0))
local ws=s.plot.WaxStations local L={} for _,st in ipairs(ws:GetChildren()) do if st:GetAttribute("HasSquishy") then local h=0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do h=h+1 end L[#L+1]=st.Name..":"..tostring(T.waxName(st)):gsub("Butter","")..(st:GetAttribute("PourLong") and "L" or "-")..h end end table.sort(L) print("ST",table.concat(L," "))
local ok,lst=pcall(listfiles,"SAB") if ok then local f={} for _,x in ipairs(lst) do f[#f+1]=tostring(x):match("[^/\\]+$") end print("FILES",table.concat(f," "):sub(1,700)) end
local ok2,h=pcall(readfile,"SAB/stats/"..T.me..".csv") if ok2 then local ls={} for l in h:gmatch("[^\n]+") do ls[#ls+1]=l end print("STATS n",#ls,"|",ls[#ls-100] or "","|",ls[#ls-6] or "","|",ls[#ls-1] or "","|",ls[#ls]) end
if T.role=="main" then local ok3,h3=pcall(readfile,"SAB/team_health.txt") print(ok3 and h3) end
