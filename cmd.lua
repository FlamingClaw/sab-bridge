--id:1796489148876
--to:o_oFlame3
local m = require(game:GetService("ReplicatedStorage").Modules.AutoRollRules)
local o = {}
for i, t in ipairs(m.tiers) do o[#o + 1] = i .. ":" .. (type(t) == "table" and (tostring(t.name or t.id or t[1]) .. "{" .. (function() local a = {} for k, v in pairs(t) do a[#a + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 20) end return table.concat(a, ",") end)() .. "}") or tostring(t)) end
local r = {} for k, v in pairs(m.renamedTiers or {}) do r[#r + 1] = k .. "->" .. tostring(v) end
print(B.me, table.concat(o, " "), "| renamed", table.concat(r, " "))
