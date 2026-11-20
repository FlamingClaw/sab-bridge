--id:1795164071485
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local hrp = LP.Character.HumanoidRootPart
local A = game.ReplicatedStorage.Remotes.ThanksgivingAction
local asks = {}
local ca = game.ReplicatedStorage.Remotes.RollConfirmAsk.OnClientEvent:Connect(function(n, why) asks[#asks+1] = tostring(n) .. ":" .. tostring(why) end)
print("claim help1:", B.ser(A:InvokeServer("claimQuest", "help1"), 2):gsub("\n", " "))
local p = plot.Lever.Wheel.ProximityPrompt
hrp.CFrame = CFrame.new(plot.Lever.Wheel.Position + Vector3.new(0, 2, 5), plot.Lever.Wheel.Position)
task.wait(0.5)
local rolls = {}
local rolled = plot.RolledSquishy
for i = 1, 6 do
  fireproximityprompt(p)
  local t0 = os.clock()
  repeat task.wait(0.1) until os.clock() - t0 > 4 or (rolled:FindFirstChildWhichIsA("Model") and rolled:FindFirstChildWhichIsA("Model"):GetAttribute("__seen") == nil)
  local m = rolled:FindFirstChildWhichIsA("Model")
  if m then m:SetAttribute("__seen", true) end
  rolls[#rolls+1] = ("%s (%.1fs)"):format(m and m.Name or "none", os.clock() - t0)
end
ca:Disconnect()
print("rolls:", table.concat(rolls, ", "))
print("asks:", table.concat(asks, ", "))
local st = A:InvokeServer("state")
for _, q in ipairs(st.quests) do if q.kind == "pull" then print(q.id, q.progress .. "/" .. q.goal) end end
print("points", st.points, "rank", st.rank, "money", LP.leaderstats.Money.Value)
