--id:1795647683879
--to:o_oFlame3
local SAB = getgenv().SAB
local T = SAB.CFG.Targets
for k in pairs(T) do T[k] = nil end
T.sushi = true
pcall(SAB.IX.compute); pcall(SAB.IX.sync, true)
task.wait(5)
local m = SAB.S.plot:FindFirstChild("RolledSquishy")
local pad = m and m:GetChildren()[1]
print(B.me, "targets: sushi only | rules:", game:GetService("Players").LocalPlayer:GetAttribute("AutoRollRules"))
print("pad:", pad and pad.Name)
local ws = SAB.S.plot:FindFirstChild("WaxStations")
local free = 0 for _, st in ipairs(ws:GetChildren()) do if not st:GetAttribute("HasSquishy") then free = free + 1 end end
print("free stations", free)
