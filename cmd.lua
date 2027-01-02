--id:1798894990308
--to:o_oFlame3
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local t=R:InvokeServer("gw","top") local D=t.data or t local s="" for i,x in ipairs(D.rows or {}) do if i<=8 then s=s..i.."."..tostring(x.nm).."="..tostring(x.s).." " end end print("G",os.date("%H:%M:%S"),os.time(),"nextAt",tostring(D.nextAt),s)
local v=R:InvokeServer("state") local d=v.data.gw.derby print("LIVE",os.time(),d.score)
local T=getgenv().SAB_TEAM print("LOADED",os.date("%H:%M:%S",os.time()-math.floor(os.clock()-T.loadedAt)))
