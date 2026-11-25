--id:1795641372306
--to:all
print("upgrading to bridge v3 in 3s")
task.delay(3, function()
  loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/bridge.lua?t=" .. tick()))()
end)
