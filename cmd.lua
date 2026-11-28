--id:1795888215193
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local a = {} for k, v in pairs(LP:GetAttributes()) do if tostring(k):find("Mult") or tostring(k):find("Boost") or tostring(k):find("Campfire") or tostring(k):find("Friend") or tostring(k):find("Income") then a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a)
print(table.concat(a, " "))
