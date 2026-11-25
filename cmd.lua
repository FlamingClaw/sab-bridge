--id:1795642777356
--to:all
local LP = game:GetService("Players").LocalPlayer
print(B.me, "FriendBoost", LP:GetAttribute("FriendBoost"), "| PrivateServerId", game.PrivateServerId ~= "" and game.PrivateServerId:sub(1,8) or "none", "owner", game.PrivateServerOwnerId, "| SAB.CFG.Rejoin", getgenv().SAB and getgenv().SAB.CFG.Rejoin)
