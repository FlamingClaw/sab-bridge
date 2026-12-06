--id:1796520793407
--to:all
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local L = {}
for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("dopt") or s:find("ish") or s:find("PET") then L[#L + 1] = s:sub(1, 110) end end
local o = {} for i = math.max(1, #L - 8), #L do o[#o + 1] = L[i] end
local cp = {} for n, v in pairs(SAB.CFG.Pets or {}) do if type(v) == "table" and (v.a or v.w or v.s) then cp[#cp + 1] = n .. "(a=" .. tostring(v.a) .. ",w=" .. tostring(v.w) .. ",s=" .. tostring(v.s) .. ")" end end table.sort(cp)
print(B.me, "CFG.Pets:", table.concat(cp, " "):sub(1, 700), "\n  " .. table.concat(o, "\n  "))
