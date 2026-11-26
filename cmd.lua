--id:1795680217153
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function()
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/b4550c3aa9794aa5852c2fd21c6398bbea8cba73/SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/b4550c3aa9794aa5852c2fd21c6398bbea8cba73/altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 100 do task.wait(1) end
task.wait(6)
local T = G.SAB_TEAM
print(B.me, G.SAB_ALT_BOOT and "deployed" or "timeout", "ref", tostring(G.SAB_ALT_REF):sub(1, 8), "| CHURN alt tab", G.SAB and G.SAB.U and G.SAB.U.alt ~= nil, "| team v" .. tostring(T and T.version), T and T.ui.built and "tab drawn" or "tab not drawn", "| mode", T and T.mode)
