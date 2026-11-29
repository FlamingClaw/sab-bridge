--id:1795976065463
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local PI = require(RS.Modules.PetInfo)
local rows = {}
for name, p in pairs(PI.Pets or {}) do
  local b = {}
  for _, x in ipairs(p.boosts or {}) do b[#b + 1] = tostring(x.kind) .. "=" .. tostring(x.value) end
  if p.kind then b[#b + 1] = tostring(p.kind) .. "=" .. tostring(p.value) end
  rows[#rows + 1] = name .. "='" .. tostring(p.displayName or p.display or p.title or p.Name) .. "' [" .. tostring(p.rarity) .. "] " .. table.concat(b, ",")
end
table.sort(rows)
print(table.concat(rows, " | "))
local SAB = getgenv().SAB
local T = getgenv().SAB_TEAM
local cfg = {}
for _, k in ipairs({ "PetTeams", "PetKeep", "PetMode" }) do cfg[#cfg + 1] = k .. "=" .. tostring(SAB.CFG[k]) end
print("econ fns:", tostring(T.econ), tostring(T.targets), tostring(T.planTrade), tostring(T.designate))
