--id:1795033693614
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local PX = SAB.PX
local R = game.ReplicatedStorage.Remotes.ClanRequest
local hrp = LP.Character.HumanoidRootPart
local home = hrp.CFrame
while SAB.S.busy do task.wait(0.1) end
SAB.S.busy, SAB.S.busyText = true, "test: helping"
local function tryHelp(plotN, stN)
  local s = workspace.Plots[plotN].WaxStations[stN]
  local ph = s:FindFirstChild("SquishyPlaceHolder")
  print("placeholder class", ph.ClassName, ph:IsA("BasePart") and ph.Size or "")
  local pos = ph:IsA("BasePart") and ph.Position or ph:GetPivot().Position
  hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 6), pos)
  task.wait(0.35)
  local c0 = PX.money()
  local h0 = s:GetAttribute("Helpers")
  local tl = ph.TimerGui:FindFirstChildWhichIsA("TextLabel", true)
  local l0 = tl.Text
  local t0 = os.clock()
  local ok, r = pcall(function() return R:InvokeServer("help", s:GetAttribute("PourOwner"), tonumber(stN)) end)
  local dt = os.clock() - t0
  task.wait(1.2)
  print(("plot %s st %s: %s %s in %.2fs | helpers %s -> %s | timer %s -> %s | cash %s -> %s (+%s)"):format(plotN, stN, tostring(ok), B.ser(r, 1):gsub("\n", " "), dt,
    tostring(h0), tostring(s:GetAttribute("Helpers")), l0, tl.Text, tostring(c0), tostring(PX.money()), tostring((PX.money() or 0) - (c0 or 0))))
end
print("income/s", LP:GetAttribute("IncomePerSecond") or "?")
tryHelp("1", "11")
tryHelp("1", "3")
hrp.CFrame = home
SAB.S.busy, SAB.S.busyText = false, ""
