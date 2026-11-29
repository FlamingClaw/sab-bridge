--id:1795983849229
--to:all
local RS = game:GetService("ReplicatedStorage")
local function dump(t, d)
  d = d or 0
  if type(t) ~= "table" then return tostring(t) end
  if d > 4 then return "{..}" end
  local s = {}
  for k, v in pairs(t) do s[#s + 1] = tostring(k) .. "=" .. (type(v) == "function" and "fn" or dump(v, d + 1)) end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local data = ok and type(st) == "table" and (st.data or st) or {}
print(B.me, "points", tostring(data.points), "| shop", dump(data.shop):sub(1, 3000))
if B.me == "o_oFlame3" then
  local cc = require(RS.Modules.ClanConfig)
  print("ClanConfig.shop", dump(cc.shop or cc.Shop or cc.shopItems):sub(1, 4000))
  local keys = {} for k in pairs(cc) do keys[#keys + 1] = tostring(k) end table.sort(keys)
  print("ClanConfig keys", table.concat(keys, ","))
end
