--id:1796502223547
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/fb0db519ec4a8ff2d7cd886a743ca2d76bed0ff6/team.lua"))() end)
local T = getgenv().SAB_TEAM
if B.me == "o_oFlame3" then T.pet.auto = false end
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
