--id:1796526964288
--to:o_oFlame3
local o = {} for _, f in ipairs(listfiles("SAB")) do o[#o + 1] = tostring(f):gsub("\\", "/"):gsub("^SAB/", "") end table.sort(o)
print(B.me, "bridge folders:", #listfiles("SAB/bridge"), "| SAB/:", table.concat(o, ", "))
