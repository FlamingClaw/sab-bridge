--id:1795644063550
--to:PINKYSAYSG,Lightning_God121
local SAB = getgenv().SAB
local QX, AR, S = SAB.QX, SAB.AR, SAB.S
local now = os.clock()
print(B.me, "pullLeft", QX.pullLeft, "nextAt-now", math.floor((QX.nextAt or 0) - now), "arPaused", QX.arPaused, "AR.busy", AR.busy, "S.busy", S.busy, "msg", QX.msg)
print("pullDue", QX.pullDue and QX.pullDue())
local p, w = QX.lever()
print("lever prompt", p and p:GetFullName(), p and p.Enabled, "wheel", w and w:GetFullName())
local L = SAB.logAll
local n = 0
for i = #L, 1, -1 do local t = typeof(L[i])=="table" and (L[i].t or "") or tostring(L[i]) if t:find("QUEST") or t:find("lever") or t:find("pull") or t:find("PULL") then print("log", t) n = n + 1 if n > 8 then break end end end
