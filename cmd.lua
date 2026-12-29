--id:1798523782670
--to:o_oFlame3
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
print(B.me,os.date("%H:%M:%S"),"tier",T.dw.tier,"live",T.dw.live,"n",T.dw.n,"base",tostring(T.dw.base),"tierUp ago",T.dw.tierUp and math.floor(os.clock()-T.dw.tierUp),"free",table.concat({T.freeStations()},"/"),"mode",tostring(T.mode):sub(1,120))
for i,t in ipairs(T.DW_TIERS) do print("tier",i,t.rar,t.secs) end
for i=1,#S.logAll do print("L",tostring(S.logAll[i]):sub(1,120)) end
for i=math.max(1,#T.log-12),#T.log do print("t",tostring(T.log[i]):sub(1,170)) end
