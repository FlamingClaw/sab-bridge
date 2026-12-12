--id:1797115554329
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/9586d6c/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
