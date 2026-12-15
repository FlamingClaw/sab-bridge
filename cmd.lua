--id:1797315466386
--to:FlamedYou2
local LP = game.Players.LocalPlayer
local a = {} for k, v in pairs(LP:GetAttributes()) do if k:lower():find("mult") or k:lower():find("money") then a[#a+1] = k .. "=" .. tostring(v) end end
print(B.me, table.concat(a, " "), "| income", LP:GetAttribute("IncomePerSecond"))
