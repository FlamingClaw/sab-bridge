--id:1797134933856
--to:o_oFlame3,trashgame6o9,GrayHairedFairy
local LP = game:GetService("Players").LocalPlayer
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local P = SAB.S.plot
local d = (hrp and P) and math.floor((hrp.Position - P:GetPivot().Position).Magnitude) or -1
print(B.me, "dist", d, "isl", LP:GetAttribute("Island"), "status", tostring(SAB.S.status or SAB.S.reason):sub(1,90))
