--id:1796502421209
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local a = {} for k, v in pairs(RS.AdminAbuseClient:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end table.sort(a)
local w = {} for k, v in pairs(workspace:GetAttributes()) do w[#w + 1] = k .. "=" .. tostring(v):sub(1, 25) end table.sort(w)
local r = {} for k, v in pairs(RS:GetAttributes()) do r[#r + 1] = k .. "=" .. tostring(v):sub(1, 25) end table.sort(r)
local p = {} for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("luck") or kl:find("boost") or kl:find("potion") or kl:find("perk") or kl:find("weather") or kl:find("golden") or kl:find("mult") then p[#p + 1] = k .. "=" .. tostring(v):sub(1, 25) end end table.sort(p)
print(B.me, "now", os.time(), "| AA:", table.concat(a, " "), "\nWS:", table.concat(w, " "), "\nRS:", table.concat(r, " "), "\nLP:", table.concat(p, " "))
