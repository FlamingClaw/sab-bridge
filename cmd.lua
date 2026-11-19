--id:1795073272234
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hrp = LP.Character.HumanoidRootPart
print("now", hrp.Position, "hold", SAB.PF.hold and SAB.PF.hold.Position, "surface", SAB.PF.surface and SAB.PF.surface.Position)
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances = { LP.Character }
local sf = SAB.PF.surface and SAB.PF.surface.Position or hrp.Position
local r = workspace:Raycast(sf + Vector3.new(0, 2, 0), Vector3.new(0, -200, 0), rp)
print("under the surface spot:", r and r.Instance:GetFullName(), r and r.Position)
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
print("my plot pivot", plot:GetPivot().Position)
