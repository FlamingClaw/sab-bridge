--id:1795926474074
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" then return tostring(t) end
  if seen[t] or d > 3 then return "{..}" end
  seen[t] = true
  local s, n = {}, 0
  for k, v in pairs(t) do
    n = n + 1 if n > 25 then s[#s + 1] = "..." break end
    if type(v) ~= "function" then s[#s + 1] = tostring(k) .. "=" .. dump(v, d + 1, seen) end
  end
  return "{" .. table.concat(s, ",") .. "}"
end
local names = {}
for _, m in ipairs(RS:GetDescendants()) do
  if m:IsA("ModuleScript") then
    local n = m.Name:lower()
    names[#names + 1] = m.Name
    if n:find("crate") or n:find("roll") or n:find("odds") or n:find("chance") or n:find("luck") or n:find("bakery") then
      local ok, c = pcall(require, m)
      out[#out + 1] = m:GetFullName() .. " = " .. (ok and dump(c):sub(1, 1800) or ("ERR " .. tostring(c)))
    end
  end
end
local SAB = getgenv().SAB
local cr = {}
pcall(function() for k, v in pairs(SAB.CR and SAB.CR.list or {}) do cr[#cr + 1] = tostring(k) .. ":" .. dump(v):sub(1, 120) end end)
print("MODULES:", table.concat(names, ","):sub(1, 2500))
print("CHURN CR.list:", table.concat(cr, " | "):sub(1, 1500))
for _, l in ipairs(out) do print(l) end
