--id:1795365842627
local RunS = game:GetService("RunService")
local SAB = getgenv().SAB
local out = {}
local function measure(label, secs)
    local dts = {}
    local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
    task.wait(secs)
    c1:Disconnect()
    table.sort(dts)
    local sum = 0 for _, d in ipairs(dts) do sum = sum + d end
    out[#out + 1] = ("%-28s fps %.1f median %.0f ms p95 %.0f ms"):format(label, #dts / sum, dts[math.floor(#dts / 2)] * 1000, dts[math.floor(#dts * 0.95)] * 1000)
end
measure("baseline", 6)
RunS:Set3dRenderingEnabled(false) task.wait(0.5)
measure("3D off", 6)
RunS:Set3dRenderingEnabled(true) task.wait(0.5)
local sg = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SABFarmGui")
sg.Enabled = false task.wait(0.5)
measure("farm window off", 6)
sg.Enabled = true
local mg = game.Players.LocalPlayer.PlayerGui:FindFirstChild("MainGui")
mg.Enabled = false task.wait(0.5)
measure("game MainGui off", 6)
mg.Enabled = true
-- undo my live test patches
local n = 0
for d, f in pairs(getgenv().FL_HELD or {}) do pcall(function() d.Parent = f end) n = n + 1 end
getgenv().FL_HELD = {}
if getgenv().TC_POLL and restorefunction then pcall(restorefunction, getgenv().TC_POLL) end
task.wait(2)
measure("test patches undone", 8)
print(table.concat(out, "\n"))
print("lights back", n, "pos", game.Players.LocalPlayer.Character:GetPivot().Position)
