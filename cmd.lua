--id:1797280989213
--to:o_oFlame3,FlamedYou2,Lightning_God121
local T = getgenv().SAB_TEAM
local o = {}
for _, l in ipairs(T.log) do local x = l:lower() if x:find("gift") or x:find("give") or x:find("gave") or x:find("pass") or x:find("feed") or x:find("taker") then o[#o+1] = l:sub(1, 170) end end
local n = #o
local out = {} for i = math.max(1, n - 9), n do out[#out+1] = o[i] end
print(B.me, "(" .. n .. " lines) mode:", tostring(T.mode):sub(1, 120), "\n" .. table.concat(out, "\n"))
