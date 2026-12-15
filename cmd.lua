--id:1797317657613
--to:FlamedYou2
local P = game:GetService("Players")
local ok, uid = pcall(function() return P:GetUserIdFromNameAsync("Trashgame6o9o") end)
local inServer = P:FindFirstChild("Trashgame6o9o") ~= nil
local fired = false
if ok and uid then fired = pcall(function() game.ReplicatedStorage.Remotes.PromptGift:FireServer("MoneyMult", uid) end) end
print(B.me, "Spiked uid", tostring(uid), "in this server", inServer, "| gift prompt asked", fired)
