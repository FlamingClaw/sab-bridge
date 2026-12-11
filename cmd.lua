--id:1796962501061
--to:FlamedYou2,SeatOnMyPickle
local T = getgenv().SAB_TEAM
print(B.me, "v", T and T.version, "step", T and tostring(T.stepName), "tick ago", T and T.tickAt and math.floor(os.clock() - T.tickAt), "mode", T and tostring(T.mode):sub(1, 60))
