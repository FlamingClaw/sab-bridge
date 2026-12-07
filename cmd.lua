--id:1796666212303
--to:all
local T, LP = getgenv().SAB_TEAM, game.Players.LocalPlayer
print(B.me, "arOn", tostring(LP:GetAttribute("AutoRollOn")), "paused", tostring(LP:GetAttribute("AutoRollPaused")), "pulls", tostring(T.unstick.pulls), "held", tostring(LP:GetAttribute("SquishyEquipped")))
