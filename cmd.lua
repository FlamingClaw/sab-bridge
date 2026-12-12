--id:1797103305782
--to:FlamedYou2,autofarmcash0
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local was = SAB.S.running
if not SAB.S.running and not T.tr.active and not SAB.S.capHit then SAB.S.running = true end
print(B.me, "was", tostring(was), "now", tostring(SAB.S.running), "capHit", tostring(SAB.S.capHit), tostring(SAB.S.capMsg):sub(1, 80))
