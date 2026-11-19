--id:1795072641484
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 140200 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 140200 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(8)
local SAB = getgenv().SAB
local CFG, PF, LP = SAB.CFG, SAB.PF, game.Players.LocalPlayer
print("running", SAB.S.running, "Campfire", CFG.Campfire, "Help", CFG.Help, "camp:", SAB.CF.msg)
local hrp = LP.Character.HumanoidRootPart
local y0 = hrp.Position.Y
local n0 = #SAB.logAll
CFG.Ghost = true
local samples = {}
for i = 1, 30 do
  task.wait(2)
  samples[#samples+1] = ("%s y=%.1f hold=%s busy=%s"):format(os.date("%M:%S"), hrp.Position.Y, tostring(PF.hold ~= nil), SAB.S.busyText)
end
print("start y", y0)
print(table.concat(samples, "\n"))
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
print("health", LP.Character.Humanoid.Health, "HX", SAB.HX.msg)
CFG.Ghost = false
task.wait(1.5)
SAB.PF.unpin()
print("ghost off, y", hrp.Position.Y)
