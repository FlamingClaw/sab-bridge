--id:1798577548428
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM local PF=getgenv().SAB.PF
print("@@",B.me,os.time(),os.date("%H:%M:%S"),"up",math.floor(os.clock()-T.loadedAt),"memReal",PF.memReal,"unattachedAt",tostring(T.unattachedMsg))
if T.role=="main" then
 print(readfile("SAB/closer/look.txt"))
 for l in readfile("SAB/team_health.txt"):sub(-3000):gmatch("[^\r\n]+") do print("H "..l) end
 for _,d in ipairs({"SAB/stats","SAB/team","SAB/bridge"}) do for _,f in ipairs(listfiles(d)) do local s=tostring(f):match("[^/\\]+$") if not s:lower():find("token") then print("D",d,s) end end end
end
