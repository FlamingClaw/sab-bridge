--id:1796521913171
--to:FlamedYou2
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
T.ALT_FARM_SPEED = 2
SAB.CFG.FarmSpeed = 2
SAB.FU.dreamSig, SAB.FU.rsCache, SAB.FU.rsN = nil, {}, 0
SAB.FU.dream()
local o = {} for _, t in ipairs(SAB.FU.dreamTeams or {}) do o[#o + 1] = tostring(t.team or t.role) .. ":" .. table.concat(t.names, ",") end
print(B.me, "FarmSpeed 2 dream:", table.concat(o, " | "))
