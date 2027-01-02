--id:1798894155416
--to:all
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local St=game:GetService("Stats")
local tags={} local sum=0
for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v then sum=sum+v if v>15 then tags[#tags+1]=t.Name.."="..math.floor(v) end end end
print(B.me,"t",os.time(),"pid",T.myPid(),"upS",math.floor(os.clock()-T.loadedAt),"distT",math.floor(workspace.DistributedGameTime),"sumMB",math.floor(sum),table.concat(tags,","))
local okI,ic=pcall(function() return St.InstanceCount end)
local okP,pc=pcall(function() return St.PrimitivesCount end)
local cc=0 pcall(function() cc=#getconnections(game:GetService("RunService").Heartbeat) end)
local rc=0 pcall(function() rc=#getconnections(game:GetService("RunService").RenderStepped) end)
local P=SAB.PF or {}
print(" inst",okI and ic,"gameDesc",#game:GetDescendants(),"wsDesc",#workspace:GetDescendants(),"guiDesc",#game.Players.LocalPlayer.PlayerGui:GetDescendants(),"heapKB",math.floor(gcinfo()),"HB",cc,"RS",rc,"prim",okP and pc,"fps",P.fps and math.floor(P.fps*10)/10,"ping",math.floor(game.Players.LocalPlayer:GetNetworkPing()*1000),"AR",tostring(game.Players.LocalPlayer:GetAttribute("AutoRoll")),"ghost",tostring(SAB.CFG.Ghost),"lite",tostring(SAB.CFG.Lite),"calm",tostring(SAB.CFG.Calm),"run",tostring(SAB.S.running))
-- table sizes
local function size(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local R={}
local function scan(root,name,d,seen) for k,v in pairs(root) do if type(v)=="table" and not seen[v] then seen[v]=true local n=size(v) if n>=150 then R[#R+1]={n,name.."."..tostring(k)} end if d<3 then scan(v,name.."."..tostring(k),d+1,seen) end end end end
local seen={[T]=true,[SAB]=true}
pcall(scan,T,"T",1,seen) pcall(scan,SAB,"SAB",1,seen)
table.sort(R,function(a,b) return a[1]>b[1] end)
local o={} for i=1,math.min(14,#R) do o[#o+1]=R[i][2].."="..R[i][1] end
print(" tables",table.concat(o," "))
print(" pf",T.pf and T.pf.scopes,T.pf and T.pf.troves)
