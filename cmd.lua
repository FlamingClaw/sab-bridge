--id:1795366073314
local out = {}
pcall(function() out[#out + 1] = "getfpscap " .. tostring(getfpscap()) end)
pcall(function() out[#out + 1] = "UserGameSettings.FramerateCap " .. tostring(UserSettings().GameSettings.FramerateCap) end)
pcall(function() out[#out + 1] = "SAB FpsCap " .. tostring(getgenv().SAB.CFG.FpsCap) end)
local RunS = game:GetService("RunService")
local function fps(secs) local n, t = 0, 0 local c = RunS.Heartbeat:Connect(function(dt) n = n + 1 t = t + dt end) task.wait(secs) c:Disconnect() return n / t end
out[#out + 1] = ("now %.1f fps"):format(fps(3))
pcall(setfpscap, 60)
task.wait(0.5)
out[#out + 1] = ("after setfpscap(60): %.1f fps, cap %s"):format(fps(4), tostring(pcall(getfpscap) and getfpscap()))
print(table.concat(out, "\n"))
