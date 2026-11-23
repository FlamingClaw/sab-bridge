--id:1795401907701
local SAB = getgenv().SAB
local HS = game:GetService("HttpService")
local CFG = SAB.CFG
print("CFGPETS " .. HS:JSONEncode(CFG.Pets))
print("ROLES", CFG.TeamNormal, CFG.TeamFull, CFG.TeamGlaze, CFG.TeamWax, "Teams", CFG.Teams, "AutoBuild", CFG.AutoBuild, "AutoFuse", CFG.AutoFuse, "PetBuy", CFG.PetBuy, "PetWish", CFG.PetWish)
local ks = {} for k, v in pairs(CFG) do if type(v) ~= "table" and type(v) ~= "function" then ks[#ks + 1] = k .. "=" .. tostring(v) end end table.sort(ks)
print("CFG " .. table.concat(ks, " "))
print("FU", SAB.FU.buildMsg, "|", SAB.FU.fuseMsg, "| need", SAB.FU.need())
