--id:1798286450747
--to:o_oFlame3
local h=game:GetService("HttpService") local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local function g() local v=R:InvokeServer("state") return v.data.gw.derby end
local names={} for _,p in ipairs(game.Players:GetPlayers()) do names[tostring(p.UserId)]=p.Name end
local d=g() local a={} for _,p in ipairs(d.points or {}) do a[tostring(p.u)]=p end local t=os.clock() if not B.x then print("raw",(h:JSONEncode(d.points[1])):sub(1,300)) end
task.wait(100) local e=g() local m=(os.clock()-t)/60
for _,p in ipairs(e.points or {}) do local o=a[tostring(p.u)] if o and names[tostring(p.u)] then local s=names[tostring(p.u)]..": " for k,v in pairs(p) do if type(v)=="table" then for kk,vv in pairs(v) do local ov=type(o[k])=="table" and o[k][kk] or 0 if tonumber(vv) and vv~=ov then s=s..kk.."="..("%.1f"):format((vv-ov)/m).." " end end elseif tonumber(v) and k~="u" and v~=o[k] then s=s..k.."="..("%.1f"):format((v-(o[k] or 0))/m).." " end end print(s) end end print("per minute over",m)
