--id:1795290002729
local B = ...
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
print("HugeRecipe", PI.HugeRecipe, "| Huge", B.ser(PI.HugeRecipes[PI.HugeRecipe], 2))
local ok, r = pcall(PI.fuseNeed, "Unicorn", "Big") print("fuseNeed(Unicorn,Big)", ok, r)
for _, n in ipairs({ "Ostrich", "Tiger", "StarWhale" }) do local p = PI.Pets[n] print(n, p and B.ser(p, 2, 20)) end
local SAB = getgenv().SAB
print("farm AutoFuse", SAB.CFG.AutoFuse, "| FU keys", (function() local t = {} for k in pairs(SAB.FU) do t[#t + 1] = k end return table.concat(t, ",") end)())
