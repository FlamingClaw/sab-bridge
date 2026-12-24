--id:1798117892722
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
print(B.me,"v"..T.version,"job",game.JobId:sub(1,6),"fill",T.fill.best,"wax",LP:GetAttribute("WaxingCount"),"$/s",("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"fps",math.floor(SAB.PF.fps or 0),"run",tostring(SAB.S.running),"|",tostring(T.mode):sub(1,70),"| derby",tostring(T.clan.derbyMine),"pts",T.clan.points,"lvl",T.clan.level,"xp",T.clan.xp)
