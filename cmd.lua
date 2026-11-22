--id:1795365975105
local RunS = game:GetService("RunService")
local out = {}
local function fps(secs)
    local n, t = 0, 0
    local c = RunS.Heartbeat:Connect(function(dt) n = n + 1 t = t + dt end)
    task.wait(secs) c:Disconnect()
    return n / t
end
local groups = {}
for _, nm in ipairs({ "RenderStepped", "Heartbeat", "Stepped", "PreRender", "PreSimulation" }) do
    for _, c in ipairs(getconnections(RunS[nm])) do
        local src = "?"
        if c.Function then pcall(function() src = debug.info(c.Function, "s") end) end
        if src ~= "?" and not src:find("DynamicThumbstick") and not src:find("StairsGate") and not src:find("%[string") then
            local k = nm .. " " .. src:gsub("^Players%.[^%.]+%.PlayerScripts%.", "")
            groups[k] = groups[k] or {}
            table.insert(groups[k], c)
        end
    end
end
out[#out + 1] = ("baseline %.1f fps"):format(fps(4))
for k, cs in pairs(groups) do
    for _, c in ipairs(cs) do pcall(function() c:Disable() end) end
    task.wait(0.3)
    local f = fps(3.5)
    for _, c in ipairs(cs) do pcall(function() c:Enable() end) end
    out[#out + 1] = ("%5.1f fps without %s (x%d)"):format(f, k, #cs)
end
out[#out + 1] = ("baseline again %.1f fps"):format(fps(4))
print(table.concat(out, "\n"))
