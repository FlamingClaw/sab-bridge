--id:1795644416245
--to:PINKYSAYSG,Lightning_God121
local SAB = getgenv().SAB
local S, QX = SAB.S, SAB.QX
print(B.me, "reason:", S.reason, "| busy", S.busy, S.busyText, "| mode", getgenv().SAB_ALT_MODE, "| camp", SAB.CFG.Campfire)
print("pullLeft", QX.pullLeft, "pullDue", QX.pullDue(), "nextAt-now", math.floor((QX.nextAt or 0) - os.clock()), "pulls done by farm", QX.pulls)
local n = 0
for k in pairs(SAB.CFG.Targets) do n = n + 1 end
print("targets", n)
local L = SAB.logAll
for i = math.max(1, #L - 14), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
