--id:1795986522943
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/e4e3c13620cc577760b1974cdbb45bd672dc4411/team.lua"))() end)
local T = getgenv().SAB_TEAM
if B.me == "o_oFlame3" then T.pet.auto = false end
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
