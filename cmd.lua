--id:1796502773718
--to:FlamedYou2
local LP = game.Players.LocalPlayer
local p0 = LP:GetAttribute("AutoRollPaused")
if p0 then game.ReplicatedStorage.Remotes.AutoRollAction:FireServer("Back") end
task.wait(2)
print(B.me, "paused before", tostring(p0), "| after Back (from where it is):", tostring(LP:GetAttribute("AutoRollPaused")), "| on", tostring(LP:GetAttribute("AutoRollOn")), "| campfire", tostring(getgenv().SAB.CFG.Campfire))
