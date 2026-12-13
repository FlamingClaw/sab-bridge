--id:1797121019713
--to:all
local T = getgenv().SAB_TEAM
local L = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("every station busy") or s:find("no free station") then L[#L+1] = s:sub(10, 110) end end
print(B.me, "bought", T.hu.bought, "passed", T.hu.passed, "holdpulls", T.hu.pulls, "|", table.concat(L, " / "):sub(1, 300))
