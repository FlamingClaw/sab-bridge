--id:1796710171192
--to:all
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local LP = game.Players.LocalPlayer
print(B.me, "team", T and T.version, "churn", SAB and SAB.S and tostring(SAB.S.version or ""), "| derbyOn", T and tostring(T.derbyPullOn()), "AR", tostring(LP:GetAttribute("AutoRollOn")), "players", #game.Players:GetPlayers(), "| mode", T and tostring(T.mode):sub(1, 80))
