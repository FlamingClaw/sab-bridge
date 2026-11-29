--id:1795977251436
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/737c2a4d42dd1b59b25da63697e4a44159010da0/team.lua"))() end)
local T = getgenv().SAB_TEAM
if B.me == "o_oFlame3" then T.pet.auto = false end
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
