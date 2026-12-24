--id:1798114324963
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM
local function dump(t,d) d=d or 0 if type(t)~="table" then return tostring(t) end if d>5 then return "{..}" end local s={} for k,v in pairs(t) do s[#s+1]=tostring(k).."="..(type(v)=="function" and "fn" or dump(v,d+1)) end table.sort(s) return "{"..table.concat(s,",").."}" end
local o={} local function p(...) local a={...} for i=1,#a do a[i]=tostring(a[i]) end o[#o+1]=table.concat(a," ") end
local at={} for k,v in pairs(LP:GetAttributes()) do at[#at+1]=k.."="..tostring(v):sub(1,160) end table.sort(at)
p("ATTR",table.concat(at," | "))
p("NOW",workspace:GetServerTimeNow(),"WEATHER",RS:GetAttribute("CurrentWeather"),RS:GetAttribute("WeatherCycle"),"SL",RS:GetAttribute("ServerLuck"),"seats",tostring(workspace:FindFirstChild("NightSeats")))
local ra={} for k,v in pairs(RS:GetAttributes()) do ra[#ra+1]=k.."="..tostring(v):sub(1,80) end table.sort(ra) p("RSATTR",table.concat(ra," | "))
p("MONEY",LP:FindFirstChild("MoneyValue") and LP.MoneyValue.Value)
local pl=SAB.S.plot if pl then local pa={} for k,v in pairs(pl:GetAttributes()) do pa[#pa+1]=k.."="..tostring(v):sub(1,80) end p("PLOT",table.concat(pa," | "))
 local ws=pl:FindFirstChild("WaxStations") local u,b,op=0,0,{} for _,s in ipairs(ws and ws:GetChildren() or {}) do if s:GetAttribute("Unlocked") then u=u+1 end if s:GetAttribute("HasSquishy") then b=b+1 op[#op+1]=s.Name..":"..tostring(s:GetAttribute("PourLong")).."/"..tostring(s:GetAttribute("PourFull")).."/"..tostring(s:GetAttribute("Helpers")) end end p("STATIONS",u,b,table.concat(op," ")) end
p("UP",dump(T.up)) p("CALLS",dump(T.calls)) p("DP",dump(T.dp)) p("CAMP",tostring(T.campFirst),tostring(SAB.CF.msg),"n",SAB.CF.n,"fails",SAB.CF.fails,"lost",SAB.CF.lost)
p("HX",SAB.HX.n,SAB.HX.calls,SAB.HX.fails,SAB.HX.msg,"waits",SAB.HX.waits) p("SNOW",dump(T.snow))
p("VER",T.version,"mode",T.mode,"status",SAB.S.reason,"cfg",dump({Help=SAB.CFG.Help,HG=SAB.CFG.HelpGuild,Camp=SAB.CFG.Campfire,Quests=SAB.CFG.Quests,Every=SAB.CFG.Every,xp=SAB.CFG.GuildXpBuy}))
local ok,st=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d=ok and type(st)=="table" and (st.data or st) or {}
local ks={} for k in pairs(d) do ks[#ks+1]=tostring(k) end table.sort(ks) p("KEYS",table.concat(ks,","))
for _,k in ipairs({"points","tasks","week","goal","bar","jar","bank","gw","asks","lastWeek","weekCard","cards","card","shop"}) do if d[k]~=nil then p("ST."..k,dump(d[k]):sub(1,2600)) end end
local c=d.clan if type(c)=="table" then local cc={} for k,v in pairs(c) do if type(v)~="table" then cc[k]=v end end p("CLAN",dump(cc)) end
local L={} for _,x in ipairs(T.log or {}) do local s=tostring(x) local l=s:lower() if l:find("daily") or l:find("camp") or l:find("snow") or l:find("offline") or l:find("team up") or l:find("calls") or l:find("ask") or l:find("guild") or l:find("advent") then L[#L+1]=s:sub(1,180) end end
p("LOG",#(T.log or {}),table.concat(L," / ",math.max(1,#L-14)))
B.post("g1",table.concat(o,"\n"))
print(B.me,"ok",#o)
