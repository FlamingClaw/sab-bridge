--id:1796712098577
--to:trashgame6o9
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local FU = SAB.FU
local p = {} pcall(function() for _, c in ipairs(FU.plan()) do p[#p + 1] = c.team .. ":" .. c.role .. " gain " .. ("%.3f"):format(c.gain) end end)
print(B.me, "full", tostring(T.full), "teamOn", tostring(T.derbyTeamOn()), "AutoBuild", tostring(SAB.CFG.AutoBuild), "Teams", tostring(SAB.CFG.Teams), "| buildMsg", tostring(FU.buildMsg), "| plan", table.concat(p, " ; "), "| editing", tostring(SAB.TM.editing), "quiet", tostring(FU.quiet()))
