--id:1795359154485
local SAB = getgenv().SAB
print("alive", SAB.S.alive, "| stopWhy", SAB.S.stopWhy, SAB.S.stopReason, "| level", SAB.S.level)
for _, l in ipairs(SAB.logAll) do if l:find("STOP") or l:find("stop") or l:find("error") or l:find("ERROR") then print(l) end end
local okB, bp = pcall(function() return SAB.buyPrompt and SAB.buyPrompt() end) print("buyPrompt()", okB, bp and bp:GetFullName())
for _, c in ipairs(getconnections(SAB.U.startB.MouseButton1Click)) do c:Fire() end
task.wait(15)
print("running", SAB.S.running, "| reason", SAB.S.reason)
for i = math.max(1, #SAB.logAll - 6), #SAB.logAll do print(SAB.logAll[i]) end
