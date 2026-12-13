--id:1797132846395
--to:all
local T = getgenv().SAB_TEAM
print(B.me, "place", game.PlaceId, "players", #game.Players:GetPlayers(), "team", tostring(T and T.version), "SAB", tostring(getgenv().SAB ~= nil))
