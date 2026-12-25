--id:1798230749828
--to:o_oFlame3
local h=game:GetService("HttpService")
if B.me=="o_oFlame3" then local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data.gw.derby
 local c={} for k,x in pairs(d) do if type(x)~="table" then c[#c+1]=k.."="..tostring(x) end end table.sort(c) print("DERBY",table.concat(c," ")) 
 for _,p in ipairs(d.points or {}) do print("P",(h:JSONEncode(p)):sub(1,260)) end
 local t=v.data.tasks if t then print("TASKS",(h:JSONEncode(t)):sub(1,1500)) end end
