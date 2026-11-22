--id:1795370236170
local RunS = game:GetService("RunService")
local function fps(secs) local n, t, mx = 0, 0, 0 local c = RunS.Heartbeat:Connect(function(dt) n = n + 1 t = t + dt mx = math.max(mx, dt) end) task.wait(secs) c:Disconnect() return n / t, mx end
local f, mx = fps(5)
print(("fps %.1f, worst frame %.0f ms"):format(f, mx * 1000))
local t0 = os.clock() local x = 0 for i = 1, 1e6 do x = x + i % 7 end
print(("cpu bench 1e6: %.1f ms"):format((os.clock() - t0) * 1000))
