--id:1798407798093
--to:PINKYSAYSG,o_oFlame3
local St=game:GetService("Stats") local t0,L=os.clock(),{} local last=St:GetTotalMemoryUsageMb() local drops={} local fr=0 local worst=0 local c=game:GetService("RunService").Heartbeat:Connect(function(dt) if dt>worst then worst=dt end fr=math.max(fr,dt) end)
local nx=0 while os.clock()-t0<200 do task.wait(0.5) local m=St:GetTotalMemoryUsageMb() if m<last-80 then drops[#drops+1]=os.date("!%H:%M:%S",os.time()-21600)..(" %d->%d"):format(last,m) end last=m if os.clock()-t0>=nx then nx=nx+10 L[#L+1]=math.floor(m).."/"..math.floor(fr*1000) fr=0 end end c:Disconnect()
print(B.me,"mem/worst frame ms per 10s",table.concat(L," ")) print(" drops",table.concat(drops," | "))
