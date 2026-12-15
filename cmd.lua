--id:1797317693919
--to:FlamedYou2
local MS = game:GetService("MarketplaceService")
local LP = game.Players.LocalPlayer
local id = 3718895887 -- ShopProducts.GiftMoneyMult[2] = the 4x gift
pcall(function() game.ReplicatedStorage.Remotes.PromptGift:FireServer("MoneyMult", 8027318236) end) -- target: Spiked
task.wait(1.5)
pcall(function() game:GetService("GuiService"):ClearError() end)
local okI, info = pcall(function() return MS:GetProductInfo(id, Enum.InfoType.Product) end)
local ok, err = pcall(function() MS:PromptProductPurchase(LP, id) end)
print(B.me, "4x gift prompt", ok, tostring(err), "| product:", okI and info.Name, okI and info.PriceInRobux)
