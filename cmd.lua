--id:1798277127863
--to:o_oFlame3
local M=game:GetService("MarketplaceService") for _,id in ipairs({3746731138,3740009153}) do local ok,i=pcall(function() return M:GetProductInfo(id,Enum.InfoType.Product) end) if ok then print(id,i.Name,"price",tostring(i.PriceInRobux),"forsale",tostring(i.IsForSale),(tostring(i.Description)):sub(1,150)) else print(id,"err",tostring(i):sub(1,120)) end end
