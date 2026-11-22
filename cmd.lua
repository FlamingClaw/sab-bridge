--id:1795366965564
local RunS = game:GetService("RunService")
local dts, adds = {}, 0
local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
local c2 = workspace.DescendantAdded:Connect(function() adds = adds + 1 end)
task.wait(30) c1:Disconnect() c2:Disconnect()
table.sort(dts) local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
print(("30 s: avg fps %.1f | median %.0f ms | p95 %.0f ms | max %.0f ms | frames >100ms %d | parts added %d"):format(#dts / sum, dts[math.floor(#dts/2)]*1000, dts[math.floor(#dts*0.95)]*1000, dts[#dts]*1000, big, adds))
local SAB = getgenv().SAB
for i = math.max(1, #SAB.logAll - 6), #SAB.logAll do print(SAB.logAll[i]) end
