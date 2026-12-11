--id:1796953299667
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local m
for _, d in ipairs(RS:GetDescendants()) do if d:IsA("ModuleScript") and (d.Name == "PetConfig" or d.Name == "PetInfo" or d.Name == "Pets") then m = d break end end
local ok, c = pcall(require, m)
local HS = game:GetService("HttpService")
local out = {}
local t = ok and (c.pets or c.Pets or c) or {}
for _, n in ipairs({"Capybara","BobaAxolotl","Elephant","Snail","Kangaroo","StarWhale","Ostrich","NebulaSeahorse"}) do
  local e = t[n]
  local s = {} if type(e) == "table" then for k, v in pairs(e) do if type(v) ~= "table" and type(v) ~= "function" then s[#s+1] = k .. "=" .. tostring(v) elseif type(v) == "table" then local ok2, j = pcall(HS.JSONEncode, HS, v) s[#s+1] = k .. "=" .. (ok2 and j or "{}"):sub(1, 120) end end end
  table.sort(s)
  out[#out+1] = n .. ": " .. table.concat(s, ","):sub(1, 400)
end
local sz = {} for k, v in pairs(c) do if type(v) ~= "table" and type(v) ~= "function" then sz[#sz+1] = k .. "=" .. tostring(v) end end
print(B.me, tostring(m and m:GetFullName()), "\n" .. table.concat(out, "\n"), "\nTOP:", table.concat(sz, ","):sub(1, 600))
