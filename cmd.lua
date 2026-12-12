--id:1797103798122
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local mods = {} for _, m in ipairs(RS.Modules:GetChildren()) do mods[#mods+1] = m.Name end table.sort(mods)
local rem = {} for _, r in ipairs(RS.Remotes:GetChildren()) do rem[#rem+1] = r.Name end table.sort(rem)
print(B.me, "MODULES", #mods, table.concat(mods, ","))
print("REMOTES", #rem, table.concat(rem, ","))
local ok, ul = pcall(require, RS.Modules:FindFirstChild("UpdateLog", true))
if ok and type(ul) == "table" then
  local e = ul[1] or ul.entries and ul.entries[1]
  print("UPDATELOG[1]", game:GetService("HttpService"):JSONEncode(e):sub(1, 2500))
end
