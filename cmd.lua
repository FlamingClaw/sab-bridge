--id:1796491484074
--to:o_oFlame3
local G = getgenv()
G.SAB_ALT_BOOT = nil
local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/85d1e9efaa64fc3fbe6990c57ca1bb2a58564368/"
task.spawn(function()
  pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "boot", G.SAB_ALT_BOOT and "ok" or "TIMEOUT", "| team v" .. tostring(T and T.version), "| running", tostring(SAB and SAB.S.running))
