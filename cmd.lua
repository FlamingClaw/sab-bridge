--id:1797111835224
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local PI = require(RS.Modules.PetInfo)
local pets = PI.Pets or PI.pets or PI
local r = pets.Reindeer
print(B.me, "Reindeer", HS:JSONEncode(r):sub(1, 600))
local CI = require(RS.Modules.CrateInfo)
local c = CI.Crates and CI.Crates["Cat Cafe"] or CI["Cat Cafe"] or (CI.crates and CI.crates["Cat Cafe"])
print("CatCafe crate", HS:JSONEncode(c):sub(1, 900))
local SAB = getgenv().SAB
local kinds = {} for k in pairs(SAB.FU and SAB.FU.KINDS or {}) do kinds[#kinds+1] = k end
print("FU kinds", table.concat(kinds, ","))
