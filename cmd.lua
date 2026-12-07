--id:1796665709230
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/36b0acedffcbe20f46ab3027ffa4aa6331af99c2/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
