--id:1795714354594
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/ad7421e154ded8536e2822fc615a14757bb8ef53/altboot.lua"))() end) end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 60 do task.wait(1) end
task.wait(25)
local SAB = G.SAB
local C, FU, PX = SAB.CFG, SAB.FU, SAB.PX
local plan = FU.dream()
local n = 0 for _ in pairs(plan or {}) do n = n + 1 end
print(B.me, "teams", C.TeamNormal, C.TeamFull, C.TeamGlaze, C.TeamWax, "| current", SAB.TM.current(), "| plan pets", n, "| buy:", PX.buyMsg, "| wish:", PX.wishMsg, "| fuse:", FU.fuseMsg, "| build:", FU.buildMsg)
local T = G.SAB_TEAM
local Cn = T and T.refreshClan()
print(B.me, "team v" .. tostring(T and T.version), "| guild:", Cn and Cn.inClan and Cn.name or "none", Cn and (Cn.done .. "/" .. Cn.n) or "", "| HelpGuild", tostring(C.HelpGuild), "| guard", tostring(G.SAB_NOROBUX and G.SAB_NOROBUX.n))
