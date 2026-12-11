--id:1796953737341
--to:PINKYSAYSG,Lightning_God121
local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local P = SAB.S.plot
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local kids = {} for _, c in ipairs(P and P:GetChildren() or {}) do kids[#kids+1] = c.Name end
local live = workspace.Plots:FindFirstChild(P and P.Name or "")
local base = P and (P:FindFirstChild("Base") or P.PrimaryPart or P:FindFirstChildWhichIsA("BasePart", true))
print(B.me, "plot parent", tostring(P and P.Parent and P.Parent:GetFullName()), "same as live", tostring(live == P), "kids", #kids, table.concat(kids, ","):sub(1, 300), "| live kids", live and #live:GetChildren() or -1, "| hrp", hrp and tostring(hrp.Position) or "-", "base", base and tostring(base.Position) or "-")
