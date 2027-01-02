--id:1798882550517
--to:o_oFlame3
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local function go() local ok,t=pcall(function() return R:InvokeServer("gw","top") end) local D=ok and type(t)=="table" and (t.data or t) or {} return D.rows or {},D end
local r,D=go() if #r==0 then print("retry",tostring(D.reason)) task.wait(6) r,D=go() end
print("TOP",os.time(),#r,"nextAt",tostring(D.nextAt),tostring(D.reason)) for i,x in ipairs(r) do if i<=10 or x.nm=="Dawg" then print("G",i,tostring(x.nm),tostring(x.s),"lv",tostring(x.lv)) end end
local d=R:InvokeServer("state").data.gw.derby print("HEAT3",os.time(),d.standings[1].nm,d.standings[1].s,d.standings[2].nm,d.standings[2].s)
local H=getgenv().SAB_DERBYHIST if H then local n=0 for i,x in ipairs(H.list) do if i<=8 then print("HL",i,x.t,os.date("%H:%M:%S",x.t),x.own) end n=i end print("HLn",n) end
print("joined",os.date("%H:%M:%S",os.time()-math.floor(workspace.DistributedGameTime)),"client time s",math.floor(workspace.DistributedGameTime))
