--id:1798283443572
--to:FlamedYou2
pcall(writefile,"SAB/team_derbymax.txt","until=1798308000 by=user") getgenv().SAB_TEAM_DERBYWAX=nil
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/51529436f5e72e232e26fded2ce43b8142edf707/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
