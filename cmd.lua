--id:1795720902570
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
G.SAB_TEAM_SELL_OFF = true -- dry run first
local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/319a75ce7c6fa9b4c813a9e38c1b86fd16817bad/"
task.spawn(function()
  pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end) -- (kills the running CHURN, starts the new one)
  pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "boot", G.SAB_ALT_BOOT and "ok" or "TIMEOUT", "| team v" .. tostring(T and T.version), "| sellOn", tostring(T.sellOn), "| running", tostring(SAB.S.running), "| stock flag in CHURN", tostring(SAB.FU.wantMore("Eagle", "", { pets = {} })))
