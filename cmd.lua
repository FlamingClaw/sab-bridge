--id:1797315478244
--to:FlamedYou2
local MS = game:GetService("MarketplaceService")
local o = {}
for i, id in ipairs({3717502629, 3717502631, 3717502637, 3717502641, 3717502644, 3717502646, 3717502652, 3717502657}) do
  local ok, info = pcall(function() return MS:GetProductInfo(id, Enum.InfoType.Product) end)
  o[#o+1] = (ok and info.Name or "?") .. "=" .. tostring(ok and info.PriceInRobux)
end
print(B.me, table.concat(o, " "))
