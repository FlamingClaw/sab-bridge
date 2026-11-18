--id:1794962103384
local B = ...
loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))()
task.wait(4)
local SAB = getgenv().SAB
print("version line:", SAB.U.log.Text:match("v%d+ loaded"), "running", SAB.S.running, "config", SAB.S.config)
SAB.U.tabPet.MouseButton1Click:Fire()
task.wait(1)
local n = 0 for _ in pairs(SAB.PX.rows or {}) do n = n + 1 end
print("PETS tab rows:", n, "built", SAB.PX.built)
print("pets info:", SAB.U.pInfo and SAB.U.pInfo.Text)
SAB.U.tabTeam.MouseButton1Click:Fire()
task.wait(1.5)
print("TEAMS built:", SAB.TM.built)
print("teams info:", SAB.U.tmInfo.Text)
print("waxes:\n" .. SAB.U.tmList.Text)
SAB.U.tabFarm.MouseButton1Click:Fire()
print("log:\n" .. SAB.U.log.Text)
