--id:1795073354289
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 145207 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 145207 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(10)
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hrp = LP.Character.HumanoidRootPart
print("Ghost", SAB.CFG.Ghost, "Quests", SAB.CFG.Quests, "Campfire", SAB.CFG.Campfire, "Help", SAB.CFG.Help)
local n0 = #SAB.logAll
local ys = {}
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances = { LP.Character }
for i = 1, 30 do
  task.wait(2)
  local up = workspace:Raycast(hrp.Position, Vector3.new(0, 40, 0), rp)
  ys[#ys+1] = ("%.0f%s%s"):format(hrp.Position.Y, SAB.PF.hold and "" or "^", up and "" or "(open sky!)")
end
print("y every 2 s (^ = up for a job):", table.concat(ys, " "))
print("home spot", SAB.PF.home() and SAB.PF.home().Position, "pad", SAB.S.plot.RolledSquishyPlaceHolder.Position)
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
print("health", LP.Character.Humanoid.Health)
