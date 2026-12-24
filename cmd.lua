--id:1798114531958
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM
local function st() local ok,s=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) return ok and type(s)=="table" and (s.data or s) or {} end
local o={} local function p(...) local a={...} for i=1,select("#",...) do a[i]=tostring(a[i]) end o[#o+1]=table.concat(a," ") end
local main=B.me=="o_oFlame3"
local function mv() return LP.MoneyValue.Value end
local d=st() local g=d.gw and d.gw.derby or {}
p("t0",workspace:GetServerTimeNow(),"score",g.score,"mine",g.mine,"h",g.mineK and g.mineK.h,"r",g.mineK and g.mineK.r,"g",g.mineK and g.mineK.g,"s",g.mineK and g.mineK.s,"x",g.mineK and g.mineK.x,"captain",d.bank and d.bank.captain,d.bank and d.bank.captainName,"role",d.clan and d.clan.myRole)
if g.standings then for _,x in ipairs(g.standings) do p(" ",x.nm,x.s) end end
p("dp.pulls",T.dp.pulls,"HX",SAB.HX.n,SAB.HX.fails,SAB.HX.msg,"nextIn",SAB.HX.nextAt-tick(),"status",SAB.S.reason,"mode",T.mode,"AR",LP:GetAttribute("AutoRollOn"),LP:GetAttribute("AutoRollPaused"),"saved",LP:GetAttribute("SavedBoosts"),"pot",(LP:GetAttribute("DailyBoostEndsAt") or 0)-workspace:GetServerTimeNow())
local pl=SAB.S.plot local ws=pl and pl:FindFirstChild("WaxStations") local miss,tot=0,0
for _,s in ipairs(ws and ws:GetChildren() or {}) do if s:GetAttribute("HasSquishy") then tot=tot+1 if not tostring(s:GetAttribute("Helpers")):find("471277440") then miss=miss+1 end end end p("waxes",tot,"without main",miss)
if main then
 local HX=SAB.HX local n0,m0,c0=HX.n,mv(),os.clock() local last=m0
 local ev={} local lastn=n0
 while os.clock()-c0<70 do task.wait(0.25) local m=mv() if m~=last then ev[#ev+1]=("%.1f:%+.3g(h%d)"):format(os.clock()-c0,m-last,HX.n) last=m end end
 p("MONEY steps",table.concat(ev," "),"helps",HX.n-n0,"steady",LP:GetAttribute("SteadyIncomePerSecond"),"ips",LP:GetAttribute("IncomePerSecond"))
else task.wait(70) end
local d2=st() local g2=d2.gw and d2.gw.derby or {}
p("t1",workspace:GetServerTimeNow(),"score",g2.score,"mine",g2.mine,"h",g2.mineK and g2.mineK.h,"r",g2.mineK and g2.mineK.r,"pulls",T.dp.pulls,"HX",SAB.HX.n)
local L={} for _,x in ipairs(T.log or {}) do L[#L+1]=tostring(x):sub(1,120) end p("LOG",table.concat(L," / ",math.max(1,#L-7)))
local ln={} for _,x in ipairs(SAB.S.log or SAB.log or {}) do local s=type(x)=="table" and tostring(x.t or x[1]) or tostring(x) if s:lower():find("help") then ln[#ln+1]=s:sub(1,100) end end p("HLOG",table.concat(ln," / ",math.max(1,#ln-6)))
print(B.me,table.concat(o,"\n"))
