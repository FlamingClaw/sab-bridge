--id:1796928092910
--to:o_oFlame3
local s = readfile("SAB/dec_crate_CrateHandler.txt")
for i = 1, #s, 3000 do print("CHUNK" .. string.format("%04d", math.floor(i / 3000) + 1) .. "|" .. s:sub(i, i + 2999):gsub("\n", "\\n"):gsub("\t", "\\t")) end
