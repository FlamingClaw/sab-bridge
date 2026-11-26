--id:1795690473003
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
task.spawn(function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/acf41969efeddf55bd795b4c7ac488501397ae47/altboot.lua"))() end) end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 60 do task.wait(1) end
task.wait(25)
local SAB = G.SAB
local C, FU, PX = SAB.CFG, SAB.FU, SAB.PX
local plan = FU.dream()
local n = 0 for _ in pairs(plan or {}) do n = n + 1 end
print(B.me, "teams", C.TeamNormal, C.TeamFull, C.TeamGlaze, C.TeamWax, "| current", SAB.TM.current(), "| plan pets", n, "| buy:", PX.buyMsg, "| wish:", PX.wishMsg, "| fuse:", FU.fuseMsg, "| build:", FU.buildMsg)
