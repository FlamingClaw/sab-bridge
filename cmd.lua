--id:1796489136504
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local m = require(RS.Modules.AutoRollRules)
local SI = require(RS.Modules.SquishyInfo)
local ks = {} for k, v in pairs(m) do ks[#ks + 1] = k .. ":" .. type(v) end
local best, bi = nil, 0
local n = 0
for name, t in pairs(m.tierOf or {}) do n = n + 1 local e = SI[name] if e and e.rarity ~= "Limited" and tonumber(e.income) and e.income > bi then best, bi = name, e.income end end
print(B.me, "keys", table.concat(ks, " "), "| tierOf", n, "| BP", tostring((m.tierOf or {}).BlueberryPieButter), "| best rollable", best)
