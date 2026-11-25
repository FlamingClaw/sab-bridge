--id:1795644583522
--to:PINKYSAYSG,Lightning_God121
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function()
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua?t=" .. tick()))() end)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/altboot.lua?t=" .. tick()))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 100 do task.wait(1) end
print(B.me, G.SAB_ALT_BOOT and "reloaded from dev + settings" or "timeout", "running", G.SAB and G.SAB.S.running)
