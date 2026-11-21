--id:1795254434287
local B = ...
local RS = game.ReplicatedStorage
local A = RS.Assets
local t = {} for _, c in ipairs(A.RarityTextLabels:GetChildren()) do t[#t + 1] = c.Name end print("rarity labels:", table.concat(t, ","))
local k = {} for _, c in ipairs(A:GetChildren()) do k[#k + 1] = c.Name .. "(" .. #c:GetChildren() .. ")" end print("assets:", table.concat(k, " "))
local cr = A:FindFirstChild("Crates") if cr then local c2 = {} for _, c in ipairs(cr:GetChildren()) do c2[#c2 + 1] = c.Name end print("crate assets:", table.concat(c2, ",")) end
local idx = game.Players.LocalPlayer.PlayerGui:FindFirstChild("IndexGui", true)
print("IndexGui", idx and idx:GetFullName())
local sf = idx and idx:FindFirstChild("ScrollingFrame", true)
if sf then local l = {} for _, c in ipairs(sf:GetChildren()) do if c.Name:find("Label$") then l[#l + 1] = c.Name end end print("index headers:", table.concat(l, ",")) end
local SI = require(RS.Modules.SquishyInfo)
local top = {} for n, v in pairs(SI) do if not v.incomeType then top[#top + 1] = { n, v.income, v.price, v.rarity, v.waxDuration } end end
table.sort(top, function(a, b) return a[2] > b[2] end)
for i = 1, 8 do local e = top[i] print(i, e[1], e[4], "income", e[2], "price", e[3], "wax", e[5]) end
