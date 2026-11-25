--id:1795644085565
--to:PINKYSAYSG,Lightning_God121
local SAB = getgenv().SAB
local S = SAB.S
local LP = game:GetService("Players").LocalPlayer
local plot = S.plot
local pad = plot and plot:FindFirstChild("RolledSquishy", true)
local function txt(m, n) local t = m and m:FindFirstChild(n, true) return t and t.Text end
print(B.me, "reason:", S.reason, "| matchSince", S.matchSince, "| noCashUntil-now", math.floor((S.noCashUntil or 0) - os.clock()))
print("pad:", pad and (#pad:GetChildren() > 0 and pad:GetChildren()[1].Name or "empty") or "nil", "price", pad and txt(pad, "PriceText"))
local ls = LP:FindFirstChild("leaderstats")
if ls then for _, v in ipairs(ls:GetChildren()) do print("leaderstat", v.Name, v.Value) end end
local L = SAB.logAll
for i = math.max(1, #L - 10), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
