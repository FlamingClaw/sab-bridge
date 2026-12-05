--id:1796507593763
--to:o_oFlame3
local MPS = game:GetService("MarketplaceService")
local T = require(game.ReplicatedStorage.Modules.MoneyMultTiers)
local o = {}
for i = 1, 9 do
  local ok, info = pcall(function() return MPS:GetProductInfo(T[i].productId, Enum.InfoType.Product) end)
  o[#o + 1] = i .. ": x" .. T[i].mult .. " = " .. (ok and tostring(info.PriceInRobux) or "?") .. " R$"
end
print(B.me, table.concat(o, " | "))
