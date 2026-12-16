--id:1797393075152
--to:o_oFlame3
local R = game.ReplicatedStorage.Remotes.ClanRequest
local ok, s = pcall(function() return R:InvokeServer("state") end)
local d = ok and (s.data or s) or {}
local mem = (d.clan and d.clan.members) or {}
local mine = { o_oFlame3 = 1, FlamedYou2 = 1, Lightning_God121 = 1, trashgame6o9 = 1, PINKYSAYSG = 1, Trashgame6o9o = 1 }
local o = {}
for _, m in pairs(mem) do if mine[m.un] then o[#o+1] = m.un .. " secs=" .. tostring(m.secs) .. " ips=" .. tostring(m.ips) end end
print(B.me, d.clan and d.clan.name, "\n" .. table.concat(o, "\n"))
