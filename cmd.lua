--id:1797134631748
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local before = LP:GetAttribute("CampfireBoost")
local ok, a, b = pcall(function() return RS.Remotes.IslandTravel:InvokeServer("fire", 1) end)
task.wait(3)
local hrp = LP.Character.HumanoidRootPart
-- sit on a free island-1 seat
local seats = workspace:FindFirstChild("NightSeats")
local sat = false
if seats then
  for _, s in ipairs(seats:GetDescendants()) do
    if s:IsA("Seat") and not s.Occupant then
      local hum = LP.Character:FindFirstChildOfClass("Humanoid")
      hrp.CFrame = s.CFrame + Vector3.new(0, 2, 0) task.wait(0.3)
      pcall(function() s:Sit(hum) end) sat = true break
    end
  end
end
task.wait(6)
print(B.me, "travel", ok, tostring(a), tostring(b), "pos", math.floor(hrp.Position.X), math.floor(hrp.Position.Z), "sat", sat, "boost", before, "->", tostring(LP:GetAttribute("CampfireBoost")), "night", tostring(LP:GetAttribute("NightMode")), "island attr", tostring(LP:GetAttribute("Island")))
