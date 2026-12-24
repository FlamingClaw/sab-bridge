--id:1798119216587
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local W = getgenv().LOGREV local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
if not W then print(B.me, "no recorder") return end
local L = {}
local sec = tick() - W.t0
L[1] = ("sec %d frame %.4f worst %.2f | rolls %d | targets %d lost %s | held-for-glaze %.0fs seat %.0fs | bought %d placed %d"):format(sec, W.dt.s / math.max(1, W.dt.n), W.dt.hi, SAB.EV.seq - W.seq0, W.tg, table.concat(W.lost, ","), W.hold, W.seat, SAB.S.bought, SAB.S.placed)
local names = {} for n in pairs(W.H) do names[#names + 1] = n end table.sort(names)
for _, n in ipairs(names) do local t = W.H[n] local o = {} for i = 0, 60 do if t[i] then o[#o + 1] = (i / 10) .. ":" .. t[i] end end L[#L + 1] = ("%s n=%d avg=%.3f sum=%.0f max=%.1f [%s]"):format(n, t.n, t.s / t.n, t.s, t.hi, table.concat(o, " ")) end
local o = {} for k, v in pairs(W.team) do o[#o + 1] = ("%s %.0fs"):format(k, v) end L[#L + 1] = "TEAM TIME " .. table.concat(o, " ")
for k, e in pairs(W.inc) do L[#L + 1] = ("INC %s n=%d avg=%.4g last=%.4g"):format(k, e.n, e.s / math.max(1, e.n), e.last or 0) end
if W_STOP then W.stop() getgenv().LOGREV = nil L[#L + 1] = "recorder stopped and removed" end
print(B.me .. "\n" .. table.concat(L, "\n"))
local e2 = {} for _, e in ipairs(W.ev) do e2[#e2 + 1] = ("%.2f\t%s\t%s"):format(e[1], e[2], tostring(e[3])) end
B.post("ev", "start " .. os.date("%H:%M:%S", math.floor(W.t0)) .. "\n" .. table.concat(e2, "\n") .. "\nLOG\n" .. table.concat(SAB.logAll, "\n"))
