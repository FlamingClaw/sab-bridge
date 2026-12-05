--id:1796489616815
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local m
for _, d in ipairs(RS:GetDescendants()) do if d:IsA("ModuleScript") and d.Name == "GuildWeekly" then m = d end end
local ok, v = pcall(require, m)
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" or seen[t] or d > 4 then return tostring(t) end
  seen[t] = true
  local o = {}
  for k, x in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. (type(x) == "table" and ("{" .. dump(x, d + 1, seen) .. "}") or tostring(x)) end
  table.sort(o) return table.concat(o, " ")
end
print(B.me, m and m:GetFullName(), ok and dump(v.derby or v):sub(1, 4000) or tostring(v))
