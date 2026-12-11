--id:1796958273976
--to:autofarmcash0
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local w = SAB.S.plot.WaxStations:FindFirstChild("23")
local ok, piv = pcall(function() return w:GetPivot().Position end)
local n0 = #w:GetDescendants()
if ok then pcall(function() LP:RequestStreamAroundAsync(piv) end) end
task.wait(2)
local pr = 0 for _, d in ipairs(w:GetDescendants()) do if d:IsA("ProximityPrompt") then pr = pr + 1 end end
local others = SAB.S.plot.WaxStations:FindFirstChild("22")
print(B.me, "23 class", w.ClassName, "pivot", ok and tostring(piv) or "-", "desc before", n0, "after", #w:GetDescendants(), "prompts", pr, "| 22 pivot", tostring(others and others:GetPivot().Position), "desc", others and #others:GetDescendants())
