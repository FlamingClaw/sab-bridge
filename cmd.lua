--id:1796489068963
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local out = {}
for _, d in ipairs(RS:GetDescendants()) do
  local n = d.Name:lower()
  if d:IsA("ModuleScript") and (n:find("rarit") or n:find("update") or n:find("log") or n:find("index") or n:find("upcoming") or n:find("season")) then out[#out + 1] = d:GetFullName():gsub("ReplicatedStorage%.", "") end
end
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" or seen[t] or d > 3 then return tostring(t) end
  seen[t] = true
  local o = {}
  for k, v in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. (type(v) == "table" and ("{" .. dump(v, d + 1, seen) .. "}") or tostring(v)) end
  table.sort(o) return table.concat(o, " ")
end
local res = {}
for _, path in ipairs(out) do
  local m = RS
  for part in path:gmatch("[^%.]+") do m = m and m:FindFirstChild(part) end
  if m and not path:find("Packages") and not path:find("Cmdr") then
    local ok, v = pcall(require, m)
    res[#res + 1] = path .. ": " .. (ok and dump(v):sub(1, 1200) or "ERR")
  end
end
print(B.me, "modules:", table.concat(out, ", "), "\n" .. table.concat(res, "\n"))
