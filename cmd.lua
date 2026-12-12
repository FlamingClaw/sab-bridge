--id:1797103571050
--to:all
getgenv().SAB_GOAL_ID = (getgenv().SAB_GOAL_ID or 0) + 100
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/e1339d4/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
