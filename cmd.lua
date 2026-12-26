--id:1798284144418
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
pcall(writefile,"SAB/team_derbymax.txt","until=1798308000 by=user") getgenv().SAB_TEAM_DERBYWAX=nil
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/868f31bc4f33d346fc2ccb668aba45923f1ce28d/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
