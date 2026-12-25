--id:1798203240180
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
G.REGS=G.REGS or {} local RunS=game:GetService("RunService")
local reg=G.REGTAB
if not reg then local L=getgc(true) for i=1,#L do local o=L[i] if type(o)=="table" and rawlen(o)>20000 and o~=L then local a=0 for j=1,200 do if type(rawget(o,j))=="thread" then a=a+1 end end if a>3 then reg=o end end end L=nil end
print("getreg",type(getreg),"found",reg~=nil, reg and rawlen(reg)) if not reg then return end
G.REGTAB=reg
local heap=collectgarbage("count")
task.spawn(function() local rec={t=os.time(),heap=heap,len=rawlen(reg),ty={},th={},fn={},tb={}} local t=os.clock()
  local short=function(s) s=tostring(s) return s:match("[^%.]+%.[^%.]+$") or s:sub(-40) end
  for i=1,rec.len do local o=rawget(reg,i) local ty=typeof(o) rec.ty[ty]=(rec.ty[ty] or 0)+1
    if ty=="thread" then local st=coroutine.status(o) local k for lv=0,6 do local a,s,l,n=pcall(debug.info,o,lv,"sln") if not a or not s then break end if s~="[C]" then k=(k and k.." < " or "")..short(s)..":"..tostring(l) if lv>=4 then break end end end k=st.." "..(k or "-") rec.th[k]=(rec.th[k] or 0)+1
    elseif ty=="function" then local a,s,l,n=pcall(debug.info,o,"sln") local k=a and (short(s)..":"..tostring(l).." "..tostring(n)) or "?" rec.fn[k]=(rec.fn[k] or 0)+1
    elseif ty=="table" then local n=0 local ks={} for kk in next,o do n=n+1 if type(kk)=="string" then ks[#ks+1]=kk end if n>30 then break end end table.sort(ks) local k=table.concat(ks,",",1,math.min(5,#ks)) if k=="" then k="arr"..n end rec.tb[k]=(rec.tb[k] or 0)+1 end
    if i%50==0 and os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end
  end
  rec.done=os.time() G.REGS[#G.REGS+1]=rec end)
