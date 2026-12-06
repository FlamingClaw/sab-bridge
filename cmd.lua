--id:1796521896483
--to:FlamedYou2
local SAB = getgenv().SAB
local plan = SAB.FU.dream()
local o = {} for _, t in ipairs(SAB.FU.dreamTeams or {}) do o[#o + 1] = tostring(t.team or t.role) .. ":" .. table.concat(t.names, ",") end
local LP = game.Players.LocalPlayer
print(B.me, "FarmSpeed", tostring(SAB.CFG.FarmSpeed), "| overflow-free", "| dream:", table.concat(o, " | "), "| long", tostring(LP:GetAttribute("PetLongWax")))
