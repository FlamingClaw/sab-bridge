--id:1798151560217
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
print(B.me,"fill",T.fill.best,"wax",LP:GetAttribute("WaxingCount"),"$/s",("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"derby",tostring(T.clan.derbyMine),"pts",T.clan.points,"lvl",T.clan.level,"xp",T.clan.xp,"bank",T.bankT.msg,"saved",LP:GetAttribute("SavedBoosts"),"wrapready",LP:GetAttribute("WrapReady"))
local n=0 for i=#T.log,1,-1 do local l=T.log[i] if n<7 and (l:find("rror") or l:find("BANK") or l:find("BOOST") or l:find("WRAP REW") or l:find("stopped")) then n=n+1 print("  ",l:sub(1,170)) end end
