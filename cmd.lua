--id:1798882250484
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM
print("##",B.me,os.date("%H:%M:%S"),"memReal",getgenv().SAB.PF.memReal,"up",math.floor(os.clock()-T.loadedAt))
if T.role=="main" then
 for _,f in ipairs({"SAB/going_offline.txt","SAB/closer/look.txt","SAB/closer/helper.txt","SAB/team_health.txt"}) do local o,c=pcall(readfile,f) print("==",f,o and #c) print(o and tostring(c):sub(-2500) or "none") end
 for _,d in ipairs({"SAB/stats","SAB/team"}) do for _,f in ipairs(listfiles(d)) do local o,c=pcall(readfile,f) print("f",f,o and #c, o and tostring(c):sub(1,80):gsub("\n"," | ")," ... ",o and tostring(c):sub(-100):gsub("\n"," | ")) end end
end
