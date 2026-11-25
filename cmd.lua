--id:1795642577601
--to:FlamedYou2,PINKYSAYSG,Lightning_God121
local SAB = getgenv().SAB
local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
local n = 0
for name, v in pairs(SI) do
  if type(v) == "table" and v.rarity ~= "Limited" then SAB.CFG.Targets[name:lower():gsub("butter$", "")] = true n = n + 1 end
end
print(B.me, "now keeps + waxes", n, "butters (all but Limited)")
