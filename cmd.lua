--id:1795721378750
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local PX = getgenv().SAB.PX
local e = T.econCompute()
T.econ = e
local w = {} for n in pairs(e.wanted) do w[#w+1] = n end table.sort(w)
print("WANTED (adopt/wish):", table.concat(w, ", "))
local sn = {} for k, c in pairs(e.sellNames or {}) do sn[#sn+1] = k .. " x" .. c end table.sort(sn)
print("WOULD SELL:")
for _, l in ipairs(sn) do print("   ", l) end
local tot = 0 for _, l in pairs(e.sell) do tot = tot + #l end
print("total to sell", tot)
print("SHORTFALLS (plan Huges / Bigs missing):")
local shl = {}
for n, t in pairs(e.short) do for who, v in pairs(t) do shl[#shl+1] = ("%s: %s H%d B%d"):format(n, who, v.H, v.B) end end
table.sort(shl) for _, l in ipairs(shl) do print("   ", l) end
local d = PX.data()
local byId = {} for _, p in ipairs(d.pets) do byId[tostring(p.id)] = p end
local us = {} for id, to in pairs(e.useful) do local p = byId[id] us[#us+1] = (p and PX.nice(p.name, p.variant or "") or id) .. " -> " .. to end table.sort(us)
print("USEFUL (main's spare -> alt team):", table.concat(us, ", "))
local mv = {} for who, l in pairs(e.move) do mv[#mv+1] = who .. " " .. #l end
print("MOVE to main:", table.concat(mv, ", "), "| reserved", e.reserved)
