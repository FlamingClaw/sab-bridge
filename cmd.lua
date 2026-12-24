--id:1798114661154
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService")
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S local P=getgenv().BUTTER_PROBE
local out={}
if P then out.p={dur=P.dur,n=P.n,rar=P.rar,but=P.but,why=P.why,sec=P.sec,camp=P.camp,held=P.held,gold=P.gold,goldS=P.goldS,done=P.done,bought=S.bought-P.b0,placed=S.placed-P.p0,sold=S.sold-P.s0,rolls=S.rolls-P.rolls0} end
local now=workspace:GetServerTimeNow() local w={}
for _,x in ipairs(S.plot and S.plot:FindFirstChild("WaxStations") and S.plot.WaxStations:GetChildren() or {}) do
 if x:GetAttribute("HasSquishy") then local nm="?" local ph=x:FindFirstChild("SquishyPlaceHolder") for _,c in ipairs(ph and ph:GetChildren() or {}) do if c:IsA("Model") then nm=c.Name:gsub("Butter","") end end
 local _,hn=tostring(x:GetAttribute("Helpers") or ""):gsub("%d+","") w[#w+1]=nm..":"..math.floor(((x:GetAttribute("PourEnd") or 0)-now)/60).."m:h"..hn end end
out.wax=w out.fill=T.fill.best out.mode=T.mode out.gifts=T.gifts out.hu=T.hu and {p=T.hu.passed,b=T.hu.bought}
local ls=LP:FindFirstChild("leaderstats") out.money=ls and ls:FindFirstChild("Money") and ls.Money.Value out.ips=LP:GetAttribute("IncomePerSecond") out.idxneed=SAB.IX.msg out.range=LP:GetAttribute("LuckRange")
out.pets={} for _,k in ipairs({"PetWaxSpeed","PetLongWax","PetRollSpeed","PetIncomeMult","PetExtraRolls","PetGlazeBonus"}) do out.pets[k]=LP:GetAttribute(k) end
local lg={} for i=math.max(1,#SAB.logAll-70),#SAB.logAll do local s=SAB.logAll[i] if s:find("gave") or s:find("give") or s:find("WAXED") or s:find("glaze") or s:find("stuck") or s:find("SOLD") or s:find("cash") or s:find("Crate") or s:find("bought") or s:find("BOUGHT") or s:find("WARN") or s:find("could") then lg[#lg+1]=s end end out.log=lg
print(H:JSONEncode(out))
