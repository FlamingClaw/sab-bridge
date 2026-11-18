--id:1794962234676
local B = ...
loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))()
task.wait(5)
local SAB = getgenv().SAB
print("running", SAB.S.running, "config", SAB.S.config, "has DUMP button:", SAB.U.dumpB ~= nil, "size check", #game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))
print(SAB.U.reason.Text)
print(SAB.U.log.Text)
