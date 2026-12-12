--id:1797104357695
--to:o_oFlame3
local A = game:GetService("ReplicatedStorage").AdminAbuseClient
print(B.me, "phase", tostring(A:GetAttribute("Phase")), "now", math.floor(workspace:GetServerTimeNow()), "ends", A:GetAttribute("EndsAt"))
if workspace:GetServerTimeNow() >= (A:GetAttribute("EndsAt") or 0) then
  pcall(delfile, "SAB/team/pets_off.txt")
  local T = getgenv().SAB_TEAM T.pet.auto = true T.pet.nextAt = 0
  print("trading back on", tostring(isfile("SAB/team/pets_off.txt")))
end
