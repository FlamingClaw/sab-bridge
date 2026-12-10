--id:1796899797905
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local ws = {} for _, c in ipairs(workspace:GetChildren()) do ws[#ws + 1] = c.Name end
local rem = {} for _, r in ipairs(game.ReplicatedStorage:FindFirstChild("Remotes") and game.ReplicatedStorage.Remotes:GetChildren() or {}) do local n = r.Name if n:lower():find("island") then rem[#rem + 1] = n end end
print(B.me, "place", game.PlaceId, "players", #game.Players:GetPlayers(), "| SAB", tostring(SAB ~= nil), "team", tostring(T and T.version), "plot", tostring(SAB and SAB.S and SAB.S.plot), "running", tostring(SAB and SAB.S and SAB.S.running), "reason", tostring(SAB and SAB.S and SAB.S.reason):sub(1, 60), "| island remotes", table.concat(rem, ","), "| ws", table.concat(ws, ","):sub(1, 700))
