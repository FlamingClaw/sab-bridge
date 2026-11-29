--id:1795926697687
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local PI = require(RS.Modules.PetInfo)
local function dump(t, d)
  d = d or 0
  if type(t) ~= "table" then return tostring(t) end
  if d > 3 then return "{..}" end
  local s = {}
  for k, v in pairs(t) do s[#s + 1] = tostring(k) .. "=" .. (type(v) == "function" and "fn" or dump(v, d + 1)) end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
print("Caps", dump(PI.Caps), "| HugeCaps", dump(PI.HugeCaps), "| CosmicCaps", dump(PI.CosmicCaps), "| CappedKinds", dump(PI.CappedKinds))
print("DigPerks", dump(PI.DigPerks), dump(PI.DigPerkNames))
for _, args in ipairs({ { LP }, { 1 }, { 2 }, { 4 }, {} }) do
  local ok, v = pcall(PI.crateBonus, table.unpack(args))
  print("crateBonus(", tostring(args[1]), ") ->", ok, dump(v))
end
local ok, R = pcall(require, RS.Modules.SquishyRNG)
print("SquishyRNG", ok, dump(R):sub(1, 4000))
local ok2, SL = pcall(require, RS.Modules.StackIncome)
print("StackIncome", ok2, dump(SL):sub(1, 1500))
local ok3, GR = pcall(require, RS.Modules.GiveRules)
print("GiveRules", ok3, dump(GR):sub(1, 1500))
local ok4, PS = pcall(require, RS.Modules.PlotStash)
print("PlotStash", ok4, dump(PS):sub(1, 800))
local ok5, UL = pcall(require, RS.Modules.UpdateLog)
print("UpdateLog", ok5, dump(UL):sub(1, 3000))
