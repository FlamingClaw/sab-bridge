--id:1796502659706
--to:FlamedYou2
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local r = game.ReplicatedStorage.Remotes.AutoRollAction
local lp, w = SAB.QX.lever()
SAB.S.running = false
pcall(function() if LP.Character.Humanoid.Sit then LP.Character.Humanoid.Sit = false LP.Character.Humanoid.Jump = true end end)
task.wait(0.5)
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if hrp and w then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
task.wait(1)
r:FireServer("Toggle", true)
task.wait(2)
local on1 = LP:GetAttribute("AutoRollOn")
SAB.S.running = true
print(B.me, "lever", tostring(lp ~= nil), "| AutoRollOn after Toggle near the lever:", tostring(on1), "| paused", tostring(LP:GetAttribute("AutoRollPaused")), "| AutoRollFree", tostring(LP:GetAttribute("AutoRollFree")), "| RS FreeAutoRoll", tostring(game.ReplicatedStorage:GetAttribute("FreeAutoRoll")))
