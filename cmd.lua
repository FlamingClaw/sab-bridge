--id:1795367917782
local B = ...
local RunS = game:GetService("RunService")
local SAB = getgenv().SAB
local by, frameAdds, spikes = {}, 0, {}
local plotOf = function(d)
    local path, p = {}, d
    while p and p.Parent and p.Parent ~= workspace do table.insert(path, 1, p.Parent.Name) p = p.Parent end
    return table.concat(path, "/", 1, math.min(#path, 3))
end
local recent = {}
local c2 = workspace.DescendantAdded:Connect(function(d)
    frameAdds = frameAdds + 1
    local k = plotOf(d)
    by[k] = (by[k] or 0) + 1
    recent[k] = (recent[k] or 0) + 1
end)
local rem = 0
local c3 = workspace.DescendantRemoving:Connect(function() rem = rem + 1 end)
local dts = {}
local c1 = RunS.Heartbeat:Connect(function(dt)
    dts[#dts + 1] = dt
    if dt > 0.08 and #spikes < 25 then
        local top, tn = "-", 0
        for k, n in pairs(recent) do if n > tn then top, tn = k, n end end
        local c = game.Players.LocalPlayer.Character
        local pos = c and c:GetPivot().Position
        spikes[#spikes + 1] = ("%4.0f ms | adds last frame %d (most: %s %d) | at %s"):format(dt * 1000, frameAdds, top, tn, pos and ("%.0f,%.0f,%.0f"):format(pos.X, pos.Y, pos.Z) or "?")
    end
    frameAdds = 0
    recent = {}
end)
local track = {}
for i = 1, 60 do task.wait(1) local c = game.Players.LocalPlayer.Character local p = c and c:GetPivot().Position if p then track[#track + 1] = ("%.0f,%.0f"):format(p.X, p.Z) end end
c1:Disconnect() c2:Disconnect() c3:Disconnect()
table.sort(dts) local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
local out = { ("60 s: avg fps %.1f | median %.0f ms | p95 %.0f ms | max %.0f ms | >100ms %d | removed %d"):format(#dts / sum, dts[math.floor(#dts/2)]*1000, dts[math.floor(#dts*0.95)]*1000, dts[#dts]*1000, big, rem) }
out[#out + 1] = "path: " .. table.concat(track, " ")
out[#out + 1] = "== spikes" for _, s in ipairs(spikes) do out[#out + 1] = s end
local A = {} for k, n in pairs(by) do A[#A + 1] = ("%6d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
out[#out + 1] = "== added" for i = 1, math.min(25, #A) do out[#out + 1] = A[i] end
B.post("walk", table.concat(out, "\n"))
print(table.concat(out, "\n"))
