--id:1797242114345
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" then return tostring(t) end
  if seen[t] or d > 5 then return "{..}" end
  seen[t] = true
  local s = {}
  for k, v in pairs(t) do s[#s + 1] = tostring(k) .. "=" .. (type(v) == "function" and "fn" or dump(v, d + 1, seen)) end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
local m = RS.Modules:FindFirstChild("WrappingConfig", true)
local ok, c = pcall(require, m)
print("WrappingConfig", ok and dump(c):sub(1, 5000) or ("ERR " .. tostring(c)))
