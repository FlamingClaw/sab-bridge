--id:1795976093262
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local PI = require(RS.Modules.PetInfo)
local function dump(t, d)
  d = d or 0
  if type(t) ~= "table" then return tostring(t) end
  if d > 3 then return "{..}" end
  local s = {}
  for k, v in pairs(t) do if type(v) ~= "function" then s[#s + 1] = tostring(k) .. "=" .. dump(v, d + 1) end end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
for _, n in ipairs({ "Parrot", "Unicorn", "StarWhale", "Kitsune", "Eagle", "Snail" }) do print(n, dump(PI.Pets[n]):sub(1, 700)) end
local SAB = getgenv().SAB
local tl = {}
pcall(function() for i, t in ipairs(SAB.PX.data().teams or {}) do local n = {} for _, id in ipairs(t.pets or t) do n[#n + 1] = tostring(id) end tl[#tl + 1] = i .. ":" .. tostring(t.name) .. "[" .. table.concat(n, ",") .. "]" end end)
print("teams", table.concat(tl, " "))
