--id:1795072205950
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hrp = LP.Character.HumanoidRootPart
local R = game.ReplicatedStorage.Remotes.ClanRequest
local list = SAB.HX.list()
print("helpable", #list)
-- what is drawn over my head (made by whom?)
for _, d in ipairs(LP.Character:GetDescendants()) do if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then print("over-head gui", d:GetFullName(), d.ClassName) end end
print("humanoid name display", LP.Character.Humanoid.DisplayDistanceType, LP.Character.Humanoid.NameDisplayDistance)
while SAB.S.busy do task.wait(0.1) end
SAB.S.busy = true
local home = hrp.CFrame
local hb
local function hold(cf) hrp.CFrame = cf hrp.AssemblyLinearVelocity = Vector3.zero end
for i = 1, math.min(3, #list) do
  local w = list[i]
  local ph, piv = w.part, w.st:GetPivot().Position
  local mid = (ph.Position + piv) / 2
  local depth = ({ 9, 12, 14 })[i]
  local target = CFrame.new(mid.X, ph.Position.Y - depth, mid.Z)
  if hb then hb:Disconnect() end
  hb = game:GetService("RunService").Heartbeat:Connect(function() hold(target) end)
  task.wait(0.4)
  local d1, d2 = (hrp.Position - ph.Position).Magnitude, (hrp.Position - piv).Magnitude
  local ok, r = pcall(function() return R:InvokeServer("help", w.st:GetAttribute("PourOwner"), tonumber(w.st.Name)) end)
  print(("depth %d under: dist placeholder %.1f pivot %.1f -> %s %s"):format(depth, d1, d2, tostring(ok), B.ser(r, 1):gsub("\n", " ")))
  task.wait(1.7)
end
if hb then hb:Disconnect() end
hrp.CFrame = home
hrp.AssemblyLinearVelocity = Vector3.zero
SAB.S.busy = false
