--id:1796520847314
--to:o_oFlame3
local ok, t = pcall(readfile, "SAB/team/econ.txt")
print(B.me, ok and t:sub(1, 2500) or "no econ")
