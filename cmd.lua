--id:1795647708860
--to:o_oFlame3,FlamedYou2
local GIVER, TAKER = "o_oFlame3", "FlamedYou2"
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local SAB = getgenv().SAB
local S = SAB.S
local log = {}
local function p(...) local t = {} for i = 1, select("#", ...) do t[#t+1] = tostring((select(i, ...))) end log[#log+1] = string.format("%.1f ", os.clock() % 1000) .. table.concat(t, " ") print(log[#log]) end
S.running = false
task.wait(1.5)
if B.me == TAKER then
  local t0 = os.clock()
  p("taker holding before:", LP:GetAttribute("SquishyEquipped"))
  local last = LP:GetAttribute("SquishyEquipped")
  while os.clock() - t0 < 200 do
    local now = LP:GetAttribute("SquishyEquipped")
    if now ~= last then p("taker SquishyEquipped ->", now) last = now end
    task.wait(0.2)
  end
  p("taker holding after:", LP:GetAttribute("SquishyEquipped"))
  S.running = true
  return
end
-- giver
local hrp = LP.Character.HumanoidRootPart
local plot = S.plot
local h = plot:FindFirstChild("RolledSquishyPlaceHolder")
local function bp() local a = h and h:FindFirstChild("BuyPromptAttachment") return (a and a:FindFirstChild("BuyPrompt")) or (h and h:FindFirstChild("BuyPrompt", true)) end
p("giver holding before:", LP:GetAttribute("SquishyEquipped"))
if not LP:GetAttribute("SquishyEquipped") then
  pcall(function() game:GetService("ReplicatedStorage").Remotes.LeaveSeat:FireServer() end)
  local hum = LP.Character:FindFirstChildOfClass("Humanoid") if hum then hum.Sit = false hum.Jump = true end
  local t0 = os.clock()
  local function padName() local m = plot:FindFirstChild("RolledSquishy") local c = m and m:GetChildren()[1] return c and c.Name end
  repeat task.wait(0.5) until padName() == "SushiButter" or os.clock() - t0 > 170
  p("pad:", padName(), "after", math.floor(os.clock() - t0), "s")
  local b = bp()
  if padName() == "SushiButter" and b and b.Enabled then
    local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
    hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) task.wait(0.6)
    fireproximityprompt(b)
    local t1 = os.clock()
    repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t1 > 5
  end
end
local held = LP:GetAttribute("SquishyEquipped")
p("giver holding:", held)
if not held then p("nothing in hand - stop") S.running = true return end
local tk = Players:FindFirstChild(TAKER)
local thrp = tk and tk.Character and tk.Character:FindFirstChild("HumanoidRootPart")
hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, -3) task.wait(1)
local gp = thrp:FindFirstChild("GivePrompt")
p("GivePrompt", gp ~= nil, gp and gp.Enabled, gp and gp.ObjectText, "dist", math.floor((hrp.Position - thrp.Position).Magnitude))
if gp then fireproximityprompt(gp) else game:GetService("ReplicatedStorage").Remotes.GiveSquishy:FireServer(tk) end
task.wait(4)
p("giver holding after give:", LP:GetAttribute("SquishyEquipped"))
S.running = true
