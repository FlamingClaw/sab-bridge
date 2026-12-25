--id:1798204274407
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
if G.MEMPRUNE then G.MEMPRUNE.on=false end
local EP=require(game:GetService("ReplicatedStorage").Packages.ExpressivePrompts) local root
for _,u in pairs(debug.getupvalues(EP.Init)) do if type(u)=="table" and rawget(u,"Trove") and rawget(u,"InnerScope") then root=u end end
local P={scopes=0,troves=0,runs=0,on=true,ms=0} G.MEMPRUNE=P
local function isTrove(o) return type(o)=="table" and rawget(o,"_cleaning")~=nil and type(rawget(o,"_objects"))=="table" end
local function sweep(tr,deadFn,key) if rawget(tr,"_cleaning") then return end local objs=rawget(tr,"_objects") local w,n=0,#objs
  for i=1,n do local e=objs[i] if deadFn(e[1]) then P[key]=P[key]+1 else w=w+1 if w~=i then objs[w]=e end end end
  for i=n,w+1,-1 do objs[i]=nil end end
local function deadScope(o) return type(o)=="table" and rawget(o,"InnerScope")~=nil and rawget(o,"Trove")==nil end
local function deadTrove(o) return isTrove(o) and rawget(o,"_cleaning")==false and next(rawget(o,"_objects"))==nil end
local vals={} for _,v in pairs(EP.Config) do if type(v)=="table" and type(rawget(v,"Destroy"))=="function" then for _,u in pairs(debug.getupvalues(rawget(v,"Destroy"))) do if isTrove(u) then vals[#vals+1]=u end end end end
function P.run() local t=os.clock() sweep(rawget(root,"Trove"),deadScope,"scopes") for _,tr in ipairs(vals) do sweep(tr,deadTrove,"troves") end P.ms=(os.clock()-t)*1000 P.runs=P.runs+1 end
local tot=0 for _,tr in ipairs(vals) do tot=tot+#rawget(tr,"_objects") end
print("config values",#vals,"entries held",tot) P.run()
local t2=0 for _,tr in ipairs(vals) do t2=t2+#rawget(tr,"_objects") end print("after",t2,"scopes",P.scopes,"troves",P.troves,"ms",P.ms)
task.spawn(function() while P.on and G.MEMPRUNE==P do task.wait(60) if P.on then pcall(P.run) end end end)
