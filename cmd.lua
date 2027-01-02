--id:1798882214395
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM
if T.role=="main" then
 print("now",os.time())
 for _,p in ipairs({10460,18124,20120,13656,25444,7672,11312,24368,17036,13872,26552,17976,7376,11732,11748,16124,22776,26188}) do local o,c=pcall(readfile,"SAB/closer/boot_"..p..".txt") print("boot",p,o and tostring(c):gsub("\n"," | "):sub(1,200) or "none") end
 for _,f in ipairs(listfiles("SAB")) do print("f",f) end
end
print("== tlog",B.me,#T.log) for i=1,math.min(#T.log,T.role=="main" and 80 or 20) do print(tostring(T.log[i]):sub(1,170)) end
