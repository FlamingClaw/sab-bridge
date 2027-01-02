--id:1798882279541
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM
print("##",B.me,os.date("%H:%M:%S"),"memReal",getgenv().SAB.PF.memReal)
if T.role=="main" then
 for _,a in ipairs({"o_oFlame3","FlamedYou2","Lightning_God121","trashgame6o9","PINKYSAYSG","Trashgame6o9o"}) do
  local c=readfile("SAB/stats/"..a..".csv") local p,n=nil,0 print("stat",a)
  for l in c:gmatch("[^\n]+") do local t=tonumber(l:match("^(%d+)")) if t then if p and t>1798560000 and (t-p>660 or t-p<560) then print("  gap",os.date("%m-%d %H:%M:%S",p),os.date("%m-%d %H:%M:%S",t),t-p) end p=t end end
 end
 print(readfile("SAB/closer/look.txt"))
end
