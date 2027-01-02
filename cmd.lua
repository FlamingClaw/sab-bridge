--id:1798894532810
--to:all
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local St=game:GetService("Stats")
local tags,sum={},0
for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v then sum=sum+v if v>25 then tags[#tags+1]=t.Name.."="..math.floor(v*10)/10 end end end
print(B.me,"t",os.time(),"sumMB",math.floor(sum),table.concat(tags,","),"inst",St.InstanceCount,"heapKB",math.floor(gcinfo()),"pf",T.pf.scopes,T.pf.troves)
-- clean frame times, 45 s, no scan before it
task.wait(2)
local RunS=game:GetService("RunService")
local ft,t0,big={},os.clock(),{}
while os.clock()-t0<45 do local x=RunS.Heartbeat:Wait() ft[#ft+1]=x if x>0.12 then big[#big+1]=("%.0f@%.0f"):format(x*1000,os.clock()-t0) end end
table.sort(ft) local s=0 for _,x in ipairs(ft) do s=s+x end
print((" frames %d avg %.1f p95 %.1f p99 %.1f max %.0f ms big %s"):format(#ft,s/#ft*1000,ft[math.ceil(#ft*.95)]*1000,ft[math.ceil(#ft*.99)]*1000,ft[#ft]*1000,table.concat(big," ")))
if T.role=="main" then
 local U=T.unstick print(" unstick pulls",U.pulls,"rolls",game.Players.LocalPlayer:GetAttribute("TotalRolls"),"HBms",St.HeartbeatTimeMs)
 local RS=RunS local g={} for _,c in ipairs(getconnections(RS.RenderStepped)) do local sname="?" pcall(function() sname=tostring(getfenv(c.Function).script) end) g[sname]=(g[sname] or 0)+1 end
 local o={} for k,v in pairs(g) do o[#o+1]=k.."="..v end print(" RS by script",table.concat(o," "))
 local ok,l=pcall(readfile,"SAB/closer/look.txt") print(l)
end
