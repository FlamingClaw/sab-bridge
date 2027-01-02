--id:1798882516186
--to:o_oFlame3
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local function go() local ok,t=pcall(function() return R:InvokeServer("gw","top") end) local D=ok and type(t)=="table" and (t.data or t) or {} return D.rows or {},D end
local r,D=go() if #r==0 then print("retry",tostring(D.reason)) task.wait(6) r,D=go() end
print("TOP",os.time(),#r,"nextAt",tostring(D.nextAt),tostring(D.reason)) for i,x in ipairs(r) do if i<=10 or x.nm=="Dawg" then print("G",i,tostring(x.nm),tostring(x.s),"lv",tostring(x.lv)) end end
local d=R:InvokeServer("state").data.gw.derby print("HEAT3",os.time(),d.standings[1].nm,d.standings[1].s,d.standings[2].nm,d.standings[2].s)
