--id:1798204141851
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local H=game:GetService("HttpService")
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local O=G.UBO
local t={n=0} for k,w in pairs(O.min) do for a,b in pairs(w) do if type(b)=="number" and a~="l" then t[a]=(t[a] or 0)+b end end end
print(LP.Name,os.date("%H:%M:%S"),"v",T.version,"OBS",H:JSONEncode(t),"dur",os.time()-O.t0,"alive",O.alive,"GOLD",table.concat(O.gold," | "),"gp",LP:GetAttribute("GoldenPulls"))
print("  saved",LP:GetAttribute("SavedBoosts"),"passReady",LP:GetAttribute("ChristmasPassReady"),"passRank",LP:GetAttribute("ChristmasPassRank"),"fill",T.fill.best,"dice",LP:GetAttribute("DiceTickets"),"flakes",LP:GetAttribute("Snowflakes"))
local tg=RS.Modules:FindFirstChild("TierGate") local ok,m=pcall(require,tg) local l={} if ok then for k,v in pairs(m.TIERS) do l[#l+1]=k.."="..tostring(v) end end print("  gate",table.concat(l,","),"files",pcall(readfile,"SAB/tier_"..LP.Name..".txt"))
for _,c in ipairs(O.c) do pcall(function() c:Disconnect() end) end O.alive=false G.UBO=nil
