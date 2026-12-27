--id:1798408674276
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local T=getgenv().SAB_TEAM
local now=os.time()
if T.events then for i,e in ipairs(T.events(now)) do if i<=10 then print(os.date("!%a %m-%d %H:%M",e.t-21600).." "..e.text) end end end
for _,d in ipairs(game.ReplicatedStorage:GetDescendants()) do local v=d:GetAttribute("NextStartsAt") if v then print(d:GetFullName().." "..tostring(v).." "..os.date("!%a %m-%d %H:%M",v-21600)) for k,x in pairs(d:GetAttributes()) do print("  "..k.."="..tostring(x)) end end end
for _,d in ipairs(workspace:GetChildren()) do local v=d:GetAttribute("NextStartsAt") if v then print("ws "..d.Name.." "..tostring(v)) end end
if T.dw then print("tier "..tostring(T.dw.tier).." bad "..tostring(T.dw.bad)) local n=0 for id,r in pairs(T.dw.ids) do if r then n=n+1 print("  "..tostring(id):sub(1,12).." long="..tostring(r.long).." h="..tostring(r.h)) if n>12 then break end end end end
