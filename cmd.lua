--id:1796665918550
--to:trashgame6o9
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local ok, e = pcall(T.housekeep)
local ct = {} for k, v in pairs(SAB.CFG.CrateTicks or {}) do if v then ct[#ct + 1] = k end end
local okL, list = pcall(SAB.CR.list)
local cr = {} for _, a in ipairs(okL and list or {}) do cr[#cr + 1] = tostring(a.k) .. "=" .. tostring(a.rar) end
print(B.me, "hk", ok, tostring(e), "best", tostring(T.BEST), "ticks", table.concat(ct, ","), "| crates", table.concat(cr, " "), "| stopped", tostring(T.stopped), "| log#", #T.log)
