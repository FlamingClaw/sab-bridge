--id:1797104129686
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService") local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local hrp = LP.Character.HumanoidRootPart
local back = hrp.CFrame
local doors = {}
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Name == "EnterPrompt" then doors[#doors+1] = d end end
local best, bd
for _, p in ipairs(doors) do local pp = p.Parent local pos = pp:IsA("Attachment") and pp.WorldPosition or pp.Position local dd = (pos - hrp.Position).Magnitude if not bd or dd < bd then best, bd = p, dd end end
SAB.S.running = false
local log = {}
if false and best then
  local pp = best.Parent local pos = pp:IsA("Attachment") and pp.WorldPosition or pp.Position
  hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 4)) task.wait(0.6)
  pcall(fireproximityprompt, best)
  task.wait(3)
  log[#log+1] = "after door: " .. tostring(hrp.Position)
end
local function tryWrap(tag)
  local ok, v = pcall(function() return RS.Remotes.WrappingAction:InvokeServer("wrap", { name = "BlueberryPieButter", amount = 25 }) end)
  log[#log+1] = tag .. ": " .. (ok and HS:JSONEncode(v) or tostring(v)):gsub('"rows":%b[]', '"rows":[..]'):sub(1, 250)
  return ok and type(v) == "table" and v.ok
end
pcall(function() LP:RequestStreamAroundAsync(Vector3.new(-50, 305, 4200)) end)
hrp.CFrame = CFrame.new(-50, 310, 4200) task.wait(2)
local Sp = workspace.ChristmasWorkshop:FindFirstChild("Spots")
local sk = {} for _, c in ipairs(Sp and Sp:GetChildren() or {}) do sk[#sk+1] = c.Name .. "@" .. tostring(c:IsA("BasePart") and c.Position) end
log[#log+1] = "spots: " .. table.concat(sk, ", ")
local C = Sp and Sp:FindFirstChild("Conveyor")
log[#log+1] = "conveyor " .. tostring(C and C.Position)
if C then
  pcall(function() LP:RequestStreamAroundAsync(C.Position) end)
  hrp.CFrame = CFrame.new(C.Position + Vector3.new(0, 4, 0)) task.wait(2)
  tryWrap("at conveyor")
end
task.wait(0.5)
hrp.CFrame = back
SAB.S.running = true
print(B.me, "doors", #doors, "\n" .. table.concat(log, "\n"), "\nSnowflakes", LP:GetAttribute("Snowflakes"))
