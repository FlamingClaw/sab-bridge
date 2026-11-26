--id:1795688236483
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function()
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/91612035e920e228730138b99b9cb5bed823e3a5/SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/91612035e920e228730138b99b9cb5bed823e3a5/altboot.lua"))() end)
  task.wait(2)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/91612035e920e228730138b99b9cb5bed823e3a5/team.lua"))() end)
end)
local t0 = os.clock()
while not (G.SAB_ALT_BOOT and G.SAB_TEAM and G.SAB_TEAM.version >= 9) and os.clock() - t0 < 120 do task.wait(1) end
local pa = pcall(function() return game:GetService("CoreGui").PurchasePromptApp.Enabled end) and game:GetService("CoreGui").PurchasePromptApp.Enabled
print(B.me, G.SAB_ALT_BOOT and "deployed" or "TIMEOUT", "| team v" .. tostring(G.SAB_TEAM and G.SAB_TEAM.version), "| purchase window shown:", pa)
