--id:1798408653630
--to:o_oFlame3,FlamedYou2
local T=getgenv().SAB_TEAM or (getgenv().SAB and getgenv().SAB.TEAM) or {}
T = T.events and T or _G.SAB_TEAM or T
local now=os.time()
if T.events then for i,e in ipairs(T.events(now)) do if i<=10 then B.me(os.date("!%a %m-%d %H:%M",e.t-21600).." "..e.text) end end end
for _,d in ipairs(game.ReplicatedStorage:GetDescendants()) do local v=d:GetAttribute("NextStartsAt") if v then B.me(d:GetFullName().." "..tostring(v).." "..os.date("!%a %m-%d %H:%M",v-21600)) for k,x in pairs(d:GetAttributes()) do B.me("  "..k.."="..tostring(x)) end end end
for _,d in ipairs(workspace:GetChildren()) do local v=d:GetAttribute("NextStartsAt") if v then B.me("ws "..d.Name.." "..tostring(v)) end end
if T.dw then B.me("tier "..tostring(T.dw.tier).." bad "..tostring(T.dw.bad)) local n=0 for id,r in pairs(T.dw.ids) do if r then n=n+1 B.me("  "..tostring(id):sub(1,12).." long="..tostring(r.long).." h="..tostring(r.h)) if n>12 then break end end end end
