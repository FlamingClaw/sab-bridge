--id:1796903259726
--to:all
local RS = game.ReplicatedStorage
local function st() local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(s) == "table" and (s.data or s) or {} local dd = (d.gw or {}).derby or {} return tonumber(dd.mine) or 0, tonumber(dd.score) or 0 end
local m0, s0 = st()
task.wait(60)
local m1, s1 = st()
print(B.me, "mine +", m1 - m0, "/60s | guild score", s1, "+", s1 - s0)
