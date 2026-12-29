--id:1798524042780
--to:o_oFlame3
local h=game:GetService("HttpService") local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local v=R:InvokeServer("state") local d=v.data.gw.derby
print("T",os.time(),"own",(function() for _,x in ipairs(d.standings) do if x.nm=="Dawg" then return x.s end end end)())
for _,p in ipairs(d.points or {}) do local n=game.Players:GetPlayerByUserId(tonumber(p.u) or 0) if n then print("P",n.Name,h:JSONEncode(p)) end end
local ok,t=pcall(function() return R:InvokeServer("gw","top") end) if ok and type(t)=="table" then local D=t.data or t for i,x in ipairs(D.rows or {}) do if i<=6 then print("G",i,tostring(x.nm),tostring(x.s)) end end end
print("C",h:JSONEncode(v.data.quests or v.data.q or {}):sub(1,2500))
local k={} for a,b in pairs(v.data) do k[#k+1]=a..":"..type(b) end print("K",table.concat(k," "))
