--id:1796708742864
--to:o_oFlame3
local id = "1796708624940"
for _, f in ipairs(listfiles("SAB/bridge/" .. id) or {}) do local s = readfile(f) if s:find("FlamedYou2") or s:find("PINKY") then print(s:sub(1, 2000)) end end
