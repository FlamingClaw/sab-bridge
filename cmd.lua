--id:1796526889728
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/a702e5ee49ddca70a09554b32c6e0a674981bc25/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
