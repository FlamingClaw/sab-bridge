--id:1795359138477
local SAB = getgenv().SAB
local plot = SAB.S.plot
for _, d in ipairs(plot:GetDescendants()) do if d.Name == "RolledSquishyPlaceHolder" or d.Name == "BuyPrompt" or d.Name == "BuyPromptAttachment" then print(d:GetFullName(), d.ClassName, d:IsA("ProximityPrompt") and d.Enabled or "") end end
local rs = plot:FindFirstChild("RolledSquishy") for _, c in ipairs(rs:GetChildren()) do print("rolled:", c.Name, c.ClassName) end
print("AR on", SAB.AR.isOn(), "| AutoRollOn", game.Players.LocalPlayer:GetAttribute("AutoRollOn"), "| rules", game.Players.LocalPlayer:GetAttribute("AutoRollRules"))
print("busy", SAB.S.busy, SAB.S.busyText, "| running", SAB.S.running, "| held", tostring((select(1, pcall(function() return game.Players.LocalPlayer:GetAttribute("SquishyEquipped") end)))))
for i = math.max(1, #SAB.logAll - 12), #SAB.logAll do print(SAB.logAll[i]) end
