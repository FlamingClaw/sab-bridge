--id:1797315412631
--to:FlamedYou2
local MS = game:GetService("MarketplaceService")
local LP = game.Players.LocalPlayer
local id = 3717502631 -- MoneyMultTiers[3] = 7x (skipping 4x)
local okI, info = pcall(function() return MS:GetProductInfo(id, Enum.InfoType.Product) end)
local ok, err = pcall(function() MS:PromptProductPurchase(LP, id) end)
print(B.me, "prompt 7x", ok, tostring(err), "| price", okI and info and info.PriceInRobux, "name", okI and info and info.Name, "| level now", LP:GetAttribute("MoneyMultLevel"))
