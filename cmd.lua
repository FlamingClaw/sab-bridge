--id:1795644108824
--to:PINKYSAYSG,Lightning_God121
local SAB = getgenv().SAB
SAB.CFG.Campfire = false
local LP = game:GetService("Players").LocalPlayer
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
pcall(function() game:GetService("ReplicatedStorage").Remotes.LeaveSeat:FireServer() end)
if hum then hum.Sit = false; hum.Jump = true end
task.wait(25)
print(B.me, "campfire off, seated:", hum and hum.Sit, "| doing:", SAB.S.reason, "| pullLeft", SAB.QX.pullLeft)
