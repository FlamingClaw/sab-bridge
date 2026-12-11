--id:1796953682056
--to:PINKYSAYSG,FlamedYou2,autofarmcash0,Lightning_God121
local LP = game.Players.LocalPlayer local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local ok, p, w = pcall(SAB.QX.lever)
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
print(B.me, "lever", ok, tostring(p and p:GetFullName()), tostring(p and p.Enabled), tostring(w and w:GetFullName()), "dist", (hrp and w and w:IsA("BasePart")) and math.floor((hrp.Position - w.Position).Magnitude) or "-", "dp.nextAt", math.floor(T.dp.nextAt - os.clock()), "pulls", T.dp.pulls, "rejoining", tostring(SAB.S.rejoining), "lastStep", tostring(SAB.S.stepAt or SAB.S.lastStep), "island", tostring(LP:GetAttribute("Island")), "plot", tostring(SAB.S.plot))
