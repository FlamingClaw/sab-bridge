--id:1795641613144
--to:FlamedYou2
local SAB = getgenv().SAB
local tg = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local q = {}
for _, x in ipairs(type(tg)=="table" and tg.quests or {}) do q[#q+1] = ("%s %d/%d%s"):format(x.id, x.progress or 0, x.goal or 0, x.claimed and " claimed" or (x.done and " DONE" or "")) end
print(B.me, "points", tg.points, "rank", tg.rank, "bonusReady", tg.bonusReady)
print(table.concat(q, ", "))
print("running", SAB.S.running, "msg", SAB.QX.msg)
local L = SAB.logAll
for i = math.max(1, #L - 15), #L do print("log", typeof(L[i]) == "table" and (L[i].t or L[i][2] or B.ser(L[i],2)) or L[i]) end
