--id:1798117356493
--to:all
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB
local LP=game:GetService("Players").LocalPlayer local RS=game:GetService("ReplicatedStorage")
local out={} local function w(...) local t={} for _,v in ipairs({...}) do t[#t+1]=tostring(v) end out[#out+1]=table.concat(t," ") end
local function enc(v,d) d=d or 0 if type(v)~="table" then return tostring(v) end if d>4 then return "{..}" end local o={} local n=0 for k,x in pairs(v) do n=n+1 if n>40 then o[#o+1]="..." break end o[#o+1]=tostring(k).."="..enc(x,d+1) end return "{"..table.concat(o,",").."}" end
w(B.me,"v"..tostring(T.version),"t",math.floor(workspace:GetServerTimeNow()),"mode",T.mode,"run",SAB.S.running,"camp",T.campFirst,"weather",RS:GetAttribute("WeatherCycle"),"WAt",RS:GetAttribute("AdminShowWeatherAt"),RS:GetAttribute("AdminShowWeather"))
if T.role=="main" then local p,n=0,0 for i=1,20 do local a=LP:GetAttribute("AutoRollPaused") n=n+1 if a then p=p+1 end task.wait(0.5) end w("paused",p.."/"..n,LP:GetAttribute("AutoRollPaused"),"held",LP:GetAttribute("SquishyEquipped"),"crate",SAB.CRATE and SAB.CRATE.on,SAB.CRATE and SAB.CRATE.waiting) end
w("msgs elf",T.elf.msg,"| wrap",T.wrap.msg,"at",math.floor(T.wrap.at-os.clock()),"| snow",T.snow.msg,"| g",T.g.msg,"| x11",T.x11.msg,"| pass",enc(T.pass):sub(1,500))
w("clan left",enc(T.clan.left),"texts",enc(T.clan.texts),"rareRar",T.clan.rareRar,"done",T.clan.done,T.clan.n,"| qs",enc(T.qs),"| fill",enc(T.fill):sub(1,300))
w("attrs gp",LP:GetAttribute("GoldenPulls"),"glz",LP:GetAttribute("GlazeCharges"),"flakes",LP:GetAttribute("Snowflakes"),LP:GetAttribute("SnowflakesTotal"),"wrapped",LP:GetAttribute("GiftsWrapped"),"ready",LP:GetAttribute("WrapReady"),"claimed",LP:GetAttribute("WrapClaimed"),"rank",LP:GetAttribute("ChristmasPassRank"),"waxing",LP:GetAttribute("WaxingCount"),"money",LP:GetAttribute("BoardValueMoney"))
local ok,st=pcall(function() return RS.Remotes.WrappingAction:InvokeServer("state") end)
if ok and type(st)=="table" then local rows=st.rows st.rows=nil w("WRAP",enc(st):sub(1,900)) for _,r in ipairs(rows or {}) do w("  row",r.name,r.count,r.snowflakes,r.glaze,r.favorites,r.last and "last" or "",r.best and "best" or "",r.rarity) end local p=T.wrapPick(rows) local s=0 for _,x in ipairs(p) do s=s+x.count*x.flakes end w("  pick",#p,"flakes",s) end
task.wait(1)
local ok2,v=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
if ok2 and type(v)=="table" and v.data then local d=v.data w("lastWeek",enc(d.lastWeek):sub(1,1500)) w("card",d.gw and d.gw.card and (tostring(d.gw.card.week).." "..tostring(d.gw.card.name).." flags"..tostring(d.gw.card.flags).." cards "..tostring(d.gw.cards and #d.gw.cards)) or "none","mine",d.gw and d.gw.derby and d.gw.derby.mine,"pts",d.points,"votes",enc(d.votes):sub(1,300),"hist",enc(d.history):sub(1,900)) end
for _,l in ipairs(T.log or {}) do local s=tostring(l) if s:find("PRESENT") or s:find("WRAP") or s:find("SNOW") or s:find("daily") or s:find("GOLD") or s:find("ELF") or s:find("ADVENT") or s:find("pop") or s:find("claimed") then w(" L",s:sub(1,190)) end end
w("pops",enc(T.pops))
B.post("p2_"..B.me,table.concat(out,"\n")) print(B.me,"ok",#table.concat(out,"\n"))
