--id:1798323381294
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local RS=game:GetService("ReplicatedStorage") local LP=game:GetService("Players").LocalPlayer
local o={} local function p(...) local a=table.pack(...) for i=1,a.n do a[i]=tostring(a[i]) end o[#o+1]=table.concat(a," ") end
local SI=require(RS.Modules.SquishyInfo)
local T=G.SAB_TEAM
p("=====",LP.Name,"now",math.floor(workspace:GetServerTimeNow()))
local at={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("snowfl") or l:find("wrap") or l:find("gift") or l:find("golden") or l:find("dice") or l:find("present") or l:find("elf") or l:find("christmas") or l:find("workshop") or l:find("savedboost") or l:find("dailyboost") or l:find("glazech") or l:find("waxingc") or l:find("invent") or l:find("stored") or l:find("luckrange") or k=="SquishyEquipped" or k=="Island" then at[#at+1]=k.."="..tostring(v) end end
table.sort(at) p(table.concat(at," | "))
local ga={} for k,v in pairs(RS:GetAttributes()) do local l=k:lower() if l:find("christmas") or l:find("wrap") or l:find("gift") then ga[#ga+1]=k.."="..tostring(v) end end p("RS",table.concat(ga," | "))
local R=RS.Remotes
local ok,v=pcall(function() return R.WrappingAction:InvokeServer("state") end)
if ok and type(v)=="table" then local ks={} for k,x in pairs(v) do if type(x)~="table" then ks[#ks+1]=k.."="..tostring(x) end end p("WRAP",table.concat(ks," "))
 for _,r in ipairs(v.rows or {}) do local q={} for k,x in pairs(r) do if k~="displayName" and k~="name" then q[#q+1]=k.."="..tostring(type(x)=="table" and "tbl" or x) end end table.sort(q) p(" R",r.name,table.concat(q," ")) end
else p("WRAP fail",v) end
task.wait(1.5)
local ok,v=pcall(function() return R.EditStack:InvokeServer("State",nil) end)
if ok and type(v)=="table" and v.state then local s=v.state local ks={} for k,x in pairs(s) do ks[#ks+1]=k.."="..(type(x)=="table" and ("#"..#x) or tostring(x)) end p("STACK",table.concat(ks," "))
 local e1=s.stored and s.stored[1] if e1 then local q={} for k,x in pairs(e1) do q[#q+1]=k.."="..tostring(x) end p("stored1",table.concat(q," ")) end
 local c={} for _,e in ipairs(s.entries or {}) do local g=(e.glaze or "")~="" and "*" or "" c[e.name..g]=(c[e.name..g] or 0)+1 end local q={} for k,n in pairs(c) do q[#q+1]=k.."x"..n end p("entries",table.concat(q," "))
 local tot=0 for _,e in ipairs(s.stored or {}) do tot=tot+(tonumber(e.count) or 1) p(" S",e.name,"x"..tostring(e.count or 1),"g="..tostring(e.glaze),"rar="..tostring((SI[e.name] or {}).rarity),"lim="..tostring(e.limited),"fav="..tostring(e.favorite),"unw="..tostring(e.unwaxed)) end p("stored total",tot)
else p("STACK fail",v) end
task.wait(1.5)
local ok,v=pcall(function() return R.ChristmasAction:InvokeServer("state") end)
if ok and type(v)=="table" then local s=v.state or v for k,x in pairs(s) do if type(x)=="table" then local q={} for a,b in pairs(x) do q[#q+1]=tostring(a).."="..tostring(b) end p("XMAS",k,table.concat(q," ")) else p("XMAS",k,x) end end end
if T then p("T",T.role,"best",T.BESTNAME,"rar",T.BESTRAR,"wrap",T.wrap and T.wrap.msg,T.wrap and T.wrap.done,"snow",T.snow and T.snow.msg,"goldhold",T.goldHold and T.goldHold(),"tierAt",T.tierAt,"soon",T.tierSoon and T.tierSoon(),"elf",T.elf and T.elf.msg,"qs",T.qs and T.qs.stored,T.qs and T.qs.want,"step",T.stepName,"camp",T.campFirst)
 local ok2,pk=pcall(function() return 1 end) end
p("off flags WRAP",G.SAB_TEAM_WRAP,"SNOW",G.SAB_TEAM_SNOW)
print(table.concat(o,"\n"))
if T then local n=0 for i=#T.log,1,-1 do local l=T.log[i] l=type(l)=="table" and (l.t or l[1]) or l l=tostring(l) if l:find("WRAP") or l:find("SNOWFL") or l:find("GOLD") or l:find("PRESENT") then n=n+1 print("LOG",l:sub(1,200)) if n>8 then break end end end end
