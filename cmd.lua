--id:1796501916848
--to:o_oFlame3
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
local e = SI.CandyAppleButter or {}
local n = 0 for _ in pairs(SI) do n = n + 1 end
local others = {}
for _, p in ipairs(game.Players:GetPlayers()) do others[#others + 1] = p.Name end
print(B.me, "PrivateServerId", tostring(game.PrivateServerId ~= "" and "yes" or "no (public)"), "owner", tostring(game.PrivateServerOwnerId), "| players", #others, table.concat(others, ","), "| SI count", n, "| CandyApple rarity", tostring(e.rarity), "income", tostring(e.income), "price", tostring(e.price))
