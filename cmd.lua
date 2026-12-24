--id:1798115143322
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local W=getgenv().__gw3 local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local h=nil pcall(function() local d=game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") d=d.data or d h=d.gw.derby.score.." mine "..d.gw.derby.mine.." h"..tostring(d.gw.derby.mineK.h).." r"..tostring(d.gw.derby.mineK.r) end)
print(B.me,"t",workspace:GetServerTimeNow(),"derby",h,"wx",LP:GetAttribute("WaxingCount"),"steady",LP:GetAttribute("SteadyIncomePerSecond"),"petinc",LP:GetAttribute("PetIncomeMult"),W and W.done,W and table.concat(W.ev," ; "):sub(1,1800))
