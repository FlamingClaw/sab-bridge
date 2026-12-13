--id:1797126750600
--to:all
local SAB = getgenv().SAB
local L = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:lower():find("crate") and s:sub(1, 5) >= "19:5" then L[#L+1] = s:sub(1, 90) end end
local o = {} for i = math.max(1, #L - 2), #L do o[#o+1] = L[i] end
print(B.me, "hud", tostring(SAB.CFG.HideHud), "|", table.concat(o, " / "))
