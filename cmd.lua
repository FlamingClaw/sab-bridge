--id:1798894408739
--to:all
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local St=game:GetService("Stats")
local RunS=game:GetService("RunService")
local tags,sum={},0
for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v then sum=sum+v if v>15 then tags[#tags+1]=t.Name.."="..math.floor(v) end end end
print(B.me,"t",os.time(),"sumMB",math.floor(sum),table.concat(tags,","))
local cnt={HB=0,RS=0,ST=0,PR=0}
for k,s in pairs({HB="Heartbeat",RS="RenderStepped",ST="Stepped",PR="PreRender"}) do pcall(function() local en=0 local cs=getconnections(RunS[s]) for _,c in ipairs(cs) do if c.Enabled then en=en+1 end end cnt[k]=#cs.."/"..en end) end
print(" conns total/enabled HB",cnt.HB,"RS",cnt.RS,"ST",cnt.ST,"PR",cnt.PR)
local byc,n={},0
for _,d in ipairs(game:GetDescendants()) do n=n+1 byc[d.ClassName]=(byc[d.ClassName] or 0)+1 end
local L={} for k,v in pairs(byc) do L[#L+1]={k,v} end table.sort(L,function(a,b) return a[2]>b[2] end)
local o={} for i=1,12 do if L[i] then o[i]=L[i][1].."="..L[i][2] end end
print(" inst",n,"statInst",St.InstanceCount,table.concat(o," "))
if getgc then local ty={} local g=getgc(true) for _,v in ipairs(g) do local t=type(v) ty[t]=(ty[t] or 0)+1 end local p={} for k,v in pairs(ty) do p[#p+1]=k.."="..v end print(" gc",#g,table.concat(p," ")) g=nil end
print(" heapKB",math.floor(gcinfo()),"pf",T.pf.scopes,T.pf.troves,("%.1fms"):format(T.pf.ms),"root",tostring(T.pf.root~=nil))
-- frame times over 20 s
local ft,t0={},os.clock()
while os.clock()-t0<20 do ft[#ft+1]=RunS.Heartbeat:Wait() end
table.sort(ft) local s=0 local o80,o100,o200=0,0,0 for _,x in ipairs(ft) do s=s+x if x>0.08 then o80=o80+1 end if x>0.1 then o100=o100+1 end if x>0.2 then o200=o200+1 end end
print((" frames %d avg %.1f med %.1f p95 %.1f p99 %.1f max %.0f ms | >80 %d >100 %d >200 %d"):format(#ft,s/#ft*1000,ft[math.ceil(#ft*.5)]*1000,ft[math.ceil(#ft*.95)]*1000,ft[math.ceil(#ft*.99)]*1000,ft[#ft]*1000,o80,o100,o200))
local m={} for _,p in ipairs({"HeartbeatTime","HeartbeatTimeMs","PhysicsStepTime","PhysicsStepTimeMs","FrameTime","RenderCPUFrameTime","RenderGPUFrameTime","DataReceiveKbps","DataSendKbps","ContactsCount","MovingPrimitivesCount","SceneDrawcallCount"}) do local ok,v=pcall(function() return St[p] end) if ok and type(v)=="number" then m[#m+1]=p..("=%.4f"):format(v) end end
print(" stats",table.concat(m," "))
for _,l in ipairs(SAB.logAll or {}) do if tostring(l):find("health:",1,true) or tostring(l):lower():find("rejoin") then print("  ",tostring(l):sub(1,140)) end end
