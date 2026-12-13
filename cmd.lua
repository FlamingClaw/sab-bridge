--id:1797159734708
--to:Lightning_God121
local o = {}
for _, f in ipairs(listfiles("") or {}) do local s = tostring(f) if s:lower():find("flame") or s:lower():find("log") then o[#o+1] = s end end
for _, f in ipairs(listfiles("SAB") or {}) do o[#o+1] = tostring(f) end
print(B.me, table.concat(o, " "):sub(1, 1500))
