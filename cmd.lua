--id:1798114818496
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local G = getgenv()
local T = G.SAB_TEAM
local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = v and v.data or {}
local c = d.clan or {}
print(os.time(), "xp", c.xp, "bank", d.bank and d.bank.bank, "pts", d.points, "role", c.myRole, "goal", d.goal and d.goal.total, "derby", d.gw and d.gw.derby and d.gw.derby.mine)
local o = {}
for _, x in ipairs(d.tasks and d.tasks.list or {}) do o[#o+1] = ("%s %s/%s%s"):format(x.id, tostring(x.progress), tostring(x.goal), x.done and "*" or "") end
print(table.concat(o, " | "))
local Q = T.qs or {}
print("qs want", Q.want, "stored", Q.stored, "full", tostring(T.full), "best", tostring(T.BEST), "fill", T.fill and (tostring(T.fill.best) .. "/" .. tostring(T.fill.cap) .. " entries " .. tostring(T.fill.entries)), "gmsg", tostring(T.g.msg), "mode", tostring(T.mode):sub(1,120))
for _, f in ipairs({"shop_", "gxp_on_"}) do local okf, b = pcall(readfile, "SAB/team/" .. f .. T.me .. ".txt") print(f, okf and tostring(b):sub(1,90) or "none") end
print("teamshop", tostring(G.SAB_TEAM_SHOP), "guildbank", tostring(G.SAB_TEAM_GUILDBANK), "save", tostring(G.SAB_TEAM_GUILDSAVE), "robux guard", (G.SAB_NOROBUX or {}).n)
