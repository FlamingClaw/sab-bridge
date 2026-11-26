--id:1795680507177
--to:Trashgame6o9o,trashgame6o9
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/altboot.lua?t=" .. tick()))() end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 110 do task.wait(1) end
task.wait(5)
local T = G.SAB_TEAM
print(B.me, G.SAB_ALT_BOOT and "booted" or "TIMEOUT", "ref", tostring(G.SAB_ALT_REF):sub(1, 8), "| CHURN", G.SAB and G.SAB.S.running, "| team", T and ("v" .. T.version .. " " .. T.role .. ": " .. tostring(T.mode)))
