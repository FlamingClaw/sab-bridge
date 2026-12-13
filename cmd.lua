--id:1797126442172
--to:all
local T = getgenv().SAB_TEAM
local L = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("STRIP") or s:find("menus hidden") then L[#L+1] = s:sub(10, 100) end end
print(B.me, "stripped", T.strip.n, "sounds stopped", T.strip.sounds, "|", table.concat(L, " / "))
