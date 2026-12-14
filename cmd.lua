--id:1797278008095
--to:o_oFlame3
local SAB = getgenv().SAB local C, TM = SAB.CFG, SAB.TM
local names = {} for _, t in ipairs(TM.teams()) do names[#names+1] = t.name end
local lg = {} local L = SAB.S.log or SAB.LOG or {}
print(B.me, "Teams", tostring(C.Teams), "glazeT", tostring(C.TeamGlaze), "waxT", tostring(C.TeamWax), "fullT", tostring(C.TeamFull), "normT", tostring(C.TeamNormal), "lead", tostring(C.GlazeLead),
  "| saved:", table.concat(names, ","), "| now:", TM.current(), "| glazed", TM.glazed, "finished", TM.finished, "switches", TM.switches, "msg", tostring(TM.msg):sub(1, 100))
