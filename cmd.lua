--id:1798894306374
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local o={} for i=1,15 do local a,b=T.freeStations() o[#o+1]=tostring(a).."/"..tostring(b).."w"..tostring(LP:GetAttribute("WaxingCount")) task.wait(2) end
print(B.me,os.date("%H:%M:%S"),table.concat(o," "),"derby msg",tostring(T.dw.msg):sub(1,120),"err",tostring(T.dw.err))
