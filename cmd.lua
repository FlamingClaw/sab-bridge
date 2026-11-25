--id:1795649255837
--to:FlamedYou2
local m = game:GetService("Players"):FindFirstChild("o_oFlame3")
print(B.me, "main in server:", m ~= nil, "| players", #game:GetService("Players"):GetPlayers())
for _, s in ipairs(getgenv().SAB_TEAM.peers()) do if s.name == "o_oFlame3" then print("main status age", os.time() - (s.t or 0), "s, mode", s.mode, "holding", s.holding) end end
