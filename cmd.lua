--id:1795679812178
--to:o_oFlame3
local P = game:GetService("Players")
for _, s in ipairs(getgenv().SAB_TEAM.peers()) do
  print(s.name, "in server", P:FindFirstChild(s.name) ~= nil, "| status age", os.time() - (s.t or 0), "s | free", s.free, "/", s.stations, "| holding", s.holding, "| mode", s.mode, "| pts", s.points)
end
