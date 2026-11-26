--id:1795720516317
--to:o_oFlame3
local I = getgenv().SAB.PX.info()
local H = game:GetService("HttpService")
for _, k in ipairs({ "Rarities", "HugeRecipe", "HugeRecipes", "SellShare", "MaxOwned", "FuseNeed", "Variants", "CosmicCaps", "SpacePasses" }) do
  local ok, j = pcall(H.JSONEncode, H, I[k]) print(k, (ok and j or tostring(I[k])):sub(1, 700))
end
print("StarWhale", H:JSONEncode(I.Pets.StarWhale):sub(1, 400))
print("Kangaroo", H:JSONEncode(I.Pets.Kangaroo):sub(1, 300))
