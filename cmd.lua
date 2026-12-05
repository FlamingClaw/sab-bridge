--id:1796502572200
--to:FlamedYou2
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/8fca69c628eaf938b3105146b6b0d981611fa5e9/team.lua"))() end)
local T = getgenv().SAB_TEAM
if B.me == "o_oFlame3" then T.pet.auto = false end
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
