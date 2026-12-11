--id:1796956201256
--to:all
local T = getgenv().SAB_TEAM
local c = 0 for _, l in ipairs(T.log) do if tostring(l):find("FROZEN") then c = c + 1 end end
print(B.me, "v", T.version, "fz.miss", T.fz.miss, "frozen notes", c)
