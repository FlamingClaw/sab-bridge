--id:1797104172157
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService") local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local hrp = LP.Character.HumanoidRootPart
local back = hrp.CFrame
local log = {}
local ev = {}
local con = RS.Remotes.WorkshopTravel.OnClientEvent:Connect(function(a, b) ev[#ev+1] = tostring(a) .. "/" .. tostring(b) end)
SAB.S.running = false
if SAB.PF and SAB.PF.hold then pcall(SAB.PF.unpin, true) end
local hum = LP.Character:FindFirstChildOfClass("Humanoid") if hum and hum.Sit then hum.Sit = false hum.Jump = true task.wait(0.3) end
local door
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Name == "EnterPrompt" then door = d end end
local pp = door.Parent local pos = pp:IsA("Attachment") and pp.WorldPosition or pp.Position
log[#log+1] = "door " .. door:GetFullName() .. " at " .. tostring(pos) .. " maxDist " .. door.MaxActivationDistance .. " hold " .. door.HoldDuration
hrp.CFrame = CFrame.new(pos + (hrp.Position - pos).Unit * 3) task.wait(0.8)
log[#log+1] = "near door, dist " .. math.floor((hrp.Position - pos).Magnitude)
pcall(fireproximityprompt, door)
task.wait(5)
log[#log+1] = "events: " .. table.concat(ev, ",") .. " pos " .. tostring(hrp.Position) .. " attrs " .. tostring(LP:GetAttribute("InWorkshop")) .. "/" .. tostring(LP:GetAttribute("Workshop"))
local C = workspace.ChristmasWorkshop:FindFirstChild("Spots") and workspace.ChristmasWorkshop.Spots:FindFirstChild("Conveyor")
if C then hrp.CFrame = CFrame.new(C.Position + Vector3.new(4, 3, 0)) task.wait(1.5) end
local ok, v = pcall(function() return RS.Remotes.WrappingAction:InvokeServer("wrap", { name = "BlueberryPieButter", amount = 25 }) end)
log[#log+1] = "wrap: " .. (ok and HS:JSONEncode(v) or tostring(v)):gsub('"rows":%b[]', '"rows":[..]'):sub(1, 250)
con:Disconnect()
print(B.me, "\n" .. table.concat(log, "\n"), "\nSnowflakes", LP:GetAttribute("Snowflakes"))
task.wait(1)
SAB.S.running = true
