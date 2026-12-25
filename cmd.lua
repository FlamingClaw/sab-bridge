--id:1798232935323
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T=G.SAB_TEAM
if B.me=="FlamedYou2" then G.SAB_TEAM_DERBYWAX=false if T.dw then T.dw.n=0 T.dw.want=false for k in pairs(T.derbyWaxKeys()) do G.SAB.CFG.Targets[k]=nil end end if G.DWO then G.DWO.id=nil end pcall(G.SAB.saveConfig,"acct_"..B.me) T.goOffline(true) end
if G.DWO then G.DWO.id=nil end
task.wait(18) print(B.me,"closing:",tostring(T.off.on),tostring(T.off.msg),"held",tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")))
