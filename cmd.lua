--id:1795926605215
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local PI = require(RS.Modules.PetInfo)
local SAB = getgenv().SAB
local function dump(t, d)
  d = d or 0
  if type(t) ~= "table" then return tostring(t) end
  if d > 2 then return "{..}" end
  local s = {}
  for k, v in pairs(t) do if type(v) ~= "function" then s[#s + 1] = tostring(k) .. "=" .. dump(v, d + 1) end end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
local top = {} for k, v in pairs(PI) do top[#top + 1] = k .. ":" .. type(v) end table.sort(top)
print("PetInfo keys:", table.concat(top, ","))
local owned = {}
local d = SAB.PX and SAB.PX.data() or {}
for _, p in ipairs(d.pets or {}) do owned[p.name] = (owned[p.name] or 0) + 1 end
local disc = d.discovered or d.index or {}
local rows = {}
for name, p in pairs(PI.Pets or {}) do
  rows[#rows + 1] = name .. "[" .. tostring(p.rarity) .. ",$" .. tostring(p.price) .. ",own " .. tostring(owned[name] or 0) .. "] " .. dump(p):sub(1, 260)
end
table.sort(rows)
for _, r in ipairs(rows) do print(r) end
local kinds = {}
for k in pairs(PI.BoostKinds or PI.Boosts or PI.Kinds or {}) do kinds[#kinds + 1] = tostring(k) end
print("boost kinds:", table.concat(kinds, ","))
local plan = {}
pcall(function() for role, team in pairs(SAB.FU.dream() or {}) do local n = {} for _, x in ipairs(team.pets or team) do n[#n + 1] = tostring(type(x) == "table" and ((x.variant or "") .. " " .. (x.name or "?")) or x) end plan[#plan + 1] = role .. "=" .. table.concat(n, "+") end end)
print("FU.dream:", table.concat(plan, " | "))
local dk = {} for k, v in pairs(d) do dk[#dk + 1] = k .. ":" .. type(v) end print("PX.data keys:", table.concat(dk, ","))
