--id:1795643899850
--to:all
task.spawn(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/altboot.lua?t=" .. tick()))() end)
local t0 = os.clock()
while not getgenv().SAB_ALT_BOOT and os.clock() - t0 < 100 do task.wait(1) end
print(B.me, getgenv().SAB_ALT_BOOT and "booted" or "boot timeout", "CHURN", getgenv().SAB and getgenv().SAB.S.running)
