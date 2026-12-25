--id:1798204331457
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
local L=getgc(true) local N=#L local sc,tr,t2=0,0,0 local RunS=game:GetService("RunService") local t=os.clock() local rest={}
for i=1,N do local o=L[i] if type(o)=="table" then if rawget(o,"InnerScope") and rawget(o,"ScopedObjects") then sc=sc+1 elseif rawget(o,"_cleaning")~=nil then tr=tr+1 end end if i%80==0 and os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end end
L=nil print("scopes in heap",sc,"troves",tr,"N",N,"heap",collectgarbage("count")/1024,"low after prune",G.MEMPRUNE and G.MEMPRUNE.lo40,"pruned",G.MEMPRUNE and G.MEMPRUNE.n)
