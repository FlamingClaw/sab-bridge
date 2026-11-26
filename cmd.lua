--id:1795724484505
--to:o_oFlame3,FlamedYou2
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local t = {} for k, v in pairs(SAB.CFG.Targets) do if v then t[#t+1] = k end end table.sort(t)
local e = 0 for _, l in ipairs(T.log) do if l:lower():find("error") then e = e + 1 end end
print(B.me, "takes", tostring(T.takes), "| targets", table.concat(t, ","), "| Best", SAB.CFG.Best, "| free", tostring(T.peers and nil), "| mode", T.mode, "| errors", e)
