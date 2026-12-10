--id:1796944254592
--to:o_oFlame3
local s = readfile("SAB/derbycfg.txt")
local out = {}
for l in s:gmatch("[^\n]+") do if l:find("^upgrades") or l:find("^bank") or l:find("^server") or l:find("^donat") or l:find("^islands") or l:find("^perks") or l:find("^roles") or l:find("^ranks") or l:find("^maxMembers") or l:find("^members") or l:find("^create") then out[#out + 1] = l end end
print(B.me, #out, table.concat(out, " ; "):sub(1, 8000))
