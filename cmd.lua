--id:1796520786291
--to:o_oFlame3
pcall(delfile, "SAB/team/pets_off.txt")
local T = getgenv().SAB_TEAM
T.pet.auto = true
T.pet.nextAt = 0
print(B.me, "pets_off removed:", tostring(not pcall(readfile, "SAB/team/pets_off.txt") or readfile("SAB/team/pets_off.txt") == ""), "| pet auto", tostring(T.pet.auto))
