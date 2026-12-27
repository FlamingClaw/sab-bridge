--id:1798407524471
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local St=game:GetService("Stats") local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local S,PF,U,CFG=SAB.S,SAB.PF,SAB.U,SAB.CFG
local RS=game:GetService("RunService") local LP=game.Players.LocalPlayer local clk=os.clock
local function tagsum() local s,o=0,{} for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v then s=s+v if v>20 then o[#o+1]=t.Name.."="..math.floor(v) end end end return s,table.concat(o," ") end
local s,o=tagsum() print(B.me,"t",os.time(),"total",math.floor(St:GetTotalMemoryUsageMb()),"tagSum",math.floor(s),"heap",math.floor(gcinfo()/1024),"inst",St.InstanceCount) print(" tags",o)
local function src(c) local x="?" pcall(function() x=debug.info(c.Function,"s") end) return tostring(x):match("([^%.]+)$") end
local function cc(sig) local n,by=0,{} for _,c in ipairs(getconnections(sig)) do if c.Enabled~=false then n=n+1 local k=src(c) by[k]=(by[k] or 0)+1 end end return n,by.StateManager or 0,by.Spring or 0 end
local a1,a2=cc(RS.RenderStepped) local b1,_,b3=cc(RS.PreRender)
local where,add={},0
local W=workspace local cs={}
cs[1]=W.DescendantAdded:Connect(function(d) add=add+1 if add%7==0 then local p,ch=d,{} while p and p~=W do ch[#ch+1]=p.Name p=p.Parent end local k=table.concat({ch[#ch] or "",ch[#ch-1]==S.plot and "" or (ch[#ch-1]==(S.plot and S.plot.Name) and "MINE" or "other"),ch[#ch-2] or ""},"/") where[k]=(where[k] or 0)+7 end end)
local P={a=0,b=0,c=0,d=0,n=0} local tR,tS,tP
cs[2]=RS.PreRender:Connect(function() tR=clk() end) cs[3]=RS.PreSimulation:Connect(function() tS=clk() if tR then P.a=P.a+(tS-tR) P.n=P.n+1 end end)
cs[4]=RS.PostSimulation:Connect(function() tP=clk() if tS then P.b=P.b+(tP-tS) end end) cs[5]=RS.Heartbeat:Connect(function() if tP then P.c=P.c+(clk()-tP) end end)
local mem,t0,nx={},clk(),0 local pc,pn=nil,0 local files=0 local hb,hn=0,0
while clk()-t0<50 do RS.Heartbeat:Wait() local pc2=T.peerCache and T.peerCache.at if pc2~=pc then pc=pc2 pn=pn+1 end hb=hb+St.HeartbeatTimeMs hn=hn+1 if clk()-t0>=nx then nx=nx+1 mem[#mem+1]=math.floor(St:GetTotalMemoryUsageMb()) end end
for _,c in ipairs(cs) do c:Disconnect() end local el=clk()-t0
print(" total each s",table.concat(mem," "))
print((" phases ms: PreRender>PreSim %.2f | PreSim>PostSim %.2f | PostSim>Heartbeat %.2f | hbMs %.2f | peers() reads/min %.0f"):format(P.a/P.n*1000,P.b/P.n*1000,P.c/P.n*1000,hb/hn,pn*60/el))
local z={} for k,v in pairs(where) do z[#z+1]={k,v} end table.sort(z,function(a,b) return a[2]>b[2] end) local q={} for i=1,8 do if z[i] then q[i]=z[i][1].."="..("%.0f/s"):format(z[i][2]/el) end end print(" wsAdd",("%.0f/s"):format(add/el),table.concat(q," "))
local e1,e2=cc(RS.RenderStepped) local f1,_,f3=cc(RS.PreRender) print(" RenderStepped",a1.."->"..e1,"StateManager",a2.."->"..e2,"PreRender",b1.."->"..f1,"Spring",b3.."->"..f3)
-- calibration: does HeartbeatTimeMs include resumed threads?
local x={} for i=1,8 do task.wait() local t=clk() while clk()-t<0.006 do end RS.Heartbeat:Wait() RS.Heartbeat:Wait() x[#x+1]=("%.1f"):format(St.HeartbeatTimeMs) end print(" calib hbMs after 6ms busy",table.concat(x," "))
-- how many files a peers() reads
local ok,fs=pcall(listfiles,"SAB/team") local n,live=0,0 local names={} for _,f in ipairs(ok and fs or {}) do local nm=tostring(f):match("([^/\\]+)%.txt$") if nm and nm~=T.me and not nm:find("^trade_") and not nm:find("^given_") and nm~="owed" and not nm:find("^stall_") and not nm:find("^goislands_") and not nm:find("^gxp_on_") and nm~="econ" and nm~="si_known" then n=n+1 names[#names+1]=nm end end
local t=clk() for _,nm in ipairs(names) do pcall(readfile,"SAB/team/"..nm..".txt") end print(" peers reads",n,("%.2f ms"):format((clk()-t)*1000),table.concat(names,","):sub(1,700))
if B.me=="o_oFlame3" or B.me=="PINKYSAYSG" then for i=1,14 do if SAB.logAll[i] then print("  L",tostring(SAB.logAll[i]):sub(1,140)) end end for i=1,8 do if T.log[i] then print("  T",tostring(T.log[i]):sub(1,140)) end end end
local ok2,br=pcall(listfiles,"SAB/bridge") print(" bridge folders",#(ok2 and br or {}),"SAB/bridge last",tostring(G.SAB_BRIDGE.last),"ran",G.SAB_BRIDGE.ran)
