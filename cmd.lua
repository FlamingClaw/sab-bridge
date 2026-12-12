--id:1797103852609
--to:o_oFlame3
getgenv().CFGNAMES = {"ChristmasConfig","WrappingConfig","WorkshopConveyor","PresentConfig"}
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local function clean(v, d, seen)
  d = d or 0 seen = seen or {}
  if type(v) == "function" then return "fn" end
  if typeof and typeof(v) ~= "table" and type(v) ~= "string" and type(v) ~= "number" and type(v) ~= "boolean" and v ~= nil then return tostring(v) end
  if type(v) ~= "table" then return v end
  if seen[v] or d > 6 then return "{..}" end
  seen[v] = true
  local o = {} for k, x in pairs(v) do o[tostring(k)] = clean(x, d + 1, seen) end
  return o
end
local names = getgenv().CFGNAMES or {}
for _, n in ipairs(names) do
  local ok, m = pcall(require, RS.Modules[n])
  local ok2, s = pcall(HS.JSONEncode, HS, clean(m))
  print("=== " .. n .. " " .. (ok2 and #s or -1))
  if ok2 then for i = 1, #s, 3500 do print(s:sub(i, i + 3499)) end else print(tostring(m)) end
end
