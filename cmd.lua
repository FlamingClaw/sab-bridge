--id:1797127713671
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local function st() local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and (s.data or s) or {} return d.gw and d.gw.derby or {} end
local a = st() local sa = 0 for _, p in ipairs(a.points or {}) do sa = sa + (p.d or 0) end
task.wait(80)
local b = st() local sb = 0 for _, p in ipairs(b.points or {}) do sb = sb + (p.d or 0) end
print(B.me, "score", a.score, "->", b.score, "members sum", sa, "->", sb, "n", #(b.points or {}))
