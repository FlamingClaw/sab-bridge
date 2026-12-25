--id:1798203059037
--to:PINKYSAYSG
-- one getgc sample on this account, classified 3 ms per frame; keeps only counts
local G=getgenv() if B.me~="PINKYSAYSG" then print(B.me,"skip") return end
G.MEMS=G.MEMS or {} if G.MEMS.busy then print("busy") return end G.MEMS.busy=true
local h0=collectgarbage("count")
local c0=os.clock() local ok,L=pcall(getgc,true) local dt=os.clock()-c0
if not ok then G.MEMS.busy=nil print("getgc failed",L) return end
local N=#L local rec={t=os.time(),heap=h0,n=N,call=dt,c={},b={},ty={}}
local RunS=game:GetService("RunService")
task.spawn(function()
  local C,Bt=rec.c,rec.b local t=os.clock()
  local short=function(s) s=tostring(s) return s:match("[^%.]+%.[^%.]+$") or s:sub(-40) end
  for i=1,N do local o=L[i] local ty=type(o) rec.ty[ty]=(rec.ty[ty] or 0)+1 local k,sz
    if ty=="function" then local okI,s,l,n=pcall(debug.info,o,"sln") k="F "..(okI and (short(s)..":"..tostring(l).." "..tostring(n)) or "?") sz=60
    elseif ty=="thread" then local okI,s,l=pcall(debug.info,o,1,"sl") local st=coroutine.status(o) if okI and s=="[C]" then local a,s2,l2=pcall(debug.info,o,2,"sl") if a and s2 then s,l=s2,l2 end end k="T "..st.." "..(okI and s and short(s)..":"..tostring(l) or "-") sz=1000
    elseif ty=="table" then local n,arr=0,rawlen(o) local ks={} for kk,vv in next,o do n=n+1 if type(kk)=="string" and #ks<40 then ks[#ks+1]=kk end if n>=5000 then break end end
      local nk=n-arr if #ks>0 and #ks<=12 then table.sort(ks) k="S "..table.concat(ks,",",1,math.min(#ks,6)) elseif #ks>12 then k="S big"..#ks else local fk,fv=next(o) k="A "..(n==0 and "empty" or (typeof(fk)..">"..typeof(fv)..(n<8 and n or n<64 and "<64" or n<1000 and "<1k" or ">=1k"))) end
      sz=48+arr*16+math.max(0,nk)*32
    else k=ty.." "..typeof(o) sz=40 end
    C[k]=(C[k] or 0)+1 Bt[k]=(Bt[k] or 0)+sz
    if i%50==0 and os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end
  end
  L=nil rec.done=os.time() G.MEMS[#G.MEMS+1]=rec G.MEMS.busy=nil
end)
L=L
print(B.me,"objects",N,"getgc took",math.floor(dt*1000),"ms heap MB",math.floor(h0/1024),"after",math.floor(collectgarbage("count")/1024))
