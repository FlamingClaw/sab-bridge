--id:1795641833851
--to:o_oFlame3
local G = getgenv()
if not G.SAB then
  task.spawn(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))() end)
end
local t0 = os.clock()
while not (G.SAB and G.SAB.S and G.SAB.S.running ~= nil) and os.clock() - t0 < 60 do task.wait(1) end
local SAB = G.SAB
if not SAB then print("CHURN did not load in 60s") return end
SAB.CFG.Help = true; SAB.CFG.AutoRoll = true
task.wait(8)
print(B.me, "CHURN", SAB.S.alive, "running", SAB.S.running, "Help", SAB.CFG.Help, "Quests", SAB.CFG.Quests)
pcall(SAB.QX.refresh)
print("quests:", SAB.QX.msg, "pullLeft", SAB.QX.pullLeft, "collectLeft", SAB.QX.collectLeft)
local L = SAB.logAll or {}
if type(L) == "table" then for i = math.max(1, #L - 12), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end else print("log", tostring(L):sub(-1500)) end
