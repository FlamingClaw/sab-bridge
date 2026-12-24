--id:1798151999599
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local St = game:GetService("Stats")
local SAB = getgenv().SAB
local o = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok, v = pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v > 6 then o[#o + 1] = { t.Name, v } end end
table.sort(o, function(a, b) return a[2] > b[2] end)
local s = {} for i = 1, math.min(12, #o) do s[i] = o[i][1] .. "=" .. math.floor(o[i][2]) end
local function cnt(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
local PF = SAB.PF
local inst = 0 pcall(function() inst = St.InstanceCount end)
print(B.me, os.date("%H:%M:%S"), "up", math.floor((tick() - SAB.S.boot) / 60), "total", math.floor(St:GetTotalMemoryUsageMb()), "gc", math.floor(gcinfo() / 1024), "inst", inst, "|", table.concat(s, " "), "| unseen", cnt(PF.unseen), "bb", cnt(PF.bb), "fx", cnt(PF.fx), "quiet", cnt(PF.quiet), "calmed", #PF.calmed, "dropped", PF.dropped, "ws", #workspace:GetChildren())

do local T = getgenv().SAB_TEAMlocal SAB = getgenv().SAB local TM = SAB.TM
print("T", T.version, "fin", TM.finished, "glazed", TM.glazed, "switches", TM.switches, "next", TM.msg, "lead", SAB.CFG.GlazeLead, "asked", T.dp and T.dp.asked, "pulls", T.dp and T.dp.pulls, "rolls", SAB.S.rolls, "bought", SAB.S.bought, "placed", SAB.S.placed, "rg", T.rg and T.rg.n, "fails", SAB.S.placeFails, "later", (function() local n = 0 for _ in pairs(TM.later) do n = n + 1 end return n end)(), "hxskip", SAB.HX.skipN) end
local W = getgenv().LOGREV local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
if not W then print(B.me, "no recorder") return end
local L = {}
local sec = tick() - W.t0
L[1] = ("sec %d frame %.4f worst %.2f | rolls %d | targets %d lost %s | held-for-glaze %.0fs seat %.0fs | bought %d placed %d"):format(sec, W.dt.s / math.max(1, W.dt.n), W.dt.hi, SAB.EV.seq - W.seq0, W.tg, table.concat(W.lost, ","), W.hold, W.seat, SAB.S.bought, SAB.S.placed)
local names = {} for n in pairs(W.H) do names[#names + 1] = n end table.sort(names)
for _, n in ipairs(names) do local t = W.H[n] local o = {} for i = 0, 60 do if t[i] then o[#o + 1] = (i / 10) .. ":" .. t[i] end end L[#L + 1] = ("%s n=%d avg=%.3f sum=%.0f max=%.1f [%s]"):format(n, t.n, t.s / t.n, t.s, t.hi, table.concat(o, " ")) end
local o = {} for k, v in pairs(W.team) do o[#o + 1] = ("%s %.0fs"):format(k, v) end L[#L + 1] = "TEAM TIME " .. table.concat(o, " ")
for k, e in pairs(W.inc) do L[#L + 1] = ("INC %s n=%d avg=%.4g last=%.4g"):format(k, e.n, e.s / math.max(1, e.n), e.last or 0) end
W.stop() getgenv().LOGREV = nil L[#L + 1] = "recorder stopped and removed, ran to " .. math.floor(W.dt.s) .. " s"
print(B.me .. "\n" .. table.concat(L, "\n"))
local e2 = {} for _, e in ipairs(W.ev) do e2[#e2 + 1] = ("%.2f\t%s\t%s"):format(e[1], e[2], tostring(e[3])) end
B.post("ev", "start " .. os.date("%H:%M:%S", math.floor(W.t0)) .. "\n" .. table.concat(e2, "\n") .. "\nLOG\n" .. table.concat(SAB.logAll, "\n"))
