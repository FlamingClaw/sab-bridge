--id:1798205166874
--to:o_oFlame3
local SAB = getgenv().SAB
local o = { "GP " .. tostring(getgenv().SAB_GLAZEPLACE) .. " ver " .. getgenv().SAB_TEAM.version .. " n " .. #SAB.logAll }
for _, s in ipairs(SAB.logAll) do o[#o + 1] = tostring(s):sub(1, 150) end
o[#o + 1] = "TEAMLOG"
for _, s in ipairs(getgenv().SAB_TEAM.log or {}) do o[#o + 1] = tostring(s):sub(1, 150) end
B.post("lg", table.concat(o, "\n")) print(B.me, "ok")
