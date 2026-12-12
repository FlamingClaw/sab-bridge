--id:1797104371239
--to:o_oFlame3
pcall(delfile, "SAB/team/pets_off.txt")
local T = getgenv().SAB_TEAM T.pet.auto = true T.pet.nextAt = 0
local A = game:GetService("ReplicatedStorage").AdminAbuseClient
local a = {} for k, v in pairs(A:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end
print(B.me, "trading on, pets_off", tostring(isfile("SAB/team/pets_off.txt")), "| AAC", table.concat(a, ","))
