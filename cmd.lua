--id:1797104205087
--to:trashgame6o9
local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local hrp = LP.Character.HumanoidRootPart
local ex = {} for _, d in ipairs(workspace.ChristmasWorkshop:GetDescendants()) do if d:IsA("ProximityPrompt") then ex[#ex+1] = d.Name .. "/" .. d.ActionText .. "/" .. d.ObjectText end end
print(B.me, "InWorkshop", tostring(LP:GetAttribute("InWorkshop")), "pos", tostring(hrp.Position), "running", tostring(SAB.S.running), "prompts in workshop:", table.concat(ex, ", "))
