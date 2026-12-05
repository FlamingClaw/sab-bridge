--id:1796497672119
--to:o_oFlame3
local a = {} for k, v in pairs(game.ReplicatedStorage.AdminAbuseClient:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end table.sort(a)
print(B.me, "now", os.time(), table.concat(a, " "))
