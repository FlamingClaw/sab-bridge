--id:1798894211982
--to:o_oFlame3
for _,p in ipairs(game.Players:GetPlayers()) do print("P",p.Name,p.UserId) end
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local v=R:InvokeServer("state") local d=v.data.gw.derby
print("NOW",os.date("%H:%M:%S"),os.time())
local s="" for i,x in ipairs(d.standings) do s=s..i.."."..x.nm.."="..x.s.." " end print("HEAT racers",d.racers,s)
local function j(t) local o={} for a,b in pairs(t) do o[#o+1]=tostring(a).."="..(type(b)=="table" and "{"..j(b).."}" or tostring(b)) end table.sort(o) return table.concat(o,",") end
pcall(function() for k,p in pairs(d.points) do if type(p)=="table" then print("M",k,j(p)) else print("M",k,tostring(p)) end end end)
local o={} for a,b in pairs(d) do if type(b)~="table" then o[#o+1]=a.."="..tostring(b) end end print("DK",table.concat(o," "))
local ok,t=pcall(function() return R:InvokeServer("gw","top") end) if ok and type(t)=="table" then local D=t.data or t local r=D.rows or {} for i,x in ipairs(r) do if i<=10 then print("G",i,tostring(x.nm),tostring(x.s)) end end local k={} for a,b in pairs(D) do if type(b)~="table" then k[#k+1]=a.."="..tostring(b) end end print("topinfo",table.concat(k," ")) else print("top err",tostring(t)) end
print("TOPT",os.date("%H:%M:%S"),os.time())
if HISTDUMP then local H=getgenv().SAB_DERBYHIST if H then print("HN",#H.list) local step=math.max(1,math.floor(#H.list/45)) for i,x in ipairs(H.list) do if i==1 or i==#H.list or i%step==0 then local o={} for a,b in pairs(x.oth) do o[#o+1]=tostring(a):sub(1,9).."="..b end table.sort(o) print("H",os.date("%H:%M:%S",x.t),x.t,"own",x.own,table.concat(o," ")) end end else print("NOHIST") end end
