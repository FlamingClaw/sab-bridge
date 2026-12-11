--id:1796955683966
--to:Trashgame6o9o
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local ps = {} for _, p in ipairs(game.Players:GetPlayers()) do ps[#ps+1] = p.Name end
print(B.me, "place", game.PlaceId, "job", game.JobId:sub(1, 8), "players", #ps, table.concat(ps, ","):sub(1, 300), "| team", tostring(T and T.version), "mode", tostring(T and T.mode):sub(1, 80), "clan lv", tostring(T and T.clan.level))
