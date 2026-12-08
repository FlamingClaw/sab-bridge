--id:1796708973140
--to:PINKYSAYSG
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local L = {}
local lg = SAB.S.log or SAB.LOG or {}
for i = math.max(1, #lg - 12), #lg do L[#L + 1] = tostring(lg[i]):sub(1, 100) end
local n = #T.log for i = math.max(1, n - 5), n do L[#L + 1] = "T " .. tostring(T.log[i]):sub(1, 100) end
print(B.me, table.concat(L, " / "))
