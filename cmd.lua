--id:1797102412699
--to:o_oFlame3
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local RS = game:GetService("ReplicatedStorage")
local SI = require(RS.Modules:FindFirstChild("SquishyInfo", true) or RS:FindFirstChild("SquishyInfo", true))
local list = SI.Squishies or SI.squishies or SI
local o = {}
for k, v in pairs(list) do if type(v) == "table" and (tostring(v.Rarity or v.rarity) == "Cat Cafe" or tostring(v.Rarity or v.rarity):find("Christmas")) then o[#o+1] = k .. " " .. tostring(v.Rarity or v.rarity) .. " inc " .. tostring(v.Income or v.income or v.MoneyPerSecond) .. " price " .. tostring(v.Price or v.price) .. " wax " .. tostring(v.WaxTime or v.waxTime) end end
table.sort(o)
local ranks = {} for k, v in pairs(SAB.IX.RANKS or {}) do ranks[#ranks+1] = k .. "=" .. tostring(v) end table.sort(ranks)
print(B.me, "BEST", tostring(T.BEST), tostring(T.BESTNAME), "| ranks", table.concat(ranks, ","):sub(1, 400), "\n" .. table.concat(o, "\n"))
