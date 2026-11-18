--id:1794963139795
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat
  src = game:HttpGet(url .. "?t=" .. tick())
  if #src == 112462 then break end
  task.wait(20)
until os.clock() - t0 > 420
print("served size", #src, "after", math.floor(os.clock() - t0), "s")
if #src ~= 112462 then print("still the old copy") return end
loadstring(src)()
task.wait(5)
local SAB = getgenv().SAB
print("running", SAB.S.running, "config", SAB.S.config, "PF", SAB.PF ~= nil, "dump button gone", SAB.U.dumpB == nil, "lite button", SAB.U.pfLite ~= nil)
print(SAB.U.log.Text)
