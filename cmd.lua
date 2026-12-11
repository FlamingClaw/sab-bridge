--id:1796962178719
--to:o_oFlame3
local ok, st = pcall(function() return game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and (st.data or st) or {}
print(B.me, "weekly rank", tostring(d.weekly and d.weekly.rank), "week cash", tostring(d.stats and d.stats.week), "lv", tostring(d.clan and d.clan.level), "xp", tostring(d.clan and d.clan.xp), "bank", tostring(d.bank and d.bank.bank), "derby score", tostring(d.gw and d.gw.derby and d.gw.derby.score))
