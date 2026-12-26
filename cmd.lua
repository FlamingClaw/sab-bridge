--id:1798323537541
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T=G.SAB_TEAM local SAB=G.SAB local LP=game:GetService("Players").LocalPlayer local RS=game:GetService("ReplicatedStorage")
local SI=require(RS.Modules.SquishyInfo)
local cash=LP:FindFirstChild("leaderstats") and LP.leaderstats:FindFirstChild("Cash") cash=cash and cash.Value or LP:GetAttribute("Cash") or LP:GetAttribute("Money")
print("==",LP.Name,"role",T.role,"cash",cash,"FNprice",4.88e28,"mode",tostring(T.mode):sub(1,200),"waxing",LP:GetAttribute("WaxingCount"),LP:GetAttribute("WaxStations"),"full",T.full,"fill",T.fill and T.fill.best,T.fill and T.fill.inStack,T.fill and T.fill.cap,"boost",T.boostTick and T.bst and T.bst.used,"mempull",SAB.QX and SAB.QX.pulls)
local P=SAB.S.plot local ws=P and P:FindFirstChild("WaxStations") local c={}
for _,w in ipairs(ws and ws:GetChildren() or {}) do local a=w:GetAttributes() local n=a.Squishy or a.SquishyName or a.Butter or a.WaxingSquishy or a.Waxing n=tostring(n) c[n]=(c[n] or 0)+1 end
local q={} for k,v in pairs(c) do q[#q+1]=k.."x"..v end print("stations",table.concat(q," "))
if ws and ws:GetChildren()[1] then local q={} for k,v in pairs(ws:GetChildren()[1]:GetAttributes()) do q[#q+1]=k.."="..tostring(v) end print("attrs",table.concat(q," "):sub(1,400)) end
local n=0 for i=#(SAB.logAll or {}),1,-1 do local l=SAB.logAll[i] l=type(l)=="table" and (l.t or "") or tostring(l) if l:find("Fire Noodles") or l:lower():find("golden") or l:lower():find("cash") then n=n+1 if n<=8 then print("CH",l:sub(1,170)) end end end print("FN lines",n)
local n=0 for i=#T.log,1,-1 do local l=tostring(T.log[i]) if l:find("GOLD") or l:find("GIVE") or l:find("wax") then n=n+1 if n<=6 then print("TL",l:sub(1,220)) end end end
print("luck",LP:GetAttribute("Luck"),LP:GetAttribute("LuckMultiplier"),LP:GetAttribute("TotalLuck"))
