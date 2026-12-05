--id:1796502645139
--to:FlamedYou2
local s = readfile("SAB/dec_AutoRollHandler.txt")
local L, i = {}, 0
for line in s:gmatch("[^\n]+") do i = i + 1 if (i >= 222 and i <= 240) or (i >= 386 and i <= 445) then L[#L + 1] = i .. ": " .. line:sub(1, 150) end end
print(B.me, "\n" .. table.concat(L, "\n"))
