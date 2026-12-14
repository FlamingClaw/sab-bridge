--id:1797238029487
--to:o_oFlame3
local n = {} for _, p in ipairs(game.Players:GetPlayers()) do n[#n+1] = p.Name end
local a = pcall(function() return game.PrivateServerId end) and tostring(game.PrivateServerId) or "ERR"
local b = pcall(function() return game.PrivateServerOwnerId end) and tostring(game.PrivateServerOwnerId) or "ERR"
local SAB = getgenv().SAB
print(B.me, "place", game.PlaceId, "psid", a, "owner", b, "players", #n, table.concat(n, ","):sub(1, 200), "| run", tostring(SAB.S.running), tostring(SAB.S.reason):sub(1, 80), "| camp?", tostring(workspace:FindFirstChild("NightSeats") ~= nil))
