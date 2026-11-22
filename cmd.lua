--id:1795365642829
local B = ...
local out = {}
local function p(s) out[#out + 1] = s end
local RunS = game:GetService("RunService")
local SAB = getgenv().SAB
local function measure(label, secs)
    local dts, adds = {}, 0
    local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
    local c2 = workspace.DescendantAdded:Connect(function() adds = adds + 1 end)
    task.wait(secs)
    c1:Disconnect() c2:Disconnect()
    table.sort(dts)
    local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
    p(("%s: avg fps %.1f | median %.0f ms | p95 %.0f ms | p99 %.0f ms | max %.0f ms | >100ms: %d | added %d"):format(label, #dts / sum,
        dts[math.floor(#dts / 2)] * 1000, dts[math.floor(#dts * 0.95)] * 1000, dts[math.floor(#dts * 0.99)] * 1000, dts[#dts] * 1000, big, adds))
end
measure("now (fireworks off, culler frozen)", 20)
-- fairy lights: take every bulb and wire out
getgenv().FL_HELD = getgenv().FL_HELD or {}
local n = 0
for _, pl in ipairs(workspace.Plots:GetChildren()) do
    local fl = pl:FindFirstChild("SkinProps") and pl.SkinProps:FindFirstChild("FairyLights")
    for _, fold in ipairs(fl and fl:GetChildren() or {}) do
        for _, d in ipairs(fold:GetChildren()) do
            if d:IsA("BasePart") and (d.Name == "Bulb" or d.Name == "Wire") then getgenv().FL_HELD[d] = fold d.Parent = nil n = n + 1 end
        end
    end
end
p("fairy light parts held: " .. n)
-- boards
local m = 0
for _, nm in ipairs({ "Leaderboards", "ClanBoard" }) do
    local f = workspace:FindFirstChild(nm)
    for _, d in ipairs(f and f:GetDescendants() or {}) do if d:IsA("SurfaceGui") and d.Enabled then d.Enabled = false m = m + 1 end end
end
p("board guis off: " .. m)
measure("+ lights held, boards off", 20)
SAB.S.running = false
task.wait(2)
measure("farm paused", 20)
SAB.S.running = true
B.post("fix2", table.concat(out, "\n"))
print(table.concat(out, "\n"))
