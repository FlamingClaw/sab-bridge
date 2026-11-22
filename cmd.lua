--id:1795366370273
local RunS = game:GetService("RunService")
local out = {}
local function fps(secs) local n, t = 0, 0 local c = RunS.Heartbeat:Connect(function(dt) n = n + 1 t = t + dt end) task.wait(secs) c:Disconnect() return n / t end
out[#out + 1] = ("farm running: %.1f fps"):format(fps(5))
pcall(getgenv().SAB_KILL)
task.wait(1)
out[#out + 1] = ("farm killed: %.1f fps"):format(fps(6))
out[#out + 1] = ("farm killed (again): %.1f fps"):format(fps(6))
loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))()
task.wait(15)
out[#out + 1] = ("farm back: %.1f fps"):format(fps(6))
print(table.concat(out, "\n"))
