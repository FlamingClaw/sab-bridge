--id:1798523618460
--to:o_oFlame3
local S,T=getgenv().SAB,getgenv().SAB_TEAM local HS=game:GetService("HttpService")
print("##",B.me,"finished",S.TM.finished,"glazed",S.TM.glazed,"gSeen",S.TM.gSeen,"doneN",S.TM.doneN)
for _,n in ipairs({"Lightning_God121","FlamedYou2","PINKYSAYSG"}) do local p=game.Players:FindFirstChild(n) local ok,d=pcall(function() return HS:JSONDecode(p:GetAttribute("PetsData")) end) if ok then local e={} local set={} for _,id in ipairs(d.equipped or {}) do set[tostring(id)]=true end for _,x in ipairs(d.pets or {}) do if set[tostring(x.id)] then e[#e+1]=(x.variant or "").." "..x.name end end print("  seen from here:",n,#(d.pets or {}),"pets, worn",table.concat(e,", ")) else print("  no",n,d) end end
local n,g,c,cap=S.TM.glazeCount() local k={} for a,b in pairs(g or {}) do k[#k+1]=a.." "..b end print("  stack",n,"glazed of",c,cap,table.concat(k,", "))
for _,f in ipairs(listfiles and listfiles("SAB") or {}) do if tostring(f):lower():find("hist") then print("  file",f) local ok,s=pcall(readfile,f) if ok and tostring(f):find("Flame3") then local L={} for l in s:gmatch("[^\n]+") do L[#L+1]=l end for i=math.max(1,#L-14),#L do print("     ",L[i]:sub(1,160)) end end end end
