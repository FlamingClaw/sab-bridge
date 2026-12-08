--id:1796707279695
--to:trashgame6o9
local LP, TS = game.Players.LocalPlayer, game:GetService("TeleportService")
local msg = "no event"
local c = TS.TeleportInitFailed:Connect(function(p, res, m) msg = tostring(res) .. " " .. tostring(m) end)
local ok, e = pcall(function() TS:TeleportToPlaceInstance(80959592833753, "472de2c0-ac93-4a58-a409-d6c8b658a011", LP) end)
task.wait(12)
c:Disconnect()
print(B.me, "tp call", ok, tostring(e), "| result", msg, "| still here", game.JobId:sub(1, 8))
