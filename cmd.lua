--id:1795644187787
--to:all
local SAB = getgenv().SAB
local C = SAB.CFG
C.Teams, C.AutoBuild, C.Lite, C.Calm = true, true, true, true
if B.me == "o_oFlame3" then C.AutoFuse, C.PetBuy, C.PetWish = true, true, true end
task.wait(30)
local PX = SAB.PX
local owned = 0
pcall(function() for _ in pairs(PX.owned or PX.inv or {}) do owned = owned + 1 end end)
print(B.me, "Teams", C.Teams, "AutoBuild", C.AutoBuild, "AutoFuse", C.AutoFuse, "PetBuy", C.PetBuy, "PetWish", C.PetWish, "Lite", C.Lite, "Calm", C.Calm, "| fps", math.floor(SAB.PF.fps or 0), "mem", math.floor(SAB.PF.mem or 0))
print("teams:", C.TeamNormal, "|", C.TeamFull, "|", C.TeamGlaze, "|", C.TeamWax)
local L = SAB.logAll
for i = math.max(1, #L - 8), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
