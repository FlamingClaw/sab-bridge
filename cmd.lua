--id:1795254406167
local B = ...
local RS = game.ReplicatedStorage
local m = RS:FindFirstChild("AdminAbuseClient")
print("AdminAbuseClient", m and m.ClassName)
if m then
  local ok, s = pcall(decompile, m) if ok then B.post("aac_src", s) end
  for _, c in ipairs(m:GetDescendants()) do if c:IsA("ModuleScript") then local ok2, s2 = pcall(decompile, c) if ok2 then B.post("aac_" .. c.Name, s2) end end end
  local at = {} for k, v in pairs(m:GetAttributes()) do at[#at + 1] = k .. "=" .. tostring(v) end print("attrs:", table.concat(at, " "))
  local ok3, M = pcall(require, m)
  if ok3 then local ok4, st = pcall(function() return M:GetState() end) print("state", ok4, ok4 and B.ser(st, 4) or st) end
end
local f = RS:FindFirstChild("AdminShow")
if f then local at = {} for k, v in pairs(f:GetAttributes()) do at[#at + 1] = k .. "=" .. tostring(v) end print("AdminShow attrs:", table.concat(at, " "))
  local ch = {} for _, c in ipairs(f:GetChildren()) do ch[#ch + 1] = c.Name .. ":" .. c.ClassName end print("AdminShow kids:", table.concat(ch, " ")) end
print("now", workspace:GetServerTimeNow())
