--id:1798202629609
--to:o_oFlame3
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
print(B.me,"fill",T.fill.best,"/",T.fill.cap,"waxing",LP:GetAttribute("WaxingCount"),"mode",T.mode,"team",SAB.TM.cur,SAB.TM.want,"mw",tostring(T.mainWantsBest and T.mainWantsBest()))
for i=math.max(1,#T.log-22),#T.log do print("  ",T.log[i]:sub(1,170)) end
local L=SAB.logAll or {} for i=math.max(1,#L-18),#L do local l=L[i] print("  C",(type(l)=="table" and (l.t or "") or tostring(l)):sub(1,150)) end
