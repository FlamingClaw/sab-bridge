--id:1797554400000
--to:all
print(B.me, "ALIVE job", game.JobId:sub(1, 8), "place", game.PlaceId, "farm", tostring(getgenv().SAB ~= nil), "remotes", tostring(game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") ~= nil), "held", tostring(game:GetService("Players").LocalPlayer:GetAttribute("SquishyEquipped")))
