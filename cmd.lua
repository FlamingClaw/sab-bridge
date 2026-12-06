--id:1796521376864
--to:o_oFlame3
local SAB = getgenv().SAB
local W = SAB.PX.wishes() or {}
local o = {} for n, v in pairs(W) do o[#o + 1] = n .. "=" .. (type(v) == "table" and (function() local a = {} for k, x in pairs(v) do a[#a + 1] = k .. ":" .. tostring(x) end return "{" .. table.concat(a, ",") .. "}" end)() or tostring(v)) end table.sort(o)
local L = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("WISH") then L[#L + 1] = s:sub(1, 60) end end
local t = {} for i = math.max(1, #L - 4), #L do t[#t + 1] = L[i] end
print(B.me, "now", os.time(), table.concat(o, " "):sub(1, 700), "\nlast wishes:", table.concat(t, " / "))
