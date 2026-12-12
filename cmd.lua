--id:1797104519098
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/e1dc084/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
