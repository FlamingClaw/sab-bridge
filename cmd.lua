--id:1795365741925
local B = ...
local RunS = game:GetService("RunService")
local by, dts = {}, {}
local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
local c = workspace.DescendantAdded:Connect(function(d)
    local path, p = {}, d
    while p and p.Parent and p.Parent ~= workspace do table.insert(path, 1, p.Parent.Name) p = p.Parent end
    local k = table.concat(path, "/", 1, math.min(#path, 3))
    by[k] = (by[k] or 0) + 1
end)
local rem = 0
local c3 = workspace.DescendantRemoving:Connect(function() rem = rem + 1 end)
task.wait(12)
c:Disconnect() c1:Disconnect() c3:Disconnect()
table.sort(dts)
local sum = 0 for _, d in ipairs(dts) do sum = sum + d end
local out = { ("fps %.1f median %.0f p95 %.0f max %.0f | removed %d"):format(#dts / sum, dts[math.floor(#dts/2)]*1000, dts[math.floor(#dts*0.95)]*1000, dts[#dts]*1000, rem) }
local A = {} for k, n in pairs(by) do A[#A + 1] = ("%5d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
for i = 1, math.min(20, #A) do out[#out + 1] = A[i] end
local st = game:GetService("Stats")
pcall(function() out[#out + 1] = ("instances %d | primitives %d | moving %d | contacts %d"):format(st.InstanceCount, st.PrimitivesCount, st.MovingPrimitivesCount, st.ContactsCount) end)
pcall(function() out[#out + 1] = ("render cpu %.1f ms | gpu %.1f ms | heartbeat %.1f ms | physics %.1f ms"):format(st.RenderCPUFrameTime, st.RenderGPUFrameTime, st.HeartbeatTimeMs, st.PhysicsStepTimeMs) end)
pcall(function() out[#out + 1] = ("scripts: %s"):format(tostring(st:FindFirstChild("PerformanceStats"))) end)
print(table.concat(out, "\n"))
