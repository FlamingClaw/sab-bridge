--id:1797126871937
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local CI = require(RS.Modules.CrateInfo)
local out = {}
local function scan(t, path, d)
  if d > 3 or type(t) ~= "table" then return end
  for k, v in pairs(t) do
    if type(v) == "table" and (tostring(k):find("Cat") or tostring(v.name or ""):find("Cat")) then out[#out+1] = path .. "." .. tostring(k) .. " = " .. HS:JSONEncode(v):sub(1, 500) end
    scan(v, path .. "." .. tostring(k), d + 1)
  end
end
scan(CI, "CI", 0)
print(B.me, "\n" .. table.concat(out, "\n"):sub(1, 2500))
