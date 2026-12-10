--id:1796900216106
--to:o_oFlame3
local s = readfile("SAB/derbycfg.txt")
local out = {}
for l in s:gmatch("[^\n]+") do
  if l:find("^asks%.") or l:find("^bar%.") or l:find("^jar") or l:find("^active") or l:find("^together") or l:find("^taskBonus") or l:find("^tasksPer") or l:find("^daily") or l:find("^shop") or l:find("^upgrades%.[%w]+%.[^%.]+$") then out[#out + 1] = l end
end
print(B.me, #out, table.concat(out, " ; "):sub(1, 7000))
