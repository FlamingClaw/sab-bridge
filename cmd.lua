--id:1796955773710
--to:Trashgame6o9o
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("ServerSquare", true)
local ok, src = pcall(decompile, s)
print(B.me, #tostring(src), "\n" .. tostring(src):sub(1, 6000))
