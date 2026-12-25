--id:1798207165388
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,Trashgame6o9o
getgenv().SAB_TEAM_FASTPULL=nil
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/b0ee4364a32ac4d7bf6960f67b7acd6234a233f8/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
