--id:1795722297322
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/737d81a421838415029cd7dbba214ee9b1470970/"
task.spawn(function()
  pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end) -- (kills the running CHURN, starts the new one)
  pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "boot", G.SAB_ALT_BOOT and "ok" or "TIMEOUT", "| team v" .. tostring(T and T.version), "| sellOn", tostring(T.sellOn), "| running", tostring(SAB.S.running), "| CHURN", tostring((SAB.U and SAB.U.title and "") or ""), getgenv().SAB and "loaded" or "")
local ok, v = pcall(function() return game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/737d81a421838415029cd7dbba214ee9b1470970/SAB_Farm.lua"):match('VERSION="?(v%d+)') end)
print(B.me, "release file says", tostring(v))
