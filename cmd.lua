--id:1796903372758
--to:o_oFlame3
local ok, s = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and (s.data or s) or {} local c = d.clan or {} print(B.me, "level", tostring(c.level), "xp", tostring(c.xp), "xpTo", tostring(c.xpTo), "xpFrom", tostring(c.xpFrom), "members", tostring(c.members or c.count), "bank", tostring(type(d.bank)=="table" and (d.bank.points or d.bank.balance) or d.bank))
