--id:1797125905733
--to:all
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local f = 0 local c = game:GetService("RunService").Heartbeat:Connect(function() f = f + 1 end) task.wait(3) c:Disconnect()
print(B.me, "fps", math.floor(f / 3), "cap", SAB.CFG.FpsCap, "calls sent", T.calls.sent, "helpAll", T.calls.helpedAll, "single", T.calls.single, "|", T.calls.msg, "| held passes", T.hu.passed, "bought", T.hu.bought, "mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
