--id:1795357933854
local SAB = getgenv().SAB
local C = SAB.CRATE
C.summonFails, C.lastFail, C.nearFails, C.ignoreUntil, C.prompt = 0, 0, 0, 0, nil
task.wait(12)
print("waiting", C.waiting, "| reason", SAB.S.reason)
for i = math.max(1, #SAB.logAll - 6), #SAB.logAll do print(" ", SAB.logAll[i]) end
