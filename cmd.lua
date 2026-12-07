--id:1796666184291
--to:trashgame6o9
local LP, TS = game.Players.LocalPlayer, game:GetService("TeleportService")
local msg = "no event"
local c = TS.TeleportInitFailed:Connect(function(p, res, m) msg = tostring(res) .. " " .. tostring(m) end)
local ok, e = pcall(function() TS:TeleportToPlaceInstance(80959592833753, "d2904674-4b2e-43c9-9a63-3e319a32f7ae", LP) end)
task.wait(12)
c:Disconnect()
print(B.me, "tp call", ok, tostring(e), "| result", msg, "| still here", game.JobId:sub(1, 8))
