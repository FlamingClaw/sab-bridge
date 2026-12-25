--id:1798204173839
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
local EP=require(game:GetService("ReplicatedStorage").Packages.ExpressivePrompts) local root
for _,u in pairs(debug.getupvalues(EP.Init)) do if type(u)=="table" and rawget(u,"Trove") and rawget(u,"InnerScope") then root=u end end
local P={n=0,runs=0,on=true} G.MEMPRUNE=P
function P.run() local objs=rawget(root,"Trove")._objects local w,n=0,#objs
  for i=1,n do local e=objs[i] local o=e[1] if type(o)=="table" and rawget(o,"InnerScope")~=nil and rawget(o,"Trove")==nil then P.n=P.n+1 else w=w+1 if w~=i then objs[w]=e end end end
  for i=n,w+1,-1 do objs[i]=nil end P.runs=P.runs+1 return n,w end
local h0=collectgarbage("count") local t=os.clock() local n,w=P.run() print("pruned",n,"->",w,"ms",(os.clock()-t)*1000,"heap",h0/1024)
task.spawn(function() local lo=1e9 for i=1,40 do task.wait(1) lo=math.min(lo,collectgarbage("count")) end P.lo40=lo/1024
 while P.on and G.MEMPRUNE==P do task.wait(60) if P.on then pcall(P.run) end end end)
