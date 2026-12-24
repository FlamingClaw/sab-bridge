--id:1798117483843
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local W = getgenv().LOGREV local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
if not W then print(B.me, "no recorder") return end
local L = {}
local function h(n, t) local o = {} for i = 0, 60 do if t[i] then o[#o + 1] = (i / 10) .. ":" .. t[i] end end L[#L + 1] = n .. " n=" .. (t.n or 0) .. " avg=" .. string.format("%.3f", (t.s or 0) / math.max(1, t.n or 0)) .. " max=" .. string.format("%.1f", t.hi or 0) .. " [" .. table.concat(o, " ") .. "]" end
L[#L + 1] = "sec " .. math.floor(tick() - W.t0) .. " frame " .. string.format("%.4f", W.dt.s / math.max(1, W.dt.n)) .. " worst " .. string.format("%.2f", W.dt.hi) .. " rolls " .. SAB.S.rolls .. " pulls " .. tostring(T.dp and T.dp.pulls) .. " lua " .. math.floor(gcinfo()) .. " run " .. tostring(SAB.S.running) .. " " .. tostring(SAB.S.reason)
h("ENABLED->PULL", W.gaps) h("PULL CYCLE", W.cyc) h("ROLL GAP", W.roll)
for k, e in pairs(W.inc) do L[#L + 1] = ("INC %s n=%d avg=%.4g last=%.4g"):format(k, e.n, e.s / math.max(1, e.n), e.last or 0) end
print(B.me .. "\n" .. table.concat(L, "\n"))
local o = {} for _, e in ipairs(W.ev) do o[#o + 1] = ("%.2f\t%s\t%s"):format(e[1], e[2], tostring(e[3])) end
B.post("ev", table.concat(o, "\n"))
