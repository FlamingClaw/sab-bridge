--id:1795359213141
local src = game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick())
print("size", #src)
local f, e = loadstring(src)
if not f then print("compile error", e) return end
local ok, err = pcall(f)
print("ran", ok, err)
task.wait(15)
local SAB = getgenv().SAB
print("alive", SAB.S.alive, "running", SAB.S.running, "| config", SAB.S.config, "| reason", SAB.S.reason)
for i = math.max(1, #SAB.logAll - 8), #SAB.logAll do print(SAB.logAll[i]) end
