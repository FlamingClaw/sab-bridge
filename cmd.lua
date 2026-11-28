--id:1795862216604
--to:o_oFlame3,PINKYSAYSG
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local cfg = require(game:GetService("ReplicatedStorage").Modules.ThanksgivingConfig)
local n = 0 for _ in pairs(cfg.ranks or {}) do n = n + 1 end
local r = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction
local ok, st = pcall(r.InvokeServer, r, "state")
local q = {}
for _, x in ipairs(st.quests or {}) do q[#q+1] = ("%s %s %s/%s%s"):format(tostring(x.kind), tostring(x.text or x.desc or x.id), tostring(x.progress), tostring(x.goal), x.done and " done" or "") end
print(B.me, "ranks in config", n, "maxRank", tostring(cfg.maxRank), "| rank", st.rank, st.points, "| quests:", table.concat(q, " ; "))
print("  guild open:", table.concat(T.clan.texts or {}, " ; "), "| QX:", tostring(SAB.QX.msg):sub(1, 200))
local tg = {} for k, v in pairs(SAB.CFG.Targets) do if v then tg[#tg+1] = k end end table.sort(tg)
print("  targets:", table.concat(tg, ","), "| Best", SAB.CFG.Best, "AutoIndex", tostring(SAB.CFG.AutoIndex))
