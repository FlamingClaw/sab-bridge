--id:1798925812076
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local n,f=0,0 for _,t in ipairs(getgc(true)) do if type(t)=="table" and rawget(t,2)=="K" and rawget(t,10)=="Oc" and rawget(t,12)=="Dc" then f=f+1 if rawget(t,11)=="No" then t[11]="N" n=n+1 end end end
print(B.me,os.date("%H:%M:%S"),"tables",f,"patched",n) local S=getgenv().SAB S.S.noCashUntil=0
task.wait(25) print(B.me,"reason",tostring(S.S.reason):sub(1,120)) local A=S.logAll for i=math.max(1,#A-25),#A do local l=tostring(type(A[i])=="table" and (A[i].text or A[i][2] or A[i][1]) or A[i]) if l:find("Banana") or l:find("Pancake") or l:find("stuck") then print("  ",l:sub(1,120)) end end
