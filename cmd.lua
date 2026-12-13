--id:1797134673057
--to:o_oFlame3,PINKYSAYSG
local LP = game.Players.LocalPlayer local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local hum = LP.Character:FindFirstChildOfClass("Humanoid") local hrp = LP.Character.HumanoidRootPart
print(B.me, "pos", math.floor(hrp.Position.X), math.floor(hrp.Position.Z), "seat", tostring(hum.SeatPart and hum.SeatPart:GetFullName():sub(-50)), "boost", tostring(LP:GetAttribute("CampfireBoost")), "bonus", tostring(LP:GetAttribute("CampfireBonus")), "island", tostring(LP:GetAttribute("Island")), "camp", tostring(T.campFirst), "reason", tostring(SAB.S.reason):sub(1, 80))
