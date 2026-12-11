--id:1796947948017
--to:FlamedYou2
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
local by = {}
for n, v in pairs(SI) do if type(v) == "table" and v.rarity and v.waxDuration then local r = v.rarity local b = by[r] or { min = 1e18, max = 0, n = 0, pmin = 1e40 } b.min = math.min(b.min, v.waxDuration) b.max = math.max(b.max, v.waxDuration) b.n = b.n + 1 b.pmin = math.min(b.pmin, tonumber(v.price) or 1e40) by[r] = b end end
local out = {} for r, b in pairs(by) do out[#out+1] = ("%s:%d-%ds n%d $%.2g"):format(r, b.min, b.max, b.n, b.pmin) end
table.sort(out)
print(B.me, table.concat(out, " | "))
