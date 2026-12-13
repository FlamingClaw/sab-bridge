--id:1797159746405
--to:Lightning_God121
local o = {}
for _, f in ipairs(listfiles("SAB/team") or {}) do local s = tostring(f) if s:find("stall") or s:find("fz") or s:find("o_oFlame3") then local ok, b = pcall(readfile, s) o[#o+1] = s .. " => " .. (ok and b:gsub("\n", " "):sub(1, 120) or "?") end end
print(B.me, os.time(), table.concat(o, " || "))
