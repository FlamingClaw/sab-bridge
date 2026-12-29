--id:1798577510667
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM local PF=getgenv().SAB.PF
print("@@",B.me,os.time(),os.date("%H:%M:%S"),"up",math.floor(os.clock()-T.loadedAt),"memReal",PF.memReal,"pid",T.myPid())
for i=1,math.min(#T.log,9) do print("L",tostring(T.log[i]):sub(1,230)) end
if T.role=="main" then
 print(readfile("SAB/closer/look.txt")) print(readfile("SAB/closer/helper.txt"))
 local lg=readfile("SAB/closer/log.txt") for l in lg:gmatch("[^\r\n]+") do if not l:find("window pid") then print("C "..l) end end
 for _,f in ipairs(listfiles("SAB")) do print("S",tostring(f):match("[^/\\]+$")) end
end
