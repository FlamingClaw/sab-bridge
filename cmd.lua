--id:1796497873970
--to:trashgame6o9
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local L = {} for i = math.max(1, #T.log - 15), #T.log do L[#L + 1] = tostring(T.log[i]):sub(1, 140) end
local C = {} for i = math.max(1, #(SAB.logAll or {}) - 12), #(SAB.logAll or {}) do C[#C + 1] = tostring(SAB.logAll[i]):sub(1, 140) end
local h = game:GetService("LogService"):GetLogHistory()
local first
for i, e in ipairs(h) do if tostring(e.message):find("stack overflow") then first = i break end end
local pre = {}
if first then for i = math.max(1, first - 8), first do pre[#pre + 1] = tostring(h[i].message):sub(1, 160) end end
print(B.me, "mode", tostring(T.mode), "| status", tostring(SAB.S.reason), "\nTEAM:\n" .. table.concat(L, "\n") .. "\nCHURN:\n" .. table.concat(C, "\n") .. "\nBEFORE FIRST OVERFLOW (" .. tostring(first) .. "/" .. #h .. "):\n" .. table.concat(pre, "\n"))
