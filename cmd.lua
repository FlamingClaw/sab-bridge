--id:1795959760285
--to:FlamedYou2
local SAB = getgenv().SAB
local st = SAB.S.plot:FindFirstChild("SquishyStack")
local e = st:GetChildren()
local s = e[#e]
local kids = {}
for _, c in ipairs(s:GetChildren()) do kids[#kids + 1] = c.Name .. "(" .. c.ClassName .. "," .. #c:GetDescendants() .. ")" end
local withTop = 0
for _, x in ipairs(e) do if #x:GetDescendants() > 60 then withTop = withTop + 1 end end
print(B.me, "entry kids:", table.concat(kids, ", "):sub(1, 700), "| entries with toppings", withTop, "of", #e)
