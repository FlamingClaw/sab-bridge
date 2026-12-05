--id:1796488952247
--to:PINKYSAYSG
local T = getgenv().SAB_TEAM
local L = {} for i = math.max(1, #T.log - 10), #T.log do L[#L + 1] = T.log[i] end
print(B.me, tostring(T.lim and T.lim.msg), "|", table.concat(L, " / "))
