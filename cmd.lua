--id:1797393063115
--to:o_oFlame3
local R = game.ReplicatedStorage.Remotes.ClanRequest
local ok, s = pcall(function() return R:InvokeServer("state") end)
local d = ok and (s.data or s) or {}
local mem = (d.clan and d.clan.members) or d.members or {}
local o = {}
for _, m in pairs(mem) do if type(m) == "table" and (m.n == "o_oFlame3" or m.name == "o_oFlame3" or o[1] == nil) then local k = {} for a, v in pairs(m) do k[#k+1] = a .. "=" .. tostring(v):sub(1, 30) end o[#o+1] = table.concat(k, " ") end end
print(B.me, "#members", #mem, "\n" .. table.concat(o, "\n"):sub(1, 1500))
