--id:1795367364964
local SAB = getgenv().SAB
local RunS = game:GetService("RunService")
local out = {}
local function measure(label, secs)
    local dts, adds = {}, 0
    local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
    local c2 = workspace.DescendantAdded:Connect(function() adds = adds + 1 end)
    task.wait(secs) c1:Disconnect() c2:Disconnect()
    table.sort(dts) local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
    out[#out + 1] = ("%s: fps %.1f | p95 %.0f ms | max %.0f ms | >100ms %d | added %d"):format(label, #dts / sum, dts[math.floor(#dts*0.95)]*1000, dts[#dts]*1000, big, adds)
end
-- how often stacks rescale
local sc = 0
local cs = {}
for _, pl in ipairs(workspace.Plots:GetChildren()) do cs[#cs + 1] = pl:GetAttributeChangedSignal("StackBandScale"):Connect(function() sc = sc + 1 end) end
measure("before", 30)
for _, c in ipairs(cs) do c:Disconnect() end
out[#out + 1] = "StackBandScale changes in 30 s: " .. sc
getgenv().QP = getgenv().QP or {}
local n = 0
local function off(sig, pat)
    local ok, list = pcall(getconnections, sig)
    for _, c in ipairs(ok and list or {}) do
        local src = "" pcall(function() src = debug.info(c.Function, "s") end)
        if type(src) == "string" and src:find(pat, 1, true) then if pcall(function() c:Disable() end) then table.insert(getgenv().QP, c) n = n + 1 end end
    end
end
for _, pl in ipairs(workspace.Plots:GetChildren()) do
    if pl ~= SAB.S.plot then
        off(pl:GetAttributeChangedSignal("StackBandScale"), "ToppingCullHandler")
        local ws, ss = pl:FindFirstChild("WaxStations"), pl:FindFirstChild("SquishyStack")
        if ws then off(ws.DescendantAdded, "LocalToppingsHandler") end
        if ss then off(ss.ChildAdded, "LocalToppingsHandler") end
    end
end
out[#out + 1] = "connections off: " .. n
getgenv().BOARDS = {}
for _, nm in ipairs({ "Leaderboards", "ClanBoard" }) do local f = workspace:FindFirstChild(nm) if f then getgenv().BOARDS[f] = workspace f.Parent = nil end end
task.wait(1)
measure("after", 30)
print(table.concat(out, "\n"))
