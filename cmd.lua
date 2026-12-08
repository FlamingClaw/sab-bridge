--id:1796709446848
--to:FlamedYou2
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
local out = {}
for n, p in pairs(PI.Pets or {}) do
  local b = p.boost
  if type(b) == "table" and tostring(b.kind):lower():find("roll") then out[#out+1] = n .. ":" .. tostring(b.kind) .. "=" .. tostring(b.value or b.amount or b.v) .. " r=" .. tostring(p.rarity) end
end
local caps = {} for k, v in pairs(PI.Caps or {}) do if tostring(k):lower():find("roll") then caps[#caps+1] = k .. "=" .. tostring(v) end end
local T = getgenv().SAB_TEAM
local SAB = getgenv().SAB
local eq = {}
pcall(function() for _, v in ipairs(SAB.FU.equipped and SAB.FU.equipped() or {}) do eq[#eq+1] = tostring(v) end end)
print(B.me, table.concat(out, ", "), "| caps", table.concat(caps, ","), "| rollspeed attr", tostring(game.Players.LocalPlayer:GetAttribute("RollSpeed")), tostring(game.Players.LocalPlayer:GetAttribute("PetRollSpeed")))
