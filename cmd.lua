--id:1796521175887
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/d79937adc9f7a06770d62d1685548836ef963757/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
