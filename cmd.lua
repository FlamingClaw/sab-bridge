--id:1795688641562
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
for k, v in pairs(LP:GetAttributes()) do if tostring(k):lower():find("guild") then print("attr", k, v) end end
local m = RS.Modules:FindFirstChild("GuildExtras")
local ok, v = pcall(require, m)
print("GuildExtras:", ok and B.ser(v, 4, 120) or v)
for _, r in ipairs(RS.Remotes:GetChildren()) do if r.Name:lower():find("guild") then print("remote", r.ClassName, r.Name) end end
local SAB = getgenv().SAB
print("main NoWax", SAB.CFG.NoWax, "| team mode", getgenv().SAB_TEAM.mode)
