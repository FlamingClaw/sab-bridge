--id:1796666006923
--to:trashgame6o9
local LP = game.Players.LocalPlayer
print(B.me, "teleporting to the team's server")
task.delay(3, function()
  pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(80959592833753, "d2904674-4b2e-43c9-9a63-3e319a32f7ae", LP) end)
end)
