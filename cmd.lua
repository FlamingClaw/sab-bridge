--id:1795366354316
local SAB = getgenv().SAB
print("farm", SAB and SAB.S.alive, SAB and SAB.S.running, SAB and SAB.S.config)
local RunS = game:GetService("RunService")
local n, t = 0, 0 local c = RunS.Heartbeat:Connect(function(dt) n = n + 1 t = t + dt end) task.wait(5) c:Disconnect()
print(("fps %.1f"):format(n / t))
