--id:1798203921705
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
G.SCO={} local RunS=game:GetService("RunService") local R=G.SCO
local L=getgc(true) local N=#L
local sc,jan,src={}, {}, {}
task.spawn(function() local t=os.clock()
 local scopes={} local nj=0 local jp={}
 for i=1,N do local o=L[i]
  if type(o)=="table" then
    if rawget(o,"InnerScope") and rawget(o,"ScopedObjects")~=nil then scopes[#scopes+1]=o
    elseif rawget(o,"_cleaning")~=nil and rawget(o,"_objects")~=nil then nj=nj+1 if #jp<4 or nj%5000==0 then local mt=getmetatable(o) local s="" local idx=mt and rawget(mt,"__index") for k,v in next,(type(idx)=="table" and idx or mt or {}) do if type(v)=="function" then local a,sr,l=pcall(debug.info,v,"sl") s=tostring(sr)..":"..tostring(l) break end end jp[#jp+1]=s end end
  elseif type(o)=="function" then local a,s=pcall(debug.info,o,"s") if a and s:find("Memory.Scope",1,true) and not src[s] then src[s]=true end end
  if i%60==0 and os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end
 end
 R.n=#scopes R.nj=nj R.jp=jp R.src=src
 -- what do scopes hold
 local h,ex={}, {}
 for i,s in ipairs(scopes) do local so=rawget(s,"ScopedObjects") local nn,k={}, "" if type(so)=="table" then local c={} for kk,v in next,so do local x=typeof(v)=="Instance" and v.ClassName..":"..v.Name or typeof(kk)=="Instance" and "k"..kk.ClassName..":"..kk.Name or typeof(v) c[x]=(c[x] or 0)+1 end for x,n in pairs(c) do nn[#nn+1]=x.."x"..n end table.sort(nn) k=table.concat(nn,",",1,math.min(8,#nn)) end
   h[k]=(h[k] or 0)+1 if not ex[k] then local ks={} for kk,v in next,s do ks[#ks+1]=tostring(kk).."="..typeof(v) end ex[k]=table.concat(ks," "):sub(1,300) end
   if i%20==0 and os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end end
 R.h=h R.ex=ex R.done=true L=nil end)
task.wait(20)
print("done",R.done,"scopes",R.n,"janitors",R.nj,"jan code",table.concat(R.jp or {}," ; "))
for s in pairs(R.src or {}) do print("src",s) end
local l={} for k,v in pairs(R.h or {}) do l[#l+1]={v,k} end table.sort(l,function(a,b) return a[1]>b[1] end) for i=1,math.min(15,#l) do print("  ",l[i][1],l[i][2]:sub(1,300)) if i<4 then print("      ",R.ex[l[i][2]]) end end
