--id:1795366174751
local RunS = game:GetService("RunService")
local SAB = getgenv().SAB
local out = {}
local function fps(secs) local n, t = 0, 0 local c = RunS.Heartbeat:Connect(function(dt) n = n + 1 t = t + dt end) task.wait(secs) c:Disconnect() return n / t end
local function cost()
    local p = Instance.new("Part")
    local t0 = os.clock() for i = 1, 20000 do p:GetAttribute("x") end
    local t1 = os.clock() for i = 1, 20000 do p.Transparency = 0.5 end
    local t2 = os.clock()
    p:Destroy()
    return ("namecall %.2f us, newindex %.2f us"):format((t1 - t0) / 20000 * 1e6, (t2 - t1) / 20000 * 1e6)
end
out[#out + 1] = ("with hooks: %.1f fps | %s"):format(fps(5), cost())
local mt = getrawmetatable(game)
local okN = pcall(restorefunction, mt.__newindex)
local okC = pcall(restorefunction, mt.__namecall)
out[#out + 1] = "restored newindex " .. tostring(okN) .. " namecall " .. tostring(okC) .. " hooked now: " .. tostring(isfunctionhooked(mt.__namecall)) .. "/" .. tostring(isfunctionhooked(mt.__newindex))
task.wait(0.5)
out[#out + 1] = ("no hooks: %.1f fps | %s"):format(fps(5), cost())
out[#out + 1] = ("no hooks again: %.1f fps"):format(fps(5))
print(table.concat(out, "\n"))
