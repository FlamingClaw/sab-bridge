--id:1795073190116
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hrp = LP.Character.HumanoidRootPart
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
if not SAB.CFG.Ghost then tap(SAB.U.ghostT) end
local n0 = #SAB.logAll
local ys = {}
for i = 1, 25 do task.wait(2) ys[#ys+1] = ("%.0f%s"):format(hrp.Position.Y, SAB.PF.hold and "" or "^") end
print("y every 2 s (^ = up for a job):", table.concat(ys, " "))
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
print("health", LP.Character.Humanoid.Health, "| ghost", SAB.CFG.Ghost)
SAB.U.cfgName.Text = "apple pie"
tap(SAB.U.cfgSave)
print("config:", SAB.U.cfgMsg.Text)
