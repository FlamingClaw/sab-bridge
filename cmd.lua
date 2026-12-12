--id:1797103979184
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("GoldenPullHandler", true)
local ok, src = pcall(decompile, s)
print(B.me, #src, "\n" .. src:sub(1, 4500))
print("ATTR GoldenPulls", LP:GetAttribute("GoldenPulls"), "GoldenLocked", tostring(LP:GetAttribute("GoldenLocked")), "PaidRandomRestricted", tostring(LP:GetAttribute("PaidRandomRestricted")))
