--id:1796710713304
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local d = SAB.PX.data()
local eq, keys = {}, {}
for _, p in ipairs(d.pets or {}) do
  for k, v in pairs(p) do keys[k] = true end
  if p.equipped or p.eq or p.worn or p.on then eq[#eq+1] = (p.variant or "") .. p.name end
end
local ks = {} for k in pairs(keys) do ks[#ks+1] = k end
local tm = {} pcall(function() for k, v in pairs(d.equipped or d.team or {}) do tm[#tm+1] = tostring(k) .. "=" .. tostring(v) end end)
print(B.me, "PetRollSpeed", LP:GetAttribute("PetRollSpeed"), "PetExtraRolls", LP:GetAttribute("PetExtraRolls"), "| keys", table.concat(ks, ","), "| eq", table.concat(eq, ","), "| team", table.concat(tm, " "):sub(1, 300), "| FU role", tostring(SAB.FU.role or SAB.FU.cur))
