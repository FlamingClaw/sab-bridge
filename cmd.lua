--id:1796501923903
--to:o_oFlame3
-- After a game update: what is new, and where every account stands on it (Dec 5, team v46).
-- Main: rarities in the game's order with their butters and best income, butters not in
-- SAB/team/si_known.txt (written before the update), the best rollable butter, new crates.
-- Every account: team's BEST, the main's wax pause, CHURN's index needs (missing / waxing).
local RS = game:GetService("ReplicatedStorage")
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local SI = require(RS.Modules.SquishyInfo)
local IX = SAB and SAB.IX
local need = {} for k in pairs(IX and IX.need or {}) do need[#need + 1] = k end table.sort(need)
local wax = {} for k in pairs(IX and IX.waxing or {}) do wax[#wax + 1] = k end table.sort(wax)
local nb = {} for k in pairs(T and T.newButters or {}) do nb[#nb + 1] = k end table.sort(nb)
print(B.me, "team v" .. tostring(T and T.version), "| BEST", tostring(T and T.BESTNAME), "| paused", tostring(T and T.paused), "done", tostring(T and T.pauseDone),
  "| new", #nb, table.concat(nb, ","), "| index missing", #need, table.concat(need, ","):sub(1, 300), "| waxing", table.concat(wax, ","):sub(1, 200))
if B.me ~= "o_oFlame3" then return end
local ARR = (T and T.ARR) or require(RS.Modules.AutoRollRules)
local by = {}
for n, v in pairs(SI) do
  if type(v) == "table" then
    local r = tostring(v.rarity)
    by[r] = by[r] or { n = 0, top = 0, topName = "", names = {} }
    local e = by[r]
    e.n = e.n + 1
    e.names[#e.names + 1] = n:gsub("Butter$", "") .. (ARR.tierOf and ARR.tierOf[n] and "" or "*")
    if (tonumber(v.income) or 0) > e.top then e.top, e.topName = tonumber(v.income), n end
  end
end
local order = (T and T.RANKS) or {}
local seen, L = {}, {}
for _, r in ipairs(order) do if by[r] then seen[r] = true L[#L + 1] = ("%s(%d, top %s %.3g/s)"):format(r, by[r].n, by[r].topName, by[r].top) end end
for r, e in pairs(by) do if not seen[r] then L[#L + 1] = ("%s(%d, top %s %.3g/s) [not ranked]"):format(r, e.n, e.topName, e.top) end end
print("RARITIES weakest up:", table.concat(L, " | "))
for _, r in ipairs({ order[#order], order[#order - 1] }) do
  if by[r] then table.sort(by[r].names) print("  " .. r .. ":", table.concat(by[r].names, ", "), "(* = not in Auto Roll)") end
end
local ok, CI = pcall(require, RS.Modules.CrateInfo)
local cr = {} for n in pairs(ok and type(CI) == "table" and type(CI.crates) == "table" and CI.crates or {}) do cr[#cr + 1] = n end table.sort(cr)
print("CRATES:", table.concat(cr, ", "))
