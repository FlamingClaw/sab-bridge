--id:1798494904192
--to:o_oFlame3
local T=getgenv().SAB_TEAM
local ok,d=pcall(function() local f=isfile("SAB/team_derbyhist.json") and readfile("SAB/team_derbyhist.json") return f end) print("file",ok,d and #d)
for _,f in ipairs(listfiles("SAB")) do if f:lower():find("derby") or f:lower():find("hist") then print(f,#readfile(f)) end end
local p=T.clan.derby and T.clan.derby.points for _,m in ipairs(type(p)=="table" and p or {}) do print("member",tostring(m.u or m.nm or m.id),tostring(m.d)) end
