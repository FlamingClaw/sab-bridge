--id:1796902680106
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local seen = {} for kk, n in pairs(T.ask.seen) do seen[#seen+1] = kk .. "=" .. n end table.sort(seen, function(a, b) return tonumber(a:match("%d+$")) > tonumber(b:match("%d+$")) end)
local A = T.clan.asks or {}
local rows = {} for _, r in ipairs(A.rows or {}) do rows[#rows+1] = tostring(r.n) .. ":" .. tostring(r.b) .. (r.mine and "(mine)" or "") .. (r.here and "" or "(away)") end
local errs = 0 for i = 1, #T.log do if tostring(T.log[i]):find("error") then errs = errs + 1 end end
local n = #T.log local L = {} for i = math.max(1, n - 2), n do L[#L+1] = tostring(T.log[i]):sub(1, 90) end
print(B.me, "err", errs, "| dp", T.dp.pulls, "| ask: made", T.ask.made, "ans", T.ask.answered, "msg", T.ask.msg, "| nextAt in", math.floor((tonumber(A.nextAt) or 0) - workspace:GetServerTimeNow()), "| rows", table.concat(rows, ","), "| seen", table.concat(seen, ","):sub(1, 120), "| ", table.concat(L, " / "))
