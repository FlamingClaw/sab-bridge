--id:1797102375779
--to:all
local SAB = getgenv().SAB
local ad = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("ADMIN") or s:find("GRABBED") then ad[#ad+1] = s:sub(1, 80) end end
local o = {} for i = math.max(1, #ad - 5), #ad do o[#o+1] = ad[i] end
print(B.me, "got", SAB.SH.got, "miss", SAB.SH.miss, "thread", getgenv().SAB_SHOWER_N, "| " .. table.concat(o, " / "))
