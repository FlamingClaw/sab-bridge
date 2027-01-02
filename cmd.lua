--id:1798927054724
--to:trashgame6o9
local G = getgenv()
G.SAB_ALT_BOOT = nil
local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/c8d8fb7cad65a69c860f7aadc0ca190605ac2f17/"
task.spawn(function()
  pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "boot", G.SAB_ALT_BOOT and "ok" or "TIMEOUT", "| team v" .. tostring(T and T.version), "| running", tostring(SAB and SAB.S.running))
