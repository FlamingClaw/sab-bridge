--id:1798205979932
--to:all
local G=getgenv() local TM=G.SAB.TM local LP=game.Players.LocalPlayer local n=TM.glazeCount()
print(os.date("%H:%M:%S"),"team v"..tostring(G.SAB_TEAM.version),"fin",TM.finished,"gl",TM.glazed,"stack glazed",n,"inc",LP:GetAttribute("IncomePerSecond"),"luck%",tostring(LP:GetAttribute("LuckPercent")),"GLX",tostring(G.GLX~=nil),"placeTeam",tostring(TM.placeTeam and TM.placeTeam()))
