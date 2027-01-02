--id:1798882316734
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM
local a,b=T.reopenProven(os.time())
print("##",B.me,os.date("%H:%M:%S"),"memReal",getgenv().SAB.PF.memReal,"up",math.floor(os.clock()-T.loadedAt),"proven",tostring(a),tostring(b),"msg",tostring(T.rc.msg))
if T.role=="main" then
 local L={} for _,f in ipairs(listfiles("SAB/closer")) do if f:find("boot_") then local o,c=pcall(readfile,f) local t=o and tonumber(tostring(c):match("t=(%d+)")) if t then L[#L+1]={t,f:match("boot_(%d+)")} end end end
 table.sort(L,function(x,y) return x[1]<y[1] end)
 for _,x in ipairs(L) do if x[1]>1798660000 then print("boot",os.date("%m-%d %H:%M:%S",x[1]),x[2]) end end
 for _,f in ipairs({"SAB/closer/trial.txt","SAB/closer/unattached.txt"}) do print(f,pcall(readfile,f)) end
 print(readfile("SAB/closer/helper.txt"),os.time())
end
