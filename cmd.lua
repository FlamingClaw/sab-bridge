--id:1795987155670
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local hits = {}
for _, l in ipairs(SAB.logAll or {}) do local t = type(l) == "table" and (l.t or "") or tostring(l) if t:find("PremiumCurry", 1, true) then hits[#hits + 1] = t end end
for _, l in ipairs(T.log or {}) do local t = tostring(l) if t:find("PremiumCurry", 1, true) then hits[#hits + 1] = t end end
local gave = {}
for _, l in ipairs(T.log or {}) do local t = tostring(l) if t:find("gave", 1, true) or t:find("GIVE", 1, true) then gave[#gave + 1] = t end end
local g2 = {} for i = math.max(1, #gave - 8), #gave do g2[#g2 + 1] = gave[i] end
local F = T.bestFill and T.bestFill() or {}
print(B.me, "fill", tostring(F.best) .. "/" .. tostring(F.cap), "| PremiumCurry lines:", table.concat(hits, " / "):sub(1, 600), "| recent gives:", table.concat(g2, " / "):sub(1, 900))
