--id:1795977428048
--to:o_oFlame3
local s = readfile("SAB/derbypage.txt")
local n = 0
for i = 1, #s, 3000 do n = n + 1 print(("CHUNK%02d"):format(n), (s:sub(i, i + 2999):gsub("\n", "\\n"))) end
