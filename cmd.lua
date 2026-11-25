--id:1795648553947
--to:o_oFlame3
local SAB = getgenv().SAB
local LP = game:GetService("Players").LocalPlayer
print(B.me, "reason:", SAB.S.reason, "| paused:", LP:GetAttribute("AutoRollPaused"), "| holding", LP:GetAttribute("SquishyEquipped"), "| seated", LP.Character.Humanoid.Sit, "| camp cfg", SAB.CFG.Campfire)
local L = SAB.logAll for i = math.max(1, #L - 10), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
