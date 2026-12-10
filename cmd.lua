--id:1796903355004
--to:o_oFlame3
local s = readfile("SAB/derbycfg.txt")
local out = {}
for l in s:gmatch("[^\n]+") do local ll = l:lower() if (ll:find("xp") or ll:find("level")) and not ll:find("cmdr") and not ll:find("^shop") and not ll:find("^shopdaily") then out[#out + 1] = l end end
print(B.me, #out, table.concat(out, " ; "):sub(1, 6000))
