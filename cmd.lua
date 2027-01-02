--id:1798882499186
--to:o_oFlame3
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local d=R:InvokeServer("state").data.gw.derby local H=game:GetService("HttpService")
local s="" for i,x in ipairs(d.standings) do if i<=4 or x.nm=="Dawg" then s=s..i.."."..x.nm.."="..x.s.." " end end print("HEAT2",os.time(),s)
for a,p in pairs(d.points) do print("P",tostring(a),H:JSONEncode(p):sub(1,260)) end
