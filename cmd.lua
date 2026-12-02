--id:1796239700551
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/46f3c865af626fe5c1b20a46e40fd16acac927f4/team.lua"))() end)
local T = getgenv().SAB_TEAM
if B.me == "o_oFlame3" then T.pet.auto = false end
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
