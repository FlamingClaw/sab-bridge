--id:1798115157617
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local G, T = getgenv(), getgenv().SAB_TEAM
local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = v and v.data or {}
local c = d.clan or {}
local o, n = {}, 0
for _, x in ipairs(d.tasks and d.tasks.list or {}) do o[#o+1] = ("%s %s/%s%s"):format(x.id, tostring(x.progress), tostring(x.goal), x.done and "*" or "") end
print(os.time(), "role", c.myRole, "lv", c.level, "xp", c.xp, "bank", d.bank and d.bank.bank, "pts", d.points, "goal", d.goal and d.goal.total, "derby", d.gw and d.gw.derby and d.gw.derby.score, "place", (function() local p=1 for _,s in ipairs(d.gw and d.gw.derby and d.gw.derby.standings or {}) do if not s.me and s.s > d.gw.derby.score then p=p+1 end end return p end)())
print(table.concat(o, " | "))
local ps = {}
for _, s in ipairs(T.peers()) do ps[#ps+1] = s.name:sub(1,6) .. " fresh=" .. tostring(s.fresh) .. " gpts=" .. tostring(s.gpts) .. " gid=" .. tostring(s.gid) end
print("peers", table.concat(ps, "; "))
