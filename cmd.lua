--id:1796665934114
--to:trashgame6o9
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
print(B.me, "alive", tostring(T.alive), "Salive", tostring(SAB.S and SAB.S.alive), "running", tostring(SAB.S and SAB.S.running), "held", tostring(LP:GetAttribute("SquishyEquipped")), "| mode", tostring(T.mode), "| status", tostring(SAB.S and SAB.S.status), "| cash", tostring(LP:GetAttribute("Money") or (LP.leaderstats and LP.leaderstats:FindFirstChildWhichIsA("ValueBase") and LP.leaderstats:FindFirstChildWhichIsA("ValueBase").Value)), "| log", tostring(T.log[1]), tostring(T.log[2]))
