--id:1795926493076
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local CI = require(RS.Modules.CrateInfo)
local function dump(t, d)
  d = d or 0
  if type(t) ~= "table" then return tostring(t) end
  if d > 4 then return "{..}" end
  local s = {}
  for k, v in pairs(t) do if type(v) ~= "function" then s[#s + 1] = tostring(k) .. "=" .. dump(v, d + 1) end end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
for _, n in ipairs({ "BakeShopCrate", "DotonboriCrate", "PicnicCrate" }) do print(n, dump(CI.crates[n])) end
local other = {}
for k, v in pairs(CI) do if k ~= "crates" and k ~= "dropWeights" then other[#other + 1] = k .. "=" .. dump(v) end end
print("CI other:", table.concat(other, " "))
local names = {}
for _, m in ipairs(RS.Modules:GetChildren()) do names[#names + 1] = m.Name end
table.sort(names)
print("Modules:", table.concat(names, ","))
local LP = game.Players.LocalPlayer
local at = {}
for k, v in pairs(LP:GetAttributes()) do at[#at + 1] = k .. "=" .. tostring(v) end
table.sort(at)
print("attrs:", table.concat(at, ","):sub(1, 2500))
