--id:1796900198534
--to:o_oFlame3
local s = readfile("SAB/derbycfg.txt")
local out = {}
for l in s:gmatch("[^\n]+") do
  local ll = l:lower()
  if (ll:find("point") or ll:find("reward") or ll:find("contrib") or ll:find("donat")) and not ll:find("cmdr") then out[#out + 1] = l end
end
print(B.me, #out, table.concat(out, " ; "):sub(1, 7000))
