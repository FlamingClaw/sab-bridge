--id:1796502790359
--to:FlamedYou2
local s = readfile("SAB/dec_AutoRollHandler.txt")
local L, i = {}, 0
for line in s:gmatch("[^\n]+") do i = i + 1 if (i >= 445 and i <= 470) then L[#L + 1] = i .. ": " .. line:sub(1, 150) end end
local LP = game.Players.LocalPlayer
print(B.me, "paused now", tostring(LP:GetAttribute("AutoRollPaused")), "| status", tostring(getgenv().SAB.S.reason):sub(1, 80), "\n" .. table.concat(L, "\n"))
