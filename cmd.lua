--id:1798577619024
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM local PF=getgenv().SAB.PF
print("@@",B.me,os.time(),os.date("%H:%M:%S"),"up",math.floor(os.clock()-T.loadedAt),"memReal",PF.memReal,"pid",T.myPid())
local o={} for l in readfile("SAB/stats/"..T.me..".csv"):sub(-3000):gmatch("[^\n]+") do local t,m=l:match("^(%d+),.*,(%d+)$") t=tonumber(t) if t and t>=1798567200 then local d=l:match("^%d+,[^,]*,[^,]*,([^,]*)") o[#o+1]=os.date("%H:%M",t).."="..tostring(d) end end
print("ST",table.concat(o," "):sub(1,290))
if T.role=="main" then print(readfile("SAB/closer/look.txt")) print(readfile("SAB/closer/helper.txt")) print(readfile("SAB/closer/log.txt"):sub(-200)) end
