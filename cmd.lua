--id:1795163992425
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local hrp = LP.Character.HumanoidRootPart
local ev = {}
local c1 = LP.AttributeChanged:Connect(function(a) ev[#ev+1] = ("%.1f %s=%s"):format(os.clock() % 1000, a, tostring(LP:GetAttribute(a)):sub(1, 80)) end)
local rolled = plot:FindFirstChild("RolledSquishy")
local c2 = rolled and rolled.ChildAdded:Connect(function(c) ev[#ev+1] = ("%.1f ROLLED %s"):format(os.clock() % 1000, c.Name) end)
local p = plot.Lever.Wheel.ProximityPrompt
print("lever prompt hold", p.HoldDuration, "dist", p.MaxActivationDistance, "requiresLOS", p.RequiresLineOfSight)
hrp.CFrame = CFrame.new(plot.Lever.Wheel.Position + Vector3.new(0, 2, 5), plot.Lever.Wheel.Position)
task.wait(0.6)
print("AtOwnLever", LP:GetAttribute("AtOwnLever"))
fireproximityprompt(p)
task.wait(4)
c1:Disconnect() if c2 then c2:Disconnect() end
print(table.concat(ev, "\n"))
local m = rolled and rolled:FindFirstChildWhichIsA("Model")
print("on pad:", m and m.Name, "| step", LP:GetAttribute("TutorialStep"), "| buy prompt", plot.RolledSquishyPlaceHolder.BuyPromptAttachment.BuyPrompt.Enabled)
