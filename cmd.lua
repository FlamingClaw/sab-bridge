--id:1796501982839
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local C = SAB.CFG
local tg = {} for k in pairs(C.Targets) do tg[#tg + 1] = k end table.sort(tg)
local wo = {} for k in pairs(C.WaxOk or {}) do wo[#wo + 1] = k end table.sort(wo)
local fi = {} for k in pairs(T.feed and T.feed.idx or {}) do fi[#fi + 1] = k end
local qs = {}
pcall(function() for k, v in pairs(T.pass or {}) do if type(v) ~= "table" then qs[#qs + 1] = k .. "=" .. tostring(v) end end end)
local L = {} for i = math.max(1, #T.log - 8), #T.log do L[#L + 1] = tostring(T.log[i]):sub(1, 120) end
print(B.me, "Targets:", table.concat(tg, ","), "| WaxOk:", table.concat(wo, ","), "| NoWax", tostring(C.NoWax), "| feed.idx:", table.concat(fi, ","), "| AutoIndex", tostring(C.AutoIndex), "| status", tostring(SAB.S.reason), "\n" .. table.concat(L, "\n"))
