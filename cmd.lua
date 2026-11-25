--id:1795642542584
--to:PINKYSAYSG,Lightning_God121
local G = getgenv()
if not G.SAB then
  task.spawn(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))() end)
end
local t0 = os.clock()
while not (G.SAB and G.SAB.S and G.SAB.S.running ~= nil) and os.clock() - t0 < 60 do task.wait(1) end
local SAB = G.SAB
if not SAB then print("CHURN did not load in 60s") return end
SAB.CFG.Help = true; SAB.CFG.MemLimit = 3000
task.wait(8)
print(B.me, "CHURN", SAB.S.alive, "running", SAB.S.running, "Help", SAB.CFG.Help, "Quests", SAB.CFG.Quests)
pcall(SAB.QX.refresh)
print("quests:", SAB.QX.msg, "pullLeft", SAB.QX.pullLeft, "collectLeft", SAB.QX.collectLeft)
local tg = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local a = game:GetService("Players").LocalPlayer:GetAttributes()
if type(tg)=="table" then print("pass rank", tg.rank, "points", tg.points, "pro", tg.pass) end
print("stations", a.WaxStations, "best", a.BestRarity, "AutoRoll pass", a.AutoRoll)
