--id:1798151466116
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local MPS=game:GetService("MarketplaceService")
local ok,i=pcall(function() return MPS:GetProductInfo(3740822477,Enum.InfoType.Product) end)
print(B.me,"catchup price",ok and tostring(i.PriceInRobux) or tostring(i),ok and tostring(i.Name) or "")
if B.me=="o_oFlame3" then local SI=require(game:GetService("ReplicatedStorage").Modules.SquishyInfo) local e=SI.GingerbreadHouseButter local o={} for k,v in pairs(e or {}) do o[#o+1]=tostring(k).."="..tostring(v) end print("GHB",table.concat(o," "),"best",tostring(SI.FrostedAnimalCookieButter and (SI.FrostedAnimalCookieButter.income or SI.FrostedAnimalCookieButter.incomePerSecond))) print("blocked prompts",getgenv().SAB_NOROBUX.n) end
