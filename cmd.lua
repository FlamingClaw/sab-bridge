--id:1797102623104
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local AS = RS:FindFirstChild("AdminShow")
local a = {} if AS then for k, v in pairs(AS:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a)
print(B.me, "now", math.floor(workspace:GetServerTimeNow()), "RS.AdminShow", tostring(AS and AS.ClassName), table.concat(a, ","):sub(1, 1200))
