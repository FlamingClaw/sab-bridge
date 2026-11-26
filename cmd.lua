--id:1795688599682
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function()
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/f438e7c35395539798dadc99967c9493af74e989/SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/f438e7c35395539798dadc99967c9493af74e989/altboot.lua"))() end)
  task.wait(2)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/f438e7c35395539798dadc99967c9493af74e989/team.lua"))() end)
end)
local t0 = os.clock()
while not (G.SAB_ALT_BOOT and G.SAB_TEAM and G.SAB_TEAM.version >= 10) and os.clock() - t0 < 120 do task.wait(1) end
local pa = pcall(function() return game:GetService("CoreGui").PurchasePromptApp.Enabled end) and game:GetService("CoreGui").PurchasePromptApp.Enabled
print(B.me, G.SAB_ALT_BOOT and "deployed" or "TIMEOUT", "| team v" .. tostring(G.SAB_TEAM and G.SAB_TEAM.version), "| purchase window shown:", pa)
