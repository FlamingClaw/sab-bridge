--id:1795163945465
local T = require(game.ReplicatedStorage.Modules.ThanksgivingConfig)
local LP = game.Players.LocalPlayer
local u = LP.UserId
local d = T.day(workspace:GetServerTimeNow())
local want = "collect25,stack3,help1,pull60,rare1"
local cands = { d + u, d * u, u * 100000 + d, d * 100000 + u, u + d * 1000, u + d * 7919, d * 1000003 + u, (u * 31 + d), (d * 31 + u), u - d, d - u, u * d + d, u % 100000 * d,
  tonumber(tostring(u) .. tostring(d)), tonumber(tostring(d) .. tostring(u)), d * 2654435761 % 4294967296 + u, u * 1000 + d }
for i, s in ipairs(cands) do
  local ok, q = pcall(T.pickQuests, s)
  if ok and table.concat(q, ",") == want then print("MATCH", i, s) end
end
print("tried", #cands, "day", d, "user", u)
