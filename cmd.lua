--id:1796148320669
--to:Lightning_God121
local T = getgenv().SAB_TEAM
local L = {} for i = math.max(1, #T.log - 10), #T.log do L[#L + 1] = T.log[i] end
print(B.me, tostring(T.lim and T.lim.msg), "|", table.concat(L, " / "))
