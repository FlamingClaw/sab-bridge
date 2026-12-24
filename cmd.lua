--id:1798113700076
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
if getgenv().SAB_TEAM then print(B.me,"already loaded v"..tostring(getgenv().SAB_TEAM.version)) return end
task.spawn(function() local ok,e=pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/altboot.lua?t="..tick()))() end) getgenv().BOOT_ERR=ok and "ok" or tostring(e) end)
print(B.me,"boot started")
