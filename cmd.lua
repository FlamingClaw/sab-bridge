--id:1795648640398
--to:o_oFlame3,FlamedYou2
local T = getgenv().SAB_TEAM
if not T then print(B.me, "NO TEAM") return end
print(B.me, "team v" .. T.version, T.role, "| mode:", T.mode, "| gifts", T.gifts)
for _, s in ipairs(T.peers()) do print("  peer", s.name, "fresh", s.fresh, "free", s.free, "stations", s.stations, "holding", s.holding, "seated", s.seated, "rank", s.rank, "pts", s.points) end
for i = math.max(1, #T.log - 5), #T.log do print("  log", T.log[i]) end
