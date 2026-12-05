--id:1796507840951
--to:o_oFlame3
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
local function dump(t, d) d = d or 0 if type(t) ~= "table" or d > 3 then return tostring(t) end local o = {} for k, x in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. dump(x, d + 1) end table.sort(o) return "{" .. table.concat(o, " ") .. "}" end
print(B.me, "Order:", dump(PI.Order):sub(1, 600), "| Restock:", dump(PI.Restock):sub(1, 400), "| Spawn:", dump(PI.Spawn):sub(1, 300), "| Variants:", dump(PI.Variants):sub(1, 300))
