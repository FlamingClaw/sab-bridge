--id:1798894959469
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM
local f for _,l in ipairs(T.log) do if tostring(l):find("TEAM v%d") then f=l end end
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"load line",tostring(f):sub(1,60),"upmin",math.floor(time()/60),"job",game.JobId:sub(1,8),"err",tostring(T.errLast),"pulls",tostring(T.unstick.pulls),"nlog",#T.log)
