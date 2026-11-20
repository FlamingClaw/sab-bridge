--id:1795163930022
local T = require(game.ReplicatedStorage.Modules.ThanksgivingConfig)
local now = workspace:GetServerTimeNow()
local today = T.day(now)
local st = game.ReplicatedStorage.Remotes.ThanksgivingAction:InvokeServer("state")
local ids = {} for _, q in ipairs(st.quests) do ids[#ids+1] = q.id end
print("server today:", table.concat(ids, ","))
for _, seed in ipairs({ today, today * 7, today + 1, now // 86400 }) do print("seed", seed, table.concat(T.pickQuests(seed), ",")) end
print("pts total", T.pointsFor(20), "rank19", T.pointsFor(19))
for d = today, T.day(T.endsAt - 1) do
  local q = T.pickQuests(d) local pts = 100
  for _, id in ipairs(q) do pts = pts + T.questById[id].points end
  print(os.date("!%b %d", d * 86400), table.concat(q, ","), "=", pts)
end
