--id:1798203639583
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local H=game:GetService("HttpService")
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local O=G.UBO
local m=LP:FindFirstChild("MoneyValue") print("ACC",LP.Name,os.date("%H:%M:%S"),"cash",m and m.Value,"ips",LP:GetAttribute("IncomePerSecond"),"best",LP:GetAttribute("BestRarity"),"pts",T.clan.points,"range",LP:GetAttribute("LuckRange"),"weather",RS:GetAttribute("CurrentWeather"),"flakes",LP:GetAttribute("Snowflakes"),"ready",LP:GetAttribute("PresentsReady"),"dice",LP:GetAttribute("DiceTickets"))
local t={n=0} local g={} for k,w in pairs(O.min) do for a,b in pairs(w) do if type(b)=="number" and a~="l" then t[a]=(t[a] or 0)+b end end if w.w then local z=g[w.w] or {n=0} g[w.w]=z for a,b in pairs(w) do if type(b)=="number" and a~="l" then z[a]=(z[a] or 0)+b end end end end
print("OBS",H:JSONEncode(t),"WEATHER",H:JSONEncode(g),"dur",os.time()-O.t0) print("GOLD",table.concat(O.gold," | "),"GP",table.concat(O.gp," | "))
print("ST",table.concat(O.st," | ",math.max(1,#O.st-30)))
if LP.Name=="FlamedYou2" or LP.Name=="o_oFlame3" then
 for _,x in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then for _,d in ipairs(x:GetDescendants()) do if d:IsA("ProximityPrompt") then print("PR",x.Name,d.Name,d.ActionText,d.ObjectText,d.Enabled,d.HoldDuration,H:JSONEncode(d:GetAttributes())) end end break end end
 local s=T.clan.shop or {} for _,l in ipairs({s.daily or {},s.list or {}}) do for _,it in ipairs(l) do print("SHOP",it.id,it.text,it.price,"locked",it.locked,"bought",it.bought,"count",it.count) end end print("restock",s.restocksAt)
end
