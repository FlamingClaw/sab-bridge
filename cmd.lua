--id:1796710728937
--to:o_oFlame3,FlamedYou2
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local d = SAB.PX.data()
local by = {} for _, p in ipairs(d.pets or {}) do by[tostring(p.id)] = (p.variant or "") .. p.name end
local tm = {} for i, id in pairs(d.equipped or {}) do tm[#tm+1] = by[tostring(id)] or ("?" .. tostring(id)) end
local a = {}
for k, v in pairs(LP:GetAttributes()) do if k:find("^Pet") then a[#a+1] = k .. "=" .. tostring(v) end end
table.sort(a)
print(B.me, "worn:", table.concat(tm, ", "), "|", table.concat(a, " "), "| FU msg", tostring(SAB.FU.msg):sub(1, 120))
