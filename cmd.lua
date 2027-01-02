--id:1798894737379
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local St=game:GetService("Stats") local RunS=game:GetService("RunService") local LP=game.Players.LocalPlayer
local function mem() local sum,int,lua=0,0,0 for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v then sum=sum+v if t.Name=="Internal" then int=v elseif t.Name=="LuaHeap" then lua=v end end end return ("%d/%.1f/%.0f"):format(sum,int,lua) end
local main=T.role=="main"
local function rs() local n,s=0,0 for _,c in ipairs(getconnections(RunS.RenderStepped)) do n=n+1 local nm pcall(function() nm=tostring(getfenv(c.Function).script) end) if nm=="StateManager" then s=s+1 end end return n.."("..s..")" end
local m0=mem() local i0=St.InstanceCount
local L,big,hb,hn,hx={}, {},0,0,0
local t0,nx=os.clock(),0 local n=0 local sumx=0 local o100=0
local pa,pad,st,k,rolls,prev,nk=0,0,0,0,0,nil,0 local p0=T.unstick.pulls local P=SAB.S.plot
while os.clock()-t0<150 do
 local x=RunS.Heartbeat:Wait() n=n+1 sumx=sumx+x local h=St.HeartbeatTimeMs hb=hb+h hn=hn+1 if h>hx then hx=h end
 if x>0.1 then o100=o100+1 end
 if x>0.115 then big[#big+1]=("%d:%.0f"):format((os.time()%1000),x*1000) end
 local c=os.clock()-t0
 if main and c>=nk then nk=c+0.25 k=k+1 if LP:GetAttribute("AutoRollPaused") then pa=pa+1 end local m=P and P:FindFirstChild("RolledSquishy") local it=m and m:GetChildren()[1] if it then pad=pad+1 end if it~=prev and it then rolls=rolls+1 end prev=it if not SAB.S.running then st=st+1 end end
 if main and c>=nx then nx=c+15 L[#L+1]=rs() end
end
print(B.me,"t",os.time(),"mem before",m0,"after",mem(),"inst",i0,St.InstanceCount,"heapKB",math.floor(gcinfo()))
print((" frames %d avg %.1f ms, >100: %d, heartbeat script ms avg %.1f max %.1f, spikes(sec:ms) %s"):format(n,sumx/n*1000,o100,hb/hn,hx,table.concat(big," ")))
if main then print(" RS over time",table.concat(L," ")) print((" paused %d%% pad busy %d%% farm held %d%% butters seen %d pulls %d"):format(pa/k*100,pad/k*100,st/k*100,rolls,T.unstick.pulls-p0))
 local ok,l=pcall(readfile,"SAB/closer/look.txt") print(l) end
