--id:1795717527658
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/7e5c28aae2d477a58293937d54f7eb48f39ea0f7/altboot.lua"))() end) end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 60 do task.wait(1) end
task.wait(25)
local SAB = G.SAB
local C, FU, PX = SAB.CFG, SAB.FU, SAB.PX
local plan = FU.dream()
local n = 0 for _ in pairs(plan or {}) do n = n + 1 end
print(B.me, "teams", C.TeamNormal, C.TeamFull, C.TeamGlaze, C.TeamWax, "| current", SAB.TM.current(), "| plan pets", n, "| buy:", PX.buyMsg, "| wish:", PX.wishMsg, "| fuse:", FU.fuseMsg, "| build:", FU.buildMsg)
local T = G.SAB_TEAM
local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
local pp = SI.PecanPieButter
print(B.me, "team v" .. tostring(T and T.version), "| SI PecanPie rarity:", pp and pp.rarity, "| CHURN isLimited:", tostring(SAB.IX.isLimited("PecanPieButter")), "limitedHere:", tostring(SAB.IX.limitedHere()),
  "| CHURN isTarget would:", tostring(SAB.IX.isLimited("PecanPieButter") and SAB.IX.limitedHere()), "| claimAltPecan", tostring(T.claimAltPecan), "| limNames", (function() local t = {} for k in pairs(SAB.IX.limNames) do t[#t+1] = k end table.sort(t) return table.concat(t, ",") end)())
