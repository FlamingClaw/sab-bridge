--id:1795366750977
local B = ...
-- put back the fireworks from my earlier test so the farm saves the real ones
local ce = require(game:GetService("ReplicatedStorage").Packages.ClientEffects)
if getgenv().CE_OLD then ce.Fireworks.Play = getgenv().CE_OLD.f ce.Confetti.Play = getgenv().CE_OLD.c getgenv().CE_OLD = nil end
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 184308 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 184308 then print("old build still served", #src) return end
loadstring(src)()
task.wait(20)
local SAB = getgenv().SAB
print("alive", SAB.S.alive, "running", SAB.S.running, "lite", SAB.CFG.Lite, "uiErrs", SAB.S.uiErrs)
print("fireworks patched", SAB.PF.ceOld ~= nil, "culler frozen", SAB.PF.tc ~= nil and SAB.PF.tc.old ~= nil)
local n = 0 for _ in pairs(SAB.PF.lit) do n = n + 1 end local m = 0 for _ in pairs(SAB.PF.boardsOff) do m = m + 1 end
print("lights held", n, "boards off", m) local r = 0 for _ in pairs(SAB.PF.reel) do r = r + 1 end print("roll reel handlers off", r)
local RunS = game:GetService("RunService")
local dts, fw, adds = {}, 0, 0
local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
local c2 = workspace.DescendantAdded:Connect(function(d) adds = adds + 1 if d.Name == "FireworkEffect" then fw = fw + 1 end end)
task.wait(40) c1:Disconnect() c2:Disconnect()
table.sort(dts) local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
print(("avg fps %.1f | median %.0f ms | p95 %.0f ms | max %.0f ms | >100ms %d | added %d | fireworks %d"):format(#dts / sum, dts[math.floor(#dts/2)]*1000, dts[math.floor(#dts*0.95)]*1000, dts[#dts]*1000, big, adds, fw))
for i = math.max(1, #SAB.logAll - 12), #SAB.logAll do print(SAB.logAll[i]) end
