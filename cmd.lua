--id:1795678906432
--to:all
local G = getgenv(); local SAB = G.SAB
local LP = game:GetService("Players").LocalPlayer
local a = LP:GetAttributes()
local tg = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local q = {}
for _, x in ipairs(type(tg)=="table" and tg.quests or {}) do q[#q+1] = ("%s %d/%d%s"):format(x.id, x.progress or 0, x.goal or 0, x.claimed and " c" or (x.done and " DONE" or "")) end
local ls = LP:FindFirstChild("leaderstats")
local money = ls and ls:FindFirstChild("Money") and ls.Money.Value
print(B.me, "v" .. B.version, "| boost", a.FriendBoost, "| altboot", G.SAB_ALT_BOOT and tostring(G.SAB_ALT_REF):sub(1,8) or "NO", "| team", G.SAB_TEAM and ("v" .. G.SAB_TEAM.version .. " " .. G.SAB_TEAM.role) or "NO")
print("CHURN", SAB and SAB.S.running, "| money", money or a.Money, "| stations", a.WaxStations, "| best", a.BestRarity, "| stack", a.StackCount or a.StackSize, "| AutoRoll pass", a.AutoRoll, "| luck", a.LuckRange)
if type(tg)=="table" then print("pass rank", tg.rank, "points", tg.points, "ready", a.ThanksgivingReady, "| quests:", table.concat(q, ", ")) end
if G.SAB_TEAM then print("team mode:", G.SAB_TEAM.mode) end
