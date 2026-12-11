--id:1796980228366
--to:all
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/78118cd/team.lua"))() end)
local OLD = getgenv().SAB_TEAM if OLD and OLD.tr and OLD.tr.paused and getgenv().SAB then getgenv().SAB.S.running = true end
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
