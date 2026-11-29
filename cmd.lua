--id:1795939894950
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local C = SAB.CFG
local F = T.bestFill and T.bestFill() or {}
local w = {} for k in pairs(C.WaxOk or {}) do w[#w + 1] = k end table.sort(w)
local n = {} for k in pairs(SAB.IX and SAB.IX.need or {}) do n[#n + 1] = k end table.sort(n)
local L = {} for i = math.max(1, #T.log - 6), #T.log do L[#L + 1] = T.log[i] end
print(B.me, "best", tostring(T.BEST), "| fill", tostring(F.best) .. "/" .. tostring(F.cap), "entries", tostring(F.entries), "| NoWax", tostring(C.NoWax), "| WaxOk", table.concat(w, ","),
  "| AutoIndex", tostring(C.AutoIndex), "| need", table.concat(n, ","), "| status", tostring(SAB.S.reason):sub(1, 70), "| mode", tostring(T.mode), "| log:", table.concat(L, " / "):sub(1, 900))
