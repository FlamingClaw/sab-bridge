--id:1796958244216
--to:autofarmcash0
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local L = SAB.logAll or SAB.LOG or {}
local n = #L local out = {} for i = math.max(1, n - 14), n do out[#out+1] = tostring(L[i]):sub(1, 140) end
local tl = {} for i = math.max(1, #T.log - 8), #T.log do tl[#tl+1] = tostring(T.log[i]):sub(1, 140) end
print(B.me, "CHURN log:\n" .. table.concat(out, "\n") .. "\nTEAM:\n" .. table.concat(tl, "\n"))
