--id:1795164049144
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local hrp = LP.Character.HumanoidRootPart
local cp = plot.Collector.CollectorPart
print("money before", LP.leaderstats.Money.Value, "collector money gui", cp.MoneyGui:FindFirstChildWhichIsA("TextLabel", true) and cp.MoneyGui:FindFirstChildWhichIsA("TextLabel", true).Text)
hrp.CFrame = CFrame.new(cp.Position + Vector3.new(0, 3, 0))
task.wait(1.5)
hrp.CFrame = CFrame.new(cp.Position + Vector3.new(0, 3, 8))
task.wait(1.5)
print("money after", LP.leaderstats.Money.Value, "| InTutorial", LP:GetAttribute("InTutorial"), "step", LP:GetAttribute("TutorialStep"))
local st = game.ReplicatedStorage.Remotes.ThanksgivingAction:InvokeServer("state")
for _, q in ipairs(st.quests) do print(q.id, q.progress .. "/" .. q.goal, q.done and "DONE" or "", q.claimed and "claimed" or "") end
print("points", st.points, "rank", st.rank)
