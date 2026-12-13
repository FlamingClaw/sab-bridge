--id:1797120028151
--to:all
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local e = 0 for _, l in ipairs(SAB.logAll or {}) do if tostring(l):find("ERR") then e = e + 1 end end
print(B.me, "held passes", T.hu.passed, "sold", T.hu.sold, "wraps", T.wrap.done, "snow bought", T.snow.bought, "churn ERR lines", e, "fz", T.fz.miss)
