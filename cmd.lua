--id:1796900762197
--to:all
local SAB=getgenv().SAB local LP=game.Players.LocalPlayer print(B.me, "seated", tostring(SAB.CF.seat() ~= nil), "boost", tostring(LP:GetAttribute("CampfireBoost")), "| cf", tostring(SAB.CF.msg):sub(1,70), "| inc", ("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0))
