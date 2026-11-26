--id:1795688396935
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function()
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/b7a80cc28529b30446310f6f923cbf2340d42296/SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/b7a80cc28529b30446310f6f923cbf2340d42296/altboot.lua"))() end)
  task.wait(2)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/b7a80cc28529b30446310f6f923cbf2340d42296/team.lua"))() end)
end)
local t0 = os.clock()
while not (G.SAB_ALT_BOOT and G.SAB_TEAM and G.SAB_TEAM.version >= 9) and os.clock() - t0 < 120 do task.wait(1) end
local pa = pcall(function() return game:GetService("CoreGui").PurchasePromptApp.Enabled end) and game:GetService("CoreGui").PurchasePromptApp.Enabled
print(B.me, G.SAB_ALT_BOOT and "deployed" or "TIMEOUT", "| team v" .. tostring(G.SAB_TEAM and G.SAB_TEAM.version), "| purchase window shown:", pa)
