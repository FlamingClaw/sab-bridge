--id:1798407344198
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local St=game:GetService("Stats") local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local S,PF,U,CFG=SAB.S,SAB.PF,SAB.U,SAB.CFG
local LP=game.Players.LocalPlayer local RS=game:GetService("RunService")
local function n(t) local k=0 for _ in pairs(t or {}) do k=k+1 end return k end
local function rd(o,k) local ok,v=pcall(function() return o[k] end) return ok and v or nil end
print(B.me,"t",os.time(),"gameTime",math.floor(workspace.DistributedGameTime),"loadedAgo",math.floor(os.clock()-(T.loadedAt or 0)))
print(" total",math.floor(St:GetTotalMemoryUsageMb()),"peak",tostring(PF.memPeak),"heapMB",math.floor(gcinfo()/1024),"rbxInstCount",tostring(rd(St,"InstanceCount")),"prims",tostring(rd(St,"PrimitivesCount")))
local tags={} for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v and v>4 then tags[#tags+1]=t.Name.."="..math.floor(v) end end
print(" tags",table.concat(tags," "))
print(" stats hbMs",tostring(rd(St,"HeartbeatTimeMs")),"phys",tostring(rd(St,"PhysicsStepTimeMs")),"frame",tostring(rd(St,"FrameTime")),"rcpu",tostring(rd(St,"RenderCPUFrameTime")),"rgpu",tostring(rd(St,"RenderGPUFrameTime")),"draw",tostring(rd(St,"SceneDrawcallCount")),"tri",tostring(rd(St,"SceneTriangleCount")),"recvKB",tostring(rd(St,"DataReceiveKbps")),"sendKB",tostring(rd(St,"DataSendKbps")))
-- instances, sliced
local function cnt(root,cls) local k,t0=0,os.clock() local ok,l=pcall(function() return root:GetDescendants() end) if not ok then return -1 end for i,d in ipairs(l) do k=k+1 if cls then local c=d.ClassName cls[c]=(cls[c] or 0)+1 end if i%500==0 and os.clock()-t0>0.004 then task.wait() t0=os.clock() end end return k end
local cls={} local ws=cnt(workspace,cls) local L={} for c,k in pairs(cls) do L[#L+1]={c,k} end table.sort(L,function(a,b) return a[2]>b[2] end) local o={} for i=1,12 do if L[i] then o[i]=L[i][1].."="..L[i][2] end end
local mine=S.plot and cnt(S.plot) or 0 local oth={} for _,p in ipairs(S.plot and S.plot.Parent:GetChildren() or {}) do if p~=S.plot then oth[#oth+1]=cnt(p) end end
print(" ws",ws,table.concat(o," ")) print(" myPlot",mine,"others",table.concat(oth,","),"RS",cnt(game:GetService("ReplicatedStorage")),"players",#game.Players:GetPlayers())
local W={} for _,c in ipairs(workspace:GetChildren()) do local k=#c:GetDescendants() if k>800 then W[#W+1]=c.Name.."="..k end end print(" wsTop",table.concat(W," "))
if S.plot then local P={} for _,c in ipairs(S.plot:GetChildren()) do local k=#c:GetDescendants() if k>300 then P[#P+1]=c.Name.."="..k end end print(" plotTop",table.concat(P," ")) end
local pg=LP.PlayerGui local en,tot={},0 for _,g in ipairs(pg:GetChildren()) do local k=#g:GetDescendants() tot=tot+k if g:IsA("ScreenGui") and g.Enabled then en[#en+1]=g.Name..":"..k end end print(" PlayerGui",tot,"enabled",table.concat(en," "))
-- our window
local sg=SAB.sg local c2={} local k=cnt(sg,c2) local vis=0 local function walk(i) for _,c in ipairs(i:GetChildren()) do if c:IsA("GuiObject") then if c.Visible then vis=vis+1 walk(c) end else walk(c) end end end walk(sg)
local cl={} for a,b in pairs(c2) do cl[#cl+1]=a.."="..b end table.sort(cl)
local tabs={} for _,key in ipairs(U.tabKeys or {}) do if U[key] then tabs[#tabs+1]=key..":"..#U[key]:GetDescendants()..(U[key].Visible and "*" or "") end end
print(" UI",k,"visible",vis,"parent",sg.Parent and sg.Parent.Name,"enabled",sg.Enabled,"hidden",S.hidden,"root",tostring(U.root.AbsoluteSize),"rootVis",U.root.Visible,"viewport",tostring(workspace.CurrentCamera.ViewportSize)) print(" UIcls",table.concat(cl," ")) print(" tabs",table.concat(tabs," "))
print(" PF bb",n(PF.bb),"fx",n(PF.fx),"unseen",n(PF.unseen),"dropped",PF.dropped,"calmed",#(PF.calmed or {}),"queue",#(PF.queue or {}),"muteI",PF.muteI,"NoRender",CFG.NoRender,"Lite",CFG.Lite,"HideBases",CFG.HideBases,"HideHud",CFG.HideHud,"fps",PF.fps,"cap",CFG.FpsCap,"hold",PF.hold~=nil,"black",pg:FindFirstChild("SABBlack")~=nil,"MemLimit",CFG.MemLimit)
print(" T.pf",T.pf.scopes,T.pf.troves,T.pf.ms,T.pf.off,"snd",n(T.strip.snd),"conns",#T.conns,"log",#T.log,"errs",#(T.errs or {}),tostring(T.errLast),"logAll",#(SAB.logAll or {}),"evAll",#(SAB.evAll or {}),"fz.miss",T.fz and T.fz.miss,"beat.n",T.beat.n,"beat.err",tostring(T.beat.err),"SAB_TEAM_N",tostring(G.SAB_TEAM_N))
local q={} for _,nm in ipairs({"RenderStepped","PreRender","PreAnimation","PreSimulation","PostSimulation","Heartbeat","Stepped"}) do local ok,cs=pcall(function() return getconnections(RS[nm]) end) local e=0 for _,c in ipairs(ok and cs or {}) do if c.Enabled~=false then e=e+1 end end q[#q+1]=nm.."="..(ok and #cs or -1).."/"..e end print(" conns(all/enabled)",table.concat(q," "))
local function tm(f,m) local t=os.clock() for i=1,m do f() end return ("%.3fms"):format((os.clock()-t)*1000/m) end
local R={}
R[#R+1]="sweepList "..tm(function() local l={} for _,s in ipairs({PF.bb,PF.fx}) do for d in pairs(s) do l[#l+1]=d end end for _,d in ipairs(l) do local _=d.Parent and d.Enabled end end,1)
local ok,fs=pcall(listfiles,"SAB/team") R[#R+1]="teamFiles "..#(ok and fs or {}).." list "..tm(function() pcall(listfiles,"SAB/team") end,3)
R[#R+1]="read6 "..tm(function() for _,a in ipairs(T.ACCOUNTS) do pcall(readfile,"SAB/team/"..a..".txt") end end,2)
T.peerCache=T.peerCache R[#R+1]="teamView "..tm(function() pcall(T.teamView) end,2) R[#R+1]="events "..tm(function() pcall(T.events,workspace:GetServerTimeNow()) end,2)
R[#R+1]="PX.data "..tm(function() pcall(SAB.PX.data) end,3) R[#R+1]="wsDesc "..tm(function() local _=workspace:GetDescendants() end,1)
print(" timings",table.concat(R," | "))
local ok,body=pcall(readfile,"SAB/stats/"..B.me..".csv") local L2={} for l in tostring(body):gmatch("[^\n]+") do local t=l:match("^(%d+)") local m=l:match("([^,]*)$") if t and os.time()-tonumber(t)<48*3600 then L2[#L2+1]=os.date("!%d%H%M",tonumber(t)-21600)..":"..m end end print(" csvmem",table.concat(L2," "))
