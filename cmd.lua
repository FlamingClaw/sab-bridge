--id:1798407402253
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local St=game:GetService("Stats") local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local S,PF,U,CFG=SAB.S,SAB.PF,SAB.U,SAB.CFG
local RS=game:GetService("RunService") local LP=game.Players.LocalPlayer
local SECS=45
local dts,hb,rc,rg,ph={}, {}, {}, {}, {} local alloc,last,gcs=0,collectgarbage("count"),0
local add,rem,uiT,uiP,pgA,slot=0,0,0,0,0,0
local cs={}
cs[#cs+1]=RS.Heartbeat:Connect(function(dt) dts[#dts+1]=dt local h=collectgarbage("count") if h>last then alloc=alloc+(h-last) elseif h<last-2000 then gcs=gcs+1 end last=h
 local function g(k,l) local ok,v=pcall(function() return St[k] end) if ok then l[#l+1]=v end end g("HeartbeatTimeMs",hb) g("RenderCPUFrameTime",rc) g("RenderGPUFrameTime",rg) g("PhysicsStepTimeMs",ph) end)
cs[#cs+1]=workspace.DescendantAdded:Connect(function() add=add+1 end) cs[#cs+1]=workspace.DescendantRemoving:Connect(function() rem=rem+1 end)
cs[#cs+1]=LP.PlayerGui.DescendantAdded:Connect(function() pgA=pgA+1 end)
local by={}
for _,d in ipairs(SAB.sg:GetDescendants()) do if d:IsA("TextLabel") or d:IsA("TextButton") then cs[#cs+1]=d:GetPropertyChangedSignal("Text"):Connect(function() uiT=uiT+1 for k,v in pairs(U) do if v==d then by[k]=(by[k] or 0)+1 break end end end) end
 if d:IsA("GuiObject") then cs[#cs+1]=d:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() uiP=uiP+1 end) cs[#cs+1]=d:GetPropertyChangedSignal("Visible"):Connect(function() uiP=uiP+1 end) end end
local h0,m0,t0,r0,p0=gcinfo(),St:GetTotalMemoryUsageMb(),os.clock(),S.rolls,T.dp and T.dp.pulls
local w={} local lastT={} while os.clock()-t0<SECS do task.wait(1) for _,a in ipairs(T.ACCOUNTS) do local ok,b=pcall(readfile,"SAB/team/"..a..".txt") local t=ok and b:match("^t=(%d+)") if t and t~=lastT[a] then if lastT[a] then w[a]=(w[a] or 0)+1 end lastT[a]=t end end end
for _,c in ipairs(cs) do c:Disconnect() end
local el=os.clock()-t0
local function avg(l) local s,m=0,0 for _,v in ipairs(l) do s=s+v if v>m then m=v end end return ("%.3f(max %.2f)"):format(#l>0 and s/#l or 0,m) end
local s2={} for _,d in ipairs(dts) do s2[#s2+1]=d end table.sort(s2) local o100,o200=0,0 for _,d in ipairs(dts) do if d>0.1 then o100=o100+1 end if d>0.2 then o200=o200+1 end end
print(B.me,"secs",math.floor(el),"frames",#dts,("fps %.1f p50 %.1f p95 %.1f p99 %.1f max %.1f ms"):format(#dts/el,s2[#s2//2]*1000,s2[math.floor(#s2*0.95)]*1000,s2[math.floor(#s2*0.99)]*1000,s2[#s2]*1000),">100ms",o100,">200ms",o200)
print(" hbMs",avg(hb),"phys",avg(ph),"renderCPU s",avg(rc),"renderGPU s",avg(rg))
print((" heap alloc %.0f KB/s, big GCs %d, heap %d->%d MB, total %d->%d"):format(alloc/el,gcs,h0/1024,gcinfo()/1024,m0,St:GetTotalMemoryUsageMb()))
print((" ws add/s %.1f rem/s %.1f, PlayerGui add/s %.1f, UI text/min %.0f colour+visible/min %.0f, rolls/min %.0f"):format(add/el,rem/el,pgA/el,uiT*60/el,uiP*60/el,(S.rolls-r0)*60/el))
local x={} for k,v in pairs(by) do x[#x+1]=k.."="..v end print(" uiBy",table.concat(x," "))
local y={} for k,v in pairs(w) do y[#y+1]=k.."="..("%.1f/min"):format(v*60/el) end print(" statusWrites",table.concat(y," "))
-- connections by script
for _,nm in ipairs({"RenderStepped","PreRender","Heartbeat"}) do local by2={} for _,c in ipairs(getconnections(RS[nm])) do if c.Enabled~=false then local src="?" pcall(function() src=debug.info(c.Function,"s") end) src=tostring(src):gsub("^.*%.([^%.]+%.[^%.]+)$","%1"):sub(1,48) by2[src]=(by2[src] or 0)+1 end end local z={} for k,v in pairs(by2) do z[#z+1]={k,v} end table.sort(z,function(a,b) return a[2]>b[2] end) local q={} for i=1,14 do if z[i] then q[i]=z[i][1].."="..z[i][2] end end print(" "..nm,table.concat(q," ")) end
local function tm(f,m) local t=os.clock() for i=1,m do f() end return ("%.3fms"):format((os.clock()-t)*1000/m) end
local st=S.plot and S.plot:FindFirstChild("WaxStations")
print(" time healthText "..tm(function() pcall(T.healthText) end,3),"24 stations 2 attrs "..tm(function() for _,s in ipairs(st:GetChildren()) do local _=s:GetAttribute("HasSquishy"),s:GetAttribute("PourId") end end,20),"farmTab puts "..tm(function() for i=1,20 do local l=U.info local _=l.Text==i end end,20),"scan stack "..tm(function() for _,b in ipairs(S.plot.SquishyStack:GetChildren()) do local _=b.Name,b:GetAttribute("Glazed") end end,3))
