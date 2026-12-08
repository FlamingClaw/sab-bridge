--id:1796710638790
--to:o_oFlame3,FlamedYou2
local LP = game.Players.LocalPlayer
local a = {}
for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("roll") or l:find("speed") or l:find("potion") or l:find("boost") or l:find("lucky") then a[#a+1] = k .. "=" .. tostring(v):sub(1, 30) end end
table.sort(a)
local SAB = getgenv().SAB
local eq = {}
pcall(function() local d = SAB.PX.data() for _, p in ipairs(d.pets or {}) do if p.equipped then eq[#eq+1] = (p.variant or "") .. p.name end end end)
print(B.me, table.concat(a, " "), "| worn", table.concat(eq, ","))
