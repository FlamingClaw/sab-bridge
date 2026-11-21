--id:1795290573970
local B = ...
local CI = require(game.ReplicatedStorage.Modules.CrateInfo)
print(B.ser(CI.crates.DotonboriCrate, 4, 30))
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
for _, r in ipairs({ "Rare", "Legendary", "Cosmic" }) do local ok, v = pcall(PI.fuseNeed, { GetAttribute = function() return nil end }, r) print("fuseNeed", r, ok, v) end
print("FU.need()", getgenv().SAB.FU.need())
