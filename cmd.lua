--id:1795358207935
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 162952 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 162952 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(12)
local SAB = getgenv().SAB
print("running", SAB.S.running, "| config", SAB.S.config, "| autoload", SAB.S.autoload, "| reason", SAB.S.reason)
local t1 = os.clock()
while os.clock() - t1 < 300 do task.wait(5) end
local cr = {} for _, l in ipairs(SAB.logAll) do if l:lower():find("crate") then cr[#cr + 1] = l end end
print("crate log:") for i = math.max(1, #cr - 12), #cr do print(" ", cr[i]) end
print("now:", SAB.S.reason, "| summonFails", SAB.CRATE.summonFails, "waiting", SAB.CRATE.waiting)
