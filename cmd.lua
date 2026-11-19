--id:1795072068265
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hum = LP.Character.Humanoid
print("seated", hum.SeatPart and hum.SeatPart.Name, "CampfireBoost", LP:GetAttribute("CampfireBoost"), "running", SAB.S.running, "Help", SAB.CFG.Help)
local L = {}
for i = math.max(1, #SAB.logAll - 40), #SAB.logAll do L[#L+1] = tostring(SAB.logAll[i]) end
print(table.concat(L, "\n"))
print("HX:", SAB.HX.msg, "n", SAB.HX.n, "waits", SAB.HX.waits)
local w = 0 for id, why in pairs(SAB.HX.skip) do if why ~= "helped" then w = w + 1 print("skip", id, why) end end
