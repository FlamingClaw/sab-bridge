--id:1795717656660
--to:all
local G = getgenv()
G.SAB_ALT_BOOT = nil
local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/7e5c28aae2d477a58293937d54f7eb48f39ea0f7/"
task.spawn(function()
  pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end) -- (kills the running CHURN, starts the new one)
  pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local SAB, T = G.SAB, G.SAB_TEAM
local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
local pp = SI.PecanPieButter
local ln = {} for k in pairs(SAB.IX.limNames or {}) do ln[#ln+1] = k end table.sort(ln)
print(B.me, "boot", G.SAB_ALT_BOOT and "ok" or "TIMEOUT", "| team v" .. tostring(T and T.version), "| running", tostring(SAB.S.running), "| SI PecanPie:", pp and pp.rarity,
  "| isLimited", tostring(SAB.IX.isLimited("PecanPieButter")), "| here", tostring(SAB.IX.limitedHere()), "| limNames", table.concat(ln, ","), "| teams", SAB.CFG.TeamNormal, "| HelpGuild", tostring(SAB.CFG.HelpGuild))
