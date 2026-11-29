--id:1795959782239
--to:FlamedYou2
local SAB = getgenv().SAB
local St = game:GetService("Stats")
local m0 = math.floor(St:GetTotalMemoryUsageMb())
local st = SAB.S.plot:FindFirstChild("SquishyStack")
local n = 0
for _, e in ipairs(st:GetChildren()) do
  local t = e:FindFirstChild("Toppings")
  if t then t:Destroy() n = n + 1 end
end
task.wait(5)
pcall(collectgarbage, "collect")
print(B.me, "stripped", n, "| stack parts now", #st:GetDescendants(), "| mem", m0, "->", math.floor(St:GetTotalMemoryUsageMb()))
