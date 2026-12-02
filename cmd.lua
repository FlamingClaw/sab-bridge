--id:1796239233730
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local SI = require(RS.Modules.SquishyInfo)
local out = {}
for name, v in pairs(SI) do
  if type(v) == "table" and (v.rarity == "Bakery" or v.rarity == "Night Market" or v.rarity == "Picnic" or v.rarity == "Sugar Rush") then
    local f = {}
    for k, x in pairs(v) do if type(x) ~= "table" and type(x) ~= "function" and type(x) ~= "userdata" then f[#f + 1] = k .. "=" .. tostring(x) end end
    table.sort(f)
    out[#out + 1] = name .. "{" .. table.concat(f, ",") .. "}"
  end
end
table.sort(out)
local ro = {}
for _, m in ipairs(RS:GetDescendants()) do
  if m:IsA("ModuleScript") and (m.Name:lower():find("rarit")) then
    local ok, c = pcall(require, m)
    if ok and type(c) == "table" then
      local s = {}
      for k, x in pairs(c) do s[#s + 1] = tostring(k) .. "=" .. (type(x) == "table" and (tostring(x.order or x.Order or x.rank or x[1] or "t")) or tostring(x)) end
      ro[#ro + 1] = m:GetFullName() .. "[" .. table.concat(s, ","):sub(1, 400) .. "]"
    end
  end
end
print(table.concat(out, " "):sub(1, 3500), "| RARITY MODULES:", table.concat(ro, " "):sub(1, 1500))
