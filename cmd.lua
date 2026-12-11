--id:1796980377012
--to:all
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local ok, st = pcall(function() return game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and (st.data or st) or {}
local q = 0 local n = 0 for _, t in ipairs(d.tasks and d.tasks.list or d.tasks or {}) do n = n + 1 if t.done or t.claimed then q = q + 1 end end
print(B.me, ("inc %.3g"):format(LP:GetAttribute("IncomePerSecond") or 0), "cash", tostring(LP.leaderstats and LP.leaderstats:FindFirstChild("Money") and LP.leaderstats.Money.Value or LP:GetAttribute("Money")), "fill", tostring(T.fill and T.fill.best), "derby", tostring(d.gw and d.gw.derby and d.gw.derby.mine), "pets", tostring(T.peerPets or ""), "lv", tostring(d.clan and d.clan.level), "xp", tostring(d.clan and d.clan.xp))
