--id:1796502806927
--to:FlamedYou2
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local r = game.ReplicatedStorage.Remotes.AutoRollAction
local p0 = LP:GetAttribute("AutoRollPaused")
local lp, w = SAB.QX.lever()
SAB.S.running = false
pcall(function() if LP.Character.Humanoid.Sit then LP.Character.Humanoid.Sit = false LP.Character.Humanoid.Jump = true end end)
task.wait(0.5)
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if hrp and w then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
task.wait(1)
r:FireServer("Back")
task.wait(2)
local p1 = LP:GetAttribute("AutoRollPaused")
local pulled = false
if p1 then pcall(fireproximityprompt, lp) pulled = true task.wait(3) end
SAB.S.running = true
print(B.me, "paused before", tostring(p0 ~= nil), "| after Back at the lever", tostring(p1), "| after a pull", pulled and tostring(LP:GetAttribute("AutoRollPaused")) or "-", "| on", tostring(LP:GetAttribute("AutoRollOn")))
