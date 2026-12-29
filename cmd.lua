--id:1798522450563
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local h=game:GetService("HttpService") local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local v=R:InvokeServer("state") local d=v.data.gw.derby local s="" for i,x in ipairs(d.standings) do s=s..i.."."..x.nm.."="..x.s.." " end print("HEAT",os.date("%H:%M:%S"),os.time(),"racers",d.racers,s)
local ok,t=pcall(function() return R:InvokeServer("gw","top") end) if ok and type(t)=="table" then local D=t.data or t local r=D.rows or {} print("TOP rows",#r) for i,x in ipairs(r) do if i<=12 or x.me or tostring(x.nm)=="Dawg" then print("G",i,tostring(x.nm),tostring(x.s),"lv",tostring(x.lv),x.me and "ME" or "") end end local k={} for a,b in pairs(D) do if type(b)~="table" then k[#k+1]=a.."="..tostring(b) end end print("topinfo",table.concat(k," ")) else print("top err",tostring(t)) end
local H=getgenv().SAB_DERBYHIST if H then for i,x in ipairs(H.list) do if i==1 or i==#H.list or i%8==0 then local o={} for a,b in pairs(x.oth) do o[#o+1]=tostring(a):sub(1,6).."="..b end table.sort(o) print("H",os.date("%H:%M",x.t),"own",x.own,table.concat(o," ")) end end end
