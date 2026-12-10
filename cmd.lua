--id:1796944513085
--to:FlamedYou2
local s = readfile("SAB/stk_Pantry.lua")
for i = 1, #s, 3000 do print("CHUNK" .. string.format("%04d", math.floor(i / 3000) + 1) .. "|" .. s:sub(i, i + 2999):gsub("\n", "\\n"):gsub("\t", "\\t")) end
