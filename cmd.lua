--id:1798115306096
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService")
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local pr=getgenv().BUTTER_PROBE
local out={dur=pr.dur,n=pr.n,rar=pr.rar,but=pr.but,sec=pr.sec,camp=pr.camp,held=pr.held,gold=pr.gold,done=pr.done,gifts=T.gifts,fill=T.fill.best,free=0,w={},range=LP:GetAttribute("LuckRange"),ips=LP:GetAttribute("IncomePerSecond"),ask=T.ask.msg,derbyEnds=T.clan.derbyEnds,derbyMine=T.clan.derbyMine,inClan=T.clan.inClan,err=SAB.S.lastErr}
local now=workspace:GetServerTimeNow()
for _,x in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy")==true then local nm="?" local ph=x:FindFirstChild("SquishyPlaceHolder") for _,c in ipairs(ph and ph:GetChildren() or {}) do if c:IsA("Model") then nm=c.Name:gsub("Butter","") end end out.w[#out.w+1]=nm..":"..math.floor(((x:GetAttribute("PourEnd") or 0)-now)/60) else out.free=out.free+1 end end
local lg={} for _,s in ipairs(SAB.logAll) do if s:find("gave") or s:find("give") or s:find("WAXED") or s:find("SOLD") or s:find("GRAB") or s:find("bought") then lg[#lg+1]=s end end out.log=lg
if pr.done then getgenv().BUTTER_PROBE=nil end
print(H:JSONEncode(out))
