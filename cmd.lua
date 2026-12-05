--id:1796488869157
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local a = {} for k, v in pairs(RS.AdminAbuseClient:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end table.sort(a)
local src = readfile("SAB/dec_AdminAbuseClient.txt")
local w = {} for k, v in pairs(workspace:GetAttributes()) do w[#w + 1] = k .. "=" .. tostring(v):sub(1, 30) end
local l = {} for k, v in pairs(game:GetService("Lighting"):GetAttributes()) do l[#l + 1] = k .. "=" .. tostring(v):sub(1, 30) end
print(B.me, "now", os.time(), "| AA attrs:", table.concat(a, " "), "| Lighting attrs:", table.concat(l, " "), "\nSRC:\n" .. src)
